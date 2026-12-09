package server

import (
	"context"
	"errors"
	"net"
	"testing"

	"github.com/btcsuite/btcd/btcutil/hdkeychain"
	"github.com/btcsuite/btcd/chaincfg"
	"github.com/stretchr/testify/require"
	"google.golang.org/grpc"
	"google.golang.org/grpc/codes"
	"google.golang.org/grpc/credentials/insecure"
	"google.golang.org/grpc/status"
	"google.golang.org/grpc/test/bufconn"
	"google.golang.org/protobuf/types/known/emptypb"

	"github.com/muun/libwallet/base/data/keys"
	libwallet "github.com/muun/libwallet/legacy"
	"github.com/muun/libwallet/platform/test/teststorage"
	"github.com/muun/libwallet/server/api"
)

func TestLightningServerPublicKeyRPC_MissingKey(t *testing.T) {
	client := newLightningServerPublicKeyTestClient(t)

	response, err := client.GetLightningServerPublicKey(t.Context(), &emptypb.Empty{})

	require.NoError(t, err)
	require.False(t, response.HasPublicKey())
}

func TestLightningServerPublicKeyRPC_SaveAndLoad(t *testing.T) {
	client := newLightningServerPublicKeyTestClient(t)
	publicKey := newLightningServerPublicKeyTestPublicKey(t, &chaincfg.RegressionNetParams)
	expectedPublicKey := api.LightningServerPublicKey_builder{
		Key: publicKey.String(), Path: "m",
	}.Build()

	saveLightningServerPublicKeyForTest(t, client, expectedPublicKey)

	requireStoredLightningServerPublicKey(t, client, expectedPublicKey)
}

func TestLightningServerPublicKeyRPC_InvalidKeyPreservesStoredKey(t *testing.T) {
	publicKey := newLightningServerPublicKeyTestPublicKey(t, &chaincfg.RegressionNetParams)
	mainnetPublicKey := newLightningServerPublicKeyTestPublicKey(t, &chaincfg.MainNetParams)
	privateKey := newLightningServerPublicKeyTestPrivateKey(t, &chaincfg.RegressionNetParams)
	expectedPublicKey := api.LightningServerPublicKey_builder{
		Key: publicKey.String(), Path: "m",
	}.Build()
	invalidPublicKeys := map[string]*api.LightningServerPublicKey{
		"missing key": nil,
		"invalid xpub": api.LightningServerPublicKey_builder{
			Key: "invalid", Path: "m",
		}.Build(),
		"private key": api.LightningServerPublicKey_builder{
			Key: privateKey.String(), Path: "m",
		}.Build(),
		"wrong network": api.LightningServerPublicKey_builder{
			Key: mainnetPublicKey.String(), Path: "m",
		}.Build(),
		"non-root path": api.LightningServerPublicKey_builder{
			Key: publicKey.String(), Path: "m/1",
		}.Build(),
		"missing path": api.LightningServerPublicKey_builder{
			Key: publicKey.String(),
		}.Build(),
	}
	for name, invalidPublicKey := range invalidPublicKeys {
		t.Run(name, func(t *testing.T) {
			client := newLightningServerPublicKeyTestClient(t)
			saveLightningServerPublicKeyForTest(t, client, expectedPublicKey)

			_, err := client.SaveLightningServerPublicKey(
				t.Context(), api.SaveLightningServerPublicKeyRequest_builder{
					PublicKey: invalidPublicKey,
				}.Build(),
			)

			requireInvalidLightningServerPublicKeyError(t, err)
			requireStoredLightningServerPublicKey(t, client, expectedPublicKey)
		})
	}
}

func TestLightningServerPublicKeyRPC_NonzeroEncodedDepth(t *testing.T) {
	client := newLightningServerPublicKeyTestClient(t)
	publicKey := newLightningServerPublicKeyTestPublicKey(t, &chaincfg.RegressionNetParams)
	childPublicKey, err := publicKey.Derive(1)
	require.NoError(t, err)
	expectedPublicKey := api.LightningServerPublicKey_builder{
		Key: childPublicKey.String(), Path: "m",
	}.Build()

	saveLightningServerPublicKeyForTest(t, client, expectedPublicKey)

	requireStoredLightningServerPublicKey(t, client, expectedPublicKey)
}

func newLightningServerPublicKeyTestClient(t *testing.T) api.WalletServiceClient {
	t.Helper()
	network := libwallet.Regtest()
	keyValueStorage := teststorage.NewTestKeyValueStorage(t)
	repository := keys.NewLightningServerPublicKeyRepository(keyValueStorage, network.ToParams())
	server := &WalletServer{lightningServerPublicKeyRepository: repository, network: network}
	listener := bufconn.Listen(1024 * 1024)
	grpcServer := grpc.NewServer(grpc.ChainUnaryInterceptor(
		RecoverUnknownErrorUnaryInterceptor(),
		RecoverPanicUnaryInterceptor(),
	))
	api.RegisterWalletServiceServer(grpcServer, server)
	t.Cleanup(func() {
		grpcServer.Stop()
		require.NoError(t, listener.Close())
	})
	go func() {
		if err := grpcServer.Serve(listener); err != nil && !errors.Is(err, grpc.ErrServerStopped) {
			t.Errorf("serve Lightning key test RPCs: %v", err)
		}
	}()
	connection, err := grpc.NewClient(
		"passthrough:///lightning-server-public-key-test",
		grpc.WithContextDialer(func(ctx context.Context, _ string) (net.Conn, error) {
			return listener.DialContext(ctx)
		}),
		grpc.WithTransportCredentials(insecure.NewCredentials()),
	)
	require.NoError(t, err)
	t.Cleanup(func() { require.NoError(t, connection.Close()) })
	return api.NewWalletServiceClient(connection)
}

func newLightningServerPublicKeyTestPrivateKey(
	t *testing.T, network *chaincfg.Params,
) *hdkeychain.ExtendedKey {
	t.Helper()
	privateKey, err := hdkeychain.NewMaster(make([]byte, 32), network)
	require.NoError(t, err)
	return privateKey
}

func newLightningServerPublicKeyTestPublicKey(
	t *testing.T, network *chaincfg.Params,
) *hdkeychain.ExtendedKey {
	t.Helper()
	privateKey := newLightningServerPublicKeyTestPrivateKey(t, network)
	publicKey, err := privateKey.Neuter()
	require.NoError(t, err)
	return publicKey
}

func saveLightningServerPublicKeyForTest(
	t *testing.T, client api.WalletServiceClient, publicKey *api.LightningServerPublicKey,
) {
	t.Helper()
	_, err := client.SaveLightningServerPublicKey(
		t.Context(), api.SaveLightningServerPublicKeyRequest_builder{PublicKey: publicKey}.Build(),
	)
	require.NoError(t, err)
}

func requireStoredLightningServerPublicKey(
	t *testing.T, client api.WalletServiceClient, expectedPublicKey *api.LightningServerPublicKey,
) {
	t.Helper()
	response, err := client.GetLightningServerPublicKey(t.Context(), &emptypb.Empty{})
	require.NoError(t, err)
	require.True(t, response.HasPublicKey())
	require.Equal(t, expectedPublicKey.GetKey(), response.GetPublicKey().GetKey())
	require.Equal(t, expectedPublicKey.GetPath(), response.GetPublicKey().GetPath())
}

func requireInvalidLightningServerPublicKeyError(t *testing.T, err error) {
	t.Helper()
	require.Error(t, err)
	grpcStatus := status.Convert(err)
	require.Equal(t, codes.InvalidArgument, grpcStatus.Code())
	require.Len(t, grpcStatus.Details(), 1)
	detail := getErrorDetail(t, grpcStatus)
	require.Equal(t, api.ErrorType_CLIENT, detail.GetType())
	require.Equal(t, int64(14_400), detail.GetCode())
	require.True(t, errorStackTraceContainsFramePackage(
		detail.GetStackTrace(), "github.com/muun/libwallet/base/domain/keys",
	))
}

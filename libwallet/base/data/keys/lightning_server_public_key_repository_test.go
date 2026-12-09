package keys_test

import (
	"fmt"
	"testing"

	"github.com/btcsuite/btcd/btcutil/hdkeychain"
	"github.com/btcsuite/btcd/chaincfg"
	"github.com/stretchr/testify/require"

	"github.com/muun/libwallet/base/data/keys"
	keymodel "github.com/muun/libwallet/base/domain/keys"
	"github.com/muun/libwallet/platform/test/teststorage"
)

func TestLightningServerPublicKeyRepository(t *testing.T) {
	ctx := t.Context()
	network := &chaincfg.RegressionNetParams
	privateKey, err := hdkeychain.NewMaster(make([]byte, 32), network)
	require.NoError(t, err)
	extendedPublicKey, err := privateKey.Neuter()
	require.NoError(t, err)
	publicKey, err := keymodel.NewLightningServerPublicKey(extendedPublicKey.String(), "m", network)
	require.NoError(t, err)
	expectedSerializedLightningServerPublicKey := fmt.Sprintf(
		`{"key":%q,"path":"m"}`, publicKey.Base58EncodedString(),
	)

	t.Run("missing key returns nil", func(t *testing.T) {
		repository := keys.NewLightningServerPublicKeyRepository(
			teststorage.NewTestKeyValueStorage(t), network,
		)
		storedPublicKey, err := repository.Load(ctx)
		require.NoError(t, err)
		require.Nil(t, storedPublicKey)
	})

	t.Run("save preserves the stored JSON format", func(t *testing.T) {
		keyValueStorage := teststorage.NewTestKeyValueStorage(t)
		repository := keys.NewLightningServerPublicKeyRepository(keyValueStorage, network)
		require.NoError(t, repository.Save(ctx, publicKey))
		storedSerializedLightningServerPublicKey, err := keyValueStorage.Get(
			"lightningServerPublicKey",
		)
		require.NoError(t, err)
		require.JSONEq(
			t, expectedSerializedLightningServerPublicKey,
			storedSerializedLightningServerPublicKey.(string),
		)
		storedPublicKey, err := repository.Load(ctx)
		require.NoError(t, err)
		require.Equal(t, publicKey.Base58EncodedString(), storedPublicKey.Base58EncodedString())
		require.Equal(t, "m", storedPublicKey.Path())
	})

	t.Run("load rejects invalid stored keys", func(t *testing.T) {
		keyValueStorage := teststorage.NewTestKeyValueStorage(t)
		repository := keys.NewLightningServerPublicKeyRepository(keyValueStorage, network)
		for _, invalidSerializedLightningServerPublicKey := range []string{
			`null`, `[]`, `{}`, `{"key":"invalid","path":"m"}`,
			fmt.Sprintf(`{"key":%q,"path":"m/1"}`, publicKey.Base58EncodedString()),
		} {
			require.NoError(t, keyValueStorage.Save(
				"lightningServerPublicKey", invalidSerializedLightningServerPublicKey,
			))
			storedPublicKey, err := repository.Load(ctx)
			require.Error(t, err)
			require.Nil(t, storedPublicKey)
		}
	})

	t.Run("invalid stored key preserves the parsing cause", func(t *testing.T) {
		keyValueStorage := teststorage.NewTestKeyValueStorage(t)
		require.NoError(t, keyValueStorage.Save(
			"lightningServerPublicKey", `{"key":"invalid","path":"m"}`,
		))
		repository := keys.NewLightningServerPublicKeyRepository(keyValueStorage, network)
		_, err := repository.Load(ctx)
		var invalidPublicKeyError *keymodel.InvalidLightningServerPublicKeyError
		require.ErrorAs(t, err, &invalidPublicKeyError)
		require.ErrorIs(t, err, hdkeychain.ErrInvalidKeyLen)
	})

}

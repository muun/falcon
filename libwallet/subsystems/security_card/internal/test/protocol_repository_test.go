package test

import (
	"context"
	"crypto/sha256"
	"math"
	"sync"
	"testing"
	"time"

	"github.com/stretchr/testify/require"

	"github.com/muun/libwallet/platform/test/teststorage"
	sc_repository "github.com/muun/libwallet/subsystems/security_card/internal/data/repository"
	"github.com/muun/libwallet/subsystems/security_card/internal/domain/model"
)

const (
	clientApprovalKeyIndexStorageKey = "securityCardClientApprovalKeyIndex"
	pendingSignChallengeStorageKey   = "pendingSignChallenge"
)

func TestProtocolRepositoryHandsOutClientApprovalKeyIndicesInOrder(t *testing.T) {
	protocolRepository := sc_repository.NewProtocolRepository(
		teststorage.NewTestKeyValueStorage(t),
	)

	for expectedIndex := range uint32(3) {
		index, err := protocolRepository.GetAndIncrementClientApprovalKeyIndex(t.Context())
		require.NoError(t, err)
		require.Equal(t, expectedIndex, index)
	}
}

func TestProtocolRepositoryHandsOutEachClientApprovalKeyIndexOnce(t *testing.T) {
	// Approvals that overlap must not sign with the same key, so calls that
	// run at once each get an index of their own.
	const callCount uint32 = 50
	protocolRepository := sc_repository.NewProtocolRepository(
		teststorage.NewTestKeyValueStorage(t),
	)

	indices := make([]uint32, callCount)
	errs := make([]error, callCount)
	var waitGroup sync.WaitGroup
	for call := range callCount {
		waitGroup.Add(1)
		go func() {
			defer waitGroup.Done()
			index, err := protocolRepository.GetAndIncrementClientApprovalKeyIndex(t.Context())
			indices[call], errs[call] = index, err
		}()
	}
	waitGroup.Wait()

	expectedIndices := make([]uint32, callCount)
	for call := range callCount {
		require.NoError(t, errs[call])
		expectedIndices[call] = call
	}
	require.ElementsMatch(t, expectedIndices, indices)
}

func TestProtocolRepositoryKeepsTheClientApprovalKeyIndexInStorage(t *testing.T) {
	keyValueStorage := teststorage.NewTestKeyValueStorage(t)

	_, err := sc_repository.NewProtocolRepository(keyValueStorage).
		GetAndIncrementClientApprovalKeyIndex(t.Context())
	require.NoError(t, err)

	index, err := sc_repository.NewProtocolRepository(keyValueStorage).
		GetAndIncrementClientApprovalKeyIndex(t.Context())
	require.NoError(t, err)
	require.Equal(t, uint32(1), index)
}

func TestProtocolRepositoryRunsOutOfClientApprovalKeyIndices(t *testing.T) {
	keyValueStorage := teststorage.NewTestKeyValueStorage(t)
	protocolRepository := sc_repository.NewProtocolRepository(keyValueStorage)
	require.NoError(t, keyValueStorage.Save(
		clientApprovalKeyIndexStorageKey,
		int32(math.MaxInt32-1),
	))

	index, err := protocolRepository.GetAndIncrementClientApprovalKeyIndex(t.Context())
	require.NoError(t, err)
	require.Equal(t, uint32(math.MaxInt32-1), index)

	_, err = protocolRepository.GetAndIncrementClientApprovalKeyIndex(t.Context())
	require.Error(t, err)
}

func TestProtocolRepositoryHandsOutNoClientApprovalKeyIndexOnACanceledContext(t *testing.T) {
	protocolRepository := sc_repository.NewProtocolRepository(
		teststorage.NewTestKeyValueStorage(t),
	)
	ctx, cancel := context.WithCancel(t.Context())
	cancel()

	_, err := protocolRepository.GetAndIncrementClientApprovalKeyIndex(ctx)
	require.ErrorIs(t, err, context.Canceled)

	index, err := protocolRepository.GetAndIncrementClientApprovalKeyIndex(t.Context())
	require.NoError(t, err)
	require.Equal(t, uint32(0), index)
}

func TestProtocolRepositoryKeepsThePendingSignChallengeInStorage(t *testing.T) {
	keyValueStorage := teststorage.NewTestKeyValueStorage(t)
	// One card with a short device id and one without, as 3.0 cards.
	challenge := model.NewPendingSignChallenge(
		testActionDigest(),
		map[string]*model.SecurityCardSignChallengeV3{
			"0102030405060708090a0b0c": newTestSignChallenge(t, 7),
			"":                         newTestSignChallenge(t, 8),
		},
		time.UnixMilli(time.Now().UnixMilli()),
	)

	err := sc_repository.NewProtocolRepository(keyValueStorage).
		SavePendingSignChallenge(t.Context(), challenge)
	require.NoError(t, err)

	loadedChallenge, err := sc_repository.NewProtocolRepository(keyValueStorage).
		LoadPendingSignChallenge(t.Context())
	require.NoError(t, err)
	require.Equal(t, challenge, loadedChallenge)
}

func TestProtocolRepositoryLoadsNoPendingSignChallengeWhenNoneIsStored(t *testing.T) {
	protocolRepository := sc_repository.NewProtocolRepository(
		teststorage.NewTestKeyValueStorage(t),
	)

	loadedChallenge, err := protocolRepository.LoadPendingSignChallenge(t.Context())
	require.NoError(t, err)
	require.Nil(t, loadedChallenge)
}

func TestProtocolRepositoryDropsAnUnreadablePendingSignChallenge(t *testing.T) {
	// An entry it cannot read loads as none, so the next sign requests a new challenge.
	keyValueStorage := teststorage.NewTestKeyValueStorage(t)
	err := keyValueStorage.Save(pendingSignChallengeStorageKey, `{"actionDigestInHex":"zz"}`)
	require.NoError(t, err)

	loadedChallenge, err := sc_repository.NewProtocolRepository(keyValueStorage).
		LoadPendingSignChallenge(t.Context())
	require.NoError(t, err)
	require.Nil(t, loadedChallenge)

	storedValue, err := keyValueStorage.Get(pendingSignChallengeStorageKey)
	require.NoError(t, err)
	require.Nil(t, storedValue)
}

func TestProtocolRepositoryClearsThePendingSignChallenge(t *testing.T) {
	protocolRepository := sc_repository.NewProtocolRepository(
		teststorage.NewTestKeyValueStorage(t),
	)
	err := protocolRepository.SavePendingSignChallenge(t.Context(), model.NewPendingSignChallenge(
		testActionDigest(),
		map[string]*model.SecurityCardSignChallengeV3{
			"": newTestSignChallenge(t, 1),
		},
		time.Now(),
	))
	require.NoError(t, err)

	err = protocolRepository.ClearPendingSignChallenge(t.Context())
	require.NoError(t, err)

	loadedChallenge, err := protocolRepository.LoadPendingSignChallenge(t.Context())
	require.NoError(t, err)
	require.Nil(t, loadedChallenge)
}

func TestProtocolRepositoryDropsThePendingSignChallengeWhenACardPairs(t *testing.T) {
	protocolRepository := sc_repository.NewProtocolRepository(
		teststorage.NewTestKeyValueStorage(t),
	)
	err := protocolRepository.SavePendingSignChallenge(t.Context(), model.NewPendingSignChallenge(
		testActionDigest(),
		map[string]*model.SecurityCardSignChallengeV3{
			"": newTestSignChallenge(t, 1),
		},
		time.Now(),
	))
	require.NoError(t, err)

	pairedCard := model.NewPairedCard("00030001", "0102030405060708090a0b0c")
	err = protocolRepository.SavePairedCard(pairedCard)
	require.NoError(t, err)

	loadedChallenge, err := protocolRepository.LoadPendingSignChallenge(t.Context())
	require.NoError(t, err)
	require.Nil(t, loadedChallenge)
	loadedCard, err := protocolRepository.LoadPairedCard()
	require.NoError(t, err)
	require.Equal(t, pairedCard, loadedCard)
}

func newTestSignChallenge(
	t *testing.T,
	callCounter uint32,
) *model.SecurityCardSignChallengeV3 {
	t.Helper()
	challenge, err := model.NewSecurityCardSignChallengeV3(
		validServerPublicKey(),
		callCounter,
		0,
		[]byte("send 1000 sats"),
		validMac(),
	)
	require.NoError(t, err)
	return challenge
}

func testActionDigest() []byte {
	digest := sha256.Sum256(
		[]byte(`{"action":{"type":"NEW_OP","destinationAddress":"bcrt1q","amountInSats":1000}}`),
	)
	return digest[:]
}

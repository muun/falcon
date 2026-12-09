package test

import (
	"crypto/sha256"
	"encoding/hex"
	"testing"
	"time"

	"github.com/btcsuite/btcd/btcec/v2/schnorr"
	"github.com/go-errors/errors"
	"github.com/stretchr/testify/mock"
	"github.com/stretchr/testify/require"

	"github.com/muun/libwallet/app_provided_data"
	"github.com/muun/libwallet/base/data/houston"
	"github.com/muun/libwallet/base/data/houston/simulator"
	"github.com/muun/libwallet/base/data/storage"
	"github.com/muun/libwallet/subsystems/security_card/internal/domain/action"
	domain_model "github.com/muun/libwallet/subsystems/security_card/internal/domain/model"
	"github.com/muun/libwallet/subsystems/security_card/internal/domain/nfc"
	sc_model "github.com/muun/libwallet/subsystems/security_card/presentation/model"
)

func TestSignSubmitSignedChallengeSignsAPreparedChallenge(t *testing.T) {
	// A challenge prepared before the tap is signed without asking Houston, and then dropped.
	forEachMockFirmwareGenerationV3(t, func(t *testing.T, generation nfc.MockFirmwareGenerationV3) {
		flow := setUpSignSubmitFlow(t, generation)
		flow.prepare(t, newTestOperationAction())

		signed, err := flow.submitAction.Run(
			t.Context(), newTestOperationAction(), flow.recordProgress,
		)
		require.NoError(t, err)

		require.Equal(t, string(generation), signed.FirmwareVersion)
		require.Equal(t, signedOnly, flow.progress)
		flow.requireNoneStored(t)
	})
}

func TestSignSubmitSignedChallengeRequestsAChallengeWhenNoneIsStored(t *testing.T) {
	// Without a prepared challenge, the tap waits for one from Houston and reports it.
	forEachMockFirmwareGenerationV3(t, func(t *testing.T, generation nfc.MockFirmwareGenerationV3) {
		flow := setUpSignSubmitFlow(t, generation)

		_, err := flow.submitAction.Run(t.Context(), newTestOperationAction(), flow.recordProgress)
		require.NoError(t, err)

		require.Equal(t, refreshedAndSigned, flow.progress)
	})
}

func TestSignSubmitSignedChallengeSignsAgainWithANewChallenge(t *testing.T) {
	// The card does not sign a challenge twice, so each signature gets its own.
	forEachMockFirmwareGenerationV3(t, func(t *testing.T, generation nfc.MockFirmwareGenerationV3) {
		flow := setUpSignSubmitFlow(t, generation)
		_, err := flow.submitAction.Run(t.Context(), newTestOperationAction(), nil)
		require.NoError(t, err)

		_, err = flow.submitAction.Run(t.Context(), newTestOperationAction(), flow.recordProgress)
		require.NoError(t, err)

		require.Equal(t, refreshedAndSigned, flow.progress)
	})
}

func TestSignSubmitSignedChallengeSignsAStoredChallengeWithAFewSecondsLeft(t *testing.T) {
	// With the card held, a challenge needs only 5 s left, not the 30 s a tap needs.
	flow := setUpSignSubmitFlow(t, nfc.MockFirmwareGenerationV3_1)
	flow.prepare(t, newTestOperationAction())
	flow.ageStoredChallenge(t, 80*time.Second)

	_, err := flow.submitAction.Run(t.Context(), newTestOperationAction(), flow.recordProgress)
	require.NoError(t, err)

	require.Equal(t, signedOnly, flow.progress)
}

func TestSignSubmitSignedChallengeRequestsANewChallengeWhenTheStoredOneExpiresDuringTheTap(
	t *testing.T,
) {
	// A challenge with less than 5 s left could expire before the submit.
	flow := setUpSignSubmitFlow(t, nfc.MockFirmwareGenerationV3_1)
	flow.prepare(t, newTestOperationAction())
	flow.ageStoredChallenge(t, 87*time.Second)

	_, err := flow.submitAction.Run(t.Context(), newTestOperationAction(), flow.recordProgress)
	require.NoError(t, err)

	require.Equal(t, refreshedAndSigned, flow.progress)
}

func TestSignSubmitSignedChallengeRequestsANewChallengeForAnotherAction(t *testing.T) {
	// The card never signs a challenge prepared for another action.
	flow := setUpSignSubmitFlow(t, nfc.MockFirmwareGenerationV3_1)
	flow.prepare(t, newTestOperationAction())

	_, err := flow.submitAction.Run(
		t.Context(),
		sc_model.NewOperationAction("bcrt1qanotherdestination", 2_000),
		flow.recordProgress,
	)
	require.NoError(t, err)

	require.Equal(t, refreshedAndSigned, flow.progress)
}

func TestSignSubmitSignedChallengeRefusesACardTheWalletDidNotPair(t *testing.T) {
	// The other card got nothing, so the paired one signs the prepared challenge right after.
	// Only 3.1 cards report a short device id, so only they can be told apart before signing.
	flow := setUpSignSubmitFlow(t, nfc.MockFirmwareGenerationV3_1)
	prepared := flow.prepare(t, newTestOperationAction())
	anotherCard, err := nfc.NewMockMuunCardV3(
		simulator.CosignerPubDev(), nfc.MockFirmwareGenerationV3_1,
	)
	require.NoError(t, err)
	flow.tapWith(nfc.NewMockJavaCard(anotherCard))

	_, err = flow.submitAction.Run(t.Context(), newTestOperationAction(), nil)

	var cardNotPaired *sc_model.CardNotPairedError
	require.ErrorAs(t, err, &cardNotPaired)
	var tappedCard *sc_model.TappedCardError
	require.ErrorAs(t, err, &tappedCard)
	flow.requestFlow.requireStored(t, prepared)

	flow.tapWith(nfc.NewMockJavaCard(flow.pairFlow.mockCard))
	_, err = flow.submitAction.Run(t.Context(), newTestOperationAction(), flow.recordProgress)
	require.NoError(t, err)
	require.Equal(t, signedOnly, flow.progress)
}

func TestSignSubmitSignedChallengeDropsTheChallengeWhenTheLinkDropsWhileSigning(t *testing.T) {
	// The card may have consumed a challenge whose answer was lost, so it is not used again.
	forEachMockFirmwareGenerationV3(t, func(t *testing.T, generation nfc.MockFirmwareGenerationV3) {
		flow := setUpSignSubmitFlow(t, generation)
		flow.prepare(t, newTestOperationAction())
		flow.tapWith(droppedLinkBridge{
			bridge: nfc.NewMockJavaCard(flow.pairFlow.mockCard),
			drops:  isSignChallengeAPDU,
		})

		_, err := flow.submitAction.Run(t.Context(), newTestOperationAction(), nil)

		var connectionLost *sc_model.CardConnectionLostError
		require.ErrorAs(t, err, &connectionLost)
		flow.requireNoneStored(t)
	})
}

func TestSignSubmitSignedChallengeKeepsTheChallengeWhenTheLinkDropsWhileSelecting(t *testing.T) {
	// A card that never got the challenge can still sign it on the next tap.
	flow := setUpSignSubmitFlow(t, nfc.MockFirmwareGenerationV3_1)
	prepared := flow.prepare(t, newTestOperationAction())
	flow.tapWith(droppedLinkBridge{drops: isSelectAPDU})

	_, err := flow.submitAction.Run(t.Context(), newTestOperationAction(), nil)

	var connectionLost *sc_model.CardConnectionLostError
	require.ErrorAs(t, err, &connectionLost)
	flow.requestFlow.requireStored(t, prepared)
}

func TestSignSubmitSignedChallengeReportsAChallengeHoustonNoLongerAccepts(t *testing.T) {
	// Houston turns down a challenge it issued too long ago, even when the stored copy still
	// looks fresh. The card already signed it, so it is dropped.
	forEachMockFirmwareGenerationV3(t, func(t *testing.T, generation nfc.MockFirmwareGenerationV3) {
		flow := setUpSignSubmitFlow(t, generation)
		flow.prepare(t, newTestOperationAction())
		require.NoError(t, flow.pairFlow.keyValueStorage.SaveBatch(map[string]any{
			// When the simulator issued its last challenge, in seconds.
			storage.KeyTimeSinceLastChallengeUnixMillis: time.Now().Add(-10 * time.Minute).Unix(),
		}))

		_, err := flow.submitAction.Run(t.Context(), newTestOperationAction(), nil)

		var expired *sc_model.ChallengeExpiredError
		require.ErrorAs(t, err, &expired)
		var tappedCard *sc_model.TappedCardError
		require.ErrorAs(t, err, &tappedCard)
		flow.requireNoneStored(t)
	})
}

func TestSignSubmitSignedChallengeSubmitsTheClientApproval(t *testing.T) {
	// The client approval has to verify under the key at the path the submit names, over the
	// challenge the client got. Both are rebuilt here from the protocol, and the challenge
	// carries a reason: with an empty one, hashing the wrong bytes would still pass.
	reason := []byte("Send 0.001 BTC to bcrt1qexample")
	flow := setUpSignSubmitFlow(t, nfc.MockFirmwareGenerationV3_1)
	recorder := &reasonIssuingHouston{
		SimulatedHoustonService: flow.pairFlow.simulatedHouston, reason: reason,
	}
	flow.useHouston(recorder)

	_, err := flow.submitAction.Run(t.Context(), newTestOperationAction(), nil)
	require.NoError(t, err)

	serverPublicKey, err := hex.DecodeString(recorder.challenge.ServerPubKeyInHex)
	require.NoError(t, err)
	reasonHash := sha256.Sum256(reason)
	toBeSigned := append([]byte("client-approval"), serverPublicKey...)
	toBeSigned = append(toBeSigned, reasonHash[:]...)
	digest := sha256.Sum256(toBeSigned)

	require.Equal(t, "m/schema:1'/recovery:1'/cards:5/0", recorder.submit.ClientApprovalKeyPath)
	userPublicKey, err := flow.pairFlow.keyProvider.UserPublicKey()
	require.NoError(t, err)
	clientApprovalKey, err := userPublicKey.DeriveTo("m/schema:1'/recovery:1'/cards:5/0")
	require.NoError(t, err)
	clientApprovalPublicKey, err := clientApprovalKey.ECPubKey()
	require.NoError(t, err)
	clientSigBytes, err := hex.DecodeString(recorder.submit.ClientSigInHex)
	require.NoError(t, err)
	clientSig, err := schnorr.ParseSignature(clientSigBytes)
	require.NoError(t, err)
	require.True(t, clientSig.Verify(digest[:], clientApprovalPublicKey))
}

func TestSignSubmitSignedChallengeApprovesEachChallengeWithTheNextKey(t *testing.T) {
	// The simulator verifies each approval at the path its submit names.
	flow := setUpSignSubmitFlow(t, nfc.MockFirmwareGenerationV3_1)
	recorder := &submitRecordingHouston{SimulatedHoustonService: flow.pairFlow.simulatedHouston}
	flow.useHouston(recorder)

	_, err := flow.submitAction.Run(t.Context(), newTestOperationAction(), nil)
	require.NoError(t, err)
	_, err = flow.submitAction.Run(t.Context(), newTestOperationAction(), nil)
	require.NoError(t, err)

	require.Len(t, recorder.submits, 2)
	require.Equal(t, "m/schema:1'/recovery:1'/cards:5/0", recorder.submits[0].ClientApprovalKeyPath)
	require.Equal(t, "m/schema:1'/recovery:1'/cards:5/1", recorder.submits[1].ClientApprovalKeyPath)
}

func TestSignSubmitSignedChallengeTakesTheKeyIndexBeforeTheKeystore(t *testing.T) {
	// An approval that never reaches Houston still moves the next one to another key.
	forEachMockFirmwareGenerationV3(t, func(t *testing.T, generation nfc.MockFirmwareGenerationV3) {
		flow := setUpSignSubmitFlow(t, generation)
		keyProvider := flow.pairFlow.keyProvider
		keyProvider.EXPECT().WithUserPrivateKey(mock.Anything).Unset()
		keyProvider.EXPECT().WithUserPrivateKey(mock.Anything).Return(errors.New("keystore locked"))

		_, err := flow.submitAction.Run(t.Context(), newTestOperationAction(), nil)

		require.ErrorContains(t, err, "keystore locked")
		nextIndex, err := flow.pairFlow.protocolRepository.GetAndIncrementClientApprovalKeyIndex(
			t.Context(),
		)
		require.NoError(t, err)
		require.Equal(t, uint32(1), nextIndex)
	})
}

func TestSignSubmitSignedChallengeHoldsOffAPrepareUntilTheTapEnds(t *testing.T) {
	// A challenge requested while the card signs would expire the one it signs, so a prepare
	// that arrives mid-tap waits for the submit, and both succeed.
	flow := setUpSignSubmitFlow(t, nfc.MockFirmwareGenerationV3_1)
	flow.prepare(t, newTestOperationAction())
	prepareDone := make(chan error, 1)

	_, err := flow.submitAction.Run(
		t.Context(),
		newTestOperationAction(),
		func(progress sc_model.SignProgress) error {
			if progress != sc_model.SignProgressChallengeSigned {
				return nil
			}
			go func() {
				_, err := flow.requestFlow.requestChallengeIfNeeded.Run(
					t.Context(), newTestOperationAction(), nil,
				)
				prepareDone <- err
			}()
			// The tap holds the mutex the prepare needs until the submit is done.
			require.False(t, flow.requestFlow.signChallengeMutex.TryLock())
			return nil
		},
	)

	require.NoError(t, err)
	require.NoError(t, <-prepareDone)
}

// signedOnly is the progress of a tap that signed a stored challenge.
var signedOnly = []sc_model.SignProgress{sc_model.SignProgressChallengeSigned}

// refreshedAndSigned is the progress of a tap that had to request its challenge.
var refreshedAndSigned = []sc_model.SignProgress{
	sc_model.SignProgressRefreshingChallenge,
	sc_model.SignProgressChallengeSigned,
}

// signSubmitFlow is a wallet with a card paired with the Houston simulator, and the actions
// that sign with it.
type signSubmitFlow struct {
	pairFlow       *challengePairFlow
	requestFlow    *signChallengeRequestFlow
	card           *nfc.MuunCardV3
	houstonService houston.HoustonService
	submitAction   action.SignSubmitSignedChallengeAction
	progress       []sc_model.SignProgress
}

func (f *signSubmitFlow) recordProgress(progress sc_model.SignProgress) error {
	f.progress = append(f.progress, progress)
	return nil
}

// prepare requests the challenge for securityCardAction ahead of the tap, as the apps do.
func (f *signSubmitFlow) prepare(
	t *testing.T,
	securityCardAction sc_model.SecurityCardAction,
) *domain_model.PendingSignChallenge {
	t.Helper()
	pending, err := f.requestFlow.requestChallengeIfNeeded.Run(t.Context(), securityCardAction, nil)
	require.NoError(t, err)
	return pending
}

// ageStoredChallenge makes the stored challenge look requested age ago.
func (f *signSubmitFlow) ageStoredChallenge(t *testing.T, age time.Duration) {
	t.Helper()
	repository := f.pairFlow.protocolRepository
	stored, err := repository.LoadPendingSignChallenge(t.Context())
	require.NoError(t, err)
	err = repository.SavePendingSignChallenge(t.Context(), domain_model.NewPendingSignChallenge(
		stored.ActionDigest, stored.CardChallenges, time.Now().Add(-age),
	))
	require.NoError(t, err)
}

// tapWith makes the flow tap the card behind bridge instead of the paired one.
func (f *signSubmitFlow) tapWith(bridge app_provided_data.NfcBridge) {
	f.card = nfc.NewCardV3(bridge)
	f.wire()
}

// useHouston makes the flow request and submit through houstonService.
func (f *signSubmitFlow) useHouston(houstonService houston.HoustonService) {
	f.houstonService = houstonService
	f.wire()
}

// wire builds the actions on the flow's card and Houston.
func (f *signSubmitFlow) wire() {
	repository := f.pairFlow.protocolRepository
	load := action.NewSignLoadPersistedChallengeAction(repository)
	request := action.NewSignRequestChallengeAction(repository, f.houstonService)
	f.requestFlow.requestChallengeIfNeeded = action.NewSignRequestChallengeIfNeededAction(
		load, request, f.requestFlow.signChallengeMutex,
	)
	f.submitAction = action.NewSignSubmitSignedChallengeAction(
		load,
		request,
		action.NewSignApproveChallengeAction(f.card, repository),
		action.NewSignSubmitApprovalAction(repository, f.houstonService, f.pairFlow.keyProvider),
		f.requestFlow.signChallengeMutex,
	)
}

func (f *signSubmitFlow) requireNoneStored(t *testing.T) {
	t.Helper()
	f.requestFlow.requireNoneStored(t)
}

// setUpSignSubmitFlow sets the flow up with a paired card of generation.
func setUpSignSubmitFlow(
	t *testing.T,
	generation nfc.MockFirmwareGenerationV3,
) *signSubmitFlow {
	t.Helper()
	requestFlow := setUpPairedSignChallengeRequestFlow(t, generation)
	flow := &signSubmitFlow{
		pairFlow:       requestFlow.pairFlow,
		requestFlow:    requestFlow,
		card:           requestFlow.pairFlow.card,
		houstonService: requestFlow.pairFlow.simulatedHouston,
	}
	flow.wire()
	return flow
}

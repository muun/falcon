package test

import (
	"sync"
	"sync/atomic"
	"testing"
	"time"

	"github.com/go-errors/errors"
	"github.com/stretchr/testify/mock"
	"github.com/stretchr/testify/require"

	houston_mock "github.com/muun/libwallet/base/data/houston/mock"
	service_model "github.com/muun/libwallet/base/data/houston/model"
	"github.com/muun/libwallet/platform/test/teststorage"
	sc_repository "github.com/muun/libwallet/subsystems/security_card/internal/data/repository"
	"github.com/muun/libwallet/subsystems/security_card/internal/domain/action"
	domain_model "github.com/muun/libwallet/subsystems/security_card/internal/domain/model"
	"github.com/muun/libwallet/subsystems/security_card/internal/domain/nfc"
	sc_model "github.com/muun/libwallet/subsystems/security_card/presentation/model"
)

func TestSignRequestChallengeIfNeededRequestsAChallengeWhenNoneIsStored(t *testing.T) {
	// With nothing stored, it requests a challenge, reports the wait and stores it.
	forEachMockFirmwareGenerationV3(t, func(t *testing.T, generation nfc.MockFirmwareGenerationV3) {
		flow := setUpPairedSignChallengeRequestFlow(t, generation)

		pending, err := flow.requestChallengeIfNeeded.Run(
			t.Context(), newTestOperationAction(), flow.recordProgress,
		)
		require.NoError(t, err)

		require.Equal(
			t,
			[]sc_model.SignProgress{sc_model.SignProgressRefreshingChallenge},
			flow.progress,
		)
		pairedCard, err := flow.pairFlow.protocolRepository.LoadPairedCard()
		require.NoError(t, err)
		require.Contains(t, pending.CardChallenges, pairedCard.ShortDeviceIDInHex)
		flow.requireStored(t, pending)
	})
}

func TestSignRequestChallengeIfNeededKeepsAStoredChallengeForTheSameAction(t *testing.T) {
	// The stored challenge is reused for the same action.
	forEachMockFirmwareGenerationV3(t, func(t *testing.T, generation nfc.MockFirmwareGenerationV3) {
		flow := setUpPairedSignChallengeRequestFlow(t, generation)
		requested, err := flow.requestChallengeIfNeeded.Run(
			t.Context(), newTestOperationAction(), nil,
		)
		require.NoError(t, err)

		kept, err := flow.requestChallengeIfNeeded.Run(
			t.Context(), newTestOperationAction(), flow.recordProgress,
		)
		require.NoError(t, err)

		require.Empty(t, flow.progress)
		require.Equal(t, requested.CardChallenges, kept.CardChallenges)
	})
}

func TestSignRequestChallengeIfNeededRequestsANewChallengeWhenTheStoredOneExpiresTooSoon(
	t *testing.T,
) {
	// A challenge with less than 30 s left is replaced.
	forEachMockFirmwareGenerationV3(t, func(t *testing.T, generation nfc.MockFirmwareGenerationV3) {
		flow := setUpPairedSignChallengeRequestFlow(t, generation)
		requested, err := flow.requestChallengeIfNeeded.Run(
			t.Context(), newTestOperationAction(), nil,
		)
		require.NoError(t, err)
		// 20 s left of Houston's 90 s.
		err = flow.pairFlow.protocolRepository.SavePendingSignChallenge(
			t.Context(),
			domain_model.NewPendingSignChallenge(
				requested.ActionDigest,
				requested.CardChallenges,
				time.Now().Add(-70*time.Second),
			),
		)
		require.NoError(t, err)

		replaced, err := flow.requestChallengeIfNeeded.Run(
			t.Context(), newTestOperationAction(), flow.recordProgress,
		)
		require.NoError(t, err)

		require.Equal(
			t,
			[]sc_model.SignProgress{sc_model.SignProgressRefreshingChallenge},
			flow.progress,
		)
		require.NotEqual(t, requested.CardChallenges, replaced.CardChallenges)
		flow.requireStored(t, replaced)
	})
}

func TestSignRequestChallengeIfNeededRequestsANewChallengeForAnotherAction(t *testing.T) {
	// Another action gets its own challenge.
	forEachMockFirmwareGenerationV3(t, func(t *testing.T, generation nfc.MockFirmwareGenerationV3) {
		flow := setUpPairedSignChallengeRequestFlow(t, generation)
		requested, err := flow.requestChallengeIfNeeded.Run(
			t.Context(), newTestOperationAction(), nil,
		)
		require.NoError(t, err)

		anotherAction := sc_model.NewOperationAction("bcrt1qanotherdestination", 2_000)
		replaced, err := flow.requestChallengeIfNeeded.Run(
			t.Context(), anotherAction, flow.recordProgress,
		)
		require.NoError(t, err)

		require.Equal(
			t,
			[]sc_model.SignProgress{sc_model.SignProgressRefreshingChallenge},
			flow.progress,
		)
		require.NotEqual(t, requested.ActionDigest, replaced.ActionDigest)
		flow.requireStored(t, replaced)
	})
}

func TestSignRequestChallengeIfNeededRefusesAWalletWithoutAPairedCard(t *testing.T) {
	// Houston refuses a wallet with no paired card.
	flow := newSignChallengeRequestFlow(
		setUpChallengePairFlow(t, nfc.MockFirmwareGenerationV3_1),
	)

	_, err := flow.requestChallengeIfNeeded.Run(
		t.Context(), newTestOperationAction(), flow.recordProgress,
	)

	var cardNotPairedErr *sc_model.CardNotPairedError
	require.ErrorAs(t, err, &cardNotPairedErr)
	flow.requireNoneStored(t)
}

func TestSignRequestChallengeIfNeededStopsWhenTheCallerCannotBeTold(t *testing.T) {
	// An onProgress error stops the run before Houston.
	flow := setUpPairedSignChallengeRequestFlow(t, nfc.MockFirmwareGenerationV3_1)
	errCallerLeft := errors.New("caller left")

	_, err := flow.requestChallengeIfNeeded.Run(
		t.Context(),
		newTestOperationAction(),
		func(sc_model.SignProgress) error {
			return errCallerLeft
		},
	)

	require.ErrorIs(t, err, errCallerLeft)
	flow.requireNoneStored(t)
}

func TestSignRequestChallengeIfNeededDropsTheStoredChallengeBeforeAskingForAnother(
	t *testing.T,
) {
	// Requesting expires the open challenge, so the stored one is gone even without an answer.
	protocolRepository := sc_repository.NewProtocolRepository(
		teststorage.NewTestKeyValueStorage(t),
	)
	storedChallenge := domain_model.NewPendingSignChallenge(
		testActionDigest(),
		map[string]*domain_model.SecurityCardSignChallengeV3{
			"": newTestSignChallenge(t, 1),
		},
		time.Now(),
	)
	err := protocolRepository.SavePendingSignChallenge(t.Context(), storedChallenge)
	require.NoError(t, err)
	houstonService := houston_mock.NewMockHoustonService(t)
	errNoAnswer := errors.New("no answer")
	houstonService.EXPECT().
		SignRequestChallenge(mock.Anything).
		Return(service_model.SignRequestChallengeResponseJSON{}, errNoAnswer)
	requestChallengeIfNeeded := action.NewSignRequestChallengeIfNeededAction(
		action.NewSignLoadPersistedChallengeAction(protocolRepository),
		action.NewSignRequestChallengeAction(protocolRepository, houstonService),
		&sync.Mutex{},
	)

	_, err = requestChallengeIfNeeded.Run(t.Context(), newTestOperationAction(), nil)

	require.ErrorIs(t, err, errNoAnswer)
	stored, err := protocolRepository.LoadPendingSignChallenge(t.Context())
	require.NoError(t, err)
	require.Nil(t, stored)
}

func TestSignRequestChallengeIfNeededAsksHoustonOnceForOverlappingCalls(t *testing.T) {
	// Overlapping calls share one request.
	flow := setUpPairedSignChallengeRequestFlow(t, nfc.MockFirmwareGenerationV3_1)
	const callCount = 5
	var refreshes atomic.Int32
	countRefreshes := func(sc_model.SignProgress) error {
		refreshes.Add(1)
		return nil
	}

	challenges := make([]*domain_model.PendingSignChallenge, callCount)
	errs := make([]error, callCount)
	var waitGroup sync.WaitGroup
	for call := range callCount {
		waitGroup.Add(1)
		go func() {
			defer waitGroup.Done()
			challenges[call], errs[call] = flow.requestChallengeIfNeeded.Run(
				t.Context(), newTestOperationAction(), countRefreshes,
			)
		}()
	}
	waitGroup.Wait()

	require.Equal(t, int32(1), refreshes.Load())
	for call := range callCount {
		require.NoError(t, errs[call])
		require.Equal(t, challenges[0].CardChallenges, challenges[call].CardChallenges)
	}
	flow.requireStored(t, challenges[0])
}

// signChallengeRequestFlow pairs a card with the Houston simulator and prepares its sign challenges.
type signChallengeRequestFlow struct {
	pairFlow                 *challengePairFlow
	signChallengeMutex       *sync.Mutex
	requestChallengeIfNeeded action.SignRequestChallengeIfNeededAction
	progress                 []sc_model.SignProgress
}

func newSignChallengeRequestFlow(pairFlow *challengePairFlow) *signChallengeRequestFlow {
	signChallengeMutex := &sync.Mutex{}
	return &signChallengeRequestFlow{
		pairFlow:           pairFlow,
		signChallengeMutex: signChallengeMutex,
		requestChallengeIfNeeded: action.NewSignRequestChallengeIfNeededAction(
			action.NewSignLoadPersistedChallengeAction(pairFlow.protocolRepository),
			action.NewSignRequestChallengeAction(
				pairFlow.protocolRepository, pairFlow.simulatedHouston,
			),
			signChallengeMutex,
		),
	}
}

func (f *signChallengeRequestFlow) recordProgress(progress sc_model.SignProgress) error {
	f.progress = append(f.progress, progress)
	return nil
}

// requireStored checks that pending is the stored challenge.
func (f *signChallengeRequestFlow) requireStored(
	t *testing.T,
	pending *domain_model.PendingSignChallenge,
) {
	t.Helper()
	stored, err := f.pairFlow.protocolRepository.LoadPendingSignChallenge(t.Context())
	require.NoError(t, err)
	require.NotNil(t, stored)
	require.Equal(t, pending.ActionDigest, stored.ActionDigest)
	require.Equal(t, pending.CardChallenges, stored.CardChallenges)
}

func (f *signChallengeRequestFlow) requireNoneStored(t *testing.T) {
	t.Helper()
	stored, err := f.pairFlow.protocolRepository.LoadPendingSignChallenge(t.Context())
	require.NoError(t, err)
	require.Nil(t, stored)
}

// setUpPairedSignChallengeRequestFlow sets the flow up with a paired card of generation.
func setUpPairedSignChallengeRequestFlow(
	t *testing.T,
	generation nfc.MockFirmwareGenerationV3,
) *signChallengeRequestFlow {
	t.Helper()
	pairFlow := setUpChallengePairFlow(t, generation)
	_, err := pairFlow.pairAction.Run(t.Context(), nil)
	require.NoError(t, err)
	return newSignChallengeRequestFlow(pairFlow)
}

func newTestOperationAction() *sc_model.OperationAction {
	return sc_model.NewOperationAction("bcrt1qtestdestination", 1_000)
}

package action

import (
	"context"
	"sync"
	"time"

	"github.com/muun/libwallet/platform/observability/tracing"
	"github.com/muun/libwallet/subsystems/security_card/internal/domain/model"
	sc_model "github.com/muun/libwallet/subsystems/security_card/presentation/model"
)

// minRemainingLifetimeBeforeTap is the lifetime a challenge needs left to start a tap.
const minRemainingLifetimeBeforeTap = 30 * time.Second

type SignRequestChallengeIfNeededAction interface {
	Run(
		ctx context.Context,
		action sc_model.SecurityCardAction,
		onProgress func(sc_model.SignProgress) error,
	) (*model.PendingSignChallenge, error)
}

type signRequestChallengeIfNeededAction struct {
	signLoadPersistedChallenge SignLoadPersistedChallengeAction
	signRequestChallenge       SignRequestChallengeAction

	// signChallengeMutex, shared with SignSubmitSignedChallengeAction, serializes Run with
	// other runs and with taps: a challenge requested meanwhile would expire the stored one.
	signChallengeMutex *sync.Mutex
}

func NewSignRequestChallengeIfNeededAction(
	signLoadPersistedChallenge SignLoadPersistedChallengeAction,
	signRequestChallenge SignRequestChallengeAction,
	signChallengeMutex *sync.Mutex,
) SignRequestChallengeIfNeededAction {
	return &signRequestChallengeIfNeededAction{
		signLoadPersistedChallenge: signLoadPersistedChallenge,
		signRequestChallenge:       signRequestChallenge,
		signChallengeMutex:         signChallengeMutex,
	}
}

// Run returns a challenge for action that lasts long enough for a tap, requesting and
// storing a new one when the stored one does not. It calls onProgress before requesting.
func (ac *signRequestChallengeIfNeededAction) Run(
	ctx context.Context,
	action sc_model.SecurityCardAction,
	onProgress func(sc_model.SignProgress) error,
) (*model.PendingSignChallenge, error) {
	if onProgress == nil {
		onProgress = func(sc_model.SignProgress) error {
			return nil
		}
	}

	ac.signChallengeMutex.Lock()
	defer ac.signChallengeMutex.Unlock()

	pending, err := ac.signLoadPersistedChallenge.Run(ctx, action, minRemainingLifetimeBeforeTap)
	if err != nil {
		return nil, err
	}

	tracing.AddEvent(ctx, eventSignChallengeLoaded, "fresh", pending != nil)

	if pending != nil {
		return pending, nil
	}

	if err := onProgress(sc_model.SignProgressRefreshingChallenge); err != nil {
		return nil, err
	}

	return ac.signRequestChallenge.Run(ctx, action)
}

package action

import (
	"context"
	"sync"
	"time"

	"github.com/muun/libwallet/platform/observability/tracing"
	sc_model "github.com/muun/libwallet/subsystems/security_card/presentation/model"
)

// minRemainingLifetimeWithCardHeld is the lifetime a challenge needs left once the card is
// held: only the sign and the submit remain.
const minRemainingLifetimeWithCardHeld = 5 * time.Second

// SignSubmitSignedChallengeAction orchestrates the tap of the sign flow by composing:
// - signLoadPersistedChallenge (stored challenge)
// - signRequestChallenge       (refresh on miss)
// - signApproveChallenge       (NFC tap)
// - signSubmitApproval         (client approval and Houston submit)
type SignSubmitSignedChallengeAction interface {
	Run(
		ctx context.Context,
		action sc_model.SecurityCardAction,
		onProgress func(sc_model.SignProgress) error,
	) (*sc_model.SecurityCardSigned, error)
}

type signSubmitSignedChallengeAction struct {
	signLoadPersistedChallenge SignLoadPersistedChallengeAction
	signRequestChallenge       SignRequestChallengeAction
	signApproveChallenge       SignApproveChallengeAction
	signSubmitApproval         SignSubmitApprovalAction

	// signChallengeMutex, shared with SignRequestChallengeIfNeededAction, is held for the whole
	// tap: a challenge requested meanwhile would expire the one the card signs.
	signChallengeMutex *sync.Mutex
}

func NewSignSubmitSignedChallengeAction(
	signLoadPersistedChallenge SignLoadPersistedChallengeAction,
	signRequestChallenge SignRequestChallengeAction,
	signApproveChallenge SignApproveChallengeAction,
	signSubmitApproval SignSubmitApprovalAction,
	signChallengeMutex *sync.Mutex,
) SignSubmitSignedChallengeAction {
	return &signSubmitSignedChallengeAction{
		signLoadPersistedChallenge: signLoadPersistedChallenge,
		signRequestChallenge:       signRequestChallenge,
		signApproveChallenge:       signApproveChallenge,
		signSubmitApproval:         signSubmitApproval,
		signChallengeMutex:         signChallengeMutex,
	}
}

// Run has the tapped card approve action and submits the approval to Houston. When the stored
// challenge does not approve action or expires too soon, it requests a new one first, which
// onProgress reports.
func (ac *signSubmitSignedChallengeAction) Run(
	ctx context.Context,
	action sc_model.SecurityCardAction,
	onProgress func(sc_model.SignProgress) error,
) (*sc_model.SecurityCardSigned, error) {
	if onProgress == nil {
		onProgress = func(sc_model.SignProgress) error {
			return nil
		}
	}

	ac.signChallengeMutex.Lock()
	defer ac.signChallengeMutex.Unlock()

	pending, err := ac.signLoadPersistedChallenge.Run(ctx, action, minRemainingLifetimeWithCardHeld)
	if err != nil {
		return nil, err
	}

	tracing.AddEvent(ctx, eventSignChallengeLoaded, "fresh", pending != nil)

	if pending == nil {
		if err := onProgress(sc_model.SignProgressRefreshingChallenge); err != nil {
			return nil, err
		}
		pending, err = ac.signRequestChallenge.Run(ctx, action)
		if err != nil {
			return nil, err
		}
	}

	approved, err := ac.signApproveChallenge.Run(ctx, pending)
	if err != nil {
		return nil, err
	}

	if err := onProgress(sc_model.SignProgressChallengeSigned); err != nil {
		return nil, err
	}

	return ac.signSubmitApproval.Run(ctx, approved)
}

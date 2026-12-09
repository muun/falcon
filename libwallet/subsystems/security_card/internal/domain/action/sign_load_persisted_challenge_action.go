package action

import (
	"context"
	"time"

	"github.com/muun/libwallet/platform/observability/tracing"
	sc_data "github.com/muun/libwallet/subsystems/security_card/internal/data"
	sc_repository "github.com/muun/libwallet/subsystems/security_card/internal/data/repository"
	"github.com/muun/libwallet/subsystems/security_card/internal/domain/model"
	sc_model "github.com/muun/libwallet/subsystems/security_card/presentation/model"
)

type SignLoadPersistedChallengeAction interface {
	Run(
		ctx context.Context,
		action sc_model.SecurityCardAction,
		minRemainingLifetime time.Duration,
	) (*model.PendingSignChallenge, error)
}

type signLoadPersistedChallengeAction struct {
	protocolRepository *sc_repository.ProtocolRepository
}

func NewSignLoadPersistedChallengeAction(
	protocolRepository *sc_repository.ProtocolRepository,
) SignLoadPersistedChallengeAction {
	return &signLoadPersistedChallengeAction{protocolRepository: protocolRepository}
}

// Run returns the stored challenge if it approves action and has at least
// minRemainingLifetime left, or nil otherwise.
func (ac *signLoadPersistedChallengeAction) Run(
	ctx context.Context,
	action sc_model.SecurityCardAction,
	minRemainingLifetime time.Duration,
) (*model.PendingSignChallenge, error) {
	actionDigest, err := sc_data.MapSignRequestChallengeJSON(action).Digest()
	if err != nil {
		return nil, err
	}

	pending, err := tracing.WithSpan1(
		ctx,
		"security_card.load_pending_sign_challenge",
		func(ctx context.Context) (*model.PendingSignChallenge, error) {
			return ac.protocolRepository.LoadPendingSignChallenge(ctx)
		},
	)
	if err != nil {
		return nil, err
	}

	if pending == nil ||
		!pending.ApprovesAction(actionDigest) ||
		pending.RemainingLifetime() < minRemainingLifetime {
		return nil, nil
	}
	return pending, nil
}

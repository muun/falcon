package action

import (
	"context"
	"time"

	"github.com/go-errors/errors"

	"github.com/muun/libwallet/base/data/houston"
	service_model "github.com/muun/libwallet/base/data/houston/model"
	"github.com/muun/libwallet/platform/observability/tracing"
	sc_data "github.com/muun/libwallet/subsystems/security_card/internal/data"
	sc_repository "github.com/muun/libwallet/subsystems/security_card/internal/data/repository"
	"github.com/muun/libwallet/subsystems/security_card/internal/domain/model"
	sc_model "github.com/muun/libwallet/subsystems/security_card/presentation/model"
)

type SignRequestChallengeAction interface {
	Run(
		ctx context.Context,
		action sc_model.SecurityCardAction,
	) (*model.PendingSignChallenge, error)
}

type signRequestChallengeAction struct {
	protocolRepository *sc_repository.ProtocolRepository
	houstonService     houston.HoustonService
}

func NewSignRequestChallengeAction(
	protocolRepository *sc_repository.ProtocolRepository,
	houstonService houston.HoustonService,
) SignRequestChallengeAction {
	return &signRequestChallengeAction{
		protocolRepository: protocolRepository,
		houstonService:     houstonService,
	}
}

// Run asks Houston for a challenge approving action and stores it in place of the stored one.
func (ac *signRequestChallengeAction) Run(
	ctx context.Context,
	action sc_model.SecurityCardAction,
) (*model.PendingSignChallenge, error) {
	request := sc_data.MapSignRequestChallengeJSON(action)
	actionDigest, err := request.Digest()
	if err != nil {
		return nil, err
	}

	// Requesting expires the open challenge, so drop it first in case no answer arrives.
	err = tracing.WithSpan(
		ctx,
		spanClearPendingSignChallenge,
		func(ctx context.Context) error {
			return ac.protocolRepository.ClearPendingSignChallenge(ctx)
		},
	)
	if err != nil {
		return nil, err
	}

	// Taken before the request, so the lifetime ends no later than Houston's.
	requestedAt := time.Now()
	response, err := tracing.WithSpan1(
		ctx,
		"security_card.simulated_houston.sign_request_challenge",
		func(context.Context) (service_model.SignRequestChallengeResponseJSON, error) {
			return ac.houstonService.SignRequestChallenge(request)
		},
	)
	if err != nil {
		if mapped := mapHoustonCardError(err); mapped != nil {
			return nil, mapped
		}
		return nil, errors.Errorf("requesting sign challenge from houston: %w", err)
	}

	cardChallenges, err := sc_data.MapSecurityCardSignChallengesByCardV3(response)
	if err != nil {
		return nil, err
	}
	// Houston answers 2094 rather than an empty challenge.
	if len(cardChallenges) == 0 {
		return nil, &sc_model.CardNotPairedError{
			Message: "sign challenge carries no card",
		}
	}

	pending := model.NewPendingSignChallenge(actionDigest, cardChallenges, requestedAt)
	err = tracing.WithSpan(
		ctx,
		"security_card.save_pending_sign_challenge",
		func(ctx context.Context) error {
			return ac.protocolRepository.SavePendingSignChallenge(ctx, pending)
		},
	)
	if err != nil {
		return nil, err
	}
	return pending, nil
}

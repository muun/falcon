package action

import (
	"context"
	"encoding/hex"

	"github.com/go-errors/errors"

	"github.com/muun/libwallet/base/data/houston"
	service_model "github.com/muun/libwallet/base/data/houston/model"
	"github.com/muun/libwallet/platform/observability/tracing"
	sc_repository "github.com/muun/libwallet/subsystems/security_card/internal/data/repository"
)

type PairRequestChallengeAction interface {
	Run(ctx context.Context) error
}

type pairRequestChallengeAction struct {
	protocolRepository *sc_repository.ProtocolRepository
	houstonService     houston.HoustonService
}

func NewPairRequestChallengeAction(
	protocolRepository *sc_repository.ProtocolRepository,
	houstonService houston.HoustonService,
) PairRequestChallengeAction {
	return &pairRequestChallengeAction{
		protocolRepository: protocolRepository,
		houstonService:     houstonService,
	}
}

func (ac *pairRequestChallengeAction) Run(ctx context.Context) error {
	challengePair, err := tracing.WithSpan1(
		ctx,
		spanHoustonPairRequestChallenge,
		func(context.Context) (service_model.PairRequestChallengeResponseJSON, error) {
			return ac.houstonService.PairRequestChallenge()
		},
	)
	if err != nil {
		return errors.Errorf("error requesting pair challenge from server: %w", err)
	}

	_, err = hex.DecodeString(challengePair.ServerPubKeyInHex)
	if err != nil {
		return errors.Errorf("server returned malformed pair challenge pub key: %w", err)
	}

	return tracing.WithSpan(
		ctx,
		"security_card.save_pending_pair_challenge",
		func(context.Context) error {
			return ac.protocolRepository.SavePendingPairChallenge(challengePair.ServerPubKeyInHex)
		},
	)
}

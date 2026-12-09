package presentation

import (
	"context"

	sc_model "github.com/muun/libwallet/subsystems/security_card/presentation/model"
)

type SecurityCard interface {
	SignMessageSecurityCard(ctx context.Context) (*sc_model.SecurityCardSigned, error)
	PairRequestChallenge(ctx context.Context) error
	PairSignAndSubmitChallenge(
		ctx context.Context,
		onProgress func(sc_model.PairProgress) error,
	) (*sc_model.SecurityCardPaired, error)
	SignRequestChallengeIfNeeded(
		ctx context.Context,
		action sc_model.SecurityCardAction,
		onProgress func(sc_model.SignProgress) error,
	) error
	SignSubmitSignedChallenge(
		ctx context.Context,
		action sc_model.SecurityCardAction,
		onProgress func(sc_model.SignProgress) error,
	) (*sc_model.SecurityCardSigned, error)
}

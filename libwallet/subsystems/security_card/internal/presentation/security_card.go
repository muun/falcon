package presentation

import (
	"context"

	"github.com/muun/libwallet/subsystems/security_card/internal/domain/action"
	sc_model "github.com/muun/libwallet/subsystems/security_card/presentation/model"
)

type SecurityCard struct {
	signMessageSecurityCard      action.SignMessageSecurityCardActionV3
	pairRequestChallenge         action.PairRequestChallengeAction
	pairSignAndSubmitChallenge   action.PairSignAndSubmitChallengeAction
	signRequestChallengeIfNeeded action.SignRequestChallengeIfNeededAction
	signSubmitSignedChallenge    action.SignSubmitSignedChallengeAction
}

func NewSecurityCard(
	signMessageSecurityCard action.SignMessageSecurityCardActionV3,
	pairRequestChallenge action.PairRequestChallengeAction,
	pairSignAndSubmitChallenge action.PairSignAndSubmitChallengeAction,
	signRequestChallengeIfNeeded action.SignRequestChallengeIfNeededAction,
	signSubmitSignedChallenge action.SignSubmitSignedChallengeAction,
) SecurityCard {
	return SecurityCard{
		signMessageSecurityCard:      signMessageSecurityCard,
		pairRequestChallenge:         pairRequestChallenge,
		pairSignAndSubmitChallenge:   pairSignAndSubmitChallenge,
		signRequestChallengeIfNeeded: signRequestChallengeIfNeeded,
		signSubmitSignedChallenge:    signSubmitSignedChallenge,
	}
}

func (s *SecurityCard) SignMessageSecurityCard(
	ctx context.Context,
) (*sc_model.SecurityCardSigned, error) {
	return s.signMessageSecurityCard.Run(ctx)
}

func (s *SecurityCard) PairRequestChallenge(ctx context.Context) error {
	return s.pairRequestChallenge.Run(ctx)
}

func (s *SecurityCard) PairSignAndSubmitChallenge(
	ctx context.Context,
	onProgress func(sc_model.PairProgress) error,
) (*sc_model.SecurityCardPaired, error) {
	return s.pairSignAndSubmitChallenge.Run(ctx, onProgress)
}

func (s *SecurityCard) SignRequestChallengeIfNeeded(
	ctx context.Context,
	securityCardAction sc_model.SecurityCardAction,
	onProgress func(sc_model.SignProgress) error,
) error {
	_, err := s.signRequestChallengeIfNeeded.Run(ctx, securityCardAction, onProgress)
	return err
}

func (s *SecurityCard) SignSubmitSignedChallenge(
	ctx context.Context,
	securityCardAction sc_model.SecurityCardAction,
	onProgress func(sc_model.SignProgress) error,
) (*sc_model.SecurityCardSigned, error) {
	return s.signSubmitSignedChallenge.Run(ctx, securityCardAction, onProgress)
}

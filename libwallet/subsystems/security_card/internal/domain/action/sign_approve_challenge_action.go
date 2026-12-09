package action

import (
	"context"

	"github.com/muun/libwallet/platform/observability/tracing"
	sc_repository "github.com/muun/libwallet/subsystems/security_card/internal/data/repository"
	"github.com/muun/libwallet/subsystems/security_card/internal/domain/model"
	"github.com/muun/libwallet/subsystems/security_card/internal/domain/nfc"
	sc_model "github.com/muun/libwallet/subsystems/security_card/presentation/model"
)

type SignApproveChallengeAction interface {
	Run(ctx context.Context, pending *model.PendingSignChallenge) (*approvedSignChallenge, error)
}

type signApproveChallengeAction struct {
	muunCard           *nfc.MuunCardV3
	protocolRepository *sc_repository.ProtocolRepository
}

func NewSignApproveChallengeAction(
	muunCard *nfc.MuunCardV3,
	protocolRepository *sc_repository.ProtocolRepository,
) SignApproveChallengeAction {
	return &signApproveChallengeAction{
		muunCard:           muunCard,
		protocolRepository: protocolRepository,
	}
}

// Run has the tapped card sign its challenge from pending. The stored challenge is dropped right
// before the card gets it, since the card may consume it even when its answer is lost.
func (ac *signApproveChallengeAction) Run(
	ctx context.Context,
	pending *model.PendingSignChallenge,
) (*approvedSignChallenge, error) {
	session, err := ac.muunCard.Connect(ctx)
	if err != nil {
		return nil, err
	}

	selectResponse := session.SelectResponse()
	firmwareVersion := selectResponse.FirmwareVersionName()
	shortDeviceIDInHex := selectResponse.ShortDeviceIDInHex()
	tracing.AddTag(ctx, "security_card:firmware_version", firmwareVersion)
	tracing.AddTag(ctx, "security_card:short_device_id", shortDeviceIDInHex)

	// From here on every failure names the card's firmware for the apps to report.
	tappedCardError := func(err error) error {
		return &sc_model.TappedCardError{FirmwareVersion: firmwareVersion, Cause: err}
	}

	// The card gets nothing here, so the challenge stays for a card it was issued for.
	challenge, ok := pending.CardChallenges[shortDeviceIDInHex]
	if !ok {
		return nil, tappedCardError(&sc_model.CardNotPairedError{
			Message: "the tapped card is not paired with this wallet",
		})
	}

	err = tracing.WithSpan(
		ctx,
		spanClearPendingSignChallenge,
		func(ctx context.Context) error {
			return ac.protocolRepository.ClearPendingSignChallenge(ctx)
		},
	)
	if err != nil {
		return nil, tappedCardError(err)
	}

	response, err := session.SignChallenge(ctx, challenge)
	if err != nil {
		return nil, tappedCardError(err)
	}

	return &approvedSignChallenge{
		Challenge:          challenge,
		Response:           response,
		ShortDeviceIDInHex: shortDeviceIDInHex,
		FirmwareVersion:    firmwareVersion,
	}, nil
}

// approvedSignChallenge is what the tap leaves for the submit.
type approvedSignChallenge struct {
	Challenge          *model.SecurityCardSignChallengeV3
	Response           *nfc.ChallengeResponseV3
	ShortDeviceIDInHex string
	FirmwareVersion    string
}

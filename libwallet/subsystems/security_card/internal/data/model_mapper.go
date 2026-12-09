package data

import (
	"encoding/hex"

	"github.com/go-errors/errors"

	"github.com/muun/libwallet/base/data/houston/model"
	"github.com/muun/libwallet/platform/preconditions"
	domain_model "github.com/muun/libwallet/subsystems/security_card/internal/domain/model"
	sc_model "github.com/muun/libwallet/subsystems/security_card/presentation/model"
)

func MapSecurityCardPairedV3(
	in model.PairSubmitSignedChallengeResponseJSON,
) *sc_model.SecurityCardPaired {
	return sc_model.NewSecurityCardPaired(
		in.IsKnownProvider,
		in.IsCardAlreadyUsed,
	)
}

func MapSecurityCardSignChallengeV3(
	in model.SignRequestChallengeResponseJSON,
	payload model.SignChallengePerCardPayloadJSON,
) (*domain_model.SecurityCardSignChallengeV3, error) {

	serverPublicKey, err := hex.DecodeString(in.ServerPubKeyInHex)
	if err != nil {
		return nil, errors.Errorf(
			"error decoding server public key: %w", err,
		)
	}

	reason, err := hex.DecodeString(in.ReasonInHex)
	if err != nil {
		return nil, errors.Errorf(
			"error decoding reason: %w", err,
		)
	}

	mac, err := hex.DecodeString(payload.MacInHex)
	if err != nil {
		return nil, errors.Errorf(
			"error decoding challenge mac: %w", err,
		)
	}

	return domain_model.NewSecurityCardSignChallengeV3(
		serverPublicKey,
		payload.CallCounter,
		payload.Index,
		reason,
		mac,
	)
}

// MapSignRequestChallengeJSON returns the request for a challenge approving action.
func MapSignRequestChallengeJSON(
	action sc_model.SecurityCardAction,
) model.SignRequestChallengeJSON {
	switch action := action.(type) {
	case *sc_model.OperationAction:
		return model.SignRequestChallengeJSON{
			Action: model.NewOpAction{
				DestinationAddress: action.DestinationAddress,
				AmountInSats:       action.AmountInSats,
			},
		}
	default:
		preconditions.Failf("no sign request for security card action %T", action)
		return model.SignRequestChallengeJSON{}
	}
}

// MapSecurityCardSignChallengesByCardV3 returns each card's challenge, keyed by short device
// id in hex. It fails when a card has more than one payload.
func MapSecurityCardSignChallengesByCardV3(
	in model.SignRequestChallengeResponseJSON,
) (map[string]*domain_model.SecurityCardSignChallengeV3, error) {
	challenges := make(
		map[string]*domain_model.SecurityCardSignChallengeV3,
		len(in.PerCardPayloads),
	)
	for _, payload := range in.PerCardPayloads {
		if _, ok := challenges[payload.ShortDeviceIDInHex]; ok {
			return nil, errors.Errorf(
				"sign challenge carries more than one payload for card %q",
				payload.ShortDeviceIDInHex,
			)
		}
		challenge, err := MapSecurityCardSignChallengeV3(in, payload)
		if err != nil {
			return nil, err
		}
		challenges[payload.ShortDeviceIDInHex] = challenge
	}
	return challenges, nil
}

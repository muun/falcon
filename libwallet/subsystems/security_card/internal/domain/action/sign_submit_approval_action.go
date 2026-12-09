package action

import (
	"context"
	"encoding/hex"

	"github.com/go-errors/errors"

	"github.com/muun/libwallet/app_provided_data/adapted"
	"github.com/muun/libwallet/base/data/houston"
	service_model "github.com/muun/libwallet/base/data/houston/model"
	"github.com/muun/libwallet/base/domain/cryptography/hd_keys"
	"github.com/muun/libwallet/base/domain/cryptography/musig"
	"github.com/muun/libwallet/platform/observability/tracing"
	sc_repository "github.com/muun/libwallet/subsystems/security_card/internal/data/repository"
	"github.com/muun/libwallet/subsystems/security_card/internal/domain/model"
	sc_model "github.com/muun/libwallet/subsystems/security_card/presentation/model"
)

type SignSubmitApprovalAction interface {
	Run(
		ctx context.Context,
		approved *approvedSignChallenge,
	) (*sc_model.SecurityCardSigned, error)
}

type signSubmitApprovalAction struct {
	protocolRepository *sc_repository.ProtocolRepository
	houstonService     houston.HoustonService
	keyProvider        adapted.KeyProvider
}

func NewSignSubmitApprovalAction(
	protocolRepository *sc_repository.ProtocolRepository,
	houstonService houston.HoustonService,
	keyProvider adapted.KeyProvider,
) SignSubmitApprovalAction {
	return &signSubmitApprovalAction{
		protocolRepository: protocolRepository,
		houstonService:     houstonService,
		keyProvider:        keyProvider,
	}
}

// Run adds the client's approval to the card's and submits both to Houston.
func (ac *signSubmitApprovalAction) Run(
	ctx context.Context,
	approved *approvedSignChallenge,
) (*sc_model.SecurityCardSigned, error) {
	// Failures name the firmware of the card that approved, for the apps to report.
	tappedCardError := func(err error) error {
		return &sc_model.TappedCardError{FirmwareVersion: approved.FirmwareVersion, Cause: err}
	}

	// Taken before signing, so an approval that never reaches Houston still moves the next one
	// to another key.
	clientApprovalKeyIndex, err := ac.protocolRepository.GetAndIncrementClientApprovalKeyIndex(ctx)
	if err != nil {
		return nil, tappedCardError(err)
	}
	clientApprovalKeyPath := hd_keys.SecurityCardClientApprovalKeyPath(clientApprovalKeyIndex)
	clientSig, err := tracing.WithSpan1(
		ctx,
		"security_card.client_approval",
		func(context.Context) ([]byte, error) {
			return ac.signClientApproval(approved.Challenge, clientApprovalKeyPath)
		},
	)
	if err != nil {
		return nil, tappedCardError(err)
	}

	submitJSON := service_model.SignSubmitSignedChallengeJSON{
		ShortDeviceIDInHex:    approved.ShortDeviceIDInHex,
		CardPubKeyInHex:       hex.EncodeToString(approved.Response.CardPublicKey),
		MacInHex:              hex.EncodeToString(approved.Response.MAC),
		CommitSigInHex:        hex.EncodeToString(approved.Response.CommitmentSig),
		ClientSigInHex:        hex.EncodeToString(clientSig),
		ClientApprovalKeyPath: clientApprovalKeyPath,
	}
	err = tracing.WithSpan(
		ctx,
		"security_card.simulated_houston.sign_submit",
		func(context.Context) error {
			return ac.houstonService.SignSubmitSignedChallenge(submitJSON)
		},
	)
	if err != nil {
		if mapped := mapHoustonCardError(err); mapped != nil {
			return nil, tappedCardError(mapped)
		}
		return nil, tappedCardError(errors.Errorf("submitting signed challenge: %w", err))
	}

	return sc_model.NewSecurityCardSigned(approved.FirmwareVersion), nil
}

// signClientApproval signs the challenge with the key at clientApprovalKeyPath, which Houston
// derives from the user's base public key. The derived key is wiped before it returns.
func (ac *signSubmitApprovalAction) signClientApproval(
	challenge *model.SecurityCardSignChallengeV3,
	clientApprovalKeyPath string,
) ([]byte, error) {
	var clientSig []byte
	err := ac.keyProvider.WithUserPrivateKey(func(userHDPrivateKey *hd_keys.HDPrivateKey) error {
		clientApprovalHDPrivateKey, err := userHDPrivateKey.DeriveTo(clientApprovalKeyPath)
		if err != nil {
			return err
		}
		defer clientApprovalHDPrivateKey.Zero()
		clientApprovalECPrivateKey, err := clientApprovalHDPrivateKey.ECPrivKey()
		if err != nil {
			return errors.Errorf("convert client approval key: %w", err)
		}
		defer clientApprovalECPrivateKey.Zero()
		clientApprovalKeyBytes := clientApprovalECPrivateKey.Serialize()
		defer clear(clientApprovalKeyBytes)

		clientSig, err = musig.SignSchnorr(clientApprovalKeyBytes, challenge.ClientApprovalDigest())
		return err
	})
	if err != nil {
		return nil, err
	}
	return clientSig, nil
}

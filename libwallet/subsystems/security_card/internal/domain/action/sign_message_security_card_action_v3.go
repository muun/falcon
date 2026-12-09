package action

import (
	"context"
	"encoding/hex"
	"log/slog"

	"github.com/go-errors/errors"

	"github.com/muun/libwallet/app_provided_data/adapted"
	"github.com/muun/libwallet/base/data/houston"
	service_model "github.com/muun/libwallet/base/data/houston/model"
	"github.com/muun/libwallet/base/domain/cryptography/hd_keys"
	"github.com/muun/libwallet/base/domain/cryptography/musig"
	"github.com/muun/libwallet/platform/observability/tracing"
	sc_data "github.com/muun/libwallet/subsystems/security_card/internal/data"
	sc_repository "github.com/muun/libwallet/subsystems/security_card/internal/data/repository"
	"github.com/muun/libwallet/subsystems/security_card/internal/domain/model"
	"github.com/muun/libwallet/subsystems/security_card/internal/domain/nfc"
	sc_model "github.com/muun/libwallet/subsystems/security_card/presentation/model"
)

// SignMessageSecurityCardActionV3 drives the full V3 challenge-response
// flow end to end: it asks Houston for a challenge (server ephemeral key,
// reason, per-card MAC + call counter), taps the card to sign it, and
// submits the card's response back to Houston: its ephemeral pubkey, the
// MAC, and the commitment signature, which is the part Houston verifies as
// the card's approval. Along with it goes the client's own signature over the
// challenge, which ties the approval to this wallet.
// It pairs first whenever the recorded paired card is not the one tapped.
//
// PROVISIONAL: it runs against the local SimulatedHoustonService and signs an
// empty-reason challenge, since reason generation is future Houston work.
// Replace it with the real V3 sign flow once Houston supports one.
type SignMessageSecurityCardActionV3 interface {
	// Run signs a challenge with the tapped card, pairing first when needed,
	// and reports the firmware version the card named itself with.
	Run(ctx context.Context) (*sc_model.SecurityCardSigned, error)
}

type signMessageSecurityCardActionV3 struct {
	muunCard                 *nfc.MuunCardV3
	houstonService           houston.HoustonService
	protocolRepository       *sc_repository.ProtocolRepository
	pairSecurityCardActionV3 PairSecurityCardActionV3
	keyProvider              adapted.KeyProvider
}

func NewSignMessageSecurityCardActionV3(
	muunCard *nfc.MuunCardV3,
	houstonService houston.HoustonService,
	protocolRepository *sc_repository.ProtocolRepository,
	pairSecurityCardActionV3 PairSecurityCardActionV3,
	keyProvider adapted.KeyProvider,
) SignMessageSecurityCardActionV3 {
	return &signMessageSecurityCardActionV3{
		muunCard:                 muunCard,
		houstonService:           houstonService,
		protocolRepository:       protocolRepository,
		pairSecurityCardActionV3: pairSecurityCardActionV3,
		keyProvider:              keyProvider,
	}
}

func (ac *signMessageSecurityCardActionV3) Run(
	ctx context.Context,
) (*sc_model.SecurityCardSigned, error) {
	// The selection that opens the session is also what says which firmware
	// answered, so it comes first.
	session, err := ac.muunCard.Connect(ctx)
	if err != nil {
		return nil, err
	}

	// The card as it named itself, which is what a pairing records.
	selectResponse := session.SelectResponse()
	tappedCard := selectResponse.PairedCard()
	firmwareVersion := selectResponse.FirmwareVersionName()

	// The traces name the card every attempt was made with, whether it signs
	// or not.
	tracing.AddTag(ctx, "security_card:firmware_version", firmwareVersion)
	tracing.AddTag(ctx, "security_card:short_device_id", selectResponse.ShortDeviceIDInHex())

	// The card has named its firmware, so from here on every failure carries it
	// for the apps to report.
	tappedCardError := func(err error) error {
		return &sc_model.TappedCardError{FirmwareVersion: firmwareVersion, Cause: err}
	}

	// Re-pair when what is recorded is not this card: nothing paired yet,
	// another card swapped in, or this one upgraded, which drops the pairing
	// it held. A firmware that reports no id cannot tell its cards apart, so
	// another card of that firmware passes for the paired one here and is
	// refused by the card itself when it signs.
	pairedCard, err := tracing.WithSpan1(
		ctx,
		"security_card.load_paired_card",
		func(context.Context) (*model.PairedCard, error) {
			return ac.protocolRepository.LoadPairedCard()
		},
	)
	if err != nil {
		return nil, tappedCardError(err)
	}
	mustPair := pairedCard == nil || *pairedCard != *tappedCard
	tracing.AddTag(ctx, "security_card:pairs_first", mustPair)
	if mustPair {
		slog.Info(
			"Pairing security card automatically",
			"tappedCard", *tappedCard,
			"pairedCard", pairedCard,
		)
		err = ac.pairTappedCard(ctx, tappedCard)
		if err != nil {
			return nil, tappedCardError(err)
		}
	}

	// Each attempt gets a span of its own, so a tap that signs twice shows both.
	signChallengeInSpan := func() error {
		return tracing.WithSpan(
			ctx,
			"security_card.sign_challenge",
			func(ctx context.Context) error {
				return ac.signChallenge(ctx, session, tappedCard)
			},
		)
	}
	err = signChallengeInSpan()

	// A card that spent its failure budget refuses every challenge until a new
	// pairing resets it, and pairing is all the user could do about it. So the
	// flow pairs again and signs once more in the same tap. A card that still
	// refuses after a pairing is not one another pairing would fix, so a tap
	// that already paired does not pair again.
	//
	// TODO: this keeps the dogfood cards signing. The spec's way out of a spent
	// budget is the refreshing challenge, because re-pairing lets a cloner with
	// an old card force a pairing. 3.0 cards never get it, since upgrading their
	// applets erases their keys, so remove this once no 3.0 card is in use, and
	// before this flow runs against the real Houston.
	var mustPairAgainErr *sc_model.CardMustPairAgainError
	pairsAgain := !mustPair && errors.As(err, &mustPairAgainErr)
	tracing.AddTag(ctx, "security_card:pairs_again", pairsAgain)
	if pairsAgain {
		slog.Info("Pairing security card again", "tappedCard", *tappedCard)
		err = ac.pairTappedCard(ctx, tappedCard)
		if err != nil {
			return nil, tappedCardError(err)
		}
		err = signChallengeInSpan()
	}
	if err != nil {
		return nil, tappedCardError(err)
	}

	return sc_model.NewSecurityCardSigned(firmwareVersion), nil
}

// signChallenge has the tapped card sign a challenge Houston issues for it,
// and submits the card's response along with the client's approval.
func (ac *signMessageSecurityCardActionV3) signChallenge(
	ctx context.Context,
	session *nfc.MuunCardV3Session,
	tappedCard *model.PairedCard,
) error {
	// Empty reason: the mock ignores the action and generates no reason
	// yet (real action/reason generation is future Houston work).
	request := service_model.SignRequestChallengeJSON{}

	slog.Info("Requesting security card sign challenge", "cardVersion", "V3")
	signRequestChallengeResponseJSON, err := tracing.WithSpan1(
		ctx,
		"security_card.simulated_houston.sign_request_challenge",
		func(context.Context) (service_model.SignRequestChallengeResponseJSON, error) {
			return ac.houstonService.SignRequestChallenge(request)
		},
	)
	if err != nil {
		return errors.Errorf("error requesting a challenge from houston: %w", err)
	}

	// The payload is the tapped card's: the one that names the id the card
	// reported at SELECT. A card of a firmware that reports none owns the
	// payload that names none, since every other payload belongs to a card
	// that does report one. Two such payloads are two cards this client
	// cannot tell apart, so the flow stops rather than guess between them.
	payloads := signRequestChallengeResponseJSON.PerCardPayloads
	tracing.AddTag(ctx, "security_card:payload_count", len(payloads))
	var payload *service_model.SignChallengePerCardPayloadJSON
	for i := range payloads {
		if payloads[i].ShortDeviceIDInHex != tappedCard.ShortDeviceIDInHex {
			continue
		}
		if payload != nil {
			return errors.New(
				"sign challenge carried more than one payload for the tapped card",
			)
		}
		payload = &payloads[i]
	}
	if payload == nil {
		return errors.New("sign challenge carried no payload for the tapped card")
	}

	challenge, err := sc_data.MapSecurityCardSignChallengeV3(
		signRequestChallengeResponseJSON,
		*payload,
	)
	if err != nil {
		return err
	}

	slog.Info(
		"Tapping security card to sign",
		"cardVersion", "V3",
		"callCounter", challenge.CallCounter,
		"index", challenge.Index,
		"reasonLength", len(challenge.Reason),
	)
	signChallengeResponse, err := session.SignChallenge(ctx, challenge)
	if err != nil {
		return err
	}

	// The client approves the challenge after the card does, as the protocol's
	// challenge flow orders it, so a challenge the card refuses never reaches
	// the keystore. The index is taken before signing, so an approval that
	// never reaches Houston still moves the next one to another key.
	clientApprovalKeyIndex, err := ac.protocolRepository.GetAndIncrementClientApprovalKeyIndex(ctx)
	if err != nil {
		return err
	}
	clientApprovalKeyPath := hd_keys.SecurityCardClientApprovalKeyPath(clientApprovalKeyIndex)
	clientSig, err := tracing.WithSpan1(
		ctx,
		"security_card.client_approval",
		func(context.Context) ([]byte, error) {
			return ac.signClientApproval(challenge, clientApprovalKeyPath)
		},
	)
	if err != nil {
		return err
	}

	slog.Info("Submitting security card sign response", "cardVersion", "V3")

	submitJSON := service_model.SignSubmitSignedChallengeJSON{
		ShortDeviceIDInHex:    payload.ShortDeviceIDInHex,
		CardPubKeyInHex:       hex.EncodeToString(signChallengeResponse.CardPublicKey),
		MacInHex:              hex.EncodeToString(signChallengeResponse.MAC),
		CommitSigInHex:        hex.EncodeToString(signChallengeResponse.CommitmentSig),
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
			return mapped
		}
		return errors.Errorf("error submitting signed challenge: %w", err)
	}

	return nil
}

// signClientApproval signs the challenge with the key at clientApprovalKeyPath,
// which Houston derives from the user's base public key, and that is what tells
// Houston the approval comes from this wallet. The key is derived for this
// signature alone and wiped before it returns, so it never outlives the
// signature.
func (ac *signMessageSecurityCardActionV3) signClientApproval(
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

// pairTappedCard pairs the tapped card on the user's behalf and records it as
// the paired card.
func (ac *signMessageSecurityCardActionV3) pairTappedCard(
	ctx context.Context,
	tappedCard *model.PairedCard,
) error {
	return tracing.WithSpan(ctx, "security_card.pair", func(ctx context.Context) error {
		if _, err := ac.pairSecurityCardActionV3.Run(ctx); err != nil {
			// What the user can act on passes through as itself; the rest is
			// an internal failure of a pairing they never asked for.
			var cardOutOfPairingsErr *sc_model.CardOutOfPairingsError
			var cardConnectionLostErr *sc_model.CardConnectionLostError
			if errors.As(err, &cardOutOfPairingsErr) || errors.As(err, &cardConnectionLostErr) {
				return err
			}
			return &sc_model.PairInternalError{
				Message: "automating V3 pairing failed",
				Cause:   err,
			}
		}

		return tracing.WithSpan(ctx, spanSavePairedCard, func(context.Context) error {
			return ac.protocolRepository.SavePairedCard(tappedCard)
		})
	})
}

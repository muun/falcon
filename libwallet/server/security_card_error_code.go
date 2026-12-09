package server

import (
	"github.com/go-errors/errors"

	sc_model "github.com/muun/libwallet/subsystems/security_card/presentation/model"
)

// toSecurityCardErrorCode returns the code the apps act on for a security card failure, or
// fallback for a failure they do not tell apart.
//
// The order only matters where one of these errors wraps another. The automatic pairing in the
// sign flow wraps failures in a PairInternalError, and only the cases above it keep their code.
func toSecurityCardErrorCode(err error, fallback errorCode) errorCode {
	var cardConnectionLostErr *sc_model.CardConnectionLostError
	var invalidMacErr *sc_model.InvalidMacError
	var challengeExpiredErr *sc_model.ChallengeExpiredError
	var pairInternalErr *sc_model.PairInternalError
	var muunAppletNotFoundErr *sc_model.MuunAppletNotFoundError
	var unsupportedVersionErr *sc_model.UnsupportedCardVersionError
	var cardMustPairAgainErr *sc_model.CardMustPairAgainError
	var cardNotPairedErr *sc_model.CardNotPairedError
	var cardOutOfPairingsErr *sc_model.CardOutOfPairingsError

	switch {
	case errors.As(err, &cardConnectionLostErr):
		return errorCodes.ErrCardConnectionLost
	case errors.As(err, &invalidMacErr):
		return errorCodes.ErrSignMacValidation
	case errors.As(err, &challengeExpiredErr):
		return errorCodes.ErrChallengeExpired
	case errors.As(err, &pairInternalErr):
		return errorCodes.ErrPairInternalError
	case errors.As(err, &muunAppletNotFoundErr):
		return errorCodes.ErrAppletNotFound
	case errors.As(err, &unsupportedVersionErr):
		return errorCodes.ErrUnsupportedCardVersion
	case errors.As(err, &cardMustPairAgainErr):
		return errorCodes.ErrCardMustPairAgain
	case errors.As(err, &cardNotPairedErr):
		return errorCodes.ErrCardNotPaired
	case errors.As(err, &cardOutOfPairingsErr):
		return errorCodes.ErrCardOutOfPairings
	default:
		return fallback
	}
}

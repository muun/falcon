package musig

// This file contains Muun specific function that interact with the MuSig2
// contexts.

import (
	"crypto/rand"

	"github.com/btcsuite/btcd/btcec/v2"
	"github.com/btcsuite/btcd/btcec/v2/schnorr"
	btcecmusig2 "github.com/btcsuite/btcd/btcec/v2/schnorr/musig2"
	"github.com/go-errors/errors"
)

type MusigVersion uint8

const (
	// Muun's variant of MuSig2 based on secp256k1_zkp implementation
	// at commit https://github.com/jonasnick/secp256k1-zkp/tree/0aeaa5dfb19445f845890f3a4502c934550f4548
	// and nonces calculated with random entropy from sessionID (only).
	// - not null scriptPath are not spendable with this implementation
	// - key sorting is disabled, the order [user,cosigner] is enforced
	// - xOnly keys are used
	// - tapscript is not spendable
	Musig2v040Muun MusigVersion = 40

	// MuSig2 as specified by BIP327, named after the 1.0.0 draft that became
	// it. Key aggregation, signing and combining go through libsecp256k1,
	// bound by the musig/internal/libsecp256k1 package.
	Musig2v100 MusigVersion = 100
)

// RandomSessionID returns a safe random session id. Session IDs must not be
// repeated otherwise private keys are compromised.
func RandomSessionID() [32]byte {
	var buf [32]byte
	_, err := rand.Read(buf[:])
	if err != nil {
		panic("couldn't read random bytes")
	}

	return buf
}

// CombinePublicKeys combines the given set of public keys into a single
// MuSig2 combined public key, applying the given tweaks.
func CombinePublicKeys(musigVersion MusigVersion,
	allSignerPubKeys []*btcec.PublicKey,
	tweaks *MuSig2Tweaks) (*btcecmusig2.AggregateKey, error) {

	tweaks.checkSingleTweakType()

	switch musigVersion {
	case Musig2v040Muun:
		return combineKeysV040(allSignerPubKeys, tweaks)

	case Musig2v100:
		return combineKeysV100(allSignerPubKeys, tweaks)

	default:
		return nil, errors.Errorf("unknown MuSig2 version: <%d>",
			musigVersion)
	}
}

// GenerateNonce derives a signer's public nonce from a session id.
// The publicKey is only required for version Musig2v100, it is ignored for Musig2v040Muun
//
// The secret nonce is not returned: signing derives it again from the same
// session id.
func GenerateNonce(
	musigVersion MusigVersion,
	sessionID []byte,
	publicKey *btcec.PublicKey,
) ([]byte, error) {

	if len(sessionID) != 32 {
		return nil, errors.Errorf("expected a 32-byte session id, got %d",
			len(sessionID))
	}

	switch musigVersion {
	case Musig2v040Muun:
		return generateNonceV040(sessionID)

	case Musig2v100:
		return generateNonceV100(sessionID, publicKey)

	default:
		return nil, errors.Errorf("unknown MuSig2 version: <%d>",
			musigVersion)
	}
}

// ComputePartialSignature produces one signer's partial signature for an N-of-N
// MuSig2 session. allParticipantPublicKeys lists every participant's public key,
// and otherParticipantPublicNonces holds the public nonces of every
// other participant.
func ComputePartialSignature(
	musigVersion MusigVersion,
	data []byte,
	signerPrivateKey *btcec.PrivateKey,
	allParticipantPublicKeys []*btcec.PublicKey,
	otherParticipantPublicNonces [][]byte,
	signerSessionID []byte,
	tweak *MuSig2Tweaks,
) ([]byte, error) {

	tweak.checkSingleTweakType()

	if len(data) != 32 {
		return nil, errors.Errorf("expected 32-byte data, got %d", len(data))
	}

	if len(signerSessionID) != 32 {
		return nil, errors.Errorf("expected a 32-byte session id, got %d",
			len(signerSessionID))
	}

	if len(otherParticipantPublicNonces) != len(allParticipantPublicKeys)-1 {
		return nil, errors.New("some nonces are missing")
	}

	for idx, pubNonce := range otherParticipantPublicNonces {
		if len(pubNonce) != 66 {
			return nil, errors.Errorf("expected 66-byte nonce at index %d, got %d",
				idx, len(pubNonce))
		}
	}

	switch musigVersion {
	case Musig2v040Muun:
		return computePartialSignatureV040(
			data,
			signerPrivateKey,
			allParticipantPublicKeys,
			otherParticipantPublicNonces,
			signerSessionID,
			tweak,
		)

	case Musig2v100:
		return computePartialSignatureV100(
			data,
			signerPrivateKey,
			allParticipantPublicKeys,
			otherParticipantPublicNonces,
			signerSessionID,
			tweak,
		)

	default:
		return nil, errors.Errorf("unknown MuSig2 version: <%d>", musigVersion)
	}
}

// VerifyPartialSignature checks one participant's partial signature of an
// N-of-N MuSig2 session. Verification only uses public data: the signer is
// named by its public key and public nonce.
func VerifyPartialSignature(
	musigVersion MusigVersion,
	data []byte,
	signerPublicKey *btcec.PublicKey,
	signerPublicNonceBytes []byte,
	allParticipantPublicKeys []*btcec.PublicKey,
	allParticipantPublicNonces [][]byte,
	partialSignatureBytes []byte,
	tweak *MuSig2Tweaks,
) error {

	tweak.checkSingleTweakType()

	if len(data) != 32 {
		return errors.Errorf("expected 32 bytes of data to verify, got %d", len(data))
	}
	if len(signerPublicNonceBytes) != 66 {
		return errors.Errorf(
			"expected a 66-byte signer public nonce, got %d", len(signerPublicNonceBytes))
	}
	if len(partialSignatureBytes) != 32 {
		return errors.Errorf("expected a 32-byte partial signature, got %d",
			len(partialSignatureBytes))
	}
	if len(allParticipantPublicNonces) != len(allParticipantPublicKeys) {
		return errors.Errorf("expected %d nonces, got %d",
			len(allParticipantPublicKeys), len(allParticipantPublicNonces))
	}

	for idx, pubNonce := range allParticipantPublicNonces {
		if len(pubNonce) != 66 {
			return errors.Errorf("expected 66-byte nonce at index %d, got %d",
				idx, len(pubNonce))
		}
	}

	switch musigVersion {
	case Musig2v040Muun:
		return errors.New("partial signature verification is not implemented for musigv40")

	case Musig2v100:
		return verifyPartialSignatureV100(
			data,
			signerPublicKey,
			signerPublicNonceBytes,
			allParticipantPublicKeys,
			allParticipantPublicNonces,
			partialSignatureBytes,
			tweak,
		)

	default:
		return errors.Errorf("unknown MuSig2 version: <%d>", musigVersion)
	}
}

// CombineSignatures aggregates the partial signatures of every participant of
// an N-of-N MuSig2 session into the final signature. The returned signature is
// validated against the aggregated public key.
func CombineSignatures(
	musigVersion MusigVersion,
	data []byte,
	allParticipantPublicKeys []*btcec.PublicKey,
	allParticipantPublicNonces [][]byte,
	allParticipantPartialSignatures [][]byte,
	tweak *MuSig2Tweaks,
) ([]byte, error) {

	tweak.checkSingleTweakType()

	if len(data) != 32 {
		return nil, errors.Errorf("expected 32-byte data, got %d", len(data))
	}

	if len(allParticipantPublicNonces) != len(allParticipantPublicKeys) {
		return nil, errors.Errorf("expected %d nonces, got %d",
			len(allParticipantPublicKeys), len(allParticipantPublicNonces))
	}
	if len(allParticipantPartialSignatures) != len(allParticipantPublicKeys) {
		return nil, errors.Errorf("expected %d signatures, got %d",
			len(allParticipantPublicKeys), len(allParticipantPartialSignatures))
	}

	for idx, pubNonce := range allParticipantPublicNonces {
		if len(pubNonce) != 66 {
			return nil, errors.Errorf("expected 66-byte nonce at index %d, got %d",
				idx, len(pubNonce))
		}
	}

	for idx, partialSig := range allParticipantPartialSignatures {
		if len(partialSig) != 32 {
			return nil, errors.Errorf(
				"expected 32-byte partial signature at index %d, got %d",
				idx, len(partialSig))
		}
	}

	switch musigVersion {
	case Musig2v040Muun:
		return combineSignaturesV040(
			data,
			allParticipantPublicKeys,
			allParticipantPublicNonces,
			allParticipantPartialSignatures,
			tweak,
		)

	case Musig2v100:
		return combineSignaturesV100(
			data,
			allParticipantPublicKeys,
			allParticipantPublicNonces,
			allParticipantPartialSignatures,
			tweak,
		)

	default:
		return nil, errors.Errorf("unknown MuSig2 version: <%d>", musigVersion)
	}
}

// ParsePubKey forces the kind of PublicKey needed for each MuSig version.
// For v100: this means parsing the given key as it is.
// For v040: this means turning it into an x-only key (aka x coordinate and an
// even y), if it was not given as one.
func ParsePubKey(musigVersion MusigVersion, pubKeyBytes []byte) (*btcec.PublicKey, error) {
	switch musigVersion {
	case Musig2v040Muun:
		var (
			pubKey *btcec.PublicKey
			err    error
		)

		if len(pubKeyBytes) == 33 {
			// if the not xOnly compressed was provided, then remove the parity bit
			pubKey, err = schnorr.ParsePubKey(pubKeyBytes[1:])
			if err != nil {
				return nil, errors.Errorf(
					"error parsing public key for v0.4.0 (compressed format): %w",
					err,
				)
			}
		} else {
			pubKey, err = schnorr.ParsePubKey(pubKeyBytes)
			if err != nil {
				return nil, errors.Errorf(
					"error parsing public key for v0.4.0 (x-only format): %w",
					err,
				)
			}
		}

		return pubKey, nil
	case Musig2v100:
		pubKey, err := btcec.ParsePubKey(pubKeyBytes)
		if err != nil {
			return nil, errors.Errorf("error parsing public key for v1.0.0 ("+
				"compressed format): %w", err)
		}
		return pubKey, nil
	default:
		return nil, errors.Errorf("unknown MuSig2 version: <%d>",
			musigVersion)
	}
}

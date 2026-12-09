package musig

import (
	"github.com/btcsuite/btcd/btcec/v2"
	btcecmusig2 "github.com/btcsuite/btcd/btcec/v2/schnorr/musig2"
)

// ComputeCosignerPartialSignature computes the first part of the 2-2 signature.
// Returns a valid partial signature.
//
// Deprecated: only used in V5 and V6. New code uses MuSig2 v100 only; use
// ComputePartialSignature2Of2 instead.
func ComputeCosignerPartialSignature(
	musigVersion MusigVersion,
	data []byte,
	userPublicKey *btcec.PublicKey,
	cosignerPrivateKey *btcec.PrivateKey,
	rawUserPublicNonce []byte,
	cosignerSessionID []byte,
	tweak *MuSig2Tweaks,
) ([]byte, error) {

	return ComputePartialSignature(
		musigVersion,
		data,
		cosignerPrivateKey,
		[]*btcec.PublicKey{userPublicKey, cosignerPrivateKey.PubKey()},
		[][]byte{rawUserPublicNonce},
		cosignerSessionID,
		tweak,
	)
}

// ComputeUserPartialSignature computes the last part of the 2-2 signature.
// Final signature is ensured to be valid.
//
// Deprecated: only used in V5 and V6. New code uses MuSig2 v100 only; use
// ComputePartialSignature2Of2 with CombineSignatures2Of2 instead.
func ComputeUserPartialSignature(
	musigVersion MusigVersion,
	data []byte,
	userPrivateKey *btcec.PrivateKey,
	cosignerPublicKey *btcec.PublicKey,
	cosignerPartialSigBytes []byte,
	cosignerPublicNonceBytes []byte,
	userSessionID []byte,
	tweak *MuSig2Tweaks,
) ([]byte, error) {

	userPublicKey := userPrivateKey.PubKey()

	userPartialSig, err := ComputePartialSignature(
		musigVersion,
		data,
		userPrivateKey,
		[]*btcec.PublicKey{userPublicKey, cosignerPublicKey},
		[][]byte{cosignerPublicNonceBytes},
		userSessionID,
		tweak,
	)
	if err != nil {
		return nil, err
	}

	userNonce, err := GenerateNonce(musigVersion, userSessionID, userPublicKey)
	if err != nil {
		return nil, err
	}

	return CombineSignatures(
		musigVersion,
		data,
		[]*btcec.PublicKey{userPublicKey, cosignerPublicKey},
		[][]byte{userNonce, cosignerPublicNonceBytes},
		[][]byte{userPartialSig, cosignerPartialSigBytes},
		tweak,
	)
}

// CombinePublicKeys2Of2 combines the given set of public keys into a single
// MuSig2 combined public key using MuSig2 v100, applying the given tweaks.
func CombinePublicKeys2Of2(
	signerPublicKey *btcec.PublicKey,
	otherSignerPublicKey *btcec.PublicKey,
	tweaks *MuSig2Tweaks,
) (*btcecmusig2.AggregateKey, error) {
	return CombinePublicKeys(
		Musig2v100,
		[]*btcec.PublicKey{signerPublicKey, otherSignerPublicKey},
		tweaks,
	)
}

// ComputePartialSignature2Of2 computes the first part of the 2-of-2 signature
// using MuSig2 v100. Returns a valid partial signature.
func ComputePartialSignature2Of2(
	data []byte,
	currentSignerPrivateKey *btcec.PrivateKey,
	otherSignerPublicKey *btcec.PublicKey,
	otherSignerPublicNonceBytes []byte,
	currentSignerSessionID []byte,
	tweak *MuSig2Tweaks,
) ([]byte, error) {

	currentSignerPublicKey := currentSignerPrivateKey.PubKey()

	return ComputePartialSignature(
		Musig2v100,
		data,
		currentSignerPrivateKey,
		[]*btcec.PublicKey{currentSignerPublicKey, otherSignerPublicKey},
		[][]byte{otherSignerPublicNonceBytes},
		currentSignerSessionID,
		tweak,
	)
}

// CombineSignatures2Of2 combines the two partial signatures of a 2-of-2
// MuSig2 v100 session into the final signature. Final signature is ensured to
// be valid.
func CombineSignatures2Of2(
	data []byte,
	signer1PublicKey *btcec.PublicKey,
	signer2PublicKey *btcec.PublicKey,
	signer1PublicNonceBytes []byte,
	signer2PublicNonceBytes []byte,
	signer1PartialSigBytes []byte,
	signer2PartialSigBytes []byte,
	tweak *MuSig2Tweaks,
) ([]byte, error) {
	return CombineSignatures(
		Musig2v100,
		data,
		[]*btcec.PublicKey{
			signer1PublicKey,
			signer2PublicKey,
		},
		[][]byte{signer1PublicNonceBytes, signer2PublicNonceBytes},
		[][]byte{signer1PartialSigBytes, signer2PartialSigBytes},
		tweak,
	)
}

// ComputeFullSignature2Of2 runs a full 2-of-2 MuSig2 session with both private
// keys using MuSig2 v100 and returns the final aggregated signature.
func ComputeFullSignature2Of2(
	data []byte,
	signerAKey, signerBKey *btcec.PrivateKey,
	tweak *MuSig2Tweaks,
) ([]byte, error) {

	signerAPublicKey := signerAKey.PubKey()
	signerBPublicKey := signerBKey.PubKey()

	signerASessionID := RandomSessionID()
	signerBSessionID := RandomSessionID()

	signerANonce, err := GenerateNonce(
		Musig2v100,
		signerASessionID[:],
		signerAPublicKey,
	)
	if err != nil {
		return nil, err
	}
	signerBNonce, err := GenerateNonce(
		Musig2v100,
		signerBSessionID[:],
		signerBPublicKey,
	)
	if err != nil {
		return nil, err
	}

	signerBPartialSig, err := ComputePartialSignature2Of2(
		data,
		signerBKey,
		signerAPublicKey,
		signerANonce,
		signerBSessionID[:],
		tweak,
	)
	if err != nil {
		return nil, err
	}

	signerAPartialSig, err := ComputePartialSignature2Of2(
		data,
		signerAKey,
		signerBPublicKey,
		signerBNonce,
		signerASessionID[:],
		tweak,
	)
	if err != nil {
		return nil, err
	}

	return CombineSignatures2Of2(
		data,
		signerAPublicKey,
		signerBPublicKey,
		signerANonce,
		signerBNonce,
		signerAPartialSig,
		signerBPartialSig,
		tweak,
	)
}

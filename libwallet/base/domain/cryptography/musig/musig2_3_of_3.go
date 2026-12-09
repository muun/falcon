package musig

import (
	"github.com/btcsuite/btcd/btcec/v2"
	btcecmusig2 "github.com/btcsuite/btcd/btcec/v2/schnorr/musig2"
)

// CombinePublicKeys3Of3 combines the given set of public keys into a single
// MuSig2 combined public key using MuSig2 v100, applying the given tweaks.
func CombinePublicKeys3Of3(
	signerPublicKey *btcec.PublicKey,
	otherSigner1PublicKey *btcec.PublicKey,
	otherSigner2PublicKey *btcec.PublicKey,
	tweaks *MuSig2Tweaks,
) (*btcecmusig2.AggregateKey, error) {
	return CombinePublicKeys(
		Musig2v100,
		[]*btcec.PublicKey{signerPublicKey, otherSigner1PublicKey, otherSigner2PublicKey},
		tweaks,
	)
}

// ComputePartialSignature3Of3 computes one signer's part of the 3-of-3
// signature using MuSig2 v100. Returns a valid partial signature.
func ComputePartialSignature3Of3(
	data []byte,
	currentSignerPrivateKey *btcec.PrivateKey,
	otherSigner1PublicKey *btcec.PublicKey,
	otherSigner2PublicKey *btcec.PublicKey,
	otherSigner1PublicNonceBytes []byte,
	otherSigner2PublicNonceBytes []byte,
	currentSignerSessionID []byte,
	tweak *MuSig2Tweaks,
) ([]byte, error) {

	currentSignerPublicKey := currentSignerPrivateKey.PubKey()

	return ComputePartialSignature(
		Musig2v100,
		data,
		currentSignerPrivateKey,
		[]*btcec.PublicKey{currentSignerPublicKey, otherSigner1PublicKey, otherSigner2PublicKey},
		[][]byte{otherSigner1PublicNonceBytes, otherSigner2PublicNonceBytes},
		currentSignerSessionID,
		tweak,
	)
}

// CombineSignatures3Of3 combines the three partial signatures of a 3-of-3
// MuSig2 v100 session into the final signature. Final signature is ensured to
// be valid.
func CombineSignatures3Of3(
	data []byte,
	signer1PublicKey *btcec.PublicKey,
	signer2PublicKey *btcec.PublicKey,
	signer3PublicKey *btcec.PublicKey,
	allPublicNonces [][]byte,
	partialSignatures [][]byte,
	tweak *MuSig2Tweaks,
) ([]byte, error) {

	return CombineSignatures(
		Musig2v100,
		data,
		[]*btcec.PublicKey{
			signer1PublicKey,
			signer2PublicKey,
			signer3PublicKey,
		},
		allPublicNonces,
		partialSignatures,
		tweak,
	)
}

// VerifyPartialSignature3Of3 checks one signer's partial signature of a
// 3-of-3 MuSig2 v100 session.
func VerifyPartialSignature3Of3(
	data []byte,
	signerPublicKey *btcec.PublicKey,
	signerPublicNonceBytes []byte,
	otherSigner1PublicKey *btcec.PublicKey,
	otherSigner2PublicKey *btcec.PublicKey,
	otherSigner1PublicNonceBytes []byte,
	otherSigner2PublicNonceBytes []byte,
	partialSignatureBytes []byte,
	tweak *MuSig2Tweaks,
) error {
	return VerifyPartialSignature(
		Musig2v100,
		data,
		signerPublicKey,
		signerPublicNonceBytes,
		[]*btcec.PublicKey{
			signerPublicKey,
			otherSigner1PublicKey,
			otherSigner2PublicKey,
		},
		[][]byte{
			signerPublicNonceBytes,
			otherSigner1PublicNonceBytes,
			otherSigner2PublicNonceBytes,
		},
		partialSignatureBytes,
		tweak,
	)
}

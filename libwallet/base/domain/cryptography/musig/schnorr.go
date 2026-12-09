package musig

import (
	"github.com/btcsuite/btcd/btcec/v2"
	"github.com/decred/dcrd/dcrec/secp256k1/v4"
	"github.com/go-errors/errors"

	"github.com/muun/libwallet/base/domain/cryptography/musig/internal/libsecp256k1"
)

// VerifySignature checks that signature is a valid schnorr signature of data
// by publicKey.
func VerifySignature(
	data []byte,
	publicKey []byte,
	signature []byte,
) (bool, error) {

	// publicKey may be compressed or x-only
	xOnlyPublicKey := publicKey
	if len(publicKey) == btcec.PubKeyBytesLenCompressed {
		if publicKey[0] != secp256k1.PubKeyFormatCompressedEven &&
			publicKey[0] != secp256k1.PubKeyFormatCompressedOdd {
			return false, errors.Errorf("invalid compressed public key prefix: %x", publicKey[0])
		}
		// BIP340 verifies against the x coordinate alone, which libsecp256k1
		// lifts to its even-y point, so trimming the prefix is enough whatever
		// the key's parity
		xOnlyPublicKey = publicKey[1:]
	}

	err := libsecp256k1.VerifySignature(signature, data, xOnlyPublicKey)
	if errors.Is(err, libsecp256k1.ErrInvalidSignature) {
		return false, nil
	}
	if err != nil {
		return false, err
	}

	return true, nil
}

// SignSchnorr produces a BIP340 single-key Schnorr signature over the 32-byte data using the
// given 32-byte private key. Used for tapscript (BIP342) CHECKSIG spends, where each key signs
// on its own rather than as part of a MuSig aggregate.
func SignSchnorr(privateKeyBytes []byte, data []byte) ([]byte, error) {
	return libsecp256k1.SignSchnorr(data, privateKeyBytes)
}

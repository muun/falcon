package nfc

import (
	"crypto/ecdsa"
	"crypto/elliptic"
	"crypto/rand"
	"crypto/sha256"
	"math/big"

	"github.com/go-errors/errors"

	"github.com/muun/libwallet/base/domain/cryptography"
)

// signWithCommitmentKeyV3 signs SHA-256 of the message, which is what
// ALG_ECDSA_SHA_256 does on the card.
func signWithCommitmentKeyV3(privateKey, message []byte) ([]byte, error) {
	key, err := parsePrivateKeyIntoEcdsaModel(privateKey)
	if err != nil {
		return nil, errors.Errorf("commitment key: %w", err)
	}

	hash := sha256.Sum256(message)
	return ecdsa.SignASN1(rand.Reader, key, hash[:])
}

// parsePrivateKeyIntoEcdsaModel builds an ecdsa.PrivateKey from a raw
// 32-byte scalar.
//
// The public half has to be filled in too: ecdsa.PrivateKey models the whole
// keypair, and signing reads X and Y from it.
func parsePrivateKeyIntoEcdsaModel(privateKey []byte) (*ecdsa.PrivateKey, error) {
	publicKey, err := cryptography.GenerateSecp256r1PublicKey(privateKey)
	if err != nil {
		return nil, errors.Errorf("derive public key: %w", err)
	}

	return &ecdsa.PrivateKey{
		PublicKey: parsePublicKeyIntoEcdsaModel(publicKey),
		D:         new(big.Int).SetBytes(privateKey),
	}, nil
}

func parsePublicKeyIntoEcdsaModel(publicKey []byte) ecdsa.PublicKey {
	// Parse the public key (65 bytes: 0x04 + 32-byte X + 32-byte Y)
	x := new(big.Int).SetBytes(publicKey[1:33])
	y := new(big.Int).SetBytes(publicKey[33:65])

	return ecdsa.PublicKey{
		Curve: elliptic.P256(),
		X:     x,
		Y:     y,
	}
}

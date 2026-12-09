// Package keys defines wallet-specific key models.
package keys

import (
	"github.com/btcsuite/btcd/chaincfg"
	"github.com/go-errors/errors"

	"github.com/muun/libwallet/base/domain/cryptography/hd_keys"
)

// LightningServerPublicKey is a public key validated for the wallet network at path m.
type LightningServerPublicKey struct {
	publicKey *hd_keys.HDPublicKey
}

// NewLightningServerPublicKey parses and validates the public key supplied by Houston.
func NewLightningServerPublicKey(
	base58, path string,
	network *chaincfg.Params,
) (*LightningServerPublicKey, error) {
	publicKey, err := hd_keys.NewHDPublicKeyFromString(base58, path, network)
	if err != nil {
		return nil, newInvalidLightningServerPublicKeyError(err)
	}
	if publicKey.Path() != "m" {
		return nil, newInvalidLightningServerPublicKeyError(errors.New("path must be m"))
	}
	if !publicKey.ExtendedKey().IsForNet(network) {
		return nil, newInvalidLightningServerPublicKeyError(errors.New("wrong network"))
	}
	return &LightningServerPublicKey{publicKey: publicKey}, nil
}

// Base58EncodedString returns the key base58-encoded.
func (k *LightningServerPublicKey) Base58EncodedString() string {
	return k.publicKey.String()
}

// Path returns the key's absolute derivation path.
func (k *LightningServerPublicKey) Path() string {
	return k.publicKey.Path()
}

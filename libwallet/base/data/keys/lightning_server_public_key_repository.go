// Package keys persists wallet public keys.
package keys

import (
	"context"
	"encoding/json"

	"github.com/btcsuite/btcd/chaincfg"
	"github.com/go-errors/errors"

	"github.com/muun/libwallet/base/data/storage"
	keymodel "github.com/muun/libwallet/base/domain/keys"
)

const keyLightningServerPublicKey = "lightningServerPublicKey"

// LightningServerPublicKeyRepository owns the Lightning key's storage format.
type LightningServerPublicKeyRepository interface {
	// Load returns nil when the key has not been fetched yet.
	Load(ctx context.Context) (*keymodel.LightningServerPublicKey, error)
	Save(ctx context.Context, publicKey *keymodel.LightningServerPublicKey) error
}

type lightningServerPublicKeyRepository struct {
	keyValueStorage *storage.KeyValueStorage
	network         *chaincfg.Params
}

// NewLightningServerPublicKeyRepository creates a repository for the given network.
func NewLightningServerPublicKeyRepository(
	keyValueStorage *storage.KeyValueStorage,
	network *chaincfg.Params,
) LightningServerPublicKeyRepository {
	return &lightningServerPublicKeyRepository{keyValueStorage: keyValueStorage, network: network}
}

func (r *lightningServerPublicKeyRepository) Load(
	ctx context.Context,
) (*keymodel.LightningServerPublicKey, error) {
	if err := ctx.Err(); err != nil {
		return nil, err
	}
	value, err := r.keyValueStorage.Get(keyLightningServerPublicKey)
	if err != nil || value == nil {
		return nil, err
	}
	serializedLightningServerPublicKey, ok := value.(string)
	if !ok {
		return nil, errors.New("unexpected Lightning server public key storage type")
	}
	var storedPublicKey storedLightningServerPublicKey
	err = json.Unmarshal([]byte(serializedLightningServerPublicKey), &storedPublicKey)
	if err != nil {
		return nil, errors.Errorf("decoding Lightning server public key: %w", err)
	}
	return keymodel.NewLightningServerPublicKey(
		storedPublicKey.Key, storedPublicKey.Path, r.network,
	)
}

func (r *lightningServerPublicKeyRepository) Save(
	ctx context.Context,
	publicKey *keymodel.LightningServerPublicKey,
) error {
	if err := ctx.Err(); err != nil {
		return err
	}
	serializedLightningServerPublicKey, err := json.Marshal(storedLightningServerPublicKey{
		Key:  publicKey.Base58EncodedString(),
		Path: publicKey.Path(),
	})
	if err != nil {
		return errors.Errorf("encoding Lightning server public key: %w", err)
	}
	return r.keyValueStorage.Save(
		keyLightningServerPublicKey, string(serializedLightningServerPublicKey),
	)
}

// storedLightningServerPublicKey is the JSON document stored under keyLightningServerPublicKey:
// the base58-encoded key and its derivation path.
type storedLightningServerPublicKey struct {
	Key  string `json:"key"`
	Path string `json:"path"`
}

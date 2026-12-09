package libwallet

import (
	"fmt"
	"io"
	"log/slog"

	"github.com/go-errors/errors"

	"github.com/muun/libwallet/legacy/emergencykit"
)

const (
	EKVersionNeverExported = -1
	// EKVersionOnlyKeys is the encrypted keys to be written down / emailed
	EKVersionOnlyKeys = 1
	// EKVersionDescriptors is the first PDF including the descriptors
	EKVersionDescriptors = 2
	// EKVersionMusig add the musig descriptors
	EKVersionMusig = 3
	// This is public because this is being consumed by the new architecture inside
	// emergency_kit packages.
	// TODO: execute the non-trivial refactor to migrate this inside emergency kit package
	EkVersionCurrent = EKVersionMusig
)

// EKInput input struct to fill the PDF
type EKInput struct {
	FirstEncryptedKey  string
	FirstFingerprint   string
	SecondEncryptedKey string
	SecondFingerprint  string
	RcChecksum         string
}

// String returns the keys' fingerprints, without the encrypted keys and the recovery code
// checksum.
func (input EKInput) String() string {
	return input.LogValue().String()
}

// Format prints String for every verb.
func (input EKInput) Format(f fmt.State, _ rune) {
	_, _ = io.WriteString(f, input.String())
}

// LogValue returns the keys' fingerprints, without the encrypted keys and the recovery code
// checksum.
func (input EKInput) LogValue() slog.Value {
	return slog.GroupValue(
		slog.String("first_fingerprint", input.FirstFingerprint),
		slog.String("second_fingerprint", input.SecondFingerprint),
	)
}

// This is public because this is being consumed by the new architecture inside
// emergency_kit packages.
// TODO: execute the non-trivial refactor to migrate this inside emergency kit package
func CreateEmergencyKitMetadata(ekParams *EKInput) (*emergencykit.Metadata, error) {
	// NOTE: this method would be more naturally placed in the `emergencykit` module, but given
	// the current project structure (heavily determined by `gomobile` and the need for
	// top-level bindings) and the use of `decodeEncryptedPrivateKey` this isn't possible.
	// Instead, we peek through the layer boundary to craft the object here.

	// Decode both keys, to extract their inner properties:
	firstKey, err := DecodeEncryptedPrivateKey(ekParams.FirstEncryptedKey)
	if err != nil {
		return nil, errors.Errorf("createEkMetadata failed to decode first key: %w", err)
	}

	secondKey, err := DecodeEncryptedPrivateKey(ekParams.SecondEncryptedKey)
	if err != nil {
		return nil, errors.Errorf("createEkMetadata failed to decode second key: %w", err)
	}

	// Obtain the list of checksumed output descriptors:
	descriptors := emergencykit.GetDescriptors(&emergencykit.DescriptorsData{
		FirstFingerprint:  ekParams.FirstFingerprint,
		SecondFingerprint: ekParams.SecondFingerprint,
	})

	// Create the keys for the key array:
	keys := []*emergencykit.MetadataKey{
		createEmergencyKitMetadataKey(firstKey),
		createEmergencyKitMetadataKey(secondKey),
	}

	metadata := &emergencykit.Metadata{
		Version:           EkVersionCurrent,
		BirthdayBlock:     secondKey.Birthday,
		EncryptedKeys:     keys,
		OutputDescriptors: descriptors,
		RcChecksum:        ekParams.RcChecksum,
	}
	return metadata, nil
}

func createEmergencyKitMetadataKey(key *EncryptedPrivateKeyInfo) *emergencykit.MetadataKey {
	return &emergencykit.MetadataKey{
		DhPubKey:         key.EphPublicKey,
		EncryptedPrivKey: key.CipherText,
		Salt:             key.Salt,
	}
}

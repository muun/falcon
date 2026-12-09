package go_render

import (
	"crypto/sha256"
	"fmt"
	"io"
	"log/slog"
	"strconv"
	"strings"

	"github.com/muun/libwallet/platform/preconditions"
)

// Input holds the keys, fingerprints and version used to render an Emergency Kit.
type Input struct {
	FirstEncryptedKey  string
	FirstFingerprint   string
	SecondEncryptedKey string
	SecondFingerprint  string
	Version            int
}

// NewInput returns the Input used to render an Emergency Kit. It panics when either encrypted key
// is empty or the version is not positive.
func NewInput(
	firstEncryptedKey string,
	firstFingerprint string,
	secondEncryptedKey string,
	secondFingerprint string,
	version int,
) *Input {
	preconditions.CheckNotEmpty(firstEncryptedKey)
	preconditions.CheckNotEmpty(secondEncryptedKey)
	preconditions.CheckPositive(version)

	return &Input{
		FirstEncryptedKey:  firstEncryptedKey,
		FirstFingerprint:   firstFingerprint,
		SecondEncryptedKey: secondEncryptedKey,
		SecondFingerprint:  secondFingerprint,
		Version:            version,
	}
}

// Format prints LogValue for every verb.
//
// Format and LogValue take value receivers so values print redacted too, not only pointers.
func (i Input) Format(state fmt.State, _ rune) {
	_, _ = io.WriteString(state, i.LogValue().String())
}

// LogValue returns the fingerprints and version, without the encrypted keys.
func (i Input) LogValue() slog.Value {
	return slog.GroupValue(
		slog.String("first_fingerprint", i.FirstFingerprint),
		slog.String("second_fingerprint", i.SecondFingerprint),
		slog.Int("version", i.Version),
	)
}

// GenerateDeterministicCode returns the stable verification code for this kit.
func (i Input) GenerateDeterministicCode() string {
	// NOTE:
	// This function creates a stable verification code given the inputs to render the
	// Emergency Kit. For now, the implementation relies exclusively on the SecondEncryptedKey,
	// which is the cosigner key. This is obviously not ideal, since we're both dropping part of the
	// input and introducing the assumption that the cosigner key will always be rendered second --
	// but it compensates for a problem with one of our clients that causes the user key
	// serialization to be recreated each time the kit is rendered (making this deterministic
	// approach useless).

	// Create a deterministic serialization of the input:
	inputMaterial := i.SecondEncryptedKey + strconv.Itoa(i.Version)

	// Compute a cryptographically secure hash of the material (critical, these are keys):
	inputHash := sha256.Sum256([]byte(inputMaterial))

	// Extract a verification code from the hash (doesn't matter if we discard bytes):
	var code strings.Builder
	for _, hashByte := range inputHash[:6] {
		code.WriteString(strconv.Itoa(int(hashByte) % 10))
	}

	return code.String()
}

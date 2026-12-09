package emergencykit

import (
	"encoding/json"
	"fmt"
	"io"
	"log/slog"
	"os"
	"path/filepath"

	"github.com/go-errors/errors"
	"github.com/pdfcpu/pdfcpu/pkg/api"
	"github.com/pdfcpu/pdfcpu/pkg/pdfcpu"

	"github.com/muun/libwallet/platform/secret"
)

// MetadataReader can extract the metadata file from a PDF.
type MetadataReader struct {
	SrcFile string
}

// Metadata holds the machine-readable data for an Emergency Kit.
type Metadata struct {
	Version           int            `json:"version"`
	BirthdayBlock     int            `json:"birthdayBlock"`
	EncryptedKeys     []*MetadataKey `json:"encryptedKeys"`
	OutputDescriptors []string       `json:"outputDescriptors"`
	RcChecksum        string         `json:"rcChecksum"`
}

// Format prints LogValue for every verb.
func (m Metadata) Format(f fmt.State, _ rune) {
	_, _ = io.WriteString(f, m.LogValue().String())
}

// LogValue returns the kit's version, birthday block and number of keys, without the
// encrypted keys, descriptors and recovery code checksum.
func (m Metadata) LogValue() slog.Value {
	return slog.GroupValue(
		slog.Int("version", m.Version),
		slog.Int("birthday_block", m.BirthdayBlock),
		slog.Int("encrypted_keys", len(m.EncryptedKeys)),
	)
}

// MetadataKey holds an entry in the Metadata key array.
type MetadataKey struct {
	DhPubKey         string `json:"dhPubKey"`
	EncryptedPrivKey string `json:"encryptedPrivKey"`
	Salt             string `json:"salt"`
}

// Format prints LogValue for every verb.
func (k MetadataKey) Format(f fmt.State, _ rune) {
	_, _ = io.WriteString(f, k.LogValue().String())
}

// LogValue returns the type name and secret.Placeholder.
func (k MetadataKey) LogValue() slog.Value {
	return slog.StringValue("MetadataKey(" + secret.Placeholder + ")")
}

// MetadataFileName is the name of the embedded metadata file in the PDF document.
const MetadataFileName = "metadata.json"

// Default configuration values copied from pdfcpu source code (some values are irrelevant to us):
var pdfConfig = &pdfcpu.Configuration{
	Reader15:          true,
	DecodeAllStreams:  false,
	ValidationMode:    pdfcpu.ValidationRelaxed,
	Eol:               pdfcpu.EolLF,
	WriteObjectStream: true,
	WriteXRefStream:   true,
	EncryptUsingAES:   true,
	EncryptKeyLength:  256,
	Permissions:       pdfcpu.PermissionsNone,
}

// HasMetadata returns whether the metadata is present (and alone) in SrcFile.
func (mr *MetadataReader) HasMetadata() (bool, error) {
	fs, err := api.ListAttachmentsFile(mr.SrcFile, pdfConfig)
	if err != nil {
		return false, errors.Errorf("HasMetadata failed to list attachments: %w", err)
	}

	return len(fs) == 1 && fs[0] == MetadataFileName, nil
}

// ReadMetadata returns the deserialized metadata file embedded in the SrcFile PDF.
func (mr *MetadataReader) ReadMetadata() (*Metadata, error) {
	// NOTE:
	// Due to library constraints, this makes use of a temporary directory in the default
	// system temp location, which for the Recovery Tool will always be accessible. If we
	// eventually want to read this metadata in mobile clients, we'll need the caller to
	// provide a directory.

	// Before we begin, verify that the metadata file is embedded:
	hasMetadata, err := mr.HasMetadata()
	if err != nil {
		return nil, errors.Errorf("ReadMetadata failed to check for existence: %w", err)
	}
	if !hasMetadata {
		return nil, errors.Errorf(
			"ReadMetadata didn't find %s (or found more) in this PDF",
			MetadataFileName,
		)
	}

	// Create the temporary directory, with a deferred call to clean up:
	tmpDir, err := os.MkdirTemp("", "ek-metadata-*")
	if err != nil {
		return nil, errors.Errorf("ReadMetadata failed to create a temporary directory")
	}

	defer func() { _ = os.RemoveAll(tmpDir) }()

	// Extract the embedded attachment from the PDF into that directory:
	err = api.ExtractAttachmentsFile(mr.SrcFile, tmpDir, []string{MetadataFileName}, pdfConfig)
	if err != nil {
		return nil, errors.Errorf("ReadMetadata failed to extract attachment: %w", err)
	}

	// Read the contents of the file:
	metadataBytes, err := os.ReadFile(filepath.Join(tmpDir, MetadataFileName))
	if err != nil {
		return nil, errors.Errorf("ReadMetadata failed to read the extracted file: %w", err)
	}

	// Deserialize the metadata:
	var metadata Metadata
	err = json.Unmarshal(metadataBytes, &metadata)
	if err != nil {
		return nil, errors.Errorf("unmarshal metadata: %w", err)
	}

	// Done we are!
	return &metadata, nil
}

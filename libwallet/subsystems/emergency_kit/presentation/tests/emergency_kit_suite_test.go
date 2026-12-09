package emergency_kit_test

import (
	"bytes"
	"os"
	"path/filepath"
	"testing"

	libwallet "github.com/muun/libwallet/legacy"
	"github.com/muun/libwallet/legacy/emergencykit"
	"github.com/muun/libwallet/platform/test/testsuite"
	"github.com/muun/libwallet/subsystems/emergency_kit"
	"github.com/muun/libwallet/subsystems/emergency_kit/presentation"
)

func TestEmergencyKit_Integration(t *testing.T) {
	testsuite.Run(t, new(EmergencyKitTestSuite))
}

// EmergencyKitTestSuite checks generated kits through the subsystem's public contract.
type EmergencyKitTestSuite struct {
	testsuite.BaseIntegrationSuite

	emergencyKit presentation.EmergencyKit
}

func (s *EmergencyKitTestSuite) SetupSuite() {
	s.BaseIntegrationSuite.SetupSuite()

	emergencyKitSubsystem := emergency_kit.NewEmergencyKit()
	s.emergencyKit = &emergencyKitSubsystem
}

// Read the kit with the same pdfcpu-based metadata reader the Recovery Tool uses.
func (s *EmergencyKitTestSuite) TestGenerateEmergencyKitPDFEmbedsReadableMetadata() {
	emergencyKitInput := &libwallet.EKInput{
		FirstEncryptedKey:  "5zZPjShrCywaeaqK3bPxL9bG18eLcXwQ5DyAkVy8asPujTWK58PJFyjwixASB967rfQcG2PhnZJ6ksKVWasup29WmPtAyjN6heNYC7pQARUxMsVrUVD5pGc4aJH5W3QdXDFhyiRrszFsedz2T4s", //nolint:lll
		SecondEncryptedKey: "4UrzWNdJzNg5XYkypVCAqxLreHnK6uYyaUNTmuEkdet6T1dDhHKkCicTT7MKa2BCKA4TA39o4gAzjBCageg9bvRVZs2deazEykpTgPaY6yF25AK1ckdT1dVKE9NbmVfuf5N6qFVLRBe1myYS6eD", //nolint:lll
		FirstFingerprint:   "af932357",
		SecondFingerprint:  "61f4d2a0",
		RcChecksum:         "checksum123",
	}
	outputDirectory := s.T().TempDir()
	outputPath := filepath.Join(outputDirectory, "emergency_kit.pdf")

	generatedKit, err := s.emergencyKit.GenerateEmergencyKitPDF(
		s.Ctx,
		emergencyKitInput,
		outputPath,
		"en",
	)
	s.NoError(err)
	s.Equal(libwallet.EkVersionCurrent, generatedKit.Version)
	s.Positive(generatedKit.Profiling.KitSizeBytes)

	pdfBytes, err := os.ReadFile(outputPath)
	s.NoError(err)
	s.True(bytes.HasPrefix(pdfBytes, []byte("%PDF-1.7\n")),
		"preserve the final PDF version previously emitted by pdfcpu")

	metadataReader := &emergencykit.MetadataReader{SrcFile: outputPath}
	actualMetadata, err := metadataReader.ReadMetadata()
	s.NoError(err)

	expectedMetadata, err := libwallet.CreateEmergencyKitMetadata(emergencyKitInput)
	s.NoError(err)
	s.Equal(expectedMetadata, actualMetadata)

	// The kit is written in one go: no intermediate files are left next to it.
	outputFiles, err := os.ReadDir(outputDirectory)
	s.NoError(err)
	s.Len(outputFiles, 1)
}

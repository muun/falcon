package nfc

import (
	"bytes"

	"github.com/muun/libwallet/platform/preconditions"
)

// MockFirmwareGenerationV3 names a firmware generation MockMuunCardV3 runs
// as. A generation is a wire behaviour named after the firmware that
// introduced it, and a card runs it as two applets, each in a file of its
// own: the metadata applet (mock_metadata_applet_v3_<generation>.go), which
// holds the generation's keys, certificate and layouts, and the firmware
// (mock_firmware_v3_<generation>.go), which runs its protocol. The
// generation builds both, and names the version that introduced it.
//
// A card moves to a later firmware within its generation with
// UpgradeFirmware, and to another generation only with ReinstallFirmware.
//
// The Houston simulator keeps one reader per generation
// (base/data/houston/simulator/card_generation_v3.go). A generation is added or
// retired there and here together.
type MockFirmwareGenerationV3 string

const (
	// MockFirmwareGenerationV3_0 is firmware 3.0, what the cards in the field
	// run: the version alone at SELECT, one key agreement key, a certificate
	// over that key and the commitment key, a challenge response MAC keyed
	// with the secret the request MAC matched, and a cap on the challenges
	// answered without one confirming the ratchet.
	MockFirmwareGenerationV3_0 MockFirmwareGenerationV3 = "3.0"

	// MockFirmwareGenerationV3_1 is firmware 3.1 as the protocol spec lays it
	// out: the short device id at SELECT, 64 key agreement keys under one
	// certified tree, the key agreement key in use in the clear in the
	// metadata, a challenge response MAC keyed with the secret the ratchet
	// derives, and a cap on the uses of each pairing secret.
	MockFirmwareGenerationV3_1 MockFirmwareGenerationV3 = "3.1"
)

// introducedIn returns the version that introduced this generation,
// major(u16be) || minor(u16be), which a card reports after a new install.
// The constants above are the only values, so anything else is a
// programming error and panics, here and in the methods below.
func (g MockFirmwareGenerationV3) introducedIn() [VersionSizeV3]byte {
	switch g {
	case MockFirmwareGenerationV3_0:
		return [VersionSizeV3]byte{0x00, 0x03, 0x00, 0x00}
	case MockFirmwareGenerationV3_1:
		return [VersionSizeV3]byte{0x00, 0x03, 0x00, 0x01}
	default:
		preconditions.MissingCase(g)
		return [VersionSizeV3]byte{}
	}
}

// runs reports whether firmware version runs on this generation's metadata
// applet: from the version that introduced the generation up to, and not
// including, the one that introduced the next.
func (g MockFirmwareGenerationV3) runs(version [VersionSizeV3]byte) bool {
	introduced := g.introducedIn()
	if bytes.Compare(version[:], introduced[:]) < 0 {
		return false
	}
	for _, other := range mockFirmwareGenerationsV3 {
		otherIntroduced := other.introducedIn()
		later := bytes.Compare(otherIntroduced[:], introduced[:]) > 0
		if later && bytes.Compare(version[:], otherIntroduced[:]) >= 0 {
			return false
		}
	}
	return true
}

// newMetadataApplet runs the generation's ceremony.
func (g MockFirmwareGenerationV3) newMetadataApplet() (mockMetadataAppletV3, error) {
	switch g {
	case MockFirmwareGenerationV3_0:
		return newMockMetadataAppletV3_0()
	case MockFirmwareGenerationV3_1:
		return newMockMetadataAppletV3_1()
	default:
		preconditions.MissingCase(g)
		return nil, nil
	}
}

// newFirmware installs the generation's MuunCardV3 at a version, on a card
// that holds metadataApplet.
func (g MockFirmwareGenerationV3) newFirmware(
	muunPub []byte,
	metadataApplet mockMetadataAppletV3,
	version [VersionSizeV3]byte,
) mockFirmwareV3 {
	switch g {
	case MockFirmwareGenerationV3_0:
		return newMockFirmwareV3_0(muunPub, metadataApplet, version)
	case MockFirmwareGenerationV3_1:
		return newMockFirmwareV3_1(muunPub, metadataApplet, version)
	default:
		preconditions.MissingCase(g)
		return nil
	}
}

// mockFirmwareGenerationsV3 lists every generation, for runs to find the one
// that follows a generation.
var mockFirmwareGenerationsV3 = []MockFirmwareGenerationV3{
	MockFirmwareGenerationV3_0,
	MockFirmwareGenerationV3_1,
}

package nfc

import (
	"bytes"
	"encoding/binary"

	"github.com/go-errors/errors"

	"github.com/muun/libwallet/app_provided_data"
	"github.com/muun/libwallet/base/domain/cryptography"
	"github.com/muun/libwallet/platform/preconditions"
)

// MockMuunCardV3 is a V3 card for testing without hardware. It is split the
// way the card is: a mockMetadataAppletV3 holds the persistent state
// MetadataApplet owns, one per firmware generation, and a mockFirmwareV3 runs
// the protocol and holds the pairing state MuunCardV3 owns. An upgrade
// replaces the firmware alone, and a reinstall replaces both.
//
// It starts where the vendor CLI's mock ends: libwallet never runs an
// initialization ceremony, so this one holds its keys and certificates,
// READY to pair.
type MockMuunCardV3 struct {
	// muunPub is Muun's identity key, which the firmware carries as the
	// MUUN_PUB constant. It is a parameter here so a test can pair against
	// whichever key its server side holds.
	muunPub []byte

	// The generation the card runs, which picks both of its applets.
	generation     MockFirmwareGenerationV3
	metadataApplet mockMetadataAppletV3
	firmware       mockFirmwareV3
}

var _ JavaCardApplet = (*MockMuunCardV3)(nil)

// NewMockMuunCardV3 returns a card of the given generation that has already
// completed its initialization ceremony, READY to pair against the given
// Muun identity key. The ceremony is the metadata applet's: what keys and
// certificates the card holds is that applet's business, and this one only
// reaches them over SIO.
func NewMockMuunCardV3(
	muunPub []byte,
	generation MockFirmwareGenerationV3,
) (*MockMuunCardV3, error) {
	if err := cryptography.ValidateSecp256r1PublicKey(muunPub); err != nil {
		return nil, errors.Errorf("invalid muun public key: %w", err)
	}

	metadataApplet, err := generation.newMetadataApplet()
	if err != nil {
		return nil, err
	}

	return &MockMuunCardV3{
		muunPub:        muunPub,
		generation:     generation,
		metadataApplet: metadataApplet,
		firmware: generation.newFirmware(
			muunPub, metadataApplet, generation.introducedIn(),
		),
	}, nil
}

// CommitmentPublicKey returns the key the card signs its approvals with, so a
// test outside this package can verify an approval under the card's own key
// rather than under anything the server holds.
func (m *MockMuunCardV3) CommitmentPublicKey() []byte {
	publicKey, err := cryptography.GenerateSecp256r1PublicKey(
		m.metadataApplet.getCommitmentKeyBytes(),
	)
	if err != nil {
		panic(errors.Errorf("mock card holds an unusable commitment key: %w", err))
	}
	return publicKey
}

// ConfirmedSecret returns the secret the card is authenticating challenges
// under, so a test outside this package can assert both sides reached the
// same one.
func (m *MockMuunCardV3) ConfirmedSecret() []byte {
	return m.firmware.confirmedSecret()
}

// ShortDeviceID returns the id the card reports at SELECT, so a test outside
// this package can assert the client read it.
func (m *MockMuunCardV3) ShortDeviceID() [ShortDeviceIDSizeV3]byte {
	return m.metadataApplet.getShortDeviceID()
}

// VendorCertificate returns the certificate the card holds for key agreement
// key keyIndex, so a test outside this package can check that a pairing
// carries the certificate of the key it used.
func (m *MockMuunCardV3) VendorCertificate(keyIndex int) []byte {
	return bytes.Clone(m.metadataApplet.getCertificate(keyIndex))
}

// SetDeviceStatus moves the card along its configuration lifecycle, so a test
// outside this package can put it where the ceremony has not finished.
func (m *MockMuunCardV3) SetDeviceStatus(status DeviceStatusV3) {
	m.metadataApplet.setDeviceStatus(status)
}

// UpgradeFirmware replaces MuunCardV3 alone with firmware major.minor, and
// leaves the card unpaired, which is the half of an upgrade a client has to
// survive: the pairing lives in the upgradeable applet, so a new one lands
// without it. The metadata applet stays as it was, and with it the
// generation, the keys, the certificates and the short device id: it is the
// same card, running newer firmware. The new version reaches that applet the
// way registerFirmwareVersion pushes it on the firmware's first SIO connect.
//
// A new MuunCardV3 has to speak the SIO interface of the metadata applet it
// finds, so an upgrade stays within the card's generation. A version older
// than the one the card runs, or one that introduced a later generation,
// panics: moving to another generation is ReinstallFirmware.
func (m *MockMuunCardV3) UpgradeFirmware(major uint16, minor uint16) {
	var version [VersionSizeV3]byte
	binary.BigEndian.PutUint16(version[:2], major)
	binary.BigEndian.PutUint16(version[2:], minor)

	current := m.firmware.version()
	preconditions.CheckStatef(
		bytes.Compare(version[:], current[:]) >= 0,
		"firmware %d.%d is older than the %d.%d the card runs",
		major, minor,
		binary.BigEndian.Uint16(current[:2]),
		binary.BigEndian.Uint16(current[2:]),
	)
	preconditions.CheckStatef(
		m.generation.runs(version),
		"firmware %d.%d does not run on a %s metadata applet: reinstall the card instead",
		major, minor, m.generation,
	)

	m.firmware = m.generation.newFirmware(m.muunPub, m.metadataApplet, version)
}

// ReinstallFirmware installs both applets of a generation, the only way a
// card moves between generations, and leaves it unpaired. Installing a
// metadata applet erases what the previous one held, so the card comes out
// with a new identity: it runs the generation's ceremony and reports the
// version that introduced the generation. A reinstall wipes the card, so any
// generation goes, the one the card ran included.
func (m *MockMuunCardV3) ReinstallFirmware(generation MockFirmwareGenerationV3) {
	metadataApplet, err := generation.newMetadataApplet()
	if err != nil {
		preconditions.Failf("ceremony of firmware %s: %v", generation, err)
	}

	m.generation = generation
	m.metadataApplet = metadataApplet
	m.firmware = generation.newFirmware(
		m.muunPub, metadataApplet, generation.introducedIn(),
	)
}

// FirmwareVersion mirrors MuunCardV3.writeFirmwareVersion:
// major(u16be) || minor(u16be).
func (m *MockMuunCardV3) FirmwareVersion() [VersionSizeV3]byte {
	return m.firmware.version()
}

// ProposedSecret returns the secret the card ratcheted to on its last
// challenge and offered to the server.
//
// The card holds two: it keeps answering under the confirmed one until a
// request arrives authenticated with the proposed one, which is the only
// proof the server received the response carrying it. So after a successful
// challenge this is what the server holds, and the confirmed secret is still
// one step behind.
func (m *MockMuunCardV3) ProposedSecret() []byte {
	return m.firmware.proposedSecret()
}

func (m *MockMuunCardV3) getAppletID() string {
	return MuuncardV3AppletID
}

func (m *MockMuunCardV3) processCommand(
	apdu []byte,
) (*app_provided_data.NfcBridgeResponse, error) {
	return m.firmware.processCommand(apdu)
}

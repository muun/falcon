package nfc

import (
	"github.com/muun/libwallet/app_provided_data"
)

// Domain separation tags, byte-identical to the firmware's and the vendor
// CLI's.
var (
	tagPairingSecret    = []byte("pairing-secret")
	tagPairingResponse  = []byte("pairing-response")
	tagChallengeReq     = []byte("challenge-request")
	tagChallengeResp    = []byte("challenge-response")
	tagChallengeRatchet = []byte("challenge-ratchet")
	tagCardApproval     = []byte("card-approval")
)

// MaxUsesPerKeyV3 is MAX_USES_PER_KEY: how many pairings one key agreement
// key serves before PAIR moves to the next, so pairing n uses key n / 16.
// Each pairing makes the card multiply that key by a point the caller
// chose, which is the sampling a differential side-channel attack collects,
// so the count bounds it. The spec bounds the HMACs under each pairing
// secret by the same count, which is how 3.1 counts them. It is the
// protocol spec's value.
const MaxUsesPerKeyV3 = 16

// mockFirmwareV3 is the MuunCardV3 applet a MockMuunCardV3 runs: the protocol,
// and the pairing state that an upgrade or a reinstall leaves behind. The
// metadata applet it reaches over SIO belongs to the card, and outlives it.
type mockFirmwareV3 interface {
	// processCommand answers an APDU the card OS routed to MuunCardV3.
	processCommand(apdu []byte) (*app_provided_data.NfcBridgeResponse, error)

	// version is major(u16be) || minor(u16be), what the firmware reports.
	version() [VersionSizeV3]byte

	// confirmedSecret is the secret the firmware authenticates challenges
	// under. Only tests read it, through MockMuunCardV3.ConfirmedSecret.
	confirmedSecret() []byte

	// proposedSecret is the protocol's next_secret: the secret the firmware
	// ratcheted to on its last challenge and offered to the server. Only tests
	// read it, through MockMuunCardV3.ProposedSecret.
	proposedSecret() []byte
}

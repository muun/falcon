package nfc

// mockMetadataAppletV3 is MetadataApplet, the persistent half of the V3
// firmware, as MockMuunCardV3 reaches it: what survives a MuunCardV3 upgrade
// lives there, and MuunCardV3 reaches it over SIO. The methods carry the SIO
// interface's names so the Go and the Java read side by side.
//
// Each firmware generation keeps its own applet: what it stores, how it lays
// the metadata out and what certificate it holds are the generation's, as is
// the firmware that runs on top of it.
type mockMetadataAppletV3 interface {
	getDeviceStatus() DeviceStatusV3
	setDeviceStatus(status DeviceStatusV3)

	// getKeyAgreementKeyBytes returns the private half of key agreement key
	// keyIndex, the way the SIO call takes it. Firmware 3.0 holds one key.
	getKeyAgreementKeyBytes(keyIndex int) []byte

	// getCommitmentKeyBytes returns the private half of the key the card
	// signs its approvals with.
	getCommitmentKeyBytes() []byte

	// getShortDeviceID returns what MuunCardV3 reports at SELECT.
	getShortDeviceID() [ShortDeviceIDSizeV3]byte

	// getMetadataForAuth returns the form of the metadata the pairing MAC
	// covers, and getMetadataForTransmission the form GET_METADATA answers
	// and the pair response embeds, both describing key agreement key
	// keyIndex: the one PAIR used, or for GET_METADATA the one the card's
	// last pairing used.
	getMetadataForAuth(keyIndex int) []byte
	getMetadataForTransmission(keyIndex int) []byte

	// getCertificate returns the certificate of key agreement key keyIndex.
	// It is the SIO interface's getCertificateLength and getCertificateChunk
	// in one call: the firmware reads a certificate in parts only because an
	// SIO call can write nothing but the APDU buffer. Firmware 3.0 holds one
	// certificate.
	getCertificate(keyIndex int) []byte

	// incrementChallengeCounter is the SIO call the card makes after
	// answering a challenge.
	//
	// NOTE: only firmware 3.0 makes this call: its metadata reports how many
	// challenges the card answered. 3.1's layout carries no such counter, and
	// its applet implements the call, doing nothing, only because every
	// generation's applet is reached through this one interface.
	incrementChallengeCounter()

	// getPairingIndex returns the spec's last_pairing_index: the index of the
	// last pairing the card handed out, -1 before the first. PAIR checks it
	// against the budget and gives the new pairing the next index.
	//
	// NOTE: only firmware 3.1 makes this call and incrementPairingIndex. 3.0's
	// PAIR_INDEX is a constant, so its PAIR gives every pairing index 0
	// without asking, and its applet implements both calls, answering -1 and
	// ignoring the increment, for the same reason as incrementChallengeCounter.
	getPairingIndex() int

	// incrementPairingIndex spends one pairing. The card makes the call
	// before it runs any key agreement, so the count bounds how many times
	// an attacker gets it to multiply its key agreement key by a point of
	// their choosing.
	incrementPairingIndex()

	// setFirmwareVersion is what MuunCardV3 pushes on its first SIO connect,
	// so the metadata reports it even after an upgrade replaces that applet.
	setFirmwareVersion(version [VersionSizeV3]byte)
}

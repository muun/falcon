package nfc

import (
	"crypto/hmac"
	"crypto/sha256"
	"encoding/binary"

	"github.com/muun/libwallet/app_provided_data"
	"github.com/muun/libwallet/base/domain/cryptography"
)

// MaxPairingIndexV3_1 is MAX_PAIRING_INDEX, the last index a card hands out
// in its life: the pairing usage budget. The first pairing gets 0, so a card
// answers MaxPairingIndexV3_1 + 1 pairings, MaxUsesPerKeyV3 on each of its
// key agreement keys.
const MaxPairingIndexV3_1 = MaxUsesPerKeyV3*KeyAgreementKeyCountV3_1 - 1

// mockFirmwareV3_1 is firmware 3.1 as the protocol spec lays it out,
// reimplemented in Go for testing without hardware. It holds the protocol and
// the pairing state MuunCardV3 owns, and reaches the metadata applet through
// the methods that mirror the SIO interface. It covers pairing and the
// challenge flow, reasons streamed in chunks included.
//
// It mirrors the internal CLI's mock card,
// cards/cards-cli/internal/muuncardv3/mockcard.go, which runs a single
// generation, so the two stay legible side by side. Until 3.1 ships, a
// protocol change reaches both.
//
// The pairing MAC and the metadata's authentication form are built here from
// the firmware's layout, independently of the Houston simulator that verifies them,
// so a pairing test fails when the two disagree.
type mockFirmwareV3_1 struct {
	metadataApplet mockMetadataAppletV3

	// muunPub is Muun's identity key, which the firmware carries as the
	// MUUN_PUB constant. It is a parameter here so a test can pair against
	// whichever key its server side holds.
	muunPub []byte

	// The version it reports. An upgrade installs another firmware, so it
	// does not change.
	firmwareVersion [VersionSizeV3]byte

	// pairingIndex names the live pairing: a copy of the index the metadata
	// applet handed out for it, kept with the rest of the pairing state so a
	// challenge for any other pairing is refused without reaching it.
	pairingIndex  uint16
	paired        bool
	confSecret    [32]byte
	secretNext    [32]byte
	lastCallCount uint32
	// What caps the traces a differential side-channel attack can collect of
	// a pairing secret: the HMACs computed under conf_secret and under
	// secret_next, each bounded by MaxUsesPerKeyV3.
	confirmedCounter uint16
	nextCounter      uint16

	// A reason too long for one command arrives in chunks, so the card has
	// to hold the request while it waits for the rest: what it will
	// authenticate against, and how much of the reason has landed.
	streamingActive       bool
	streamingChallengeC   []byte // C, the server's ephemeral public key
	streamingCallCounter  uint32
	streamingIndex        uint16
	streamingMac          []byte
	streamingReasonLength int // the total the first command declared
	accumulatedReason     []byte
	accumulatedLength     int
}

var _ mockFirmwareV3 = (*mockFirmwareV3_1)(nil)

// newMockFirmwareV3_1 installs firmware version on a card that holds
// metadataApplet. It starts unpaired, as a newly installed MuunCardV3 does, and
// pushes its version into the metadata applet the way the firmware does on its
// first SIO connect, in registerFirmwareVersion.
func newMockFirmwareV3_1(
	muunPub []byte,
	metadataApplet mockMetadataAppletV3,
	version [VersionSizeV3]byte,
) mockFirmwareV3 {
	firmware := &mockFirmwareV3_1{
		metadataApplet:    metadataApplet,
		muunPub:           muunPub,
		firmwareVersion:   version,
		accumulatedReason: make([]byte, MaxReasonSizeV3),
	}
	metadataApplet.setFirmwareVersion(version)
	return firmware
}

func (m *mockFirmwareV3_1) processCommand(
	apdu []byte,
) (*app_provided_data.NfcBridgeResponse, error) {
	if len(apdu) < 4 {
		return newErrorResponse(SWMuuncardV3WrongLength), nil
	}

	instruction := apdu[iso7816OffsetIns]

	// The firmware resets streaming state before it dispatches, so a fresh
	// pair or challenge abandons a stream in flight instead of being
	// refused.
	if m.streamingActive &&
		(instruction == INSMuuncardV3Pair || instruction == INSMuuncardV3SignChallenge) {
		m.resetStreaming()
	}

	switch instruction {
	case insSelect:
		return m.handleSelect(apdu), nil
	case insMuuncardV3GetVersion:
		return m.handleGetVersion(), nil
	case INSMuuncardV3GetMetadata:
		return m.handleGetMetadata(), nil
	case INSMuuncardV3Pair:
		return m.handlePair(apdu), nil
	case INSMuuncardV3SignChallenge:
		return m.handleSignChallenge(apdu), nil
	case insMuuncardV3ContinueChallenge:
		return m.handleContinueChallenge(apdu), nil
	default:
		return newErrorResponse(SWINSNotSupported), nil
	}
}

func (m *mockFirmwareV3_1) version() [VersionSizeV3]byte {
	return m.firmwareVersion
}

func (m *mockFirmwareV3_1) confirmedSecret() []byte {
	secret := m.confSecret
	return secret[:]
}

func (m *mockFirmwareV3_1) proposedSecret() []byte {
	secret := m.secretNext
	return secret[:]
}

// handleSelect mirrors MuunCardV3.sendSelectResponse: the SELECT response
// carries firmware_version || short_device_id when Le can hold all of it, and
// nothing otherwise, which includes the no-Le form clients from before the
// payload send. Le is the byte after the AID, where 0x00 means 256.
func (m *mockFirmwareV3_1) handleSelect(apdu []byte) *app_provided_data.NfcBridgeResponse {
	expectedLength := 0
	if leOffset := iso7816OffsetCData + int(apdu[iso7816OffsetLc]); leOffset < len(apdu) {
		expectedLength = int(apdu[leOffset])
		if expectedLength == 0 {
			expectedLength = 256
		}
	}

	if expectedLength < SelectResponseWithDeviceIDSizeV3 {
		return newOkResponse(nil)
	}

	version := m.firmwareVersion
	shortDeviceID := m.metadataApplet.getShortDeviceID()

	response := make([]byte, 0, SelectResponseWithDeviceIDSizeV3)
	response = append(response, version[:]...)
	response = append(response, shortDeviceID[:]...)
	return newOkResponse(response)
}

func (m *mockFirmwareV3_1) handleGetVersion() *app_provided_data.NfcBridgeResponse {
	version := m.firmwareVersion

	response := make([]byte, 12)
	copy(response[0:6], []byte{'M', 'u', 'u', 'n', 'V', '3'})
	response[6] = version[1] // the low byte of the major
	response[7] = version[3] // the low byte of the minor
	return newOkResponse(response)
}

func (m *mockFirmwareV3_1) handleGetMetadata() *app_provided_data.NfcBridgeResponse {
	// GET_METADATA takes no input and describes the key agreement key of
	// the card's last pairing, the way PAIR picks it, or key 0 before the
	// first pairing.
	keyIndex := 0
	if lastPairingIndex := m.metadataApplet.getPairingIndex(); lastPairingIndex >= 0 {
		keyIndex = lastPairingIndex / MaxUsesPerKeyV3
	}
	return newOkResponse(m.metadataApplet.getMetadataForTransmission(keyIndex))
}

func (m *mockFirmwareV3_1) handlePair(apdu []byte) *app_provided_data.NfcBridgeResponse {
	data, errResp := m.validateAPDUData(apdu)
	if errResp != nil {
		return errResp
	}

	// Length before status, the order MuunCardV3.pair uses.
	if len(data) != Secp256r1PointSize {
		return newErrorResponse(SWMuuncardV3WrongLength)
	}

	// Only a READY card pairs. One that handed out its last pairing stays
	// READY, and the pairing index check below refuses it.
	status := m.metadataApplet.getDeviceStatus()
	if status != DeviceStatusReadyV3 {
		return newErrorResponse(SWMuuncardV3NotReady)
	}

	serverC := data[0:Secp256r1PointSize]
	if err := cryptography.ValidateSecp256r1PublicKey(serverC); err != nil {
		return newErrorResponse(SWMuuncardV3InvalidPubKey)
	}

	// The SIO calls first, as in the firmware, where every SIO call has to
	// complete before any crypto because a call disturbs the crypto engine.
	// The pairing is spent ahead of the key agreement it bounds: a tear
	// before the commit costs the attacker the trace, one after it still
	// spends the pairing. A card that handed out its last one never pairs
	// again.
	lastPairingIndex := m.metadataApplet.getPairingIndex()
	if lastPairingIndex >= MaxPairingIndexV3_1 {
		return newErrorResponse(SWMuuncardV3TooManyPairings)
	}
	m.metadataApplet.incrementPairingIndex()
	pairingIndex := uint16(lastPairingIndex + 1)
	// Each key serves MaxUsesPerKeyV3 pairings, then the next takes over,
	// with its own certificate in the metadata.
	keyIndex := int(pairingIndex) / MaxUsesPerKeyV3
	keyAgreementPriv := m.metadataApplet.getKeyAgreementKeyBytes(keyIndex)
	metadataForAuth := m.metadataApplet.getMetadataForAuth(keyIndex)
	metadata := m.metadataApplet.getMetadataForTransmission(keyIndex)

	ephemeral, err := cryptography.GenerateSecp256r1PKeyPair()
	if err != nil {
		return newErrorResponse(swMuuncardV3CryptoError)
	}

	dh1, err := cryptography.ECDH(keyAgreementPriv, serverC)
	if err != nil {
		return newErrorResponse(swMuuncardV3CryptoError)
	}

	dh2, err := cryptography.ECDH(ephemeral.PrivateKey, m.muunPub)
	if err != nil {
		return newErrorResponse(swMuuncardV3CryptoError)
	}

	ikm := make([]byte, 0, 64)
	ikm = append(ikm, dh1...)
	ikm = append(ikm, dh2...)

	// Written after the crypto above, the way the firmware commits in one
	// transaction, so a pair that fails leaves the previous pairing intact.
	secret := ComputeHMACSHA256(tagPairingSecret, ikm)
	copy(m.confSecret[:], secret)
	copy(m.secretNext[:], secret)
	m.lastCallCount = 0
	// The pair MAC is the first HMAC under the new secret.
	m.confirmedCounter = 1
	m.nextCounter = 1
	m.pairingIndex = pairingIndex
	m.paired = true

	macInput := make([]byte, 0, len(tagPairingResponse)+
		Secp256r1PointSize+Secp256r1PointSize+PairIndexSize+len(metadataForAuth))
	macInput = append(macInput, tagPairingResponse...)
	macInput = append(macInput, serverC...)
	macInput = append(macInput, ephemeral.PublicKey...)
	macInput = binary.BigEndian.AppendUint16(macInput, pairingIndex)
	macInput = append(macInput, metadataForAuth...)

	mac := ComputeHMACSHA256(m.confSecret[:], macInput)

	// P(65) || index(2) || metadata || MAC(32)
	response := make([]byte, 0, Secp256r1PointSize+PairIndexSize+len(metadata)+MACSize)
	response = append(response, ephemeral.PublicKey...)
	response = binary.BigEndian.AppendUint16(response, pairingIndex)
	response = append(response, metadata...)
	response = append(response, mac...)

	return newOkResponse(response)
}

func (m *mockFirmwareV3_1) validateAPDUData(
	apdu []byte,
) ([]byte, *app_provided_data.NfcBridgeResponse) {
	if len(apdu) < 5 {
		return nil, newErrorResponse(SWMuuncardV3WrongLength)
	}
	headerSize := 5
	dataLength := int(apdu[iso7816OffsetLc])
	if apdu[iso7816OffsetLc] == NullByte && len(apdu) >= 7 {
		headerSize = 7
		dataLength = int(binary.BigEndian.Uint16(apdu[5:]))
	}
	expectedLen := headerSize + dataLength
	// Whatever trails the data is the Le field: absent, or one or two bytes.
	trailing := len(apdu) - expectedLen
	if trailing == 0 || trailing == 1 || trailing == 2 {
		return apdu[headerSize:expectedLen], nil
	}
	return nil, newErrorResponse(SWMuuncardV3WrongLength)
}

// handleSignChallenge runs the card side of a challenge: it authenticates the
// request under one of the two secrets it holds, answers with a MAC and a
// commitment signature, and ratchets to a fresh secret.
//
// A reason too long for one APDU only begins here: the request is held while
// the rest of it arrives through CONTINUE_CHALLENGE.
func (m *mockFirmwareV3_1) handleSignChallenge(
	apdu []byte,
) *app_provided_data.NfcBridgeResponse {
	data, errorResponse := m.validateAPDUData(apdu)
	if errorResponse != nil {
		return errorResponse
	}

	// The status, then the pairing, each checked once and first, the way
	// MuunCardV3.signChallenge does: a card that left READY answers no
	// challenge, even for a pairing it made before. The internal CLI's mock
	// checks the pairing inside each path instead, so a malformed challenge
	// on an unpaired card answers differently there.
	if m.metadataApplet.getDeviceStatus() != DeviceStatusReadyV3 {
		return newErrorResponse(SWMuuncardV3NotReady)
	}
	if !m.paired {
		return newErrorResponse(SWMuuncardV3SlotNotPaired)
	}
	if len(data) < SignChallengeHeaderSizeV3+MACSize {
		return newErrorResponse(SWMuuncardV3WrongLength)
	}

	challengeC := data[:Secp256r1PointSize]
	if err := cryptography.ValidateSecp256r1PublicKey(challengeC); err != nil {
		return newErrorResponse(SWMuuncardV3InvalidPubKey)
	}

	offset := Secp256r1PointSize
	callCounter := binary.BigEndian.Uint32(data[offset:])
	offset += CallCounterSizeV3
	receivedIndex := binary.BigEndian.Uint16(data[offset:])
	offset += PairIndexSize
	declaredLength := int(binary.BigEndian.Uint16(data[offset:]))
	offset += reasonLengthSizeV3

	// The firmware reads reason_len as a signed short and answers
	// WRONG_LENGTH when it is negative, so nothing past MaxReasonSizeV3 ever
	// opens a stream on a card. Read unsigned, a declared 32768 would open
	// one here, on an accumulator that is a byte shorter than that.
	if declaredLength > MaxReasonSizeV3 {
		return newErrorResponse(SWMuuncardV3WrongLength)
	}

	if declaredLength > MaxReasonChunkSizeV3 {
		return m.startStreaming(data, declaredLength)
	}
	if len(data) != SignChallengeHeaderSizeV3+declaredLength+MACSize {
		return newErrorResponse(SWMuuncardV3WrongLength)
	}

	reason := data[offset : offset+declaredLength]
	receivedMac := data[offset+declaredLength:]
	reasonHash := sha256.Sum256(reason)

	return m.verifyChallengeAndRespond(
		challengeC, callCounter, receivedIndex, reasonHash[:], receivedMac,
	)
}

// verifyChallengeAndRespond is the shared tail of the single-shot and the
// streaming paths, the way MuunCardV3.verifyChallengeAndRespond is. Chunking
// is a transport decision, so what the card verifies, answers and commits
// cannot depend on how the reason arrived.
func (m *mockFirmwareV3_1) verifyChallengeAndRespond(
	challengeC []byte,
	callCounter uint32,
	receivedIndex uint16,
	reasonHash []byte,
	receivedMac []byte,
) *app_provided_data.NfcBridgeResponse {
	// The card keeps one pairing, so an index other than the live one names
	// a pairing it does not have. Ahead of the counters: a challenge for a
	// pairing that was never made must not spend a use of the one that was.
	if receivedIndex != m.pairingIndex {
		return newErrorResponse(SWMuuncardV3SlotNotPaired)
	}

	// Ahead of the MAC, so a replayed request never reaches the HMAC.
	// Repeating one call counter would otherwise hand an attacker any number
	// of traces of the same computation over the same input, which is what a
	// differential side-channel attack needs.
	if callCounter <= m.lastCallCount {
		return newErrorResponse(swMuuncardV3InvalidCounter)
	}

	macInput := m.buildChallengeMacInput(
		challengeC, callCounter, receivedIndex, reasonHash,
	)
	return m.respondCountingUses(challengeC, callCounter, reasonHash, macInput, receivedMac)
}

// respondCountingUses verifies and answers a challenge the way the spec bounds
// them: every HMAC under a pairing secret spends a use of it, committed before
// the HMAC runs, and a secret with no use left refuses the challenge.
func (m *mockFirmwareV3_1) respondCountingUses(
	challengeC []byte,
	callCounter uint32,
	reasonHash []byte,
	macInput []byte,
	receivedMac []byte,
) *app_provided_data.NfcBridgeResponse {
	if !m.spendUse(proposedSecretSlot) {
		return newErrorResponse(SWMuuncardV3SecretSpent)
	}
	promoted := m.verifyChallengeMac(macInput, receivedMac, proposedSecretSlot)
	if !promoted {
		if !m.spendUse(confirmedSecretSlot) {
			return newErrorResponse(SWMuuncardV3SecretSpent)
		}
		if !m.verifyChallengeMac(macInput, receivedMac, confirmedSecretSlot) {
			return newErrorResponse(swMuuncardV3InvalidMac)
		}
	}

	if promoted {
		copy(m.confSecret[:], m.secretNext[:])
		// The promoted secret keeps the uses it had as secret_next.
		m.confirmedCounter = m.nextCounter
	}
	m.lastCallCount = callCounter

	// The ratchet is an HMAC under conf_secret.
	if !m.spendUse(confirmedSecretSlot) {
		return newErrorResponse(SWMuuncardV3SecretSpent)
	}

	answer, err := m.generateChallengeAnswer(challengeC, reasonHash, m.confSecret[:])
	if err != nil {
		return newErrorResponse(swMuuncardV3CryptoError)
	}
	copy(m.secretNext[:], answer.nextSecret)
	// The response MAC is the first HMAC under the new secret.
	m.nextCounter = 1

	return newOkResponse(answer.response)
}

// spendUse spends a use of the secret in slot ahead of an HMAC under it. It
// reports false, and spends nothing, when the secret has no use left.
func (m *mockFirmwareV3_1) spendUse(slot secretSlot) bool {
	counter := &m.confirmedCounter
	if slot == proposedSecretSlot {
		counter = &m.nextCounter
	}
	if *counter >= MaxUsesPerKeyV3 {
		return false
	}
	*counter++
	return true
}

// generateChallengeAnswer builds the card's answer and the secret it will
// ratchet to, without touching stored state. matchedSecret is the secret the
// request MAC verified under, the one the ratchet starts from.
func (m *mockFirmwareV3_1) generateChallengeAnswer(
	challengeC []byte,
	reasonHash []byte,
	matchedSecret []byte,
) (*challengeAnswer, error) {
	ephemeral, err := cryptography.GenerateSecp256r1PKeyPair()
	if err != nil {
		return nil, err
	}

	sharedSecret, err := cryptography.ECDH(ephemeral.PrivateKey, challengeC)
	if err != nil {
		return nil, err
	}

	ikm := append([]byte{}, tagChallengeRatchet...)
	ikm = append(ikm, sharedSecret...)
	nextSecret := ComputeHMACSHA256(matchedSecret, ikm)

	responseKey := nextSecret

	macInput := append([]byte{}, tagChallengeResp...)
	macInput = append(macInput, challengeC...)
	macInput = append(macInput, ephemeral.PublicKey...)
	responseMac := ComputeHMACSHA256(responseKey, macInput)

	toBeSigned := append([]byte{}, tagCardApproval...)
	toBeSigned = append(toBeSigned, challengeC...)
	toBeSigned = append(toBeSigned, reasonHash...)

	commitmentSig, err := signWithCommitmentKeyV3(
		m.metadataApplet.getCommitmentKeyBytes(), toBeSigned,
	)
	if err != nil {
		return nil, err
	}

	// P(65) || MAC(32) || sig_len(2) || commitment_sig
	response := append([]byte{}, ephemeral.PublicKey...)
	response = append(response, responseMac...)
	response = binary.BigEndian.AppendUint16(response, uint16(len(commitmentSig)))
	response = append(response, commitmentSig...)

	return &challengeAnswer{response: response, nextSecret: nextSecret}, nil
}

func (m *mockFirmwareV3_1) secretFor(slot secretSlot) []byte {
	if slot == proposedSecretSlot {
		return m.secretNext[:]
	}
	return m.confSecret[:]
}

func (m *mockFirmwareV3_1) verifyChallengeMac(
	macInput, receivedMac []byte, slot secretSlot,
) bool {
	return hmac.Equal(ComputeHMACSHA256(m.secretFor(slot), macInput), receivedMac)
}

// startStreaming takes the header and the first chunk of a reason too long
// for one APDU, and waits for the rest.
func (m *mockFirmwareV3_1) startStreaming(
	data []byte, declaredLength int,
) *app_provided_data.NfcBridgeResponse {
	macOffset := len(data) - MACSize
	firstChunkLength := macOffset - SignChallengeHeaderSizeV3

	// A first chunk carrying the whole reason is not a stream. An extended
	// APDU can hold more than the single path accepts, so without this the
	// card would wait for bytes that never come.
	if firstChunkLength < 0 || firstChunkLength >= declaredLength {
		return newErrorResponse(SWMuuncardV3WrongLength)
	}

	m.streamingChallengeC = append([]byte{}, data[:Secp256r1PointSize]...)
	m.streamingCallCounter = binary.BigEndian.Uint32(data[Secp256r1PointSize:])
	m.streamingIndex = binary.BigEndian.Uint16(
		data[Secp256r1PointSize+CallCounterSizeV3:],
	)
	m.streamingReasonLength = declaredLength
	m.streamingMac = append([]byte{}, data[macOffset:]...)

	if firstChunkLength > 0 {
		copy(m.accumulatedReason[:firstChunkLength], data[SignChallengeHeaderSizeV3:macOffset])
	}
	m.accumulatedLength = firstChunkLength

	m.streamingActive = true
	return &app_provided_data.NfcBridgeResponse{
		Response:   []byte{},
		StatusCode: swMuuncardV3MoreDataNeeded,
	}
}

func (m *mockFirmwareV3_1) handleContinueChallenge(
	apdu []byte,
) *app_provided_data.NfcBridgeResponse {
	data, errorResponse := m.validateAPDUData(apdu)
	if errorResponse != nil {
		return errorResponse
	}

	if !m.streamingActive {
		return newErrorResponse(swMuuncardV3StreamingNotStarted)
	}
	if len(data) < 1 {
		return newErrorResponse(SWMuuncardV3WrongLength)
	}
	if m.accumulatedLength+len(data) > m.streamingReasonLength {
		m.resetStreaming()
		return newErrorResponse(SWMuuncardV3WrongLength)
	}

	copy(m.accumulatedReason[m.accumulatedLength:], data)
	m.accumulatedLength += len(data)

	// The declared total says when the reason is complete, so a stream ends
	// where it said it would rather than where a flag claims.
	if m.accumulatedLength < m.streamingReasonLength {
		return &app_provided_data.NfcBridgeResponse{
			Response:   []byte{},
			StatusCode: swMuuncardV3MoreDataNeeded,
		}
	}

	response := m.completeStreaming()
	m.resetStreaming()
	return response
}

// completeStreaming hashes the reason its chunks assembled and answers
// through the shared tail.
func (m *mockFirmwareV3_1) completeStreaming() *app_provided_data.NfcBridgeResponse {
	reasonHash := sha256.Sum256(m.accumulatedReason[:m.accumulatedLength])

	return m.verifyChallengeAndRespond(
		m.streamingChallengeC,
		m.streamingCallCounter,
		m.streamingIndex,
		reasonHash[:],
		m.streamingMac,
	)
}

func (m *mockFirmwareV3_1) resetStreaming() {
	m.streamingActive = false
	m.streamingCallCounter = 0
	m.streamingIndex = 0
	m.streamingReasonLength = 0
	m.streamingChallengeC = nil
	m.streamingMac = nil
	m.accumulatedLength = 0
	for i := range m.accumulatedReason {
		m.accumulatedReason[i] = 0
	}
}

func (m *mockFirmwareV3_1) buildChallengeMacInput(
	challengeC []byte,
	callCounter uint32,
	index uint16,
	reasonHash []byte,
) []byte {
	input := make([]byte, 0,
		len(tagChallengeReq)+Secp256r1PointSize+CallCounterSizeV3+PairIndexSize+sha256.Size)
	input = append(input, tagChallengeReq...)
	input = append(input, challengeC...)
	input = binary.BigEndian.AppendUint32(input, callCounter)
	input = binary.BigEndian.AppendUint16(input, index)
	return append(input, reasonHash...)
}

package test

import (
	"crypto/sha256"
	"encoding/binary"
	"encoding/hex"
	"fmt"
	"slices"
	"testing"

	"github.com/fxamacker/cbor/v2"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"

	"github.com/muun/libwallet/base/data/houston"
	"github.com/muun/libwallet/base/data/houston/model"
	"github.com/muun/libwallet/base/data/houston/simulator"
	"github.com/muun/libwallet/platform/test/teststorage"
)

// The simulator checks a 3.1 vendor certificate, its inclusion proof among the
// rest, before it checks the pairing MAC. So a pairing that carries a junk MAC
// tells the two outcomes apart from outside: a certificate the simulator
// refuses fails the pairing with ErrInvalidSignature, and one it accepts gets
// as far as the MAC and fails there, with ErrInvalidMac.

// keyAgreementKeyCount is NUM_KEYS, the number of leaves of a 3.1 card's key
// agreement tree, which the simulator pins to the spec's minimum.
const keyAgreementKeyCount = 64

func TestSimulatedHoustonV3_1PairingAcceptsTheInclusionProofOfEveryLeaf(t *testing.T) {
	// The first and last leaves, and two in between with each parity, so the
	// walk puts the node on both sides at every level.
	keyAgreementPub := testKeyAgreementPub(t)
	for _, keyIndex := range []int{0, 1, 38, keyAgreementKeyCount - 1} {
		t.Run(fmt.Sprintf("leaf_%d", keyIndex), func(t *testing.T) {
			tree := newTestKeyAgreementTree(t, keyIndex, keyAgreementPub)
			inclusionProof := encodeInclusionProof(
				t, keyAgreementKeyCount, keyIndex, tree.inclusionPath(keyIndex),
			)
			certificate := vendorCertificateV3_1(t, tree.root(), inclusionProof)

			err := submitPairingV3_1(t, metadataV3_1(t, certificate, keyAgreementPub))

			requireHoustonErrorCode(t, err, houston.ErrInvalidMac)
		})
	}
}

func TestSimulatedHoustonV3_1PairingRefusesAKeyTheCertificateDoesNotCertify(t *testing.T) {
	const keyIndex = 5
	keyAgreementPub := testKeyAgreementPub(t)
	tree := newTestKeyAgreementTree(t, keyIndex, keyAgreementPub)
	path := tree.inclusionPath(keyIndex)

	flippedPath := make([][]byte, len(path))
	for i, hash := range path {
		flippedPath[i] = slices.Clone(hash)
	}
	flippedPath[2][0] ^= 0x01

	// The generator with its other parity: a point on the curve, but not the
	// key the tree holds.
	anotherKey := decodeHex(t, "02"+p256GeneratorX)
	offCurveKey := append([]byte{0x02}, slices.Repeat([]byte{0xFF}, 32)...)

	testCases := []struct {
		name            string
		inclusionProof  []byte
		keyAgreementPub []byte
		expectReason    string
	}{
		{
			name:            "proof is for a tree of 32 keys",
			inclusionProof:  encodeInclusionProof(t, 32, keyIndex, path[:5]),
			keyAgreementPub: keyAgreementPub,
			expectReason:    "inclusion proof is for a tree of 32 keys, a 3.1 card has 64",
		},
		{
			name:            "leaf index is outside the tree",
			inclusionProof:  encodeInclusionProof(t, keyAgreementKeyCount, 64, path),
			keyAgreementPub: keyAgreementPub,
			expectReason:    "inclusion proof is for leaf 64 of a tree of 64",
		},
		{
			name:            "path is one hash short",
			inclusionProof:  encodeInclusionProof(t, keyAgreementKeyCount, keyIndex, path[:5]),
			keyAgreementPub: keyAgreementPub,
			expectReason:    "inclusion path must have 6 hashes, got 5",
		},
		{
			name:            "a path hash is flipped",
			inclusionProof:  encodeInclusionProof(t, keyAgreementKeyCount, keyIndex, flippedPath),
			keyAgreementPub: keyAgreementPub,
			expectReason:    "inclusion proof does not lead from the key agreement key to the root",
		},
		{
			name:            "proof is of the leaf's sibling",
			inclusionProof:  encodeInclusionProof(t, keyAgreementKeyCount, keyIndex-1, path),
			keyAgreementPub: keyAgreementPub,
			expectReason:    "inclusion proof does not lead from the key agreement key to the root",
		},
		{
			// A card, or whoever relays its metadata, pairs a genuine
			// certificate with a key of its own: the MAC would verify under it.
			name:            "key is not the tree's",
			inclusionProof:  encodeInclusionProof(t, keyAgreementKeyCount, keyIndex, path),
			keyAgreementPub: anotherKey,
			expectReason:    "inclusion proof does not lead from the key agreement key to the root",
		},
		{
			// The spec checks the key agreement key as part of the certificate
			// it comes with (step 5).
			name:            "key is off the curve",
			inclusionProof:  encodeInclusionProof(t, keyAgreementKeyCount, keyIndex, path),
			keyAgreementPub: offCurveKey,
			expectReason:    "key agreement key:",
		},
	}

	for _, testCase := range testCases {
		t.Run(testCase.name, func(t *testing.T) {
			certificate := vendorCertificateV3_1(t, tree.root(), testCase.inclusionProof)

			err := submitPairingV3_1(t, metadataV3_1(t, certificate, testCase.keyAgreementPub))

			houstonError := requireHoustonErrorCode(t, err, houston.ErrInvalidSignature)
			assert.Contains(t, houstonError.DeveloperMessage, "3.1: invalid vendor certificate: ")
			assert.Contains(t, houstonError.DeveloperMessage, testCase.expectReason)
		})
	}
}

//==========================
// Private, helper functions
//==========================

// P-256's generator, which the tests use as the key agreement key and the
// commitment key.
const (
	p256GeneratorX = "6b17d1f2e12c4247f8bce6e563a440f277037d812deb33a0f4a13945d898c296"
	p256GeneratorY = "4fe342e2fe1a7f9b8ee7eb4a7c0f9e162bce33576b315ececbb6406837bf51f5"
)

// testKeyAgreementPub is P-256's generator, compressed: its y is odd.
func testKeyAgreementPub(t *testing.T) []byte {
	t.Helper()
	return decodeHex(t, "03"+p256GeneratorX)
}

// submitPairingV3_1 submits a pairing that carries the given metadata to a
// fresh simulator, with a well-formed card key and a junk MAC, and returns
// the simulator's refusal.
func submitPairingV3_1(t *testing.T, metadata []byte) error {
	t.Helper()

	simulatedHouston := simulator.NewSimulatedHoustonService(
		teststorage.NewTestKeyValueStorage(t), nil,
	)
	_, err := simulatedHouston.PairRequestChallenge()
	require.NoError(t, err)

	_, err = simulatedHouston.PairSubmitSignedChallenge(model.PairSubmitSignedChallengeJSON{
		CardPubKeyInHex: "04" + p256GeneratorX + p256GeneratorY,
		Index:           0,
		MetadataInHex:   hex.EncodeToString(metadata),
		MacInHex:        hex.EncodeToString(make([]byte, sha256.Size)),
	})
	return err
}

func requireHoustonErrorCode(
	t *testing.T,
	err error,
	errorCode int,
) *houston.HoustonResponseError {
	t.Helper()

	var houstonError *houston.HoustonResponseError
	require.ErrorAs(t, err, &houstonError)
	require.Equal(t, errorCode, houstonError.ErrorCode, houstonError.DeveloperMessage)
	return houstonError
}

// metadataV3_1 lays a 3.1 card's PAIR metadata out:
//
//	metadata_version(4) || firmware_version(4) || len(vendor_certificate)(2) ||
//	vendor_certificate || key_agreement_pub(33) || device_status(1)
//
// with metadata 1.0, firmware 3.1 and a READY card.
func metadataV3_1(t *testing.T, certificate []byte, keyAgreementPub []byte) []byte {
	t.Helper()

	certificateLength := binary.BigEndian.AppendUint16(nil, uint16(len(certificate)))
	return slices.Concat(
		[]byte{0x00, 0x01, 0x00, 0x00}, // metadata version 1.0
		[]byte{0x00, 0x03, 0x00, 0x01}, // firmware version 3.1
		certificateLength,
		certificate,
		keyAgreementPub,
		[]byte{0x04}, // READY
	)
}

// vendorCertificateV3_1 encodes the spec's certificate over a key agreement
// tree with the given root, carrying the given inclusion proof, with a
// placeholder signature: the simulator does not check it.
func vendorCertificateV3_1(t *testing.T, keyAgreementRoot, inclusionProof []byte) []byte {
	t.Helper()

	commitmentKey := map[int]any{
		1:  2, // kty: EC2
		-1: 1, // crv: P-256
		-2: decodeHex(t, p256GeneratorX),
		-3: true, // the generator's y is odd
	}
	claims := map[int]any{
		6:   uint64(1_700_000_000),                     // iat
		8:   map[int]any{1: commitmentKey},             // cnf
		256: append([]byte{0x01}, keyAgreementRoot...), // ueid
		258: 67_132,                                    // oemid: Muun's
		259: []byte{1, 2, 3, 4, 5, 6, 7, 8},            // hwmodel
	}

	return encodeDeterministic(t, []any{
		encodeDeterministic(t, map[int]int{1: -7, 395: 1}), // ES256 over an RFC 9162 tree
		cbor.RawMessage(encodeDeterministic(t, map[int]any{
			396: map[int]any{-1: [][]byte{inclusionProof}},
		})),
		encodeDeterministic(t, claims),
		make([]byte, 64),
	})
}

// encodeInclusionProof encodes an RFC 9162 inclusion proof as a certificate
// carries it: [tree_size, leaf_index, inclusion_path].
func encodeInclusionProof(
	t *testing.T,
	treeSize int,
	leafIndex int,
	inclusionPath [][]byte,
) []byte {
	t.Helper()
	return encodeDeterministic(t, []any{treeSize, leafIndex, inclusionPath})
}

// encodeDeterministic encodes per RFC 8949, section 4.2.1, as the spec
// requires of every item of the certificate.
func encodeDeterministic(t *testing.T, value any) []byte {
	t.Helper()

	encoder, err := cbor.CoreDetEncOptions().EncMode()
	require.NoError(t, err)
	encoded, err := encoder.Marshal(value)
	require.NoError(t, err)
	return encoded
}

func decodeHex(t *testing.T, s string) []byte {
	t.Helper()

	decoded, err := hex.DecodeString(s)
	require.NoError(t, err)
	return decoded
}

// testKeyAgreementTree is a tree of keyAgreementKeyCount leaves, built level by
// level rather than walked. Leaf keyIndex hashes the given key; the others hash
// their own index, since a test only ever walks the one key.
type testKeyAgreementTree struct {
	// levels[0] holds the leaf hashes, each next level the hashes of the pairs
	// below it, and the last one the root alone.
	levels [][][]byte
}

func newTestKeyAgreementTree(
	t *testing.T,
	keyIndex int,
	keyAgreementPub []byte,
) *testKeyAgreementTree {
	t.Helper()

	// RFC 9162: a leaf hashes 0x00 || data, an inner node 0x01 || left || right.
	leaves := make([][]byte, keyAgreementKeyCount)
	for i := range leaves {
		data := []byte{byte(i)}
		if i == keyIndex {
			data = keyAgreementPub
		}
		hash := sha256.Sum256(slices.Concat([]byte{0x00}, data))
		leaves[i] = hash[:]
	}

	levels := [][][]byte{leaves}
	for below := leaves; len(below) > 1; below = levels[len(levels)-1] {
		above := make([][]byte, len(below)/2)
		for i := range above {
			hash := sha256.Sum256(slices.Concat([]byte{0x01}, below[2*i], below[2*i+1]))
			above[i] = hash[:]
		}
		levels = append(levels, above)
	}

	return &testKeyAgreementTree{levels: levels}
}

func (tree *testKeyAgreementTree) root() []byte {
	return tree.levels[len(tree.levels)-1][0]
}

// inclusionPath returns the siblings of leaf leafIndex and of each of its
// ancestors below the root, from the leaf up.
func (tree *testKeyAgreementTree) inclusionPath(leafIndex int) [][]byte {
	path := make([][]byte, 0, len(tree.levels)-1)
	index := leafIndex
	for _, level := range tree.levels[:len(tree.levels)-1] {
		path = append(path, level[index^1])
		index /= 2
	}
	return path
}

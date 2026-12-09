package simulator

import (
	"bytes"
	"crypto/sha256"
	"slices"
	"testing"

	"github.com/stretchr/testify/require"
)

func TestCardGenerationV3_1_ParseMetadata(t *testing.T) {
	// A key other than the first, so the certificate's proof is one a card
	// sends only once it rotated.
	const keyIndex = 21
	tree := newTestKeyAgreementTreeV3_1(t, keyIndex, testKeyAgreementPubV3_1(t))
	certificate := tree.certificate(t, keyIndex)
	metadataBytes := generateMetadataV3_1(t, certificate, testKeyAgreementPubV3_1(t))

	metadata, err := cardGenerationV3_1{}.ParseMetadata(metadataBytes)
	require.NoError(t, err)

	// The authentication form carries the versions, the certificate's hash
	// and the status: what the card MACs.
	certificateHash := sha256.Sum256(certificate)
	expectedForAuth := append([]byte{}, testMetadataVersionV3_1[:]...)
	expectedForAuth = append(expectedForAuth, testFirmwareVersionV3_1[:]...)
	expectedForAuth = append(expectedForAuth, certificateHash[:]...)
	expectedForAuth = append(expectedForAuth, testDeviceStatusReadyV3_1)
	require.Equal(t, expectedForAuth, metadata.MetadataForAuth)

	// The key agreement key comes out of the metadata, decompressed, and
	// the commitment key out of the certificate.
	generator := decodeHex(t, "04"+p256GeneratorX+p256GeneratorY)
	require.Equal(t, generator, metadata.KeyAgreementPub)
	require.Equal(t, generator, metadata.CommitmentPub)

	// The short device id is the device model and the last 4 bytes of the
	// root.
	rootTail := tree.root()[len(tree.root())-4:]
	expectedShortDeviceID := append([]byte{}, testDeviceModelIDV3_1...)
	expectedShortDeviceID = append(expectedShortDeviceID, rootTail...)
	require.Equal(t, expectedShortDeviceID, metadata.ShortDeviceID)

	require.Equal(t, uint16(1), metadata.JSON.MetadataVersionMajor)
	require.Equal(t, uint16(3), metadata.JSON.FirmwareVersionMajor)
	require.Equal(t, uint16(1), metadata.JSON.FirmwareVersionMinor)
	require.Equal(t, uint16(0), metadata.JSON.ChallengeCounter)
	require.Equal(t, testDeviceStatusReadyV3_1, metadata.JSON.DeviceStatus)
}

func TestCardGenerationV3_1_RefusesTheOtherGenerationsLayout(t *testing.T) {
	// A 3.0 metadata carries the certificate first, so under this layout its
	// len(vendor_certificate) lands on certificate bytes. Houston relies on a wrong reading
	// failing here or at the MAC, never on it passing by accident.
	metadataBytes := generateMetadataV3_0(t, bytes.Repeat([]byte{0xAA}, 200))

	_, err := cardGenerationV3_1{}.ParseMetadata(metadataBytes)
	require.Error(t, err)
}

func TestCardGenerationsV3_NewestFirst(t *testing.T) {
	// A pairing is attributed to the first generation that reads it, so the
	// order is part of the table.
	names := make([]string, 0, len(cardGenerationsV3))
	for _, generation := range cardGenerationsV3 {
		names = append(names, generation.Name())
	}
	require.Equal(t, []string{"3.1", "3.0"}, names)
}

//==========================
// Private, helper functions
//==========================

// testKeyAgreementTreeV3_1 is a tree of keyAgreementKeyCountV3_1 leaves, built
// level by level rather than walked, so it does not share the verifier's
// arithmetic. Leaf keyIndex hashes the given key; the others hash their own
// index, since a test only ever walks the one key.
type testKeyAgreementTreeV3_1 struct {
	// levels[0] holds the leaf hashes, each next level the hashes of the pairs
	// below it, and the last one the root alone.
	levels [][][]byte
}

func newTestKeyAgreementTreeV3_1(
	t *testing.T,
	keyIndex int,
	keyAgreementPub []byte,
) *testKeyAgreementTreeV3_1 {
	t.Helper()

	// RFC 9162: a leaf hashes 0x00 || data, an inner node 0x01 || left || right.
	leaves := make([][]byte, keyAgreementKeyCountV3_1)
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

	return &testKeyAgreementTreeV3_1{levels: levels}
}

func (tree *testKeyAgreementTreeV3_1) root() []byte {
	return tree.levels[len(tree.levels)-1][0]
}

// inclusionPath returns the siblings of leaf leafIndex and of each of its
// ancestors below the root, from the leaf up.
func (tree *testKeyAgreementTreeV3_1) inclusionPath(leafIndex int) [][]byte {
	path := make([][]byte, 0, len(tree.levels)-1)
	index := leafIndex
	for _, level := range tree.levels[:len(tree.levels)-1] {
		path = append(path, level[index^1])
		index /= 2
	}
	return path
}

// inclusionProof encodes leaf leafIndex's proof as a certificate carries it:
// [tree_size, leaf_index, inclusion_path].
func (tree *testKeyAgreementTreeV3_1) inclusionProof(t *testing.T, leafIndex int) []byte {
	t.Helper()
	return encodeDeterministic(t, []any{
		len(tree.levels[0]), leafIndex, tree.inclusionPath(leafIndex),
	})
}

// certificate is the spec's certificate of leaf leafIndex: the tree's root in
// the ueid claim, and the leaf's inclusion proof.
func (tree *testKeyAgreementTreeV3_1) certificate(t *testing.T, leafIndex int) []byte {
	t.Helper()
	return specCertificateWithV3_1(t, specCertificateOptionsV3_1{
		ueid: append([]byte{ueidTypeV3_1}, tree.root()...),
		unprotectedHeader: map[int]any{
			coseHeaderVDP: map[int]any{
				coseVDPInclusionProofs: [][]byte{tree.inclusionProof(t, leafIndex)},
			},
		},
	})
}

package simulator

import (
	"bytes"
	"crypto/sha256"
	"slices"

	"github.com/go-errors/errors"
)

const (
	// keyAgreementKeyCountV3_1 is NUM_KEYS, the number of key agreement keys
	// a 3.1 card holds and so the number of leaves of the tree its certificate
	// attests the root of. The spec reads it from the model registry, which
	// the real Houston will hold, and asks for at least 64; the simulator pins
	// 64, the count the 3.1 mock card holds.
	keyAgreementKeyCountV3_1 = 64
	// keyAgreementTreeDepthV3_1 is log2(NUM_KEYS), the length of every
	// inclusion path in a tree of keyAgreementKeyCountV3_1 leaves.
	keyAgreementTreeDepthV3_1 = 6

	// RFC 9162 domain separation: a leaf hashes 0x00 || data, an inner node
	// 0x01 || left || right.
	merkleLeafPrefixV3_1 = 0x00
	merkleNodePrefixV3_1 = 0x01
)

// inclusionProofV3_1 is what a 3.1 certificate carries to prove that the card's
// key agreement key is a leaf of the tree whose root the vendor signed: an
// RFC 9162 inclusion proof, [tree_size, leaf_index, inclusion_path], in a byte
// string. It sits in the unprotected header, so the vendor's signature does not
// cover it.
type inclusionProofV3_1 struct {
	_             struct{} `cbor:",toarray"`
	TreeSize      uint64
	LeafIndex     uint64
	InclusionPath [][]byte
}

// verify checks that the proof is the spec's for a 3.1 card's tree and that
// it leads from keyAgreementPub, as the metadata carries it (a compressed
// SEC1 point), to keyAgreementRoot.
func (p *inclusionProofV3_1) verify(keyAgreementRoot, keyAgreementPub []byte) error {
	if p.TreeSize != keyAgreementKeyCountV3_1 {
		return errors.Errorf(
			"inclusion proof is for a tree of %d keys, a 3.1 card has %d",
			p.TreeSize, keyAgreementKeyCountV3_1,
		)
	}
	if p.LeafIndex >= p.TreeSize {
		return errors.Errorf(
			"inclusion proof is for leaf %d of a tree of %d", p.LeafIndex, p.TreeSize,
		)
	}
	if len(p.InclusionPath) != keyAgreementTreeDepthV3_1 {
		return errors.Errorf(
			"inclusion path must have %d hashes, got %d",
			keyAgreementTreeDepthV3_1, len(p.InclusionPath),
		)
	}

	// Each step hashes the node with its sibling, on the side the node's
	// index puts it: an even index is a left child.
	leaf := sha256.Sum256(slices.Concat([]byte{merkleLeafPrefixV3_1}, keyAgreementPub))
	node := leaf[:]
	index := p.LeafIndex
	for _, sibling := range p.InclusionPath {
		left, right := node, sibling
		if index%2 == 1 {
			left, right = sibling, node
		}
		parent := sha256.Sum256(slices.Concat([]byte{merkleNodePrefixV3_1}, left, right))
		node = parent[:]
		index /= 2
	}

	if !bytes.Equal(node, keyAgreementRoot) {
		return errors.New("inclusion proof does not lead from the key agreement key to the root")
	}
	return nil
}

// parseInclusionProofV3_1 decodes an inclusion proof and checks its shape: two
// unsigned integers and an array of 32-byte hashes, in deterministic encoding.
func parseInclusionProofV3_1(proof []byte) (*inclusionProofV3_1, error) {
	var decoded inclusionProofV3_1
	if err := deterministicCBOR.unmarshal(proof, &decoded); err != nil {
		return nil, errors.Errorf("inclusion proof: %w", err)
	}
	for i, hash := range decoded.InclusionPath {
		if len(hash) != sha256.Size {
			return nil, errors.Errorf(
				"inclusion path hash %d must be %d bytes, got %d", i, sha256.Size, len(hash),
			)
		}
	}
	return &decoded, nil
}

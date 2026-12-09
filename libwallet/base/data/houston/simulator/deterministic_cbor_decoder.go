package simulator

import (
	"bytes"

	"github.com/fxamacker/cbor/v2"
	"github.com/go-errors/errors"

	"github.com/muun/libwallet/platform/preconditions"
)

// deterministicCBOR decodes the items of a 3.1 vendor certificate, holding each
// to the encoding the protocol spec requires of it at every depth: the
// deterministic encoding of RFC 8949, section 4.2.1, of exactly the types the
// certificate's schema names, with no tag anywhere, since the schema has none.
var deterministicCBOR = newDeterministicCBORDecoder()

// deterministicCBORDecoder decodes an item into its Go value, then encodes the
// value again deterministically and requires the two encodings to be equal.
// That refuses an item not in its deterministic form (an integer or length
// longer than it needs, map keys out of order), and also one a typed decode
// would coerce into the value: a text string where an integer label goes, an
// array of integers where a byte string goes, or a label past int64 that wraps
// into a negative one. A field the decode leaves empty has to be omitempty, so
// that an absent field is told from a wrong one by the caller's own checks.
type deterministicCBORDecoder struct {
	decoder cbor.DecMode
	encoder cbor.EncMode
}

func newDeterministicCBORDecoder() deterministicCBORDecoder {
	decoder, err := cbor.DecOptions{
		DupMapKey:         cbor.DupMapKeyEnforcedAPF,
		IndefLength:       cbor.IndefLengthForbidden,
		TagsMd:            cbor.TagsForbidden,
		ExtraReturnErrors: cbor.ExtraDecErrorUnknownField,
	}.DecMode()
	preconditions.CheckStatef(err == nil, "build deterministic cbor decoder: %v", err)

	encoder, err := cbor.CoreDetEncOptions().EncMode()
	preconditions.CheckStatef(err == nil, "build deterministic cbor encoder: %v", err)

	return deterministicCBORDecoder{decoder: decoder, encoder: encoder}
}

// unmarshal decodes item into value, which must point to the item's Go type,
// and returns an error unless item is that value's deterministic encoding.
// A cbor.RawMessage field is encoded back as is, so the item it holds is
// checked where it is decoded, as is an item a byte string wraps.
func (d deterministicCBORDecoder) unmarshal(item []byte, value any) error {
	if err := d.decoder.Unmarshal(item, value); err != nil {
		return errors.Errorf("decode: %w", err)
	}
	reencoded, err := d.encoder.Marshal(value)
	if err != nil {
		return errors.Errorf("re-encode: %w", err)
	}
	if !bytes.Equal(reencoded, item) {
		return errors.New("not in deterministic encoding")
	}
	return nil
}

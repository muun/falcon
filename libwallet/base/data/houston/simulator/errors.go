package simulator

import "github.com/go-errors/errors"

// errInvalidVendorCertificate marks a card generation's refusal of the vendor
// certificate in a pairing's metadata, which Houston reports as
// SECURITY_CARD_INVALID_SIGNATURE rather than as metadata it cannot read.
var errInvalidVendorCertificate = errors.New("invalid vendor certificate")

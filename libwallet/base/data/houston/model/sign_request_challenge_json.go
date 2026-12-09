package model

import (
	"crypto/sha256"
	"encoding/json"

	"github.com/go-errors/errors"
)

// SignRequestChallengeJSON is the V3 sign challenge request. The client
// asks Houston to issue a challenge that the card will sign to approve
// a sensitive action. Action identifies what is being approved — it is
// a discriminated union (see ActionDescriptor) carrying a "type" tag
// alongside the variant-specific fields.
type SignRequestChallengeJSON struct {
	Action ActionDescriptor `json:"action"`
}

// Digest returns the SHA-256 of the request's JSON encoding, which identifies its action.
func (r SignRequestChallengeJSON) Digest() ([]byte, error) {
	encodedRequest, err := json.Marshal(r)
	if err != nil {
		return nil, errors.Errorf("encoding sign request: %w", err)
	}
	digest := sha256.Sum256(encodedRequest)
	return digest[:], nil
}

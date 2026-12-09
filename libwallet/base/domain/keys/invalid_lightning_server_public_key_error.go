package keys

import "github.com/go-errors/errors"

// InvalidLightningServerPublicKeyError reports a key that cannot be stored.
type InvalidLightningServerPublicKeyError struct {
	error
}

func newInvalidLightningServerPublicKeyError(cause error) *InvalidLightningServerPublicKeyError {
	return &InvalidLightningServerPublicKeyError{
		errors.Errorf("invalid Lightning server public key: %w", cause),
	}
}

func (e *InvalidLightningServerPublicKeyError) Unwrap() error {
	return e.error
}

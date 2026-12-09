package musig2v040

import (
	"fmt"
	"io"
	"log/slog"

	"github.com/muun/libwallet/platform/secret"
)

// Format prints secret.Placeholder for every verb.
func (c Context) Format(f fmt.State, _ rune) {
	_, _ = io.WriteString(f, secret.Placeholder)
}

// LogValue returns secret.Placeholder.
func (c Context) LogValue() slog.Value {
	return slog.StringValue(secret.Placeholder)
}

// Format prints secret.Placeholder for every verb.
func (o sessionOptions) Format(f fmt.State, _ rune) {
	_, _ = io.WriteString(f, secret.Placeholder)
}

// LogValue returns secret.Placeholder.
func (o sessionOptions) LogValue() slog.Value {
	return slog.StringValue(secret.Placeholder)
}

// Format prints secret.Placeholder for every verb.
func (s Session) Format(f fmt.State, _ rune) {
	_, _ = io.WriteString(f, secret.Placeholder)
}

// LogValue returns secret.Placeholder.
func (s Session) LogValue() slog.Value {
	return slog.StringValue(secret.Placeholder)
}

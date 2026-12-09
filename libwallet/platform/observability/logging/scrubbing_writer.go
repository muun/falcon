package logging

import (
	"io"

	"github.com/muun/libwallet/platform/secret"
)

// ScrubbingWriter passes what slog handlers write through secret.Scrub before writing it to an
// underlying writer. Handlers write one record per call, so a secret never spans two writes.
type ScrubbingWriter struct {
	writer io.Writer
}

// NewScrubbingWriter returns a ScrubbingWriter that writes to writer.
func NewScrubbingWriter(writer io.Writer) *ScrubbingWriter {
	return &ScrubbingWriter{writer: writer}
}

// Write scrubs p and writes it. It reports all of p as written when the underlying write
// succeeds, since scrubbing changes its length.
func (w *ScrubbingWriter) Write(p []byte) (int, error) {
	text := string(p)
	if scrubbed := secret.Scrub(text); scrubbed != text {
		if _, err := io.WriteString(w.writer, scrubbed); err != nil {
			return 0, err
		}
		return len(p), nil
	}
	return w.writer.Write(p)
}

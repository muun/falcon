package test

import (
	"bytes"
	"log/slog"
	"strings"
	"testing"

	"github.com/go-errors/errors"
	"github.com/stretchr/testify/require"

	"github.com/muun/libwallet/platform/observability/logging"
	"github.com/muun/libwallet/platform/secret"
)

// extendedPrivateKey has the shape of a base58 xprv.
var extendedPrivateKey = "xprv" + strings.Repeat("9s21ZrQH143K", 9)

func TestScrubbingWriter(t *testing.T) {
	var output bytes.Buffer
	logger := slog.New(slog.NewJSONHandler(logging.NewScrubbingWriter(&output), nil))

	logger.Error("Signing failed",
		"error", errors.Errorf("can't derive %s", extendedPrivateKey),
		"request", struct{ Key string }{extendedPrivateKey},
	)

	require.NotContains(t, output.String(), extendedPrivateKey)
	require.Equal(t, 2, strings.Count(output.String(), secret.ScrubbedPlaceholder))
}

func TestScrubbingWriterReportsTheInputAsWritten(t *testing.T) {
	var output bytes.Buffer
	writer := logging.NewScrubbingWriter(&output)
	line := []byte("key=" + extendedPrivateKey + "\n")

	n, err := writer.Write(line)

	require.NoError(t, err)
	require.Equal(t, len(line), n)
	require.Equal(t, "key="+secret.ScrubbedPlaceholder+"\n", output.String())
}

func TestScrubbingWriterPassesCleanTextThrough(t *testing.T) {
	var output bytes.Buffer
	writer := logging.NewScrubbingWriter(&output)
	line := []byte("level=INFO msg=\"Synced\" height=840000\n")

	n, err := writer.Write(line)

	require.NoError(t, err)
	require.Equal(t, len(line), n)
	require.Equal(t, string(line), output.String())
}

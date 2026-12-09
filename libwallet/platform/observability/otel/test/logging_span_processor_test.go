package test

import (
	"bytes"
	"context"
	"log/slog"
	"strings"
	"testing"

	"github.com/go-errors/errors"
	"github.com/stretchr/testify/require"
	"go.opentelemetry.io/otel/codes"
	"go.opentelemetry.io/otel/trace"

	"github.com/muun/libwallet/platform/observability/logging"
	"github.com/muun/libwallet/platform/observability/otel"
	"github.com/muun/libwallet/platform/observability/tracing"
)

func TestLoggedSpansReportAFailureOnceForItsRequest(t *testing.T) {
	// The apps send every error line to their crash reporter as an error of its own. A step that
	// fails the request it runs in is reported by the request's span alone, so the failure is
	// reported once however many steps deep it started.
	ctx, logs := startLoggingSpans(t)
	ctx, request := tracing.StartWithoutSampling(ctx, "request", true)
	stepErr := tracing.WithSpan(ctx, "outer step", func(ctx context.Context) error {
		return tracing.WithSpan(ctx, "inner step", func(context.Context) error {
			return errors.New("step failed")
		})
	})
	_ = tracing.WithSpan(ctx, "working step", func(context.Context) error {
		return nil
	})
	request.RecordErrorInline(stepErr)
	request.Finish()

	lines := strings.Split(strings.TrimSpace(logs.String()), "\n")
	require.Len(t, lines, 4)
	require.Contains(t, lines[0], `level=WARN msg="inner step"`)
	require.Contains(t, lines[1], `level=WARN msg="outer step"`)
	require.Contains(t, lines[2], `level=INFO msg="working step"`)
	require.Contains(t, lines[3], `level=ERROR msg=request`)
}

func TestLoggedSpansReportNoErrorForAFailedStepOfARequestThatSucceeds(t *testing.T) {
	// A request that recovers from a failed step did not fail, so no span logs an error for it.
	// A step whose failure needs a report anyway has to log the error itself.
	ctx, logs := startLoggingSpans(t)
	ctx, request := tracing.StartWithoutSampling(ctx, "request", true)
	_ = tracing.WithSpan(ctx, "step", func(context.Context) error {
		return errors.New("step failed")
	})
	request.Finish()

	lines := strings.Split(strings.TrimSpace(logs.String()), "\n")
	require.Len(t, lines, 2)
	require.Contains(t, lines[0], `level=WARN msg=step`)
	require.Contains(t, lines[1], `level=INFO msg=request`)
}

func TestLoggedSpansReportTheFailureOfASpanWhoseParentIsRemote(t *testing.T) {
	// A span whose parent ran in another process is the first span of its request in this one,
	// so it is the span that reports the failure here.
	ctx, logs := startLoggingSpans(t)
	parent := trace.NewSpanContext(trace.SpanContextConfig{
		TraceID:    trace.TraceID{1},
		SpanID:     trace.SpanID{1},
		TraceFlags: trace.FlagsSampled,
		Remote:     true,
	})
	ctx = trace.ContextWithRemoteSpanContext(ctx, parent)

	tracer := tracing.GetOpenTelemetrySetup(ctx).TracerProvider.Tracer("test")
	_, span := tracer.Start(ctx, "request")
	span.SetStatus(codes.Error, "request failed")
	span.End()

	lines := strings.Split(strings.TrimSpace(logs.String()), "\n")
	require.Len(t, lines, 1)
	require.Contains(t, lines[0], `level=ERROR msg=request`)
}

// startLoggingSpans returns a context whose spans are logged when they end, and where those
// lines go.
func startLoggingSpans(t *testing.T) (context.Context, *bytes.Buffer) {
	t.Helper()

	logs := &bytes.Buffer{}
	ctx := logging.WithLogger(t.Context(), slog.New(slog.NewTextHandler(logs, nil)))

	setup, err := otel.NewSetup(ctx, otel.NewConfig().WithLogSpans(true))
	require.NoError(t, err)
	t.Cleanup(func() {
		_ = setup.Shutdown(context.Background())
	})
	// Setting up logs a line of its own.
	logs.Reset()

	return tracing.WithOpenTelemetrySetup(ctx, setup), logs
}

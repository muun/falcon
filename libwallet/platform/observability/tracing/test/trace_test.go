package test

import (
	"strings"
	"testing"

	"github.com/stretchr/testify/require"
	"go.opentelemetry.io/otel/attribute"
	sdktrace "go.opentelemetry.io/otel/sdk/trace"
	"go.opentelemetry.io/otel/sdk/trace/tracetest"
	semconv "go.opentelemetry.io/otel/semconv/v1.26.0"

	"github.com/muun/libwallet/platform/observability/tracing"
)

// derivationError is an error type of the test package, so the exception events can tell it
// apart from go-errors' type.
type derivationError struct{ key string }

func (e derivationError) Error() string { return "can't derive " + e.key }

func TestRecordErrorInlineScrubsTheMessageAndKeepsTheType(t *testing.T) {
	recorder := tracetest.NewSpanRecorder()
	tracer := sdktrace.NewTracerProvider(sdktrace.WithSpanProcessor(recorder)).Tracer("test")
	extendedPrivateKey := "xprv" + strings.Repeat("9s21ZrQH143K", 9)

	cleanCtx, cleanSpan := tracer.Start(t.Context(), "clean")
	tracing.Current(cleanCtx).RecordErrorInline(derivationError{key: "m/1"})
	cleanSpan.End()

	secretCtx, secretSpan := tracer.Start(t.Context(), "secret")
	secretErr := derivationError{key: extendedPrivateKey}
	tracing.Current(secretCtx).RecordErrorInline(secretErr, "path", "m/1")
	secretSpan.End()

	ended := recorder.Ended()
	cleanEvent := attributeValues(ended[0].Events()[0].Attributes)
	secretEvent := attributeValues(ended[1].Events()[0].Attributes)
	secretSpanAttributes := attributeValues(ended[1].Attributes())

	require.Equal(t, semconv.ExceptionEventName, ended[1].Events()[0].Name)
	require.Equal(t, cleanEvent[semconv.ExceptionTypeKey], secretEvent[semconv.ExceptionTypeKey])
	require.Equal(t, "can't derive <scrubbed secret>", secretEvent[semconv.ExceptionMessageKey])
	require.Equal(t, "m/1", secretEvent["path"])
	require.Equal(t, "can't derive <scrubbed secret>", ended[1].Status().Description)
	require.Equal(t,
		"can't derive <scrubbed secret>",
		secretSpanAttributes[semconv.ExceptionMessageKey],
	)
}

// attributeValues maps each attribute's key to its value as text.
func attributeValues(attrs []attribute.KeyValue) map[attribute.Key]string {
	values := make(map[attribute.Key]string, len(attrs))
	for _, attr := range attrs {
		values[attr.Key] = attr.Value.Emit()
	}
	return values
}

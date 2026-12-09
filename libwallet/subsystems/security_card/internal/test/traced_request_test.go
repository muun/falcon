package test

import (
	"context"
	"strings"
	"testing"

	"go.opentelemetry.io/otel/attribute"
	sdktrace "go.opentelemetry.io/otel/sdk/trace"
	"go.opentelemetry.io/otel/sdk/trace/tracetest"
	"go.opentelemetry.io/otel/trace"

	"github.com/muun/libwallet/platform/observability/otel"
	"github.com/muun/libwallet/platform/observability/tracing"
)

// tracedRequest is a request's span, as the tracing interceptor opens one for each request, and
// the spans that ended under it.
type tracedRequest struct {
	ctx      context.Context
	span     tracing.Trace
	exporter *tracetest.InMemoryExporter
}

// newTracedRequest opens the span of a request for a flow to run under.
func newTracedRequest(t *testing.T) *tracedRequest {
	t.Helper()

	exporter := tracetest.NewInMemoryExporter()
	tracerProvider := sdktrace.NewTracerProvider(
		sdktrace.WithSampler(otel.MuunSampler{}),
		sdktrace.WithSyncer(exporter),
	)
	t.Cleanup(func() {
		_ = tracerProvider.Shutdown(context.Background())
	})

	ctx := tracing.WithOpenTelemetrySetup(
		t.Context(),
		&otel.Setup{ServiceName: "libwallet", TracerProvider: tracerProvider},
	)
	ctx, span := tracing.StartWithoutSampling(ctx, "request", true)

	return &tracedRequest{ctx: ctx, span: span, exporter: exporter}
}

// finish ends the request's span, so the request's spans are all there to read.
func (r *tracedRequest) finish() {
	r.span.Finish()
}

// spanTree lists the names of the request's spans from the request's down, each indented under
// its parent. Steps that share a parent run one after the other, so the order they ended in is
// the order they ran in.
func (r *tracedRequest) spanTree() []string {
	children := make(map[trace.SpanID][]tracetest.SpanStub)
	for _, span := range r.exporter.GetSpans() {
		children[span.Parent.SpanID()] = append(children[span.Parent.SpanID()], span)
	}

	var tree []string
	var appendBelow func(parent trace.SpanID, depth int)
	appendBelow = func(parent trace.SpanID, depth int) {
		for _, span := range children[parent] {
			tree = append(tree, strings.Repeat("  ", depth)+span.Name)
			appendBelow(span.SpanContext.SpanID(), depth+1)
		}
	}
	appendBelow(trace.SpanID{}, 0)

	return tree
}

// spansNamed returns the request's spans called name, in the order they ended.
func (r *tracedRequest) spansNamed(name string) []tracetest.SpanStub {
	var named []tracetest.SpanStub
	for _, span := range r.exporter.GetSpans() {
		if span.Name == name {
			named = append(named, span)
		}
	}
	return named
}

// spanAttributes returns span's attributes by key.
func spanAttributes(span tracetest.SpanStub) map[attribute.Key]attribute.Value {
	attributes := make(map[attribute.Key]attribute.Value)
	for _, keyValue := range span.Attributes {
		attributes[keyValue.Key] = keyValue.Value
	}
	return attributes
}

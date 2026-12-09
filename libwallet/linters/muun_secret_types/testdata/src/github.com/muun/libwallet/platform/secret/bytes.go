package secret

import (
	"fmt"
	"io"
	"log/slog"
)

type byteString interface {
	[]byte | [32]byte
}

type Bytes[T byteString] struct{ value **T }

func (b Bytes[T]) Reveal() T { return **b.value }

func (b Bytes[T]) Len() int { return len(b.Reveal()) }

func (Bytes[T]) Format(f fmt.State, _ rune) { _, _ = io.WriteString(f, "<secret>") }

func (Bytes[T]) LogValue() slog.Value { return slog.StringValue("<secret>") }

package libwallet

import (
	"fmt"
	"io"
	"log/slog"
)

type HDPrivateKey struct{ key []byte }

func (p *HDPrivateKey) Base58() string { return string(p.key) }

func (p HDPrivateKey) Format(f fmt.State, _ rune) { _, _ = io.WriteString(f, "<secret>") }

func (p HDPrivateKey) LogValue() slog.Value { return slog.StringValue("<secret>") }

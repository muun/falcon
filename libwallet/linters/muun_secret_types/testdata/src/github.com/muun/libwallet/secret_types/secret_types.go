package secret_types

import (
	"crypto/ecdh"
	"fmt"
	"io"
	"log/slog"

	"github.com/btcsuite/btcd/btcec/v2"
	"github.com/btcsuite/btcd/btcec/v2/schnorr/musig2"
	"github.com/btcsuite/btcd/btcutil/hdkeychain"
	"github.com/go-errors/errors"

	libwallet "github.com/muun/libwallet/legacy"
	"github.com/muun/libwallet/platform/secret"
)

type guarded struct{ key *btcec.PrivateKey }

func (guarded) Format(f fmt.State, _ rune) { _, _ = io.WriteString(f, "<secret>") }

func (guarded) LogValue() slog.Value { return slog.StringValue("<secret>") }

type guardedRaw struct{ raw []byte }

func (guardedRaw) Format(f fmt.State, _ rune) { _, _ = io.WriteString(f, "<secret>") }

func (guardedRaw) LogValue() slog.Value { return slog.StringValue("<secret>") }

type holdsKey struct {
	key *btcec.PrivateKey // want `holdsKey holds a btcec\.PrivateKey in field key: implement Format and LogValue on holdsKey`
}

type holdsNonces struct {
	Nonces map[string]musig2.Nonces // want `holdsNonces holds a musig2\.Nonces in field Nonces`
}

type holdsExtendedKeys struct {
	Keys []*hdkeychain.ExtendedKey // want `holdsExtendedKeys holds a hdkeychain\.ExtendedKey in field Keys`
}

type holdsSigningContext struct {
	ctx     *musig2.Context // want `holdsSigningContext holds a musig2\.Context in field ctx`
	session *musig2.Session // want `holdsSigningContext holds a musig2\.Session in field session`
}

type holdsGuardedByValue struct {
	inner guarded // want `holdsGuardedByValue holds a secret_types\.guarded by value in unexported field inner, where fmt prints it raw`
}

type holdsGuardedSlice struct {
	inner []guarded // want `holdsGuardedSlice holds a secret_types\.guarded by value in unexported field inner`
}

type guardedList []guarded

type guardedMap map[string]guarded

type guardedArray [2]guarded

type holdsGuardedContainers struct {
	list  guardedList  // want `holdsGuardedContainers holds a secret_types\.guarded by value in unexported field list`
	byKey guardedMap   // want `holdsGuardedContainers holds a secret_types\.guarded by value in unexported field byKey`
	pair  guardedArray // want `holdsGuardedContainers holds a secret_types\.guarded by value in unexported field pair`
}

type wrongLogValue struct {
	key *btcec.PrivateKey // want `wrongLogValue holds a btcec\.PrivateKey in field key`
}

func (wrongLogValue) Format(f fmt.State, _ rune) { _, _ = io.WriteString(f, "<secret>") }

func (wrongLogValue) LogValue() string { return "<secret>" }

type holdsGuardedByPointer struct {
	inner *guarded
}

type exportsGuarded struct {
	Inner guarded
}

type holdsSecretBytes struct {
	preimage   secret.Bytes[[]byte]
	sessionIDs []secret.Bytes[[32]byte]
}

type holdsHolder struct {
	holder *holdsKey
}

func logged(
	key *btcec.PrivateKey,
	ecdhKey *ecdh.PrivateKey,
	nonces musig2.Nonces,
	signingContext *musig2.Context,
	session *musig2.Session,
	hd *libwallet.HDPrivateKey,
	extendedKey *hdkeychain.ExtendedKey,
	preimage secret.Bytes[[]byte],
	sessionID secret.Bytes[[32]byte],
	logger *slog.Logger,
) {
	_ = fmt.Sprintf("%v", key)                                 // want `btcec\.PrivateKey passed to fmt\.Sprintf: it prints the secret`
	slog.Info("signing", "key", ecdhKey)                       // want `ecdh\.PrivateKey passed to slog\.Info`
	logger.Debug("signing", "nonces", nonces)                  // want `musig2\.Nonces passed to slog\.Debug`
	logger.Debug("signing", "context", signingContext)         // want `musig2\.Context passed to slog\.Debug`
	_ = errors.Errorf("bad session %v", session)               // want `musig2\.Session passed to errors\.Errorf`
	_ = errors.Errorf("bad keys %v", []*btcec.PrivateKey{key}) // want `btcec\.PrivateKey passed to errors\.Errorf`
	_ = slog.Any("holder", holdsHolder{})                      // want `btcec\.PrivateKey passed to slog\.Any`
	slog.Info("signing", "key", hd.Base58())                   // want `HDPrivateKey\.Base58\(\) passed to slog\.Info: it returns the secret`
	fmt.Println("xprv: " + hd.Base58())                        // want `HDPrivateKey\.Base58\(\) passed to fmt\.Println`
	fmt.Println([]byte(hd.Base58()))                           // want `HDPrivateKey\.Base58\(\) passed to fmt\.Println`
	slog.Info("paying", "preimage", preimage.Reveal())         // want `Bytes\.Reveal\(\) passed to slog\.Info: it returns the secret`
	fmt.Println(string(preimage.Reveal()))                     // want `Bytes\.Reveal\(\) passed to fmt\.Println`
	slog.Info("signing", "session", sessionID.Reveal())        // want `Bytes\.Reveal\(\) passed to slog\.Info`
	slog.Info("deriving", "key", extendedKey.String())         // want `ExtendedKey\.String\(\) passed to slog\.Info: it returns the secret`
	_ = errors.Errorf("bad key %x", key.Serialize())           // want `PrivateKey\.Serialize\(\) passed to errors\.Errorf`
	fmt.Println(ecdhKey.Bytes())                               // want `PrivateKey\.Bytes\(\) passed to fmt\.Println`
	fmt.Println(preimage.Reveal()[:])                          // want `Bytes\.Reveal\(\) passed to fmt\.Println`
	fmt.Println([]any{preimage.Reveal()})                      // want `Bytes\.Reveal\(\) passed to fmt\.Println`
	fmt.Println(map[string]any{"key": hd.Base58()})            // want `HDPrivateKey\.Base58\(\) passed to fmt\.Println`
	fmt.Println((*btcec.PrivateKey).Serialize(key))            // want `PrivateKey\.Serialize\(\) passed to fmt\.Println`

	fmt.Println(struct{ value guardedRaw }{guardedRaw{raw: preimage.Reveal()}}) // want `secret_types\.guardedRaw by value in an unexported field passed to fmt\.Println: fmt prints it raw`
	slog.Info("signing", "holder", &struct{ inner guarded }{guarded{key: key}}) // want `secret_types\.guarded by value in an unexported field passed to slog\.Info`

	panic(key) // want `btcec\.PrivateKey passed to panic`
}

func safe(key *btcec.PrivateKey, hd *libwallet.HDPrivateKey, preimage secret.Bytes[[]byte], input string) {
	slog.Info("paying", "preimage", preimage, "length", preimage.Len())
	fmt.Println(guardedRaw{raw: preimage.Reveal()})
	slog.Info("paying", "invoices", []guardedRaw{{raw: preimage.Reveal()}})
	fmt.Println([]*guardedRaw{{raw: preimage.Reveal()}})
	fmt.Println(struct{ Value guardedRaw }{guardedRaw{raw: preimage.Reveal()}})
	fmt.Println(struct{ value *guardedRaw }{&guardedRaw{raw: preimage.Reveal()}})
	fmt.Println(guarded{key: key})
	slog.Info("key", "key", hd)
	slog.Info("signing", "fingerprint", fingerprint(hd.Base58()))
	var n int
	_, _ = fmt.Sscan(input, &n)
}

func fingerprint(string) string { return "" }

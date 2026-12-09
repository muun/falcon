package muun_secret_types

import (
	"go/ast"
	"go/token"
	"go/types"
	"strings"

	"github.com/golangci/plugin-module-register/register"
	"golang.org/x/tools/go/analysis"
	"golang.org/x/tools/go/analysis/passes/inspect"
	"golang.org/x/tools/go/ast/inspector"

	"github.com/muun/libwallet/linters"
)

func init() {
	register.Plugin("muun_secret_types", newPlugin)
}

func newPlugin(any) (register.LinterPlugin, error) {
	return &plugin{}, nil
}

type plugin struct{}

func (p *plugin) BuildAnalyzers() ([]*analysis.Analyzer, error) {
	return []*analysis.Analyzer{Analyzer}, nil
}

func (p *plugin) GetLoadMode() string {
	return register.LoadModeTypesInfo
}

var Analyzer = &analysis.Analyzer{
	Name: "muun_secret_types",
	Doc: "Checks that secret types and revealed keys are never passed to logs, errors, spans or " +
		"panics, and that structs holding them implement Format and LogValue.",
	Requires: []*analysis.Analyzer{inspect.Analyzer},
	Run:      run,
}

const module = "github.com/muun/libwallet"

// namedTraversal says whether walk looks into this module's unguarded named types, other than
// named slices, arrays and maps, which it always follows.
type namedTraversal int

const (
	stopAtNamed namedTraversal = iota
	followNamed
)

// pointerTraversal says whether walk follows pointers.
type pointerTraversal int

const (
	stopAtPointers pointerTraversal = iota
	followPointers
)

// externalSecretTypes maps the secret types from other modules, which can't implement Format or
// LogValue, to the name diagnostics use. btcec.PrivateKey is an alias of the secp256k1 one.
var externalSecretTypes = map[string]string{
	"crypto/ecdh.PrivateKey":                                   "ecdh.PrivateKey",
	"github.com/decred/dcrd/dcrec/secp256k1/v4.PrivateKey":     "btcec.PrivateKey",
	"github.com/btcsuite/btcd/btcec/v2/schnorr/musig2.Nonces":  "musig2.Nonces",
	"github.com/btcsuite/btcd/btcec/v2/schnorr/musig2.Context": "musig2.Context",
	"github.com/btcsuite/btcd/btcec/v2/schnorr/musig2.Session": "musig2.Session",
	"github.com/btcsuite/btcd/btcutil/hdkeychain.ExtendedKey":  "hdkeychain.ExtendedKey",
}

// revealingMethods return a secret in the clear, as Type.Method. ExtendedKey.String returns the
// xprv of a private key.
var revealingMethods = map[string]bool{
	module + "/base/domain/cryptography/hd_keys.HDPrivateKey.Base58": true,
	module + "/legacy.HDPrivateKey.Base58":                           true,
	module + "/platform/secret.Bytes.Reveal":                         true,
	"github.com/btcsuite/btcd/btcutil/hdkeychain.ExtendedKey.String": true,
	"github.com/decred/dcrd/dcrec/secp256k1/v4.PrivateKey.Serialize": true,
	"crypto/ecdh.PrivateKey.Bytes":                                   true,
}

// sinkPackages print the arguments of their functions and methods.
var sinkPackages = map[string]bool{
	"fmt":                         true,
	"log":                         true,
	"log/slog":                    true,
	"github.com/go-errors/errors": true,
	"github.com/pkg/errors":       true,
	module + "/platform/observability/logging": true,
	module + "/platform/observability/tracing": true,
}

func run(pass *analysis.Pass) (any, error) {
	linters.ReportStalenessOnce(pass)

	if !inModulePackage(pass.Pkg) {
		return nil, nil
	}

	insp := pass.ResultOf[inspect.Analyzer].(*inspector.Inspector)
	nodeFilter := []ast.Node{(*ast.CallExpr)(nil), (*ast.TypeSpec)(nil)}

	insp.Preorder(nodeFilter, func(n ast.Node) {
		switch n := n.(type) {
		case *ast.CallExpr:
			checkSinkCall(pass, n)
		case *ast.TypeSpec:
			checkStruct(pass, n)
		}
	})

	return nil, nil
}

// checkSinkCall reports secret-typed arguments, guarded types in unexported fields of anonymous
// structs, and revealed keys passed to a sink.
func checkSinkCall(pass *analysis.Pass, call *ast.CallExpr) {
	sink, ok := sinkName(pass, call)
	if !ok {
		return
	}

	for _, arg := range call.Args {
		if secret := externalSecretIn(pass.TypesInfo.TypeOf(arg), followNamed); secret != nil {
			pass.Reportf(arg.Pos(), "%s passed to %s: it prints the secret", typeName(secret), sink)
			continue
		}
		if guarded := guardedInAnonymousStruct(pass.TypesInfo.TypeOf(arg)); guarded != nil {
			pass.Reportf(arg.Pos(),
				"%s by value in an unexported field passed to %s: fmt prints it raw",
				typeName(guarded), sink)
			continue
		}
		if method := revealedIn(pass, arg); method != "" {
			pass.Reportf(arg.Pos(), "%s() passed to %s: it returns the secret", method, sink)
		}
	}
}

// checkStruct reports an unguarded struct that holds an external secret type, or a guarded type
// by value in an unexported field, where fmt can't call its Format.
func checkStruct(pass *analysis.Pass, spec *ast.TypeSpec) {
	if _, ok := spec.Type.(*ast.StructType); !ok {
		return
	}
	obj := pass.TypesInfo.Defs[spec.Name]
	if obj == nil {
		return
	}
	named, ok := obj.Type().(*types.Named)
	if !ok || isGuarded(named) {
		return
	}

	structType := named.Underlying().(*types.Struct)
	for i := range structType.NumFields() {
		field := structType.Field(i)
		if secret := externalSecretIn(field.Type(), stopAtNamed); secret != nil {
			pass.Reportf(field.Pos(),
				"%s holds a %s in field %s: implement Format and LogValue on %s",
				spec.Name.Name, typeName(secret), field.Name(), spec.Name.Name)
			continue
		}
		if field.Exported() {
			continue
		}
		if guarded := guardedByValueIn(field.Type()); guarded != nil {
			pass.Reportf(field.Pos(),
				"%s holds a %s by value in unexported field %s, where fmt prints it raw: "+
					"implement Format and LogValue on %s, or hold it by pointer",
				spec.Name.Name, typeName(guarded), field.Name(), spec.Name.Name)
		}
	}
}

// sinkName returns the qualified name of the called function when it belongs to a sink package.
func sinkName(pass *analysis.Pass, call *ast.CallExpr) (string, bool) {
	var ident *ast.Ident
	switch fun := ast.Unparen(call.Fun).(type) {
	case *ast.Ident:
		ident = fun
	case *ast.SelectorExpr:
		ident = fun.Sel
	default:
		return "", false
	}

	switch obj := pass.TypesInfo.Uses[ident].(type) {
	case *types.Builtin:
		return "panic", obj.Name() == "panic"
	case *types.Func:
		if obj.Pkg() == nil || !sinkPackages[obj.Pkg().Path()] {
			return "", false
		}
		if obj.Pkg().Path() == "fmt" && strings.Contains(strings.ToLower(obj.Name()), "scan") {
			return "", false
		}
		return obj.Pkg().Name() + "." + obj.Name(), true
	}
	return "", false
}

// externalSecretIn returns the external secret type held by t, through pointers, slices, arrays,
// maps and struct fields. Guarded types are safe to print, so their fields are not checked.
// named decides whether the fields of this module's named structs are checked too.
func externalSecretIn(t types.Type, named namedTraversal) *types.Named {
	return walk(t, named, followPointers, map[types.Type]bool{}, func(t *types.Named) bool {
		return externalSecretTypes[qualifiedName(t)] != ""
	})
}

// guardedByValueIn returns a guarded type held by t without a pointer in between: fmt prints
// those raw from an unexported field. secret.Bytes is exempt: fmt prints its raw form as an
// address.
func guardedByValueIn(t types.Type) *types.Named {
	return walk(t, stopAtNamed, stopAtPointers, map[types.Type]bool{}, func(t *types.Named) bool {
		return isGuarded(t) && qualifiedName(t) != module+"/platform/secret.Bytes"
	})
}

// guardedInAnonymousStruct returns a guarded type held by value in an unexported field of an
// anonymous struct within t, which checkStruct doesn't see. It follows a pointer only at the
// top, where fmt prints the struct it points to.
func guardedInAnonymousStruct(t types.Type) *types.Named {
	if pointer, ok := types.Unalias(t).(*types.Pointer); ok {
		t = pointer.Elem()
	}
	return anonymousStructWalk(t, map[types.Type]bool{})
}

// anonymousStructWalk implements guardedInAnonymousStruct below the top-level pointer.
func anonymousStructWalk(t types.Type, seen map[types.Type]bool) *types.Named {
	t = types.Unalias(t)
	if t == nil || seen[t] {
		return nil
	}
	seen[t] = true

	switch t := t.(type) {
	case *types.Slice:
		return anonymousStructWalk(t.Elem(), seen)
	case *types.Array:
		return anonymousStructWalk(t.Elem(), seen)
	case *types.Map:
		if found := anonymousStructWalk(t.Key(), seen); found != nil {
			return found
		}
		return anonymousStructWalk(t.Elem(), seen)
	case *types.Struct:
		for i := range t.NumFields() {
			field := t.Field(i)
			if !field.Exported() {
				if guarded := guardedByValueIn(field.Type()); guarded != nil {
					return guarded
				}
				continue
			}
			if found := anonymousStructWalk(field.Type(), seen); found != nil {
				return found
			}
		}
	}
	return nil
}

// walk returns the first named type within t that match accepts. It follows slices, arrays and
// maps, named or not, anonymous structs, pointers with followPointers, and this module's other
// unguarded named types with followNamed. It stops at guarded named types.
func walk(
	t types.Type,
	named namedTraversal,
	pointers pointerTraversal,
	seen map[types.Type]bool,
	match func(*types.Named) bool,
) *types.Named {
	t = types.Unalias(t)
	if t == nil || seen[t] {
		return nil
	}
	seen[t] = true

	next := func(t types.Type) *types.Named {
		return walk(t, named, pointers, seen, match)
	}

	switch t := t.(type) {
	case *types.Named:
		if match(t) {
			return t
		}
		if isGuarded(t) {
			return nil
		}
		switch t.Underlying().(type) {
		case *types.Slice, *types.Array, *types.Map:
			return next(t.Underlying())
		}
		if named == stopAtNamed || !inModule(t) {
			return nil
		}
		return next(t.Underlying())
	case *types.Pointer:
		if pointers == stopAtPointers {
			return nil
		}
		return next(t.Elem())
	case *types.Slice:
		return next(t.Elem())
	case *types.Array:
		return next(t.Elem())
	case *types.Map:
		if found := next(t.Key()); found != nil {
			return found
		}
		return next(t.Elem())
	case *types.Struct:
		for i := range t.NumFields() {
			if found := next(t.Field(i).Type()); found != nil {
				return found
			}
		}
	}
	return nil
}

// revealedIn returns the revealing method called by expr, as a method or a method expression,
// looking through parentheses, string concatenation, conversions, slicing and composite literals.
// It stops at literals of guarded types, whose Format and LogValue keep the secret out.
func revealedIn(pass *analysis.Pass, expr ast.Expr) string {
	switch expr := ast.Unparen(expr).(type) {
	case *ast.SliceExpr:
		return revealedIn(pass, expr.X)
	case *ast.CompositeLit:
		literalType := types.Unalias(pass.TypesInfo.TypeOf(expr))
		if pointer, ok := literalType.(*types.Pointer); ok {
			literalType = types.Unalias(pointer.Elem())
		}
		if named, ok := literalType.(*types.Named); ok && isGuarded(named) {
			return ""
		}
		for _, element := range expr.Elts {
			if keyValue, ok := element.(*ast.KeyValueExpr); ok {
				if method := revealedIn(pass, keyValue.Key); method != "" {
					return method
				}
				element = keyValue.Value
			}
			if method := revealedIn(pass, element); method != "" {
				return method
			}
		}
	case *ast.BinaryExpr:
		if expr.Op != token.ADD {
			return ""
		}
		if method := revealedIn(pass, expr.X); method != "" {
			return method
		}
		return revealedIn(pass, expr.Y)
	case *ast.CallExpr:
		if tv, ok := pass.TypesInfo.Types[expr.Fun]; ok && tv.IsType() && len(expr.Args) == 1 {
			return revealedIn(pass, expr.Args[0])
		}
		sel, ok := ast.Unparen(expr.Fun).(*ast.SelectorExpr)
		if !ok {
			return ""
		}
		selection := pass.TypesInfo.Selections[sel]
		if selection == nil ||
			(selection.Kind() != types.MethodVal && selection.Kind() != types.MethodExpr) {
			return ""
		}
		recv := types.Unalias(selection.Recv())
		if pointer, ok := recv.(*types.Pointer); ok {
			recv = types.Unalias(pointer.Elem())
		}
		named, ok := recv.(*types.Named)
		if !ok {
			return ""
		}
		method := qualifiedName(named) + "." + sel.Sel.Name
		if revealingMethods[method] {
			return named.Obj().Name() + "." + sel.Sel.Name
		}
	}
	return ""
}

// isGuarded reports whether t's values implement fmt.Formatter and slog.LogValuer.
func isGuarded(t *types.Named) bool {
	methods := types.NewMethodSet(t)
	format := methods.Lookup(nil, "Format")
	logValue := methods.Lookup(nil, "LogValue")
	if format == nil || logValue == nil {
		return false
	}

	formatSignature := format.Type().(*types.Signature)
	logValueSignature := logValue.Type().(*types.Signature)
	return formatSignature.Params().Len() == 2 &&
		isNamed(formatSignature.Params().At(0).Type(), "fmt.State") &&
		types.Identical(formatSignature.Params().At(1).Type(), types.Typ[types.Int32]) &&
		formatSignature.Results().Len() == 0 &&
		logValueSignature.Params().Len() == 0 &&
		logValueSignature.Results().Len() == 1 &&
		isNamed(logValueSignature.Results().At(0).Type(), "log/slog.Value")
}

// isNamed reports whether t is the named type with the given qualified name.
func isNamed(t types.Type, qualified string) bool {
	named, ok := types.Unalias(t).(*types.Named)
	return ok && qualifiedName(named) == qualified
}

func inModule(t *types.Named) bool {
	return inModulePackage(t.Obj().Pkg())
}

// inModulePackage reports whether pkg is libwallet or one of its packages.
func inModulePackage(pkg *types.Package) bool {
	return pkg != nil && (pkg.Path() == module || strings.HasPrefix(pkg.Path(), module+"/"))
}

func qualifiedName(t *types.Named) string {
	if t.Obj().Pkg() == nil {
		return t.Obj().Name()
	}
	return t.Obj().Pkg().Path() + "." + t.Obj().Name()
}

// typeName returns t's name as diagnostics show it, with its package name.
func typeName(t *types.Named) string {
	if name := externalSecretTypes[qualifiedName(t)]; name != "" {
		return name
	}
	return types.TypeString(t, func(pkg *types.Package) string { return pkg.Name() })
}

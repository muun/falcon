# Libwallet

Local backend for the mobile apps (Android & iOS). Treat it like backend code.

## Conventions

The conventions for this codebase are documented in the review guidance, which is also what the
automated PR review uses. Read these before writing or reviewing libwallet code:

- **General Go**: `../.github/review/sources/go/review-go-style.md`: general Go style conventions that apply to all Go projects.
- **Libwallet**: `../.github/review/sources/go/review-libwallet-conventions.md`: Libwallet specific conventions.

The canonical upstream is the Notion "Go style-conventions guide" and "Libwallet conventions guide"
pages, cited from those files.

## Design Guidelines

These are development guidelines, distilled from code review feedback. Most are written as
properties and decision ladders rather than hard thresholds: where a rule has no hard cut,
the surrounding reasoning is the rule. Apply the reasoning, not a number.

Where these guidelines and the review guidance under `.github/review/sources/go/` disagree,
these guidelines win. The review docs mirror Notion and get refreshed periodically;
conflicts are debts to resolve there, not reasons to soften the rules here.

### Design before code

Before writing implementation code for a new subsystem or substantial feature, enumerate
the components the work requires and organize them into packages as a design step,
reviewed with the person driving the work. The package layout is a design artifact, not
an emergent property of the code: correcting it after the code exists is possible, but
always costs more than getting it roughly right up front. The enumeration needs no
ceremony: a list of the moving pieces, the pure-logic concerns, where each lives and why.
Whether new work is its own subsystem or joins an existing one is decided here too, never
implicitly by where files happen to land.

### Top-level packages

Each top-level directory is defined by what its code is, and that definition decides what it
may import. A package that needs something outside its allowance is not what the directory
says it is, and belongs elsewhere:

| directory | holds | may import | because |
|---|---|---|---|
| `platform/` | shared utilities: logging, tracing, concurrency, preconditions, i18n, and the shared test infrastructure under `platform/test` | nothing first-party | a utility that needs the shared domain, shared data or a feature is not a utility |
| `base/domain/` | shared domain: keys, derivation, MuSig2, output scripts and addresses, wire encodings | platform | shared domain is pure and fixed by the protocol; domain that persists, talks to a service or needs a feature is data or a feature |
| `base/data/` | shared persistence and service adapters: walletdb, storage, securekv, the houston and electrum clients | platform, base/domain, app_provided_data | subsystems consume shared data; data that needs a subsystem inverts that |
| `subsystems/` | functional areas with a public API (see below) | platform, base, other subsystems through presentation only | |

`base/` mirrors a subsystem's `internal/{domain,data}` split, one level up: it is what every
subsystem shares and no subsystem owns.

### Subsystems and their boundaries

Libwallet is organized into subsystems: functional areas with a public API someone else
consumes. Subsystems are flat (no subsystems inside subsystems).

Each subsystem presents its public API in a **presentation package**: one interface named
after the subsystem (plus one per other kind of consumer, if any), and the data types that
cross its boundary. Cross-subsystem dependencies go through presentation packages only: a
consumer never imports another subsystem's domain or data packages, and never defines, in
its own packages, types or interfaces that represent another subsystem's concepts.

**Layout**: `subsystems/<name>/{presentation, internal, wiring.go}`.

- `presentation/` holds the subsystem's contract in a single file named after it, which
  exports only interfaces, the one named after the subsystem among them, and imports
  nothing under `internal/`. The linter `muun_presentation_purity` enforces this.
- `presentation/model/` holds concrete boundary types (DTOs, value objects) that appear
  in interface signatures or that external consumers need, and their proto mappers
  (`ToProto...`, `FromProto...`).
- `presentation/tests/` holds integration test suites that exercise the subsystem
  through its presentation interfaces.
- `internal/domain/` holds the implementation, layered like the Java backend services
  (see `houston/src/main/java/io/muun/houston/domain/`): `domain/action/` for
  orchestration, one action per use case named `<Verb><Noun>Action`, and `domain/model/`
  for internal types. Other `domain/` packages are not a place to put things: one is
  created only when the design review explicitly approves it. An action is an exported
  interface with a single `Run(...)` method, implemented by an unexported struct; its
  `New<Verb><Noun>Action(deps...)` constructor returns the interface. `domain/action/`
  holds only actions. A rare exception is a file with constants shared by multiple
  actions, named for what values they hold (`locks.go`) and never with a catch-all
  name like `constants.go`.
- `internal/data/` holds persistence and external-service adapters. Repositories go in
  `internal/data/repository/`.
- `internal/test/` holds every test that is not an integration test, plus the subsystem's
  own test support (fixtures, fakes, builders) while no other subsystem needs it; a second
  caller promotes the support to `platform/test`.
- `internal/presentation/` holds the contract's implementation in a single file named after
  the subsystem: an exported struct that delegates each method to an action, and its
  constructor. Its methods take pointer receivers, so only the struct's address satisfies
  the contract. The same linter enforces this.
- `wiring.go` is the sole Go file at the subsystem root. It imports `internal/` to build
  the actions, re-exports the implementation struct by alias under the subsystem's name,
  and returns it by value. This is what `libwallet_init/` imports.
- No other directories and no other Go files at the subsystem root. The linter
  `muun_subsystem_boundary` enforces this.

**Mutual dependencies**: subsystems may depend on each other, cycles included. A contract
imports nothing under `internal/`, so a cycle between subsystems never becomes an import
cycle. `libwallet_init` wires them in any order: it holds each subsystem as a value and
hands out its address, which a wiring constructor only stores and never calls. The value
does not satisfy the contract, so handing out a copy does not compile.

The pre-subsystems code lives in `legacy/`; it migrates opportunistically, and new code does
not add to it.

**Boundary enforcement**: Go's `internal/` visibility rule prevents external code from
importing a subsystem's domain or data packages. The `muun_subsystem_boundary` linter
adds a belt-and-suspenders import check and also enforces that `internal/` may only
contain `data/`, `domain/`, `presentation/` and `test/` (no other directories, no dangling
Go files).
Test files are exempt from the import rule. Code outside `subsystems/` is not checked by
this linter; platform and base are covered by the `depguard` rules in `.muun-golangci.yml`.

**Boundary types**: the default is to convert at the boundary. The presentation type and
the internal model are separate types from day one. Using the internal model directly as
the presentation type is a tolerated shortcut only while the shapes are identical. The
type must split the moment they diverge or the internal side grows behavior the boundary
should not see. A reviewer may require the split up front; "same shape today" explains
why the shortcut has not hurt yet, it does not argue against splitting.

When a subsystem a consumer depends on does not exist yet, create its presentation
package as a contract skeleton (interfaces + boundary types) and mock it from there.
Never define the contract inside the consumer.

### Package granularity

There is no hard rule for when a package should split. Keep these properties true, and
split (or merge) when one fails:

- **Conceptually cohesive**: the package owns one nameable concern. If describing its
  responsibility needs an "and", it is probably two packages.
- **Small-ish**: a human can hold the package's contents in their head. File count is a
  proxy, not a rule. Ten files of one concern can be fine; six files of three concerns
  are not.
- **Navigable**: a human looking for something finds it by reading file names. Needing
  file-name prefixes to fake grouping (`fee_rate.go`, `fee_selection.go`, ... inside a
  package about something else) is a signal the group wants to be a package.
- **Distinct vocabularies live apart**: orchestration code (state machines, endpoint
  flows) and self-contained domain algorithms (graph walks, fee math) read differently,
  change for different reasons, and are tested differently. When both grow inside one
  package, the algorithms want out. Inside a subsystem, "out" is a type in `domain/model/`
  first; a new `domain/` package for it is a design-review decision, never a default.

Do not go micro. A package that exports a single function, or exists only to serve
exactly one caller with no independently meaningful test surface, is organizational
noise: it adds an import and an indirection without buying cohesion. A one-function
classifier stays inside its consumer; a couple of cohesive types with their own behavior
and test surface earn a package.

### Files

The file tree is a navigation tool: someone looking for a thing must find it by reading
file names.

- **One struct definition per file**, named after the struct. This is strict in model
  packages (any second struct is a violation there). Elsewhere, additional structs in a
  file are acceptable only as strict support for the file's main thing: an unexported
  implementation detail, a helper struct in the context of an action struct. A struct
  another file (or subsystem) would look for is not support, and exported support is the
  rare, justified exception rather than the norm.
- **Inside a file, given a struct, the order is**: definition (with any compile-time
  interface assertions immediately after it), constructor(s), public methods, private
  methods. Nothing else is ever mixed into that sequence. Constants or support types the
  methods need go before or after the block, never in between. In an allowed
  multiple-struct file, each struct forms its own ordered block, the file's namesake
  first, with no interleaving between blocks.

### Functions and methods

Package-level functions are for constructors. Beyond those, a last resort taken only
after the alternatives are discarded, in this order:

1. **If the logic operates on data some type already owns, it is a method on that type.**
   This is the common case, and where extracted logic lands by default.
2. **If no type owns the data but the logic has inputs, state, or configuration that
   travel together, introduce the type.** Selection logic taking a tx set, a confirmed
   set, and two fee rates as repeated parameters is a `Selector` struct waiting to exist:
   binding it makes every call site say what it means and gives the parameters one home.
3. **Only when neither applies may it be a package-level function**, and then it must
   pass the signature test below.

The reason for the ladder is Go's visibility model. Package scope is the default reuse
surface: a "private helper" is callable from every file in the package, invites reuse
that was never designed for, and sits one exported letter away from becoming API. A
method is deliberately awkward to reach from another context. That awkwardness is the
feature, because it keeps use bounded to the context the code was written for.

**The signature test**: a package-level function is only acceptable when its signature
alone (name plus parameter and return types) tells a caller everything needed to use it
correctly. Cautionary example: `classifyBroadcastError(message string)` sounds
well-defined, but the signature is a lie of omission: message of what, from which field
of whose response? Which errors does the mapping know about, and what happens on a miss?
None of that is answerable without opening the implementation and its call sites. Logic
like that belongs bound to the type that owns the data (a method on the error type),
where the receiver supplies the missing context.

**Single-use helpers**: a helper called from exactly one place must justify itself.
Extraction moves logic away from its only context and widens its audience. The bar: it
is self-describing (the signature test) and makes the calling code genuinely easier to
read. This applies wherever the helper lands on the ladder. A single-use method must meet
it too, and the self-describing bar is higher for an unbound package function than for a
method, whose receiver supplies context. "The function was getting long" does not meet
the bar (see next rule).

**Long flows stay whole**: a long flow is one function by default. Length alone is never
a reason to decompose: a flow that reads top to bottom, in order, with every step
visible, beats a stack of short "readable" functions that scatter the sequence across a
file and force the reader to reassemble it. Write the flow whole first. Decompose only
when the written-out version demonstrably cannot be read: you scroll to track state, or a
self-contained sub-problem obscures the main line. Refactor pieces out one at a time,
each extraction justified on its own and landing as a method per the ladder above. Never
a blanket "break it into steps" pass.

### Mechanical enforcement

What is enforced programmatically vs. by review (checks marked *pending* are agreed but
not built yet):

- Top-level package imports (platform, base/domain, base/data): **linter** (`depguard`).
- Cross-subsystem boundaries: **linter** (`muun_subsystem_boundary`), checking imports
  and directory structure.
- Subsystem tree shape: the same linter, asserting the root whitelist (internal/,
  presentation/, wiring.go) and the internal/ whitelist (data/, domain/, presentation/,
  test/).
- One struct per file + file named after it: custom analyzer (*pending*). One exported
  struct per file everywhere; any second struct in model packages. Exported support
  structs take a justified `//nolint`.
- In-file ordering (definition, assertions, constructors, public, private; contiguous
  blocks; namesake first): custom analyzer (*pending*). A constructor is any
  `New<Type>...` function returning the type, a pointer to it, or either with an error.
- Model construction through constructors: `muun_model_constructor` (existing).
- Presentation contents: **linter** (`muun_presentation_purity`), asserting the contract
  file exports only interfaces, the namesake among them, and imports nothing under
  `internal/`, the implementation file exports only the struct and its constructor with
  pointer-receiver methods, and only types, constants, constructors and proto mappers under
  `presentation/model`.
- Secrets (see "Secrets" below): **linter** (`muun_secret_types`).

Deliberately not enforced mechanically: the method ladder, the signature test, long-flow
decomposition, package cohesion, and the unit/integration balance. Those are review
judgment, and a `time.Sleep` ban in tests was considered and rejected as too noisy.

## Testing Guidelines

Integration tests at the domain layer are the primary testing strategy. Everything below
refines that; nothing overrides it.

Tests use [testify](https://github.com/stretchr/testify) for assertions and suites, and
[mockery](https://github.com/vektra/mockery) to generate mocks of interfaces. A hand-written
fake is for what a generated mock cannot express, such as a wrapper around a real
implementation.

The packages listed in `.mockery.yml` are libwallet's boundaries to the apps and to external
services. Each interface in them has a generated mock, `Mock<Interface>` in
`mock/mock_<interface>.go` next to it. To mock an interface of another package, add the package
to the list rather than write a fake. A `mock/` directory holds only generated mocks, and is the
one exception to the directory rules above. After changing a mocked interface, run
`muun libwallet regenmocks`; `muun lint libwallet` fails when the mocks drift. To skip an
interface in a listed package, put `//mockery:generate: false` in its doc comment, with the
reason.

Assert only the calls that are the behavior under test: a request the code must send, or a
failure it must handle. A call that only feeds the code its inputs takes `.Maybe()`: it is
allowed but not required, and the test's checks on the result already catch a missing input. An
expectation on an incidental call ties the test to how the code works rather than to what it
does, and breaks when the code changes for an unrelated reason. A mock with no expectations
fails on any call, which is how a test asserts that a dependency is never called.

### What goes where

A behavior is integration-tested when the real environment can produce it. The real
environment is what the `BaseIntegrationSuite` docker harness stands up (bitcoind, the
electrum servers, and friends). This is the default, and it must cover all core flows. In
a self-custodial wallet, core means anything involved in safeguarding users' money. A
changeset whose integration-reachable behavior is covered only by unit tests is not
acceptable, however thorough the units are.

A unit test is justified in exactly two situations:

- **Pure algorithm or logic** with a combinatorially large input space:
  state-transition tables, graph algorithms, fee math, classification tables.
  Integration tests naturally traverse a few rows of these; the unit suite owns the
  full table.
- **The triggering condition cannot be reliably produced by the real environment**: a
  specific node error string, a race, a transient dependency failure, timing and
  ordering edges. These are simulated with test doubles because reality will not produce
  them on demand, not because units are more convenient.

A unit test never substitutes for an integration test of a reachable behavior. It
supplements the integration suite with what integration cannot reach.

**One behavior, one home**: if an integration test covers a behavior, there is no unit
test for the same behavior. Delete the unit rather than keep both. Incidental overlap is
fine (an integration flow inevitably passes through logic whose full table lives in a
unit suite); intentional double coverage is not.

**Keep integration suites honest**: edge-case combinatorics do not belong in integration
tests. Pushing a table of variants through docker is what makes suites slow, and is
exactly what the unit criteria exist for. In any test, never sleep for a fixed duration
as synchronization; poll with a deadline. Make timing constants injectable so production
timeouts never leak into test runtime.

### Test code organization

Test code follows the same design rules as production code: the method ladder, the
signature test, file navigation, struct ordering. Test code held to a lower bar is how
helpers end up thrown around.

- **Integration tests** live in `presentation/tests/` inside the subsystem. They
  exercise the subsystem through its presentation interfaces, the same contract
  external consumers use. They import `domain/action` to construct concrete instances
  (test files are exempt from the boundary linter).
- **Unit tests** live in `internal/test/` in a subsystem, and in a `test/` subpackage of the
  package they test elsewhere, never as `_test.go` next to the code. They cover pure
  algorithms and conditions the integration harness cannot produce, using only what the
  package under test exports. Something that cannot be tested from there because it is
  unexported is probably the wrong thing to test: test the exported behavior that depends
  on it. If it really must be tested on its own, export it; in a subsystem, `internal/`
  already keeps it from leaking outside the subsystem.
- **Shared test support** (fakes, fixtures, builders): one fake per file, named after
  what it fakes. A `fakes_test.go` holding ten fakes fails the navigability rule the
  same way any grab-bag file does. `platform/test/test<thing>` is the testing infrastructure
  every test can build on: the harness, the test clients, and fixtures with more than one
  consumer.

## Secrets

Secrets never reach a log, an error message, a span attribute or a panic value. A secret is
anything that can spend funds or impersonate the user or a card: private keys, seeds, recovery
codes, passwords, MuSig2 session IDs and secret nonces, preimages, symmetric keys, auth tokens.
Ciphertext is a secret when its key derives from a password or recovery code (the challenge
setup's encrypted key, the Emergency Kit keys), and so is its salt.

Keep them out by construction, not by care at each log site:

- **In-memory fields** hold raw secret bytes in `secret.Bytes[[]byte]`, or
  `secret.Bytes[[32]byte]` for fixed-size secrets (`platform/secret`). It prints
  `secret.Placeholder` through `String`, fmt and slog, also from an unexported field where
  `Format` can't run. `Reveal()` is the only way to the bytes; `Len()` gives a size that is safe
  to log. Functions take and return raw bytes; wrap when storing in a field, `Reveal()` where
  the field is read. Fields a serializer reads keep raw bytes, since it can't see through
  `secret.Bytes`: exported fields of gomobile-bound types, gorm columns, and JSON or proto
  messages. The guard of the struct holding them keeps them out of logs.
- **Types that hold secrets** implement `Format` (fmt) and `LogValue` (slog and span tags),
  printing only their safe fields or their type name and `secret.Placeholder` (`platform/secret`).
  Value receivers cover both values and pointers. gomobile-bound structs whose exported fields
  hold secrets also implement `String` with the same output: gobind builds the apps' `toString()`
  from it, and without it prints every exported field.
- **Private key types** print their type name and the placeholder. Serialize HD keys with
  `Base58()` (`base58()` in the apps).
- **External secret types** (`*btcec.PrivateKey`, `ecdh.PrivateKey`, `musig2.Nonces`,
  `musig2.Context`, `musig2.Session`, `*hdkeychain.ExtendedKey`) can't take methods, so they
  only live inside guarded types.
- **Unexported fields**: fmt can't call methods on an unexported field, so a secret type held
  there by value prints raw wherever values go through fmt: `%v`, span tags and slog's Text
  handler. The struct holding it holds a secret too, so it implements `Format` and `LogValue`
  itself and fmt never walks into the field. This has to hold at every level of nesting.
  Raw secret bytes in `secret.Bytes` are safe in any field. As a last resort, hold the field
  by pointer, which fmt prints as an address.
- **Generated protos** print every field through `String`, recovery codes included. Protos that
  hold a secret, directly or in a nested message, are never logged. Adding a secret field to a
  proto means checking where that proto is logged.
- **Last resort**: the bridge handler's lines, the diagnostic session log, span attributes,
  recorded span errors and gRPC error details go through `secret.Scrub`, which replaces extended
  private keys and recovery codes with `<scrubbed secret>`. It can't recognize raw or hex-encoded
  secrets, so it replaces none of the rules above, and finding `<scrubbed secret>` in a log or
  report means a guard failed. A new handler that writes to an `io.Writer` wraps it in
  `logging.NewScrubbingWriter`.

`muun_secret_types` enforces the external-type and unexported-field rules, and rejects external
secret types and the results of `Base58()`, `Reveal()`, `ExtendedKey.String()`,
`PrivateKey.Serialize()` and `ecdh.PrivateKey.Bytes()` as log, error, span or panic arguments. It
can't tell a public `ExtendedKey` from a private one, so new code holds public keys in
`hd_keys.HDPublicKey`, which prints the xpub. Legacy code that can't use `HDPublicKey` because
of import cycles keeps the `ExtendedKey` inside a guarded type. The linter only knows the external
secret types and revealing methods listed in `linters/muun_secret_types/analyzer.go`: a new
external secret type goes in `externalSecretTypes`, and a new method that returns a secret in
`revealingMethods`.

A guard that only selects safe fields needs no test: reading it is the check. Guards whose effect
isn't visible in their own code, such as a redacting `String` that replaced a serializer or a
representation fmt can't see into, get a `testsecret.RequireRedacted` test
(`platform/test/testsecret`); `testsecret.PrintedForms` lists the forms a byte secret prints in.

### Secrets in memory

Only a secret's owner keeps it between uses, held the way the rules above say or in secure
storage. Everyone else holds it only while using it. Go can't guarantee that a secret leaves
memory (a growing stack leaves stale copies behind; `runtime/secret` from Go 1.26 is experimental
and not on iOS or Android), so this is best effort that shrinks the exposure window, not a
guarantee.

- **Lend with scope.** Whoever owns a secret lends it through a callback (like
  `securekv.Secret.WithSecret`) and wipes it when the callback returns. Nothing that shares its
  memory leaves the callback: not into a field, an outer variable, a map or a slice. A local
  inside the callback is fine. Don't add getters that hand a secret to the caller to keep, and
  don't add callers to the ones that exist: code that needs a key reads it inside its owner's
  callback.
- **Transfer ownership only explicitly.** Deep copy, the giver wipes its copy, and the receiver
  owns the copy and wipes it.
- **Wipe what you derive.** Keys and bytes derived inside the scope (`DeriveTo`, `ECPrivKey`,
  `Serialize`), and the copy `Reveal()` returns, are new allocations nobody else wipes: `Zero` or
  `clear` them right after their last use.
- **Copies share memory.** HD keys are made of slices, so a by-value copy of the key struct shares
  the secret bytes: wiping one zeroes the other. Never copy a key to keep it past a wipe.
- **Using a wiped secret fails loudly**, never computes with zeros. New secret types must enforce
  it, and none does yet: `secret.Bytes` has no wipe, and an HD private key copied before the wipe
  signs with a zero scalar. So never use one outside its scope.

## Error reporting

Apollo sends every error line that libwallet logs to Crashlytics as a non-fatal. So an error line
is a report, and each failure must log exactly one. Falcon keeps error lines in the Crashlytics
log and reports none, but the rule is the same for both apps.

libwallet logs every span when it ends. A request that fails is reported once, by its root span,
which logs an error line. A child span that fails logs only a warning. So a failure that does not
reach the root span has no report unless the code logs it:

- **You return the error:** do not log it. The error fails the request, and the request's root
  span logs the one error line for it. A `logging.Error` call would report the failure twice.
- **You swallow the error and someone must look at it:** log it with `logging.Error`. Examples:
  a best-effort step, a background function that fails without failing its run.
- **You swallow the error and it is expected:** do not log it. Examples: a retry that succeeds,
  a cancel.

When you log, include what the span would have said: the step or function, and the error.

This is review judgment: no linter checks it.

## KV Storage

New keys go in `BuildKVMigrationPlan()` (`base/data/storage/kv_migrations.go`) as an appended `Migration{...}` with `Define(...)` entries. `KeyValueStorage` rejects any key not in the migration-derived classification map, so a missing `Define` makes every save/get for that key fail with "classification not found" — and callers often swallow it silently.

- Never mutate a shipped migration — only append. Migrations are ordered history gated by the persisted schema version.
- After adding a migration, refresh the lockfile: `go generate ./base/data/storage/...`.
- `Define` currently only accepts `NoAutoBackup + NotApplicable + securityCritical=false`; other combinations panic until auto-backup and security-critical storage are implemented.
- `MigrateValueTypeWithMap`, `UpdateAccordingToMap`, and `AddCustomChange` need Wallet-team sign-off — rollback isn't designed yet.
- `base/data/storage/schema.go` holds the `ValueType` / `Classification` / `BackupType` machinery used by `Define`; its `KeyXxx` string constants are legacy — don't add new ones there. If the key is only referenced from client code, keep the string constant on the client side.

## Build & Test

Run all tests with:
```bash
cd libwallet && go test ./...
```

When modifying tests or logic covered by tests, run the affected tests:
```bash
go test ./path/to/affected/package/...
```

After applying any Go code changes, always run:
```bash
go vet ./...
go fmt ./...
```

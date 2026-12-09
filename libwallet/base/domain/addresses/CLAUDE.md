# Addresses

## Overview

The main focus of this package is to provide the necessary logic for each Muun3 output type,
including address creation, signing and verification, we call each of these logic units an
output model. It is the Go counterpart of the Java `TransactionScheme<Name>` classes in
`backend-libs/bitcoin/.../schemes`: both must agree on addresses, metadata and, where
deterministic, signed transactions.

Pre-Muun3 address versions (V1–V6) live in `legacy/addresses` and are out of scope here.

## Organization/Architecture

The package consists of:
* `<output>.go`: One file per output (`v9.go`, `to_server.go`), holding the `<Output>` struct
  (`ToClientV9`, `ToServerOutput`), its constructor and every spending path operation. Outputs
  are self-contained: duplicating code between outputs is accepted, sharing types is not. A new
  version of an output is a new file.
* `wallet_address.go`: `WalletAddress` and the version constants. Every output adds its version
  here (`V7`–`V9` for `to_client`, `301` onwards for the rest).
* `participant_ec_keys.go`: Derives the participant EC keys from the base `PublicKeyTriple` and
  the output's derivation path, and a signer's EC private key from its base HD private key.
* `derivation_path.go`: The address path grammar, `m/schema:1'/recovery:1'/<change:0|external:1>/<index>`.
* `pre_taproot_to_client.go`: The ECDSA spending logic shared by V7 and V8.
* `spend_delays.go`: The spec's non-collaborative delays (`to_client`, `to_client_withdrawal`,
  `to_server`). Constructors read them instead of taking a block count, so no address can depart
  from its descriptor; tests shorten them through `setSpendDelaysForTest`.
* `longest.go`: Placeholder keys and signatures for the `Longest…` size estimators.
* `taproot.go`: Sighash and control block plumbing shared by the taproot outputs.

## Muun3 Output Properties

* Each output must fully comply with its matching spec detailed in **New Muun3 Addresses
  Implementation** (`387c8573de2c806290b0e04271034121`)
* Each output must fully comply with the **Muun3 Address Implementation Guidelines**
  (`3bbc8573de2c80bebc9eff0e3ace9d37`)
* Outputs are built from base keys: `New<Output>(baseKeys *hd_keys.PublicKeyTriple, derivationPath string, ...)`.
  Signers take base `*hd_keys.HDPrivateKey` and derive to the output's path; they never take raw EC keys.
* The revocation key is named after its owner: `ServerRevocationPubKey` when the server reveals
  it, `ClientRevocationPubKey` when the user does.
* Participant-dependent arguments (signatures, nonces, public keys) are conventionally
  ordered user, cosigner, lightningServer, except that `Verify<Signer>…PartialSignature` takes
  the verified signer's nonce first. The order of the other participants does not affect the
  result: MuSig2 v100 sorts keys and sums nonces and partial signatures.
* Signing methods should use `SIGHASH_DEFAULT` unless otherwise stated by the spec. Revocation
  spends the watchtower pre-signs use `SIGHASH_ALL | SIGHASH_ANYONECANPAY`.
* `MetadataOutputData` is derived from the real tap script tree (the non-collaborative leaf's
  inclusion proof), never rebuilt independently of it.

## Muun3 Output API (V7 onwards)

Muun3 output models must comply with these methods and ordering:

* `New<Output>`
* `Address`
* If the spec includes metadata:
  * `MetadataOutputData`
* For each X spend path in spec order:
  * either:
    * For each Y signer:
      * `ComputeY<X>PartialSignature`
    * For each Y signer:
      * `VerifyY<X>PartialSignature`
    * `Combine<X>Signatures`
  * or:
    * `Compute<X>FullSignature`
  * `Assemble<X>Witness`
* For each X spend path:
  * `Longest<Output><X>Witness`
* If not native segwit:
  * `Longest<Output>InputScript`

Each path-dependent method must mention the path in its name, for example
`AssembleCollaborativeWitness`. `Compute<X>FullSignature` is implemented when every private key
is on one side: a `NonCollaborative` spend involving `User` & `Cosigner`, or a `Revocation`
spend involving `User` and a revealed `ServerRevocationPubKey`.

Two shapes are deliberate exceptions:
* A path signed with server-held keys only (`lightningServer` alone, or
  `lightningServer + clientRevocation`) exports no signing operations; it is proven through a
  `…ForTest` helper in the output's `_test.go`. Its `Longest<Output><X>Witness` is still
  required. Any path with a user or cosigner key gets the full surface, whoever completes it.
* A non-collaborative spend the user must build from the channel metadata alone is a
  package-level pair, `Compute<Output>NonCollaborativeFullSignature` /
  `Assemble<Output>NonCollaborativeWitness`, taking base keys, derivation path and metadata
  instead of the output: at recovery time the payment hashes and revocation keys are unknown.

Note: V7 & V8 are ECDSA, so they have no nonces and their API doesn't fully follow this:
`Compute<Signer>PartialSignature` / `Verify<Signer>PartialSignature` /
`AssembleCollaborativeWitness`, and `ComputeNonCollaborativeFullSignatures` returning the
user and cosigner signature pair.

## Testing

Each output added must also include:
* `<output>_test.go` containing:
  * `Test<Output>_Address` (and `_MetadataOutputData` when applicable): fixed vectors over the
    fixture keys at a pinned path, shared with `TransactionSchemeAddressLibwalletCrossTest` on
    the Java side. A pinned value changes on both sides or on neither.
  * `Test<Output>_RejectsUncoveredDerivationPath`
  * One spend test per path running the assembled witness through btcd's script engine
    (`testbtcscript.VerifyInput`), with the negative cases the path admits: a spend before its
    timelock, a wrong preimage, an invalid partial signature, a mismatched revocation key.
    Tests call `Verify…` before `Combine…` to illustrate proper usage. Tests are documentation too.
  * If a path uses `ANYONECANPAY`, a test that the signature survives another input being appended.
  * Every `Longest<Output><X>Witness` asserted to bound the `SerializeSize` of the real witness.
* Cases in `lightning_outputs_integration_test.go`: a full signing cycle broadcast against the
  regtest node for each spend path, including the multi-input revocation sweeps.

Each output must also be cross tested against its Java counterpart: `Test<Output>_Address` pins
the address `TransactionSchemeAddressLibwalletCrossTest` reproduces, and a
`Test<Output>_<X>CrossCheck` per spend path pins the fully signed transaction
`TransactionSchemeSignedTransactionLibwalletCrossTest` reproduces. Spend paths where one party
owns every key (the ones implementing `Compute<X>FullSignature`) are exempt from the signed
transaction cross test: their signing sessions are internal, making signatures
non-deterministic. The bitcoind output descriptor test,
`to_client_descriptors_integration_test.go`, covers `to_client` (V7–V9) only and needs the
`regtest-musig` node.

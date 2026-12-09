# Security card

## Overview

The client side of the Muun security card: pairing a card to the wallet and having it approve
actions by signing a challenge. The protocol is the one in **Card-client-server protocol v2**
(`e25c8573de2c82a1aa41814e82df0b0e`); the firmware and its vendor tooling live in `cards/`.

The client supports V3 cards only.

## Firmware generations

Cards in the field keep the firmware they shipped with: upgrading the two applets in place erases
the keys and the certificate. So more than one firmware runs at a time, and the client has to work
with every one of them without being told which one it tapped.

The cards handed out so far run 3.0 and are in the hands of internal users testing them: a
managed set, not a public release. That is what makes the rules below cheap to keep. Nothing in
the code depends on it, but a generation can be retired by collecting its cards, and a card
flashed from the firmware's master branch before it reaches the spec is expected not to pair or
sign.

A **generation** is a wire layout named after the firmware that introduced it: what SELECT answers,
how the metadata is laid out and authenticated, what certificate the card holds, which secret
keys the challenge response MAC, and how it bounds the HMACs under a pairing secret. 3.0 gives
every pairing index 0 under its one key agreement key; 3.1 counts pairings against a budget,
moving to the next key every `MAX_USES_PER_KEY` pairings, as the spec does. 3.0 keys the response
MAC with the secret the request MAC matched; 3.1 keys it with the `next_secret` the ratchet
derives, as the spec does. 3.0 caps the challenges answered without one confirming the ratchet;
3.1 caps the uses of each pairing secret, as the spec does.
The Houston simulator does not store which generation paired: it tells them apart by the short
device id, which 3.1 introduced (`pairedCardGenerationV3` in
`base/data/houston/simulator/simulated_houston_service.go`). The spec's refreshing challenge is in
no generation yet. The supported generations are the ones released with cards in the field, plus
the next one as the protocol spec lays it out.

Three rules keep the generations out of the client's way:

1. **The client parses only what it builds, and relays the rest.** The PAIR response is
   `P(65) || index(2) || metadata || MAC(32)`, with the MAC last so the metadata can be cut out
   without reading it. The client never parses the metadata; it hands the bytes to Houston
   (`internal/domain/nfc/protocol_common_v3.go`). The client knows no list of generations, and
   only refuses a SELECT answer of a length no firmware sends (`select_response_v3.go`).
2. **The MAC picks the generation.** Houston reads the metadata with each generation it knows,
   newest first, and keeps the first reading whose MAC verifies. A wrong layout never verifies, so
   nothing is guessed and the version comes out of authenticated bytes. The Houston simulator keeps
   that table in `base/data/houston/simulator/card_generation_v3.go`, one file per row.
3. **The mock card runs one firmware file per generation.** `nfc.NewMockMuunCardV3(muunPub,
   generation)` installs the two applets the generation builds
   (`internal/domain/nfc/mock_firmware_generation_v3.go`): the metadata applet
   (`mock_metadata_applet_v3_<generation>.go`), which holds the generation's keys, certificate and
   layouts, and the firmware (`mock_firmware_v3_<generation>.go`), which runs its protocol from
   SELECT to the challenge response with no per-generation flags. Each firmware file holds all of
   its generation's protocol code, the stateless parts too (APDU checks, MAC input layout,
   streaming), so a change to one generation's protocol cannot reach another. The firmware files
   share only constants, value types and primitives such as `ComputeHMACSHA256`,
   `signWithCommitmentKeyV3` and the response builders. `UpgradeFirmware` replaces the firmware
   alone and keeps the metadata applet, and with it the generation and the card's identity;
   `ReinstallFirmware` installs another generation, which gives the card a new identity. Tests that
   reach the pairing run over every generation through `forEachMockFirmwareGenerationV3` in
   `internal/test/`.

Keeping the generations in order:

* A firmware change under the label of the next version updates that generation's reader in the
  Houston simulator and its files in the mock card, and nothing else. Until that version ships,
  they follow the protocol spec rather than the firmware's master branch. When the change needs a
  shared constant or primitive to behave differently, that generation gets its own copy; the shared
  one stays as it is.
* When a version ships, its reader and its mock files freeze: only repo-wide mechanical changes,
  such as renames, touch them. A later version that changes the layout or the protocol gets a
  new generation, whose mock firmware starts as a copy of the latest one; a version that keeps
  both adds none, since the generation already runs it, and the mock card reaches it with
  `UpgradeFirmware`.
* A generation is retired by deleting its reader and its mock files, once no card in the field
  runs it.
* The Houston simulator does not verify the vendor certificate's signature, and leaves it and the
  model registry to the real Houston. On a 3.1 certificate it checks the rest of the spec's
  "Verifying the vendor certificate": the encoding and shape, and the inclusion proof of the key
  agreement key. It pins `NUM_KEYS`, which the real Houston reads from the registry, to 64: the
  spec's minimum, and the count the 3.1 mock card holds.

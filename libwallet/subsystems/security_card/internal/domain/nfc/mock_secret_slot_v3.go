package nfc

// secretSlot names the two secrets a challenge can authenticate under: the one
// the card confirmed, and the one it proposed in its last response. Which of
// them matched decides the rest of the flow, so it travels as a value rather
// than as a flag.
type secretSlot byte

const (
	confirmedSecretSlot secretSlot = iota
	proposedSecretSlot
)

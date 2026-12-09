package nfc

// challengeAnswer is what a challenge produces before anything is committed:
// the bytes that go back to the client and the secret the card ratchets to.
type challengeAnswer struct {
	response   []byte
	nextSecret []byte
}

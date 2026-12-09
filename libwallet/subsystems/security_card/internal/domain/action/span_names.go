package action

// The spans more than one security card action opens. The pairing the sign flow runs on its own
// and the one the user asks for take the same steps, so their spans share a name.
const (
	spanSavePairedCard            = "security_card.save_paired_card"
	spanClearPendingSignChallenge = "security_card.clear_pending_sign_challenge"

	// Houston's side of both flows is the local simulator, and these names say so: the spans time
	// no request to the real Houston.
	spanHoustonPairRequestChallenge = "security_card.simulated_houston.pair_request_challenge"
	spanHoustonPairSubmit           = "security_card.simulated_houston.pair_submit"
)

// eventSignChallengeLoaded tells a tap that signed a stored challenge from one that requested it.
const eventSignChallengeLoaded = "security_card.sign_challenge_loaded"

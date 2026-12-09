package test

import (
	"github.com/muun/libwallet/base/data/houston/model"
	"github.com/muun/libwallet/base/data/houston/simulator"
)

// submitRecordingHouston keeps every sign submit before passing it on to the
// simulator, so a test can check what the client sent across several signs
// while the simulator still verifies each of them.
type submitRecordingHouston struct {
	*simulator.SimulatedHoustonService
	submits []model.SignSubmitSignedChallengeJSON
}

func (h *submitRecordingHouston) SignSubmitSignedChallenge(
	request model.SignSubmitSignedChallengeJSON,
) error {
	h.submits = append(h.submits, request)
	return h.SimulatedHoustonService.SignSubmitSignedChallenge(request)
}

package test

import (
	"testing"

	"github.com/muun/libwallet/base/data/houston"
	"github.com/muun/libwallet/base/data/houston/model"
	"github.com/muun/libwallet/base/data/houston/simulator"
	"github.com/muun/libwallet/platform/test/teststorage"
)

func TestSimulatedHoustonIssuesNoSignChallengeToAWalletWithoutAPairedCard(t *testing.T) {
	simulatedHouston := simulator.NewSimulatedHoustonService(
		teststorage.NewTestKeyValueStorage(t), nil,
	)

	_, err := simulatedHouston.SignRequestChallenge(model.SignRequestChallengeJSON{})

	requireHoustonErrorCode(t, err, houston.ErrSecurityCardNotFound)
}

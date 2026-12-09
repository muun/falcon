package test

import (
	"testing"

	"github.com/stretchr/testify/require"

	"github.com/muun/libwallet/subsystems/emergency_kit/internal/domain/model/go_render"
)

func TestGenerateDeterministicCode(t *testing.T) {
	// List our cases for each version:
	versionExpectedCodes := []struct {
		version      int
		expectedCode string
	}{
		{version: 1, expectedCode: "190981"},
		{version: 2, expectedCode: "257250"},
		{version: 3, expectedCode: "494327"},
	}

	// Do the thing:
	for _, testCase := range versionExpectedCodes {
		input := go_render.NewInput("foo", "", "bar", "", testCase.version)
		require.Equal(t, testCase.expectedCode, input.GenerateDeterministicCode())
	}
}

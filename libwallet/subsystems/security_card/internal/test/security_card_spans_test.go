package test

import (
	"fmt"
	"testing"

	"github.com/stretchr/testify/require"
	"go.opentelemetry.io/otel/attribute"
	"go.opentelemetry.io/otel/codes"

	"github.com/muun/libwallet/base/data/houston/simulator"
	"github.com/muun/libwallet/subsystems/security_card/internal/domain/nfc"
)

func TestSignMessageSecurityCardV3TracesEveryStepOfATapThatPairsFirst(t *testing.T) {
	// The trace of a tap has to say where its time went, so every step that waits on the card,
	// on Houston or on storage gets a span of its own, under the step that ran it.
	forEachMockFirmwareGenerationV3(t, func(t *testing.T, generation nfc.MockFirmwareGenerationV3) {
		flow := setUpV3SignFlow(t, generation)
		request := newTracedRequest(t)

		require.NoError(t, signError(flow.signAction.Run(request.ctx)))

		request.finish()
		require.Equal(
			t,
			[]string{
				"request",
				"  security_card.connect",
				"    security_card.transmit_apdu",
				"  security_card.load_paired_card",
				"  security_card.pair",
				"    security_card.simulated_houston.pair_request_challenge",
				"    security_card.connect",
				"      security_card.transmit_apdu",
				"    security_card.card.pair",
				"      security_card.transmit_apdu",
				"    security_card.simulated_houston.pair_submit",
				"    security_card.save_paired_card",
				"  security_card.sign_challenge",
				"    security_card.simulated_houston.sign_request_challenge",
				"    security_card.card.sign_challenge",
				"      security_card.transmit_apdu",
				"    security_card.client_approval",
				"    security_card.simulated_houston.sign_submit",
			},
			request.spanTree(),
		)
	})
}

func TestSignMessageSecurityCardV3TracesTheStatusWordOfACardThatRefuses(t *testing.T) {
	// The error the apps get does not say what the card answered. The command's span does, and
	// the step that failed for it is the one marked as an error.
	forEachMockFirmwareGenerationV3(t, func(t *testing.T, generation nfc.MockFirmwareGenerationV3) {
		flow := setUpV3SignFlowOnMustPairAgainCard(t, generation)
		request := newTracedRequest(t)

		require.Error(t, signError(flow.signAction.Run(request.ctx)))

		request.finish()
		commands := request.spansNamed("security_card.transmit_apdu")
		refused := commands[len(commands)-1]
		require.Equal(
			t,
			"sign_challenge",
			spanAttributes(refused)["security_card:apdu_command"].AsString(),
		)
		require.Equal(
			t,
			fmt.Sprintf("0x%02X", nfc.INSMuuncardV3SignChallenge),
			spanAttributes(refused)["security_card:apdu_ins"].AsString(),
		)
		require.Equal(
			t,
			fmt.Sprintf("0x%04X", nfc.SWMuuncardV3SecretSpent),
			spanAttributes(refused)["security_card:apdu_status_word"].AsString(),
		)

		signs := request.spansNamed("security_card.card.sign_challenge")
		require.Len(t, signs, 1)
		require.Equal(t, codes.Error, signs[0].Status.Code)
	})
}

func TestSignMessageSecurityCardV3TracesTheCommandALostLinkCutShort(t *testing.T) {
	// A link that drops gives the phone no answer, so the command's span has no status word. The
	// trace still says which command was waiting on the card, and marks it as the one that failed.
	forEachMockFirmwareGenerationV3(t, func(t *testing.T, generation nfc.MockFirmwareGenerationV3) {
		mockCard, err := nfc.NewMockMuunCardV3(simulator.CosignerPubDev(), generation)
		require.NoError(t, err)
		flow := setUpV3SignFlowOn(t, droppedLinkBridge{
			bridge: nfc.NewMockJavaCard(mockCard),
			drops:  isSignChallengeAPDU,
		})
		request := newTracedRequest(t)

		require.Error(t, signError(flow.signAction.Run(request.ctx)))

		request.finish()
		commands := request.spansNamed("security_card.transmit_apdu")
		cutShort := commands[len(commands)-1]
		require.Equal(t, codes.Error, cutShort.Status.Code)
		require.Equal(
			t,
			fmt.Sprintf("0x%02X", nfc.INSMuuncardV3SignChallenge),
			spanAttributes(cutShort)["security_card:apdu_ins"].AsString(),
		)
		require.NotContains(
			t,
			spanAttributes(cutShort),
			attribute.Key("security_card:apdu_status_word"),
		)

		signs := request.spansNamed("security_card.card.sign_challenge")
		require.Len(t, signs, 1)
		require.Equal(t, codes.Error, signs[0].Status.Code)
	})
}

func TestPairSignAndSubmitChallengeTracesEveryStep(t *testing.T) {
	// A pairing that has to ask Houston for a challenge first takes longer than one that had a
	// challenge stored, and its trace shows the request and says no stored challenge was fresh.
	forEachMockFirmwareGenerationV3(t, func(t *testing.T, generation nfc.MockFirmwareGenerationV3) {
		flow := setUpChallengePairFlow(t, generation)
		request := newTracedRequest(t)

		_, err := flow.pairAction.Run(request.ctx, flow.recordProgress)
		require.NoError(t, err)

		request.finish()
		require.Equal(
			t,
			[]string{
				"request",
				"  security_card.load_pending_pair_challenge",
				"  security_card.simulated_houston.pair_request_challenge",
				"  security_card.save_pending_pair_challenge",
				"  security_card.load_pending_pair_challenge",
				"  security_card.connect",
				"    security_card.transmit_apdu",
				"  security_card.card.pair",
				"    security_card.transmit_apdu",
				"  security_card.simulated_houston.pair_submit",
				"  security_card.save_paired_card",
			},
			request.spanTree(),
		)

		requestSpan := request.spansNamed("request")[0]
		require.Len(t, requestSpan.Events, 1)
		require.Equal(t, "security_card.pair_challenge_loaded", requestSpan.Events[0].Name)
		require.Equal(
			t,
			[]attribute.KeyValue{attribute.Bool("fresh", false)},
			requestSpan.Events[0].Attributes,
		)

		// The request's span names the card, as the sign flow's does.
		attributes := spanAttributes(requestSpan)
		require.NotEmpty(t, attributes["security_card:firmware_version"].AsString())
		require.Contains(t, attributes, attribute.Key("security_card:short_device_id"))
	})
}

func TestSignSubmitSignedChallengeTracesEveryStepOfATapThatRequestsItsChallenge(t *testing.T) {
	// A tap that requests its challenge first takes longer, and its trace shows the request
	// and says no stored challenge was fresh.
	forEachMockFirmwareGenerationV3(t, func(t *testing.T, generation nfc.MockFirmwareGenerationV3) {
		flow := setUpSignSubmitFlow(t, generation)
		request := newTracedRequest(t)

		_, err := flow.submitAction.Run(request.ctx, newTestOperationAction(), nil)
		require.NoError(t, err)

		request.finish()
		require.Equal(
			t,
			[]string{
				"request",
				"  security_card.load_pending_sign_challenge",
				"  security_card.clear_pending_sign_challenge",
				"  security_card.simulated_houston.sign_request_challenge",
				"  security_card.save_pending_sign_challenge",
				"  security_card.connect",
				"    security_card.transmit_apdu",
				"  security_card.clear_pending_sign_challenge",
				"  security_card.card.sign_challenge",
				"    security_card.transmit_apdu",
				"  security_card.client_approval",
				"  security_card.simulated_houston.sign_submit",
			},
			request.spanTree(),
		)

		requestSpan := request.spansNamed("request")[0]
		require.Len(t, requestSpan.Events, 1)
		require.Equal(t, "security_card.sign_challenge_loaded", requestSpan.Events[0].Name)
		require.Equal(
			t,
			[]attribute.KeyValue{attribute.Bool("fresh", false)},
			requestSpan.Events[0].Attributes,
		)

		attributes := spanAttributes(requestSpan)
		require.Equal(
			t, string(generation), attributes["security_card:firmware_version"].AsString(),
		)
		require.Contains(t, attributes, attribute.Key("security_card:short_device_id"))
	})
}

func TestSignSubmitSignedChallengeTracesATapThatSignsAPreparedChallenge(t *testing.T) {
	// A tap with a prepared challenge asks Houston only for the submit, and says the stored
	// challenge was fresh.
	flow := setUpSignSubmitFlow(t, nfc.MockFirmwareGenerationV3_1)
	flow.prepare(t, newTestOperationAction())
	request := newTracedRequest(t)

	_, err := flow.submitAction.Run(request.ctx, newTestOperationAction(), nil)
	require.NoError(t, err)

	request.finish()
	require.Empty(t, request.spansNamed("security_card.simulated_houston.sign_request_challenge"))
	requestSpan := request.spansNamed("request")[0]
	require.Len(t, requestSpan.Events, 1)
	require.Equal(t, "security_card.sign_challenge_loaded", requestSpan.Events[0].Name)
	require.Equal(
		t,
		[]attribute.KeyValue{attribute.Bool("fresh", true)},
		requestSpan.Events[0].Attributes,
	)
}

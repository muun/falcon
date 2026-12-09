package test

import (
	"fmt"
	"testing"

	"github.com/go-errors/errors"
	"github.com/stretchr/testify/mock"
	"github.com/stretchr/testify/require"
	"go.opentelemetry.io/otel/attribute"

	"github.com/muun/libwallet/app_provided_data"
	app_provided_data_mock "github.com/muun/libwallet/app_provided_data/mock"
	"github.com/muun/libwallet/base/domain/cryptography"
	"github.com/muun/libwallet/subsystems/security_card/internal/domain/nfc"
	sc_model "github.com/muun/libwallet/subsystems/security_card/presentation/model"
)

// Connect is where the selection's answer turns into something the session
// can hand out, so what it makes of each shape the parser accepts is pinned
// here. That a shape the parser refuses reaches the user as an unsupported
// card is covered end to end by the sign flow's own test.

func TestMuunCardV3Connect_CarriesWhatTheAppletAnswered(t *testing.T) {
	muun, err := cryptography.GenerateSecp256r1PKeyPair()
	require.NoError(t, err)
	applet, err := nfc.NewMockMuunCardV3(muun.PublicKey, nfc.MockFirmwareGenerationV3_1)
	require.NoError(t, err)

	session, err := nfc.NewCardV3(nfc.NewMockJavaCard(applet)).Connect(t.Context())
	require.NoError(t, err)

	response := session.SelectResponse()
	require.NotNil(t, response)
	require.Equal(t, applet.FirmwareVersion(), response.FirmwareVersion)
	shortDeviceID := applet.ShortDeviceID()
	require.Equal(t, &shortDeviceID, response.ShortDeviceID)
}

func TestMuunCardV3Connect_CarriesAnAnswerWithoutAShortDeviceID(t *testing.T) {
	// Firmware 3.0 is from before the short device id, so the answer has
	// none to carry.
	muun, err := cryptography.GenerateSecp256r1PKeyPair()
	require.NoError(t, err)
	applet, err := nfc.NewMockMuunCardV3(muun.PublicKey, nfc.MockFirmwareGenerationV3_0)
	require.NoError(t, err)

	session, err := nfc.NewCardV3(nfc.NewMockJavaCard(applet)).Connect(t.Context())
	require.NoError(t, err)

	response := session.SelectResponse()
	require.NotNil(t, response)
	require.Equal(t, applet.FirmwareVersion(), response.FirmwareVersion)
	require.Nil(t, response.ShortDeviceID)
}

func TestMuunCardV3Connect_RefusesAnAppletThatSaidNothing(t *testing.T) {
	// The parser refuses silence; this pins that Connect reports it as a
	// firmware this client does not know, the same as any other answer it
	// cannot read.
	session, err := nfc.NewCardV3(silentSelectBridge{}).Connect(t.Context())
	require.Nil(t, session)

	var unsupportedVersionErr *sc_model.UnsupportedCardVersionError
	require.ErrorAs(t, err, &unsupportedVersionErr)
}

func TestMuunCardV3Connect_ReportsALinkThatDropped(t *testing.T) {
	// A selection the bridge failed, as the apps' bridges do when the NFC link
	// drops, never reached the applet, so it says nothing about it.
	bridgeErr := errors.New("tag was lost")
	bridge := app_provided_data_mock.NewMockNfcBridge(t)
	bridge.EXPECT().Transmit(mock.Anything).Return(nil, bridgeErr)

	session, err := nfc.NewCardV3(bridge).Connect(t.Context())
	require.Nil(t, session)

	var connectionLostErr *sc_model.CardConnectionLostError
	require.ErrorAs(t, err, &connectionLostErr)
	require.ErrorIs(t, err, bridgeErr)
}

// silentSelectBridge answers with an empty success, which is all Connect
// needs: it sends one selection and reads nothing else.
type silentSelectBridge struct{}

func (silentSelectBridge) Transmit(_ []byte) (*app_provided_data.NfcBridgeResponse, error) {
	return &app_provided_data.NfcBridgeResponse{
		Response:   nil,
		StatusCode: nfc.ResponseOK,
	}, nil
}

func TestMuunCardV3_TracesEveryCommandItSends(t *testing.T) {
	// A tap spends most of its time waiting on the card, so each command gets a span that says
	// which one it was and what the card answered, under the step that sent it. The spans name
	// sizes and codes only, since the payloads carry keys and MACs.
	muun, err := cryptography.GenerateSecp256r1PKeyPair()
	require.NoError(t, err)
	server, err := cryptography.GenerateSecp256r1PKeyPair()
	require.NoError(t, err)
	applet, err := nfc.NewMockMuunCardV3(muun.PublicKey, nfc.MockFirmwareGenerationV3_1)
	require.NoError(t, err)
	request := newTracedRequest(t)

	session, err := nfc.NewCardV3(nfc.NewMockJavaCard(applet)).Connect(request.ctx)
	require.NoError(t, err)
	_, err = session.Pair(request.ctx, server.PublicKey)
	require.NoError(t, err)

	request.finish()
	require.Equal(
		t,
		[]string{
			"request",
			"  security_card.connect",
			"    security_card.transmit_apdu",
			"  security_card.card.pair",
			"    security_card.transmit_apdu",
		},
		request.spanTree(),
	)

	commands := request.spansNamed("security_card.transmit_apdu")
	selection, pairing := spanAttributes(commands[0]), spanAttributes(commands[1])
	require.Equal(t, "select", selection["security_card:apdu_command"].AsString())
	require.Equal(t, "pair", pairing["security_card:apdu_command"].AsString())
	require.Equal(t, "0xA4", selection["security_card:apdu_ins"].AsString())
	require.Equal(
		t,
		fmt.Sprintf("0x%02X", nfc.INSMuuncardV3Pair),
		pairing["security_card:apdu_ins"].AsString(),
	)
	for _, command := range []map[attribute.Key]attribute.Value{selection, pairing} {
		require.Equal(
			t,
			fmt.Sprintf("0x%04X", nfc.ResponseOK),
			command["security_card:apdu_status_word"].AsString(),
		)
		require.Positive(t, command["security_card:apdu_command_length"].AsInt64())
		require.Positive(t, command["security_card:apdu_response_length"].AsInt64())
	}
}

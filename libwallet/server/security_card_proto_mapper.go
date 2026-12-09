package server

import (
	goerr "github.com/go-errors/errors"

	"github.com/muun/libwallet/server/api"
	sc_model "github.com/muun/libwallet/subsystems/security_card/presentation/model"
)

// fromProtoSecurityCardAction converts the action received over gRPC. It fails when no variant
// is set or a value is invalid.
func fromProtoSecurityCardAction(
	proto *api.SecurityCardAction,
) (sc_model.SecurityCardAction, error) {
	switch proto.WhichAction() {
	case api.SecurityCardAction_Operation_case:
		operation := proto.GetOperation()
		if operation.GetDestinationAddress() == "" {
			return nil, goerr.New("operation has no destination address")
		}
		if operation.GetAmountInSats() <= 0 {
			return nil, goerr.Errorf("operation sends %d sats", operation.GetAmountInSats())
		}
		return sc_model.NewOperationAction(
			operation.GetDestinationAddress(),
			operation.GetAmountInSats(),
		), nil
	default:
		return nil, goerr.New("security card action has no variant set")
	}
}

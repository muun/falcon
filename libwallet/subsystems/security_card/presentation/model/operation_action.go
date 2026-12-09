package model

import "github.com/muun/libwallet/platform/preconditions"

// OperationAction approves sending AmountInSats to DestinationAddress.
type OperationAction struct {
	DestinationAddress string
	AmountInSats       int64
}

// NewOperationAction returns an OperationAction.
func NewOperationAction(destinationAddress string, amountInSats int64) *OperationAction {
	preconditions.CheckNotEmptyf(destinationAddress, "an operation has a destination address")
	preconditions.CheckPositivef(amountInSats, "an operation sends a positive amount")
	return &OperationAction{
		DestinationAddress: destinationAddress,
		AmountInSats:       amountInSats,
	}
}

func (*OperationAction) isSecurityCardAction() {}

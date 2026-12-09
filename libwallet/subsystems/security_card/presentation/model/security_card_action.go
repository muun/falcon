package model

// SecurityCardAction is an action a security card approves. OperationAction is its only variant.
type SecurityCardAction interface {
	isSecurityCardAction()
}

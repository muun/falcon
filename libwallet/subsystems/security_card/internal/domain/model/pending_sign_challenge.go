package model

import (
	"bytes"
	"crypto/sha256"
	"time"

	"github.com/muun/libwallet/platform/preconditions"
)

// pendingSignChallengeLifetime is how long Houston accepts a sign challenge.
const pendingSignChallengeLifetime = 90 * time.Second

// PendingSignChallenge is a sign challenge requested ahead of the tap, with one
// challenge per paired card.
type PendingSignChallenge struct {
	// ActionDigest is the SHA-256 of the request, which identifies the approved action.
	ActionDigest []byte

	// CardChallenges is keyed by short device id in hex. The key is empty for a firmware that
	// reports no short device id.
	CardChallenges map[string]*SecurityCardSignChallengeV3

	// RequestedAt is when the request left, before Houston issued the challenge.
	RequestedAt time.Time
}

// NewPendingSignChallenge returns a pending sign challenge.
func NewPendingSignChallenge(
	actionDigest []byte,
	cardChallenges map[string]*SecurityCardSignChallengeV3,
	requestedAt time.Time,
) *PendingSignChallenge {
	preconditions.CheckStatef(
		len(actionDigest) == sha256.Size,
		"an action digest is %d bytes, got %d",
		sha256.Size,
		len(actionDigest),
	)
	preconditions.CheckStatef(
		len(cardChallenges) > 0,
		"a pending sign challenge holds a challenge for at least one card",
	)
	preconditions.CheckStatef(
		!requestedAt.IsZero(),
		"a pending sign challenge records when it was requested",
	)
	return &PendingSignChallenge{
		ActionDigest:   actionDigest,
		CardChallenges: cardChallenges,
		RequestedAt:    requestedAt,
	}
}

// ApprovesAction reports whether the challenge was requested for the action with actionDigest.
func (c *PendingSignChallenge) ApprovesAction(actionDigest []byte) bool {
	return bytes.Equal(c.ActionDigest, actionDigest)
}

// RemainingLifetime returns how long Houston still accepts the challenge, negative once expired.
func (c *PendingSignChallenge) RemainingLifetime() time.Duration {
	return time.Until(c.RequestedAt.Add(pendingSignChallengeLifetime))
}

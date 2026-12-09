package repository

import (
	"context"
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"fmt"
	"math"
	"sync"
	"time"

	"github.com/go-errors/errors"

	"github.com/muun/libwallet/base/data/storage"
	"github.com/muun/libwallet/platform/observability/logging"
	"github.com/muun/libwallet/subsystems/security_card/internal/domain/model"
)

// The keys the paired card is recorded under: the version it reported and,
// from the firmware that reports one, its short device id.
const (
	keySecurityCardPairedVersion       = "securityCardPairedVersion"
	keySecurityCardPairedShortDeviceID = "securityCardPairedShortDeviceId"
)

// keySecurityCardClientApprovalKeyIndex holds the index of the next key the
// client approves a challenge with.
const keySecurityCardClientApprovalKeyIndex = "securityCardClientApprovalKeyIndex"

// keyPendingSignChallenge holds the pending sign challenge, as a storedPendingSignChallenge.
const keyPendingSignChallenge = "pendingSignChallenge"

// ProtocolRepository owns the client-side state of the Security Cards
// protocol.
// Backed by KeyValueStorage; callers never touch the raw KV API.
//
// clientApprovalKeyIndexMutex makes the read and the write of the client
// approval key index one step.
type ProtocolRepository struct {
	kv                          *storage.KeyValueStorage
	clientApprovalKeyIndexMutex sync.Mutex
}

func NewProtocolRepository(kv *storage.KeyValueStorage) *ProtocolRepository {
	return &ProtocolRepository{kv: kv}
}

// SavePendingPairChallenge persists the challenge atomically. The
// timestamp is captured here so callers don't need to coordinate it.
func (r *ProtocolRepository) SavePendingPairChallenge(serverPubKeyInHex string) error {
	var items = make(map[string]any)
	items[storage.KeyPendingPairChallengeServerPubKeyInHex] = serverPubKeyInHex
	items[storage.KeyPendingPairChallengeReceivedAtUnixMillis] = time.Now().UnixMilli()
	if err := r.kv.SaveBatch(items); err != nil {
		return fmt.Errorf("saving pending pair challenge: %w", err) //nolint:forbidigo // TODO: use errors.Errorf from go-errors for stack traces
	}
	return nil
}

// LoadPendingPairChallenge returns the persisted challenge, or nil if it
// is absent. The two backing keys are written together via SaveBatch in
// SavePendingPairChallenge, so they are either both present or both
// absent. A nil return means "no pending challenge" — callers must
// trigger a refresh before proceeding.
func (r *ProtocolRepository) LoadPendingPairChallenge() (*model.PendingPairChallenge, error) { //nolint:lll // TODO: line too long
	keys := []string{
		storage.KeyPendingPairChallengeServerPubKeyInHex,
		storage.KeyPendingPairChallengeReceivedAtUnixMillis,
	}
	items, err := r.kv.GetBatch(keys)
	if err != nil {
		return nil, fmt.Errorf("loading pending pair challenge: %w", err) //nolint:forbidigo // TODO: use errors.Errorf from go-errors for stack traces
	}

	serverPubKeyHex := items[storage.KeyPendingPairChallengeServerPubKeyInHex]
	receivedAtMillis := items[storage.KeyPendingPairChallengeReceivedAtUnixMillis]

	if serverPubKeyHex == nil || receivedAtMillis == nil {
		return nil, nil
	}
	return &model.PendingPairChallenge{ //nolint:muun_model_constructor // TODO: use NewPendingPairChallenge instead of struct literal
		ServerPubKeyInHex:  serverPubKeyHex.(string),
		ReceivedAtInMillis: receivedAtMillis.(int64),
	}, nil
}

// ClearPendingPairChallenge wipes the persisted challenge once it has
// been consumed (success) or the attempt failed. Errors are ignored on
// purpose: if Delete fails, the next SavePendingPairChallenge call will
// overwrite the keys anyway.
func (r *ProtocolRepository) ClearPendingPairChallenge() {
	// TODO: DeleteBatch or a transaction should be used here to
	// delete all items at the same time. It is not a bug now.
	_ = r.kv.Delete(storage.KeyPendingPairChallengeServerPubKeyInHex)
	_ = r.kv.Delete(storage.KeyPendingPairChallengeReceivedAtUnixMillis)
}

// SavePendingSignChallenge replaces the stored pending sign challenge.
func (r *ProtocolRepository) SavePendingSignChallenge(
	ctx context.Context,
	challenge *model.PendingSignChallenge,
) error {
	if err := ctx.Err(); err != nil {
		return err
	}

	stored := storedPendingSignChallenge{
		ActionDigestInHex:     hex.EncodeToString(challenge.ActionDigest),
		CardChallenges:        make([]storedCardSignChallenge, 0, len(challenge.CardChallenges)),
		RequestedAtUnixMillis: challenge.RequestedAt.UnixMilli(),
	}
	for shortDeviceIDInHex, cardChallenge := range challenge.CardChallenges {
		stored.CardChallenges = append(
			stored.CardChallenges,
			newStoredCardSignChallenge(shortDeviceIDInHex, cardChallenge),
		)
	}

	serializedChallenge, err := json.Marshal(stored)
	if err != nil {
		return errors.Errorf("encoding pending sign challenge: %w", err)
	}
	err = r.kv.Save(keyPendingSignChallenge, string(serializedChallenge))
	if err != nil {
		return errors.Errorf("saving pending sign challenge: %w", err)
	}
	return nil
}

// LoadPendingSignChallenge returns the pending sign challenge, or nil when none is stored.
// It does not check its age. An entry it cannot read is dropped and loads as none.
func (r *ProtocolRepository) LoadPendingSignChallenge(
	ctx context.Context,
) (*model.PendingSignChallenge, error) {
	if err := ctx.Err(); err != nil {
		return nil, err
	}

	value, err := r.kv.Get(keyPendingSignChallenge)
	if err != nil {
		return nil, errors.Errorf("loading pending sign challenge: %w", err)
	}
	if value == nil {
		return nil, nil
	}
	serializedChallenge, ok := value.(string)
	if !ok {
		return r.dropUnreadablePendingSignChallenge(
			ctx, errors.New("unexpected pending sign challenge storage type"),
		)
	}

	var stored storedPendingSignChallenge
	err = json.Unmarshal([]byte(serializedChallenge), &stored)
	if err != nil {
		return r.dropUnreadablePendingSignChallenge(
			ctx, errors.Errorf("decoding pending sign challenge: %w", err),
		)
	}
	challenge, err := stored.toModel()
	if err != nil {
		return r.dropUnreadablePendingSignChallenge(ctx, err)
	}
	return challenge, nil
}

// ClearPendingSignChallenge deletes the pending sign challenge, if one is
// stored.
func (r *ProtocolRepository) ClearPendingSignChallenge(ctx context.Context) error {
	if err := ctx.Err(); err != nil {
		return err
	}

	err := r.kv.Delete(keyPendingSignChallenge)
	if err != nil {
		return errors.Errorf("deleting pending sign challenge: %w", err)
	}
	return nil
}

// SavePairedCard records the card the sign flow paired with, in place of
// whichever card was recorded before.
// It also drops the pending sign challenge, which the new pairing invalidates.
func (r *ProtocolRepository) SavePairedCard(card *model.PairedCard) error {
	items := map[string]any{
		keySecurityCardPairedVersion:       card.Version,
		keySecurityCardPairedShortDeviceID: card.ShortDeviceIDInHex,
		// nil clears the key.
		keyPendingSignChallenge: nil,
	}
	if err := r.kv.SaveBatch(items); err != nil {
		return errors.Errorf("saving paired card: %w", err)
	}
	return nil
}

// LoadPairedCard returns the card the sign flow last paired with, or nil
// when none is recorded.
//
// A card recorded before the short device id was, has a version and no id.
// It comes back with an empty id, so a card that reports one pairs once
// more and is recorded whole.
func (r *ProtocolRepository) LoadPairedCard() (*model.PairedCard, error) {
	items, err := r.kv.GetBatch([]string{
		keySecurityCardPairedVersion,
		keySecurityCardPairedShortDeviceID,
	})
	if err != nil {
		return nil, errors.Errorf("loading paired card: %w", err)
	}

	version, ok := items[keySecurityCardPairedVersion].(string)
	if !ok {
		return nil, nil
	}
	shortDeviceIDInHex, _ := items[keySecurityCardPairedShortDeviceID].(string)
	return model.NewPairedCard(version, shortDeviceIDInHex), nil
}

// GetAndIncrementClientApprovalKeyIndex returns the index of the key to
// approve the next challenge with, and stores that index plus one, so the
// approval after it signs with another key. Indices start at 0.
//
// Calls that overlap never get the same index, so no two approvals sign with
// the same key.
//
// The next index is stored as an int32, so the last index handed out is
// 2^31 - 2, and the call after it fails.
func (r *ProtocolRepository) GetAndIncrementClientApprovalKeyIndex(
	ctx context.Context,
) (uint32, error) {
	r.clientApprovalKeyIndexMutex.Lock()
	defer r.clientApprovalKeyIndexMutex.Unlock()

	if err := ctx.Err(); err != nil {
		return 0, err
	}

	storedIndex, err := r.kv.Get(keySecurityCardClientApprovalKeyIndex)
	if err != nil {
		return 0, errors.Errorf("loading client approval key index: %w", err)
	}

	// Nothing stored means no index was handed out yet, so the first is 0.
	var index int32 = 0
	if storedIndex != nil {
		index = storedIndex.(int32)
	}
	if index == math.MaxInt32 {
		return 0, errors.New("client approval key indices ran out")
	}

	err = r.kv.Save(keySecurityCardClientApprovalKeyIndex, index+1)
	if err != nil {
		return 0, errors.Errorf("saving client approval key index: %w", err)
	}
	return uint32(index), nil
}

// dropUnreadablePendingSignChallenge deletes an entry Load cannot read and loads it as none:
// keeping it would fail every sign until the next pairing, and it caches a challenge that lives
// 90 s at most.
func (r *ProtocolRepository) dropUnreadablePendingSignChallenge(
	ctx context.Context,
	cause error,
) (*model.PendingSignChallenge, error) {
	logging.Error(ctx, "Dropping an unreadable pending sign challenge", "error", cause)
	err := r.kv.Delete(keyPendingSignChallenge)
	if err != nil {
		return nil, errors.Errorf("deleting unreadable pending sign challenge: %w", err)
	}
	return nil, nil
}

// storedPendingSignChallenge is the JSON stored under keyPendingSignChallenge.
type storedPendingSignChallenge struct {
	ActionDigestInHex     string                    `json:"actionDigestInHex"`
	CardChallenges        []storedCardSignChallenge `json:"cardChallenges"`
	RequestedAtUnixMillis int64                     `json:"requestedAtUnixMillis"`
}

// toModel decodes the challenge, refusing what Save never writes.
func (c storedPendingSignChallenge) toModel() (*model.PendingSignChallenge, error) {
	actionDigest, err := hex.DecodeString(c.ActionDigestInHex)
	if err != nil {
		return nil, errors.Errorf("decoding stored action digest: %w", err)
	}
	if len(actionDigest) != sha256.Size {
		return nil, errors.Errorf("stored action digest is %d bytes", len(actionDigest))
	}
	if len(c.CardChallenges) == 0 {
		return nil, errors.New("stored pending sign challenge holds no card challenge")
	}

	cardChallenges := make(
		map[string]*model.SecurityCardSignChallengeV3,
		len(c.CardChallenges),
	)
	for _, storedCardChallenge := range c.CardChallenges {
		cardChallenge, err := storedCardChallenge.toModel()
		if err != nil {
			return nil, err
		}
		cardChallenges[storedCardChallenge.ShortDeviceIDInHex] = cardChallenge
	}

	return model.NewPendingSignChallenge(
		actionDigest,
		cardChallenges,
		time.UnixMilli(c.RequestedAtUnixMillis),
	), nil
}

// storedCardSignChallenge is one card's challenge, with its bytes in hex.
type storedCardSignChallenge struct {
	ShortDeviceIDInHex   string `json:"shortDeviceIdInHex"`
	ServerPublicKeyInHex string `json:"serverPublicKeyInHex"`
	CallCounter          uint32 `json:"callCounter"`
	Index                uint16 `json:"index"`
	ReasonInHex          string `json:"reasonInHex"`
	MACInHex             string `json:"macInHex"`
}

func newStoredCardSignChallenge(
	shortDeviceIDInHex string,
	challenge *model.SecurityCardSignChallengeV3,
) storedCardSignChallenge {
	return storedCardSignChallenge{
		ShortDeviceIDInHex:   shortDeviceIDInHex,
		ServerPublicKeyInHex: hex.EncodeToString(challenge.ServerPublicKey),
		CallCounter:          challenge.CallCounter,
		Index:                challenge.Index,
		ReasonInHex:          hex.EncodeToString(challenge.Reason),
		MACInHex:             hex.EncodeToString(challenge.MAC),
	}
}

// toModel decodes the challenge and validates its sizes.
func (c storedCardSignChallenge) toModel() (*model.SecurityCardSignChallengeV3, error) {
	serverPublicKey, err := hex.DecodeString(c.ServerPublicKeyInHex)
	if err != nil {
		return nil, errors.Errorf("decoding stored server public key: %w", err)
	}
	reason, err := hex.DecodeString(c.ReasonInHex)
	if err != nil {
		return nil, errors.Errorf("decoding stored reason: %w", err)
	}
	mac, err := hex.DecodeString(c.MACInHex)
	if err != nil {
		return nil, errors.Errorf("decoding stored mac: %w", err)
	}
	return model.NewSecurityCardSignChallengeV3(
		serverPublicKey,
		c.CallCounter,
		c.Index,
		reason,
		mac,
	)
}

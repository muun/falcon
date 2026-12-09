package test

import (
	"testing"

	"github.com/btcsuite/btcd/btcutil/hdkeychain"
	"github.com/btcsuite/btcd/chaincfg"
	"github.com/stretchr/testify/require"

	"github.com/muun/libwallet/base/domain/cryptography/hd_keys"
)

func TestSecurityCardClientApprovalKeyPathNamesTheKeyAtIndex(t *testing.T) {
	require.Equal(
		t,
		"m/schema:1'/recovery:1'/cards:5/7",
		hd_keys.SecurityCardClientApprovalKeyPath(7),
	)
}

func TestSecurityCardClientApprovalKeyPathDerivesTheSameKeyPrivateAndPublic(t *testing.T) {
	basePrivateKey := newBasePrivateKey(t)
	path := hd_keys.SecurityCardClientApprovalKeyPath(hdkeychain.HardenedKeyStart - 1)

	approvalPrivateKey, err := basePrivateKey.DeriveTo(path)
	require.NoError(t, err)
	approvalPublicKey, err := basePrivateKey.PublicKey().DeriveTo(path)
	require.NoError(t, err)

	require.Equal(t, approvalPrivateKey.PublicKey().String(), approvalPublicKey.String())
}

func TestSecurityCardClientApprovalKeyPathGivesEachIndexItsOwnKey(t *testing.T) {
	basePublicKey := newBasePrivateKey(t).PublicKey()

	firstKey, err := basePublicKey.DeriveTo(hd_keys.SecurityCardClientApprovalKeyPath(0))
	require.NoError(t, err)
	firstECKey, err := firstKey.ECPubKey()
	require.NoError(t, err)
	secondKey, err := basePublicKey.DeriveTo(hd_keys.SecurityCardClientApprovalKeyPath(1))
	require.NoError(t, err)
	secondECKey, err := secondKey.ECPubKey()
	require.NoError(t, err)

	// The extended keys would differ by their child number even if the keys
	// were the same, so the EC keys are what is compared.
	require.NotEqual(t, firstECKey.SerializeCompressed(), secondECKey.SerializeCompressed())
}

func TestSecurityCardClientApprovalKeyPathDoesNotDeriveAHardenedIndex(t *testing.T) {
	basePrivateKey := newBasePrivateKey(t)
	path := hd_keys.SecurityCardClientApprovalKeyPath(hdkeychain.HardenedKeyStart)

	_, err := basePrivateKey.DeriveTo(path)
	require.ErrorContains(t, err, "is not a valid level")
	_, err = basePrivateKey.PublicKey().DeriveTo(path)
	require.ErrorContains(t, err, "is not a valid level")
}

// newBasePrivateKey returns a key at the base path, derived from a fixed seed.
func newBasePrivateKey(t *testing.T) *hd_keys.HDPrivateKey {
	t.Helper()

	masterKey, err := hd_keys.NewHDPrivateKeyFromSeed(
		make([]byte, 32),
		&chaincfg.RegressionNetParams,
	)
	require.NoError(t, err)

	basePrivateKey, err := masterKey.DeriveTo(hd_keys.SchemaBasePath)
	require.NoError(t, err)

	return basePrivateKey
}

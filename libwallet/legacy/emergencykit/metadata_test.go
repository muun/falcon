package emergencykit

import (
	"testing"

	"github.com/stretchr/testify/require"
)

var someMetadata = Metadata{
	Version:       1,
	BirthdayBlock: 12345,

	EncryptedKeys: []*MetadataKey{
		{
			DhPubKey:         "0338c52ecbb886ab45de31120c76888da73437e3d6e81510f56d3746399f0fef52",
			EncryptedPrivKey: "d0a801c1923663295892e9a9a0bfc770abcb00c20e7cef28e2d743c96b441e677c875e8d6495afb8362aba886ae9ee346c62e82758f5b5ba9a70f61957529255", //nolint:lll
			Salt:             "d579c14c61365bc0",
		},
	},

	OutputDescriptors: []string{
		"sh(wsh(multi(2, 89a1749c/1'/1'/0/*, 77e21d45/1'/1'/0/*)))#0wp4hp36",
	},
}

// TestReadLegacyMetadata checks that kits exported by the retired HTML generator remain readable
// by our reader for future updates.
// TestGenerateEmergencyKitPDFEmbedsReadableMetadata in emergency_kit_suite_test.go covers embedding
// metadata in newly generated Go kits and reading it back.
func TestReadLegacyMetadata(t *testing.T) {
	reader := MetadataReader{SrcFile: "testdata/legacy_emergency_kit.pdf"}
	metadata, err := reader.ReadMetadata()
	require.NoError(t, err)
	require.Equal(t, &someMetadata, metadata)
}

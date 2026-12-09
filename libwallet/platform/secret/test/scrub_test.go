package test

import (
	"testing"

	"github.com/stretchr/testify/require"

	"github.com/muun/libwallet/platform/secret"
)

const (
	// xprv and xpub are the master keys of BIP32 test vector 1.
	xprv = "xprv9s21ZrQH143K3QTDL4LXw2F7HEK3wJUD2nW2nRk4stbPy6cq3jPPqjiChkV" +
		"vvNKmPGJxWUtg6LnF5kejMRNNU3TGtRBeJgk33yuGBxrMPHi"
	xpub = "xpub661MyMwAqRbcFtXgS5sYJABqqG9YLmC4Q1Rdap9gSE8NqtwybGhePY2gZ29" +
		"ESFjqJoCu1Rupje8YtGqsefD265TMg7usUDFdp6W1EGMcet8"
	tprv = "tprv8ZgxMBicQKsPd9TeAdPADNnSyH9SSUUbTVeFszDE23Ki6TBB5nCefAdHkK8" +
		"Fm3qMQR6sHwA56zqRmKmxnHk37JkiFzvncDqoKmPWubu7hDF"

	recoveryCode       = "LA2Y-MXQ4-5RBN-EZ7K-8VUD-PCH3-STW9-JF4A"
	legacyRecoveryCode = "AB2Y-MXQ4-5RBN-EZ7K-8VUD-PCH3-STW9-JF4A"
)

func TestScrub(t *testing.T) {
	tests := []struct {
		name  string
		value string
		want  string
	}{
		{
			name:  "extended private key",
			value: "failed to derive " + xprv + ": bad path",
			want:  "failed to derive <scrubbed secret>: bad path",
		},
		{
			name:  "testnet extended private key",
			value: `{"key":"` + tprv + `"}`,
			want:  `{"key":"<scrubbed secret>"}`,
		},
		{
			name:  "cut extended private key",
			value: "key " + xprv[:30] + "...",
			want:  "key <scrubbed secret>...",
		},
		{
			name:  "recovery code",
			value: "code=" + recoveryCode + " rejected",
			want:  "code=<scrubbed secret> rejected",
		},
		{
			name:  "legacy recovery code",
			value: legacyRecoveryCode,
			want:  "<scrubbed secret>",
		},
		{
			name:  "every occurrence",
			value: xprv + " " + recoveryCode + " " + tprv,
			want:  "<scrubbed secret> <scrubbed secret> <scrubbed secret>",
		},
		{
			name:  "the word xprv",
			value: "expected an xprv, got an xpub",
			want:  "expected an xprv, got an xpub",
		},
		{
			name:  "extended public key",
			value: xpub,
			want:  xpub,
		},
		{
			name:  "seven groups",
			value: "LA2Y-MXQ4-5RBN-EZ7K-8VUD-PCH3-STW9",
			want:  "LA2Y-MXQ4-5RBN-EZ7K-8VUD-PCH3-STW9",
		},
		{
			name:  "uuid",
			value: "session 9f8b3c2e-1d4a-4f6b-8e7c-2a1b3c4d5e6f",
			want:  "session 9f8b3c2e-1d4a-4f6b-8e7c-2a1b3c4d5e6f",
		},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			require.Equal(t, tt.want, secret.Scrub(tt.value))
		})
	}
}

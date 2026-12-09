package secret

import (
	"regexp"
	"strings"
)

// ScrubbedPlaceholder is what Scrub prints in place of a secret. It differs from Placeholder, so
// searching logs and error reports for it finds the secrets that got past their guards.
const ScrubbedPlaceholder = "<scrubbed secret>"

// recoveryCodeCharacters is the recovery code alphabet, legacy codes included.
const recoveryCodeCharacters = "[ABCDEFHJKLMNPQRSTUVWXYZ2345789]"

// scrubbedPattern matches a BIP32 extended private key (xprv, tprv and their SLIP-132 variants),
// whole or cut after at least 20 characters, and a recovery code: 8 dash-separated groups of 4.
var scrubbedPattern = regexp.MustCompile(
	`[tuvxyzUVYZ]prv[1-9A-HJ-NP-Za-km-z]{20,}` +
		`|` + recoveryCodeCharacters + `{4}(?:-` + recoveryCodeCharacters + `{4}){7}`,
)

// Scrub returns s with every extended private key and recovery code replaced by
// ScrubbedPlaceholder. Raw and hex-encoded secrets have no recognizable shape and pass through.
func Scrub(s string) string {
	if !strings.Contains(s, "prv") && strings.Count(s, "-") < 7 {
		return s
	}
	return scrubbedPattern.ReplaceAllString(s, ScrubbedPlaceholder)
}

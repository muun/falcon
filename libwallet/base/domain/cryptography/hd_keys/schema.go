package hd_keys

import "fmt"

// SchemaBasePath is the derivation path every wallet key derives from: the
// base keys sit there and address paths hang below it.
const SchemaBasePath = "m/schema:1'/recovery:1'"

// SecurityCardClientApprovalKeyPath returns the path of the key at index that
// the client signs a security card challenge approval with. Each approval takes
// the next index.
//
// The keys are non-hardened children of the base key, so Houston derives their
// public halves from the user's base public key, which it already holds,
// without the client registering them. Index 5 is the first child of the base
// key no other branch uses.
//
// The index is written without the hardened mark, and a path level holds 31
// bits, so the path for an index of 2^31 or more does not derive.
func SecurityCardClientApprovalKeyPath(index uint32) string {
	return fmt.Sprintf("%s/cards:5/%d", SchemaBasePath, index)
}

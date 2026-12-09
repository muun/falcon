package hdkeychain

type ExtendedKey struct{ key []byte }

func (k *ExtendedKey) String() string { return string(k.key) }

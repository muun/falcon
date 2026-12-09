package secp256k1

type PrivateKey struct{ key [32]byte }

func (p *PrivateKey) Serialize() []byte { return p.key[:] }

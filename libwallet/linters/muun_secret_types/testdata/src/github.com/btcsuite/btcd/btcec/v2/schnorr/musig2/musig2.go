package musig2

type Nonces struct{ SecNonce [97]byte }

type Context struct{ signingKey [32]byte }

type Session struct{ localNonces *Nonces }

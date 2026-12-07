package clockwork_escrow

import (
	"chain"
	"testing"

	"gno.land/p/nt/uassert/v0"
	"gno.land/p/nt/urequire/v0"
)

// Tests behind the two REVIEW.md items about unsafe.OriginSend and guard
// callbacks. Each one checks that a refusal leaves the deal as it was.

const msgDirect = "escrow: deposit must be a direct call"

// A realm in the call path could keep the -send coins and still forward the
// call (effective-gno.md, "Verifying inbound Coin payments"). Here the buyer
// IS the wrapper realm, so role and guard would both pass: only the
// IsUserCall check in requireSent stops it. The refusal is the same whatever
// the envelope holds, so requireSent fails before it reads OriginSend.
func TestDepositRefusedFromRealmCaller(cur realm, t *testing.T) {
	const wrapper = "gno.land/r/evil/wrapper"
	noCoins()
	testing.SetRealm(testing.NewUserRealm(seller))
	id := Open(cross(cur), chain.PackageAddress(wrapper), price)
	realmBefore := balance(realmAdr)

	for _, sent := range []chain.Coins{ugnot(price), ugnot(price - 1), nil} {
		testing.SetOriginSend(sent)
		testing.SetRealm(testing.NewCodeRealm(wrapper))
		uassert.AbortsWithMessage(t, cur, msgDirect, func() { Transition(cross(cur), id, "deposit", 0) })
	}
	noCoins()
	state, ver, flagged := DealState(id)
	uassert.Equal(t, "open", state)
	uassert.Equal(t, 0, ver)
	uassert.False(t, flagged)
	uassert.Equal(t, realmBefore, balance(realmAdr))
}

// The same deposit as a direct user call with the exact amount goes through.
func TestDepositDirectUserExactAmountPasses(cur realm, t *testing.T) {
	noCoins()
	testing.SetRealm(testing.NewUserRealm(seller))
	id := Open(cross(cur), buyer, price)

	testing.SetRealm(testing.NewUserRealm(buyer))
	pay()
	uassert.Equal(t, "ok v1", Transition(cross(cur), id, "deposit", 0))
	noCoins()
	state, ver, _ := DealState(id)
	uassert.Equal(t, "funded", state)
	uassert.Equal(t, 1, ver)
}

// The guard path in p/clockwork is live: buyerOnly is set on release by this
// realm (escrow.gno:43). The seller owns the deal, so the participant role
// check passes and the refusal comes from the guard. Nothing moves; the buyer then
// releases through the same guard.
func TestGuardLiveSellerReleaseRefusedByBuyerOnly(cur realm, t *testing.T) {
	noCoins()
	testing.SetRealm(testing.NewUserRealm(seller))
	id := Open(cross(cur), buyer, price)
	testing.SetRealm(testing.NewUserRealm(buyer))
	pay()
	Transition(cross(cur), id, "deposit", 0)
	noCoins()
	testing.SetRealm(testing.NewUserRealm(seller))
	Transition(cross(cur), id, "deliver", 1)
	sellerBefore, realmBefore := balance(seller), balance(realmAdr)

	tr, ok := escrow.TransitionByName("release")
	urequire.True(t, ok)
	uassert.Equal(t, "participant", tr.Role, "the owner passes the participant role")

	testing.SetRealm(testing.NewUserRealm(seller))
	uassert.AbortsWithMessage(t, cur, msgGuard, func() { Transition(cross(cur), id, "release", 2) })
	state, ver, flagged := DealState(id)
	uassert.Equal(t, "delivered", state)
	uassert.Equal(t, 2, ver)
	uassert.False(t, flagged)
	uassert.Equal(t, sellerBefore, balance(seller))
	uassert.Equal(t, realmBefore, balance(realmAdr))

	testing.SetRealm(testing.NewUserRealm(buyer))
	uassert.Equal(t, "ok v3", Transition(cross(cur), id, "release", 2))
	uassert.Equal(t, sellerBefore+price, balance(seller))
}

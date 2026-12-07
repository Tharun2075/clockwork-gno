package clockwork_v2

import (
	"strings"
	"testing"

	"gno.land/p/nt/uassert/v0"
	"gno.land/p/nt/urequire/v0"
)

// These tests cover the review checklist on clockwork_v2: who may call what
// (owner, participant, stranger), the stale-version flag and both Resolve
// branches, and the links a tester clicks on the home and instance pages.

const anyTransitions = "submit: draft > review @any; publish: review > published @owner; drop: review > dropped"

// The owner holds the participant role too, so it can fire a participant move.
func TestOwnerFiresParticipantTransition(cur realm, t *testing.T) {
	testing.SetRealm(testing.NewUserRealm(alice))
	id := newReview(cur)
	testing.SetRealm(testing.NewUserRealm(alice))
	uassert.Equal(t, "ok v1", Transition(cross(cur), id, "submit", 0))
	state, version, _ := InstanceState(id)
	uassert.Equal(t, "review", state)
	uassert.Equal(t, 1, version)
}

// A participant cannot fire an owner move; the call aborts and writes nothing.
func TestParticipantCannotFireOwnerTransition(cur realm, t *testing.T) {
	testing.SetRealm(testing.NewUserRealm(alice))
	id := newReview(cur)
	testing.SetRealm(testing.NewUserRealm(bob))
	Transition(cross(cur), id, "submit", 0)
	uassert.AbortsWithMessage(t, cur, "clockwork: caller lacks the required role", func() {
		Transition(cross(cur), id, "publish", 1)
	})
	state, version, flagged := InstanceState(id)
	uassert.Equal(t, "review", state)
	uassert.Equal(t, 1, version)
	uassert.False(t, flagged)
}

// A stranger may fire an "any" move, but a stale stranger call aborts and
// never flags an instance it does not belong to.
func TestStrangerOnAnyTransition(cur realm, t *testing.T) {
	testing.SetRealm(testing.NewUserRealm(alice))
	wfID := CreateWorkflow(cross(cur), "Open review", reviewStates, anyTransitions)
	id := StartInstance(cross(cur), wfID, bob.String())

	testing.SetRealm(testing.NewUserRealm(carol))
	uassert.AbortsContains(t, cur, "clockwork: version conflict", func() {
		Transition(cross(cur), id, "submit", 5)
	})
	_, _, flagged := InstanceState(id)
	uassert.False(t, flagged, "a stranger cannot flag the instance")

	uassert.Equal(t, "ok v1", Transition(cross(cur), id, "submit", 0))
	uassert.AbortsWithMessage(t, cur, "clockwork: caller lacks the required role", func() {
		Transition(cross(cur), id, "drop", 1)
	})
}

// Neither a stranger nor a participant can resolve; the flag stays set.
func TestOnlyOwnerResolves(cur realm, t *testing.T) {
	testing.SetRealm(testing.NewUserRealm(alice))
	id := newReview(cur)
	testing.SetRealm(testing.NewUserRealm(bob))
	Transition(cross(cur), id, "submit", 0)
	res := Transition(cross(cur), id, "drop", 0)
	uassert.True(t, strings.HasPrefix(res, "conflict: "), res)

	testing.SetRealm(testing.NewUserRealm(carol))
	uassert.AbortsWithMessage(t, cur, "clockwork: only the instance owner can resolve", func() {
		Resolve(cross(cur), id, "", 1)
	})
	testing.SetRealm(testing.NewUserRealm(bob))
	uassert.AbortsWithMessage(t, cur, "clockwork: only the instance owner can resolve", func() {
		Resolve(cross(cur), id, "", 1)
	})
	_, _, flagged := InstanceState(id)
	uassert.True(t, flagged)
}

// Resolve branch "": the instance stays where it is, the version goes up and
// the flag is cleared; the log says so.
func TestResolveStayBranch(cur realm, t *testing.T) {
	testing.SetRealm(testing.NewUserRealm(alice))
	id := newReview(cur)
	testing.SetRealm(testing.NewUserRealm(bob))
	Transition(cross(cur), id, "submit", 0)
	Transition(cross(cur), id, "drop", 0) // stale: flags

	testing.SetRealm(testing.NewUserRealm(alice))
	uassert.Equal(t, "ok v2", Resolve(cross(cur), id, "", 1))
	state, version, flagged := InstanceState(id)
	uassert.Equal(t, "review", state)
	uassert.Equal(t, 2, version)
	uassert.False(t, flagged)
	page := Render("i/" + id)
	uassert.True(t, strings.Contains(page, "resolve: stay in review"), page)

	// Back to normal: the participant can move it again at the new version.
	testing.SetRealm(testing.NewUserRealm(bob))
	uassert.Equal(t, "ok v3", Transition(cross(cur), id, "drop", 2))
}

// Resolve with a branch: the owner moves the instance along that transition,
// even one whose role is participant.
func TestResolveTransitionBranch(cur realm, t *testing.T) {
	testing.SetRealm(testing.NewUserRealm(alice))
	id := newReview(cur)
	testing.SetRealm(testing.NewUserRealm(bob))
	Transition(cross(cur), id, "submit", 0)
	Transition(cross(cur), id, "submit", 0) // stale: flags

	testing.SetRealm(testing.NewUserRealm(alice))
	uassert.Equal(t, "ok v2", Resolve(cross(cur), id, "drop", 1))
	state, version, flagged := InstanceState(id)
	uassert.Equal(t, "dropped", state)
	uassert.Equal(t, 2, version)
	uassert.False(t, flagged)
	page := Render("i/" + id)
	uassert.True(t, strings.Contains(page, "resolve via **drop**: review → dropped"), page)
	uassert.True(t, strings.Contains(page, "This instance is finished."))
}

// A bad branch aborts and leaves the instance flagged.
func TestResolveRejectsBadBranch(cur realm, t *testing.T) {
	testing.SetRealm(testing.NewUserRealm(alice))
	id := newReview(cur)
	testing.SetRealm(testing.NewUserRealm(bob))
	Transition(cross(cur), id, "submit", 0)
	Transition(cross(cur), id, "drop", 0) // stale: flags

	testing.SetRealm(testing.NewUserRealm(alice))
	uassert.AbortsWithMessage(t, cur, "clockwork: unknown transition", func() {
		Resolve(cross(cur), id, "vanish", 1)
	})
	uassert.AbortsWithMessage(t, cur, "clockwork: transition not allowed from current state", func() {
		Resolve(cross(cur), id, "submit", 1)
	})
	uassert.AbortsWithMessage(t, cur, "clockwork: negative version", func() {
		Resolve(cross(cur), id, "", -1)
	})
	state, version, flagged := InstanceState(id)
	uassert.Equal(t, "review", state)
	uassert.Equal(t, 1, version)
	uassert.True(t, flagged)
}

// A flagged instance offers the owner both Resolve branches as links, and the
// home list marks it.
func TestRenderNeedsReviewOffersBranches(cur realm, t *testing.T) {
	testing.SetRealm(testing.NewUserRealm(alice))
	id := newReview(cur)
	testing.SetRealm(testing.NewUserRealm(bob))
	Transition(cross(cur), id, "submit", 0)
	Transition(cross(cur), id, "drop", 0) // stale: flags

	page := Render("i/" + id)
	uassert.True(t, strings.Contains(page, "**Needs review.**"), page)
	uassert.True(t, strings.Contains(page, "[stay in review]("), page)
	uassert.True(t, strings.Contains(page, "func=Resolve&branch=&expectedVersion=1&instanceID="+id), page)
	uassert.True(t, strings.Contains(page, "[drop to dropped]("), page)
	uassert.True(t, strings.Contains(page, "func=Resolve&branch=drop&expectedVersion=1&instanceID="+id), page)
	uassert.True(t, strings.Contains(page, "conflict on **drop** (stale version), flagged in review"), page)

	home := Render("")
	uassert.True(t, strings.Contains(home, "]("+instancePath(id)+"): Article review, state **review**, v1 (needs review)"), home)
	uassert.True(t, strings.Contains(Render("i/"+id+"/svg"), "needs review by its owner"))
}

// Every link in the Try-it block is absolute: a web URL or this realm's path.
func TestRenderTryItLinksAbsolute(t *testing.T) {
	urequire.True(t, strings.HasPrefix(home(), "/r/"), home())
	urequire.True(t, strings.HasSuffix(home(), "/clockwork_v2"), home())
	page := Render("")
	start := strings.Index(page, "## Try it (2 minutes)")
	end := strings.Index(page, "## Started just now")
	urequire.True(t, start >= 0 && end > start)
	block := page[start:end]

	links := strings.Split(block, "](")[1:]
	uassert.Equal(t, 3, len(links), block)
	for _, l := range links {
		ok := strings.HasPrefix(l, "https://") || strings.HasPrefix(l, home()+"$help&func=")
		uassert.True(t, ok, "not absolute: "+l[:20])
	}
	uassert.True(t, strings.Contains(block, "]("+home()+"$help&func=StartInstance&participantsCSV=&workflowID="+demoWorkflow+")"), block)
	uassert.True(t, strings.Contains(block, "]("+walletURL+")"))
	uassert.True(t, strings.Contains(block, "]("+faucetURL+")"))
}

// "Started just now" lists the newest instance first, each line an absolute
// link with workflow name, state, version and a short owner address.
func TestRenderStartedJustNowOrder(cur realm, t *testing.T) {
	testing.SetRealm(testing.NewUserRealm(alice))
	first := StartInstance(cross(cur), demoWorkflow, "")
	testing.SetRealm(testing.NewUserRealm(bob))
	second := StartInstance(cross(cur), demoWorkflow, "")
	testing.SetRealm(testing.NewUserRealm(carol))
	third := StartInstance(cross(cur), demoWorkflow, "")

	page := Render("")
	list := page[strings.Index(page, "## Started just now"):strings.Index(page, "## Workflows")]
	i3 := strings.Index(list, "- ["+third+"]("+instancePath(third)+")")
	i2 := strings.Index(list, "- ["+second+"]("+instancePath(second)+")")
	i1 := strings.Index(list, "- ["+first+"]("+instancePath(first)+")")
	uassert.True(t, i3 >= 0 && i3 < i2 && i2 < i1, list)
	uassert.True(t, strings.Contains(list, instancePath(third)+"): Handshake, state **proposed**, v0, started by "+shortAddr(carol)), list)
	uassert.True(t, strings.Contains(page, "## Started just now ("), page)
}

// The instance page links back to the list, its workflow, its large diagram
// and one GnoScan block per log row; the diagram page links back.
func TestRenderInstancePageLinks(cur realm, t *testing.T) {
	testing.SetRealm(testing.NewUserRealm(alice))
	id := newReview(cur)
	testing.SetRealm(testing.NewUserRealm(bob))
	Transition(cross(cur), id, "submit", 0)
	wfID := ""
	state, _, _ := InstanceState(id)
	uassert.Equal(t, "review", state)

	page := Render("i/" + id)
	uassert.True(t, strings.Contains(page, "[Back to the list]("+home()+")"), page)
	wfStart := strings.Index(page, "[Workflow]("+home()+":w/")
	urequire.True(t, wfStart >= 0, page)
	wfID = page[wfStart+len("[Workflow]("+home()+":w/"):]
	wfID = wfID[:strings.Index(wfID, ")")]
	uassert.True(t, strings.Contains(Render("w/"+wfID), "]("+instancePath(id)+")"), "workflow page lists the instance")
	uassert.True(t, strings.Contains(page, "[Diagram only]("+instancePath(id)+"/svg)"), page)

	uassert.True(t, strings.Contains(page, "### On GnoScan"), page)
	uassert.Equal(t, 2, strings.Count(page, "](https://gnoscan.io/block/"), "one block link per log row")
	uassert.True(t, strings.Contains(page, "?chainId=onyx-1), by "+shortAddr(bob)), page)
	uassert.True(t, strings.Contains(page, "func=Transition&expectedVersion=1&instanceID="+id+"&name=drop"), page)

	big := Render("i/" + id + "/svg")
	uassert.True(t, strings.Contains(big, "[Back to the instance]("+instancePath(id)+")"), big)
	uassert.True(t, strings.Contains(big, "[Workflow]("+workflowPath(wfID)+")"), big)
}

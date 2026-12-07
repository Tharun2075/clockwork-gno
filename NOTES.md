# Build notes (phase 1)

Places where the code differs from build/IDIOMS.md, or where a decision was needed.

1. `testing.SetRealm` applies to the frame that calls it (gnovm/tests/stdlibs/testing/context_testing.gno:90).
   A helper like `func as(who address) { testing.SetRealm(...) }` silently does nothing: every
   cross call still sees the test realm itself as the caller. Tests call SetRealm directly.
2. Conflicts do not abort. A panic reverts the whole tx, so the "needs review" flag could never be
   stored. `Transition` therefore stores the flagged instance and returns "conflict: ..." when the
   caller is the owner or a participant. All other refusals (role, wrong state, guard, review lock)
   panic and write nothing.
3. Check order in `Apply`: review lock, transition exists, role, version, from-state, guard.
   The role check runs before the version check so that a stranger cannot lock an instance by
   sending a stale version; on `any` transitions a stale version from a non-member is refused
   without flagging.
4. Guards are Go funcs (the design asks for an optional guard func; an earlier idioms note said data only).
   They receive a `GuardInput` value made of strings, numbers and an address, so a guard cannot
   reach or change the instance. Panics and errors both become `ErrGuardRejected` via a same-realm
   `recover`. Guards can only be set from Go code; `Parse` (used by the registry) never sets one.
5. `ufmt.Errorf` has no `%w` at v1.8.1, so p/ wraps errors with a small `detailError` that has
   `Unwrap`, and `errors.Is` works on every returned error.
6. `runtime.CurrentRealm()` and `runtime.OriginCaller()` exist only in `chain/runtime/unsafe` at
   v1.8.1, which the review guide bans next to `cur realm`. The seeded demo records are owned by
   the namespace address (const `admin`), and tx links use txlink's relative realm.
7. `gno fmt` has no `-l` flag at v1.8.1; `gno fmt -diff ./...` is the clean check (exit 0, no output).
8. The licence does not name a designated Attribution URL. The footer links https://gno.land with
   "Built on" and links the licence text. Confirm the designated URL before submission.

## Phase 2: SVG diagram (2026-12-07)
9. One variadic `append` cannot mix concrete types under an interface slice at v1.8.1
   ("incompatible varg types"); svg.gno appends shapes one per call.
10. `p/nt/svg/v0` writes `Text` unescaped and has no text-anchor attribute: labels go through
    `svgEscape` (sanitize.HTMLEscape), anchoring is CSS via `AddStyle` (keys emitted sorted, so the
    output is deterministic). `Canvas.Render` returns a Markdown image with a base64 data URI;
    gnoweb strips raw `<svg>`.
11. `RenderSVGWidth` scales width/height and keeps the viewBox; /i/<id>/svg uses 1200px.
12. The instance log is now `| ver | move | by | block |` with short addresses, so headers no
    longer wrap one letter per line at 1280px.
13. Local gnodev transactions for screenshots were signed with gnodev's public test1 key in a
    throwaway keybase (deleted after); no project keys were touched.

## Phase 3: r/clockwork_escrow importer realm (2026-12-07)
14. Inbound coins: the review guide flags any `chain/runtime/unsafe` import next to `cur realm`, but
    gno-src says `unsafe.OriginSend()` paired with `cur.Previous().IsUserCall()` is the only way to
    verify a `-send` payment (docs/resources/effective-gno.md "Verifying inbound Coin payments";
    examples r/demo/defi/atomicswap does the same). We follow gno-src: coins.gno imports unsafe for
    OriginSend only, inside `requireSent`, which checks IsUserCall first. scripts/audit.sh allows the
    import only when every `unsafe.*` use is `OriginSend()` and each function that calls it also
    checks `IsUserCall()`; PreviousRealm/CurrentRealm/OriginCaller stay violations.
15. Roles: the seller opens the deal and owns the instance; the buyer is its one participant.
    `deposit` and `release` carry a guard (caller must be the buyer). Because `cw.Resolve` runs guards
    but ignores roles, the seller's review power is limited to "stay" and "refund" (which pays the
    buyer); a seller cannot resolve a deal into funded or released.
16. A stale `deposit` aborts instead of flagging the deal: a stored flag would keep the tx and strand
    the coins sent with it. Other stale calls from members flag the deal as in r/clockwork.
17. p/clockwork's conflict check runs before the from-state check, so a stale call can flag a deal that
    is already released or refunded. Resolving it with "stay" must not pay again: the realm pays only
    while `paid` is false and sets it before the send. TestFlaggedFinishedDealIsNotPaidTwice covers it.
18. Exact amount means one coin, denom ugnot, amount equal to the deal; extra denoms are refused so no
    coin can be stranded. Every other call (Open, deliver, release, refund, Resolve) refuses coins.
19. In unit tests `testing.SetOriginSend` does not move coins; tests `IssueCoins` the price to the
    realm address at deposit time, as the bank module does for `maketx call -send`.
20. p/clockwork's RenderInstance builds a plain `deposit` link without `-send`; the deal page adds its
    own "Deposit as buyer" link with `SetSend(amount+"ugnot")` above it.
21. Judge r3 asked to swap `unsafe.OriginSend` for a banker API. gno v1.8.1 has none that reads the
    coins sent with a call (chain/banker/banker.gno:213-267), so OriginSend stays, paired with
    IsUserCall as effective-gno.md:875-896 shows. `chain/runtime/unsafe/unsafe.gno:55-63` also suggests
    `runtime.AssertOriginCall()`; effective-gno.md:901-905 calls it stricter than needed (it blocks
    MsgRun), and the live realm is not redeployed for it. Proof: TestDepositRefusedFromRealmCaller,
    TestDepositDirectUserExactAmountPasses (r/clockwork_escrow/review_test.gno).
22. Judge r3 called the guard path dead code. It is live: buyerOnly is set on deposit and release in
    r/clockwork_escrow (escrow.gno:43, 62-67). Proof: TestGuardLiveSellerReleaseRefusedByBuyerOnly
    (seller passes the participant role, is refused by the guard, nothing changes).
    `testing.NewCodeRealm` refuses gno.land/e/ paths ("should only be called for Realms"), so the
    maketx-run case is not unit-tested; IsUserCall is false for any non-empty PkgPath either way.

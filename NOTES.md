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
4. Guards are Go funcs (the brief asks for an optional guard func; IDIOMS.md said data only).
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

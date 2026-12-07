# Review checklist

This file goes through the "Review Checklist" in the Gno Contract Review Guide for AI Agents (`docs/resources/gno-ai-contract-review.md` in gnolang/gno at v1.8.1, lines 238-250). Each item names the line or test that proves it. Two items are exceptions to the guide's literal wording; each is ticked with the reason and the tests that prove it is safe.

Scope: `p/clockwork`, `r/clockwork`, `r/clockwork_escrow`. Test names come from `gno test ./... -v` (88 PASS, 0 FAIL, see [docs/test-output.txt](docs/test-output.txt)). `scripts/audit.sh` runs grep checks for the items it can see and prints `audit: 9 files checked, 0 violations`.

## Items

- [x] **Authenticated mutators take `cur realm` and call `cur.IsCurrent()`**
  - `r/clockwork/clockwork.gno:79` (CreateWorkflow), `:97` (StartInstance), `:129` (Transition), `:161` (Resolve).
  - `r/clockwork_escrow/escrow.gno:71` (Open), `:94` (Transition), `:116` (Resolve).
  - The caller is always `cur.Previous().Address()`, never an address argument. Test: `TestCallerIsPreviousRealmNotOrigin`. Audit checks 4 and 5.
  - Note: the repo's `AGENTS.md` line 109 says this guard is always true inside a crossing function. It costs nothing, and the checklist asks for it, so we keep it.

- [x] **No import of `chain/runtime/unsafe` alongside `cur realm` parameters** (one documented exception, proven by test)
  - Holds for `p/clockwork` and `r/clockwork`: neither imports it.
  - `r/clockwork_escrow` imports it (`coins.gno:8`) for one call, `unsafe.OriginSend()` (`coins.gno:25`), because gno v1.8.1 has no other API that reads the coins sent with a call: the `chain/banker` banker only has GetCoins/GetCoin/SendCoins/TotalCoin/IssueCoin/RemoveCoin (`gnovm/stdlibs/chain/banker/banker.gno:213-267`). effective-gno.md, "Verifying inbound Coin payments" (lines 837-896), gives exactly this pattern: `IsUserCall()` first, then `OriginSend()`, kept together, with a `testing.NewCodeRealm()` regression test.
  - We do that: the read sits in one helper (`requireSent`, `coins.gno:18`) whose first check is `cur.Previous().IsUserCall()` (`coins.gno:19`). `PreviousRealm`, `CurrentRealm` and `OriginCaller` are never used. Audit check 3 enforces the pairing.
  - Tests: `TestDepositRefusedFromRealmCaller` (`r/clockwork_escrow/review_test.gno:21`): the buyer is itself a code realm, so role and guard would pass; a deposit from that realm is refused with "deposit must be a direct call" whether the envelope holds the exact amount, a wrong amount or nothing, so the refusal comes before OriginSend is read; deal, version and realm balance are unchanged. `TestDepositDirectUserExactAmountPasses` (`review_test.gno:42`): the same deposit as a direct user call with the exact amount funds the deal. `TestDepositWrongAmountRejected` (`escrow_test.gno:100`): five wrong envelopes from the buyer are refused.

- [x] **Payment-guarded functions use `cur.Previous().IsUserCall()`**
  - `r/clockwork_escrow/coins.gno:19`. Every escrow mutator calls `requireSent` (`escrow.gno:74`, `:102`, `:120`).
  - Tests: `TestDepositOnlyByBuyerDirectly`, `TestDepositWrongAmountRejected`, `TestCallsOtherThanDepositTakeNoCoins`. Audit check 1 (no `IsUser(` anywhere).

- [x] **No exported function returns a pointer to internal mutable state**
  - Realm exports return `string`, `int` or `(string, int, bool)`: `r/clockwork/clockwork.gno:78`, `:96`, `:128`, `:160`, `:183`, `:189`, `:192`; `r/clockwork_escrow/escrow.gno:70`, `:93`, `:115`, `:145`. Audit check 6.

- [x] **No exported function returns a `/p/`-type pointer whose type has mutation methods**
  - The avl trees live in unexported vars (`r/clockwork/clockwork.gno:47-52`; `r/clockwork_escrow/escrow.gno:57-60`) and are never returned. Audit check 6.

- [x] **No exported `/p/`-struct field is itself a pointer to a type with mutation methods**
  - The exported types in `p/clockwork/clockwork.gno:74-139` (State, GuardInput, Transition, Workflow, Event, Instance) hold only strings, numbers, addresses, slices of values and the `Guard` func. No pointer fields.

- [x] **No method accepts a `func(...)` callback with a `/p/`-typed parameter and invokes it** (one design exception, live and tested)
  - `Transition.Guard` (`p/clockwork/clockwork.gno:105`) has type `Guard`, a `func(GuardInput) error` (`:97`), and `Apply` and `Resolve` call it (`runGuard`, `p/clockwork/clockwork.gno:419-428`). The guide's worry is a callback supplied by an untrusted caller; here none can be.
  - No realm entry point lets a caller supply a guard. `Parse` builds workflows with no guards (`p/clockwork/parse.gno:22`), so `CreateWorkflow` cannot carry one, and no exported realm function takes a `func` or a `Workflow`.
  - The path is live, not dead code: `r/clockwork_escrow` sets its own guard `buyerOnly` (`r/clockwork_escrow/escrow.gno:62-67`) on `deposit` and `release` (`escrow.gno:43`), and every on-chain escrow move runs through it.
  - Tests: `TestGuardLiveSellerReleaseRefusedByBuyerOnly` (`r/clockwork_escrow/review_test.gno:60`): the seller passes the `participant` role but is refused by `buyerOnly` ("guard rejected the transition: only the buyer"), and state, version, review flag and balances stay the same; the buyer then releases through the same guard and the seller is paid. Also `TestReviewCannotFundOrReleaseForSeller` (`escrow_test.gno:225`, guard runs inside `Resolve`), `TestGuardPanicLeavesState`, `TestGuardErrorLeavesState`, `TestResolveRunsGuard` (`p/clockwork`).

- [x] **Interface parameters from external callers are guarded with canonical-type asserts**
  - Not applicable: no exported function takes an interface parameter.

- [x] **No `realm`-typed value in package-level vars, struct fields, or closure captures**
  - `cur` is only used inside the call. Stored records hold addresses (`workflowRec.creator`, `r/clockwork/clockwork.gno:35-45`; `deal`, `r/clockwork_escrow/escrow.gno:50-55`).

- [x] **`/p/`-type fields with callback iterators are unexported**
  - The avl trees are unexported vars or unexported fields (`workflowRec.instances`, `r/clockwork/clockwork.gno:39`). The `cw.Workflow` and `cw.Instance` values sit in unexported fields (`def`, `inst`).

- [x] **Data types holding sensitive state are declared in this realm (`/r/`), not in shared `/p/`**
  - `workflowRec` and `instanceRec` are declared in `r/clockwork/clockwork.gno:35-45`; `deal` (instance, buyer, amount, paid flag) in `r/clockwork_escrow/escrow.gno:50-55`. `p/clockwork` holds only value types and pure functions.

- [x] **`Render` sanitizes path segments, keys, and user-supplied values before writing to output**
  - `sanitize.InlineText` / `sanitize.LinkTitle` in `r/clockwork/render.gno:54-155`, `r/clockwork_escrow/render.gno:56`, `:66`, `p/clockwork/render.gno:16`. SVG labels use `sanitize.HTMLEscape` (`p/clockwork/svg.gno:410`).
  - Tests: `TestRenderEscapesUserNames`, `TestRenderWorkflowEscapesNames`, `TestSVGEscapesLabels`, `TestRenderNeverPanicsOnBadPaths`.

- [x] **Single-denom balance checks use `GetCoin(addr, denom)`, not `GetCoins(addr).AmountOf(denom)`**
  - `r/clockwork_escrow/coins.gno:41`. The denom is the constant `ugnot`, never caller input. Audit check 2 (no `GetCoins(` anywhere).

## How to re-check

```sh
export PATH=$HOME/go/bin:$PATH
gno test ./... -v          # 88 PASS
bash scripts/audit.sh      # audit: 9 files checked, 0 violations
```

`audit.sh` matches text, not syntax, so a clean run is a smoke test, not proof. The items above were also read by hand.

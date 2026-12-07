# clockwork quick start on onyx-1

This guide takes about 10 minutes. Part 1 needs no key and no test coins: it only reads the live realm. Part 2 sends your own transactions.

The live app is `gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_v2` (one link, clicks only: [TRY-IT.md](TRY-IT.md)). The earlier version `.../clockwork` stays live with its own instances.

Tools: `gnokey` from gno v1.8.1 (see [Install](../README.md#install)). `go install` puts it in `$(go env GOPATH)/bin`; if `gnokey version` says "command not found", run `export PATH="$PATH:$(go env GOPATH)/bin"`. Every output in Part 1 is real, copied from a run on 2026-12-07 against clockwork_v2. Lists grow as people use the realm, so yours may be longer.

```sh
R=https://rpc.onyx.testnets.gno.land:443
PKG=gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_v2
EPKG=gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_escrow
```

## Part 1: read the live realm (no key needed)

### 1.1 Is the code live?

```
$ gnokey query vm/qpkgmeta_json -data "gno.land/p/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork" -remote https://rpc.onyx.testnets.gno.land:443
height: 0
data: {"path":"gno.land/p/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork","status":"live","creator":"g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20","height":1679959,"max_deposit":"100000000ugnot"}
```

```
$ gnokey query vm/qpkgmeta_json -data "gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_v2" -remote https://rpc.onyx.testnets.gno.land:443
height: 0
data: {"path":"gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_v2","status":"live","creator":"g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20","height":1683997,"max_deposit":"50000000ugnot"}
```

```
$ gnokey query vm/qpkgmeta_json -data "gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_escrow" -remote https://rpc.onyx.testnets.gno.land:443
height: 0
data: {"path":"gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_escrow","status":"live","creator":"g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20","height":1680185,"max_deposit":"100000000ugnot"}
```

`status` is `live`, `inert` (deployed, not enabled yet) or `absent`.

### 1.2 Read state with vm/qeval

`InstanceState` returns the state, the version and the "needs review" flag. Instance 0000004 was flagged by a stale `reject` (run c in [TEST-RUNS.md](TEST-RUNS.md)); 0000005 is the one made in the walkthrough video.

```
$ gnokey query vm/qeval -data 'gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_v2.InstanceState("0000004")' -remote https://rpc.onyx.testnets.gno.land:443
height: 0
data: ("accepted" string)
(1 int)
(true bool)
```

```
$ gnokey query vm/qeval -data 'gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_v2.InstanceState("0000005")' -remote https://rpc.onyx.testnets.gno.land:443
height: 0
data: ("accepted" string)
(1 int)
(false bool)
```

```
$ gnokey query vm/qeval -data 'gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_escrow.DealState("0000001")' -remote https://rpc.onyx.testnets.gno.land:443
height: 0
data: ("released" string)
(3 int)
(false bool)
```

```
$ gnokey query vm/qeval -data 'gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_v2.WorkflowCount()' -remote https://rpc.onyx.testnets.gno.land:443
height: 0
data: (1 int)
```

This count goes up by one each time someone runs step 2.7.

### 1.3 Read pages with vm/qrender

The same Markdown that gnoweb shows. Each page starts with a diagram as a long base64 data URL; `...` marks the parts cut here.

```
$ gnokey query vm/qrender -data 'gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_v2:i/0000004' -remote https://rpc.onyx.testnets.gno.land:443
height: 0
data: # Clockwork instance
...
## Instance 0000004

Workflow: **Handshake** | State: **Accepted** | Version: **1**

Owner: g18lt7px0unj60c4rf9pf87snq5zxwt7l8n2vnww

**Needs review.** A transition arrived with a stale version. Only the owner can move this instance now, by picking a branch:

- [stay in accepted](/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_v2$help&func=Resolve&branch=&expectedVersion=1&instanceID=0000004)
- [complete to done](/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_v2$help&func=Resolve&branch=complete&expectedVersion=1&instanceID=0000004)

### Log

| ver | move | by | block |
|---|---|---|---|
| 0 | start in proposed | g18lt7…vnww | 1685034 |
| 1 | **accept**: proposed → accepted | g18lt7…vnww | 1685035 |
| 1 | conflict on **reject** (stale version), flagged in accepted | g18lt7…vnww | 1685036 |
...
```

```
$ gnokey query vm/qrender -data 'gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_v2:' -remote https://rpc.onyx.testnets.gno.land:443
height: 0
data: # Clockwork
...
## Started just now (5)

- [0000005](/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_v2:i/0000005): Handshake, state **accepted**, v1, started by g1u729…3g0j, block 1686125
- [0000004](/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_v2:i/0000004): Handshake, state **accepted**, v1 (needs review), started by g18lt7…vnww, block 1685034
- [0000003](/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_v2:i/0000003): Handshake, state **accepted**, v1, started by g1u729…3g0j, block 1684216
- [0000002](/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_v2:i/0000002): Handshake, state **accepted**, v1, started by g15ut5…k5t0, block 1684025
- [0000001](/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_v2:i/0000001): Handshake, state **proposed**, v0, started by g1sg7v…fx20, block 1684004

## Workflows (1)

- [Handshake](/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_v2:w/0000001): 4 states, 3 transitions
...
```

### 1.4 The same pages in a browser

- Registry: https://onyx.testnets.gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_v2
- Instance 0000004 with its diagram and the Needs review links: https://onyx.testnets.gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_v2:i/0000004
- Escrow deal 0000001: https://onyx.testnets.gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_escrow:d/0000001
- The stale `reject` tx that flagged 0000004, on Gnoscan: https://gnoscan.io/transactions/details?txhash=xqY7eflXDRC%2B4ziTuHyO%2FmiNpC2kxKKSa0t8tBN5AoA%3D&chainId=onyx-1

## Part 2: your own transactions

### 2.1 Create a key

```sh
gnokey add mykey
```

gnokey asks for a passphrase twice and prints your address (`g1...`) and 24 words. Write the words down offline; they are the only way to restore the key. Show your address again with `gnokey list`.

### 2.2 Get test GNOT

Open https://faucet.gno.land, pick "Onyx Faucet", paste your g1 address, choose an amount, solve the captcha. Then:

```sh
gnokey query bank/balances/<your g1 address> -remote $R
# data: "100000000ugnot"   (100 GNOT; ugnot is one millionth)
```

Part 2 costs about 2.5 test GNOT in all. Each call pays the 0.03 GNOT fee and also locks a storage deposit for the bytes it writes: about 0.71 GNOT for `StartInstance` and `CreateWorkflow`, about 0.09 GNOT for each `Transition` or `Resolve`. With too little left, the call fails with `insufficient funds` or `insufficient coins`; get more from the faucet and send it again.

The faucet limits requests per IP address. If it refuses, see [Troubleshooting](../README.md#troubleshooting).

### 2.3 Start an instance

The registry ships one workflow, Handshake (id `0000001`): `accept` and `reject` need a participant, `complete` needs the owner. The owner counts as a participant, so you can run every step alone. Pass `""` for no participants, or a comma-separated list of g1 addresses.

```sh
gnokey maketx call -pkgpath $PKG -func StartInstance -args 0000001 -args "" \
  -gas-fee 30000ugnot -gas-wanted 30000000 -chainid onyx-1 -remote $R -broadcast mykey
```

The first line of the output is the new instance id, for example `("0000004" string)`. The output also shows `OK!`, `GAS USED` (about 10M to 13M), `STORAGE FEE` (about 711000ugnot) and `TX HASH`. Paste the hash into Gnoscan with `&chainId=onyx-1`, or into `https://rpc.onyx.testnets.gno.land/tx?hash=0x<hash as hex>`.

### 2.4 Move it

The last argument is the version you last saw. A new instance is at version 0.

```sh
ID=0000004   # your id from 2.3
gnokey maketx call -pkgpath $PKG -func Transition -args $ID -args accept -args 0 \
  -gas-fee 30000ugnot -gas-wanted 30000000 -chainid onyx-1 -remote $R -broadcast mykey
# ("ok v1" string)
gnokey maketx call -pkgpath $PKG -func Transition -args $ID -args complete -args 1 \
  -gas-fee 30000ugnot -gas-wanted 30000000 -chainid onyx-1 -remote $R -broadcast mykey
# ("ok v2" string)
```

### 2.5 Read it back

```sh
gnokey query vm/qeval -data "$PKG.InstanceState(\"$ID\")" -remote $R
# data: ("done" string)
# (2 int)
# (false bool)
gnokey query vm/qrender -data "$PKG:i/$ID" -remote $R
```

Or open `https://onyx.testnets.gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_v2:i/<your id>`.

### 2.6 See a conflict yourself

Start a second instance (2.3), run `accept` at version 0, then send `reject` at version 0 again. The second call does not fail; it returns `("conflict: instance <id> needs review by its owner" string)` and stores the flag. `InstanceState` now ends with `(true bool)`. Clear it as the owner:

```sh
gnokey maketx call -pkgpath $PKG -func Resolve -args $ID -args complete -args 1 \
  -gas-fee 30000ugnot -gas-wanted 30000000 -chainid onyx-1 -remote $R -broadcast mykey
# ("ok v2" string)
```

Use branch `""` to clear the flag and stay in the current state.

### 2.7 Declare your own workflow

```sh
gnokey maketx call -pkgpath $PKG -func CreateWorkflow -args Review \
  -args "draft, review, published*" -args "submit: draft > review; publish: review > published @owner" \
  -gas-fee 30000ugnot -gas-wanted 30000000 -chainid onyx-1 -remote $R -broadcast mykey
# returns the new workflow id; open .../clockwork_v2:w/<id> to see its diagram
```

States: `id`, `id*` (terminal) or `id=Label`; the first one is the initial state. Transitions: `name: from > to @role`, role `owner`, `participant` (default) or `any`.

The registry page also has a "Create a workflow" link that opens gnoweb's call form with these values filled in.


## Quick start re-run (2026-12-07 09:39Z, clean clone, Clockwork team)

A fresh `git clone` of this repo into an empty folder, at commit `10f4b10`, following this page as written. Tools: `gnokey version: develop`, built from gno tag v1.8.1. Chain onyx-1, RPC `https://rpc.onyx.testnets.gno.land:443`.

Steps 2.1 and 2.2 were skipped: the run used a test key that already existed and already held test GNOT, so no new key and no faucet request were needed. Everything else was typed as shown above, with `mykey` replaced by that key's name.

| step | result |
|---|---|
| 1.1 to 1.4 (read only) | every command printed the output shown on this page: three packages live, instance 0000004 `accepted, 1, true`, instance 0000005 `accepted, 1, false`, deal 0000001 `released, 3, false`, `WorkflowCount` 1 |
| 2.3 | new instance **[0000006](https://onyx.testnets.gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_v2:i/0000006)** |
| 2.4 | `ok v1`, then `ok v2` |
| 2.5 | `InstanceState` = `done, 2, false`; the page shows State **Done**, Version **2**, "This instance is finished." and a 3-row log |
| 2.6 | second instance **[0000007](https://onyx.testnets.gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_v2:i/0000007)**: `ok v1`, the stale `reject` returned the conflict text and `InstanceState` ended with `(true bool)`; `Resolve ... complete 1` returned `ok v2`, then `done, 2, false` |
| 2.7 | new workflow **[0000002](https://onyx.testnets.gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_v2:w/0000002)**; `WorkflowCount` is now 2 |

Every transaction of the run. Each RPC link was checked: `Error` is `null` for all 8.

| step | call | returned | block | links |
|---|---|---|---|---|
| 2.3 | `StartInstance 0000001 ""` | `("0000006" string)`, OK | 1686468 | [Gnoscan](https://gnoscan.io/transactions/details?txhash=jyEKhA1FqUbjiEoCm5lYIYiEIH%2F760ZQS2wjr60SukY%3D&chainId=onyx-1), [RPC](https://rpc.onyx.testnets.gno.land/tx?hash=0x8f210a840d45a946e3884a029b9958218884207ffbeb46504b6c23afad12ba46) |
| 2.4 | `Transition 0000006 accept 0` | `("ok v1" string)` | 1686470 | [Gnoscan](https://gnoscan.io/transactions/details?txhash=z0TYDCWWVHJjg%2BqZeL7uCg9%2BPvdu%2B30pfjqaxiFzXaM%3D&chainId=onyx-1), [RPC](https://rpc.onyx.testnets.gno.land/tx?hash=0xcf44d80c259654726383ea9978beee0a0f7e3ef76efb7d297e3a9ac621735da3) |
| 2.4 | `Transition 0000006 complete 1` | `("ok v2" string)` | 1686471 | [Gnoscan](https://gnoscan.io/transactions/details?txhash=QkfO2pr44lkaV5TcJNvmeNefx5KQIxFRM8mRXHavUKU%3D&chainId=onyx-1), [RPC](https://rpc.onyx.testnets.gno.land/tx?hash=0x4247ceda9af8e2591a5794dc24dbe678d79fc7929023115133c9915c76af50a5) |
| 2.6 | `StartInstance 0000001 ""` | `("0000007" string)` | 1686479 | [Gnoscan](https://gnoscan.io/transactions/details?txhash=g9%2BGytLLPV6aq5%2BzIDxCQBJGsx5xROtac5YnQe3U%2BZU%3D&chainId=onyx-1), [RPC](https://rpc.onyx.testnets.gno.land/tx?hash=0x83df86cad2cb3d5e9aab9fb3203c42401246b31e7144eb5a73962741edd4f995) |
| 2.6 | `Transition 0000007 accept 0` | `("ok v1" string)` | 1686482 | [Gnoscan](https://gnoscan.io/transactions/details?txhash=rf5obZkzdIOACEcvPlSh9pUMTw2PtwbrR%2BUqkb1LhNs%3D&chainId=onyx-1), [RPC](https://rpc.onyx.testnets.gno.land/tx?hash=0xadfe686d993374838008472f3e54a1f6950c4f0d8fb706eb47e52a91bd4b84db) |
| 2.6 | `Transition 0000007 reject 0` (stale) | `("conflict: instance 0000007 needs review by its owner" string)` | 1686483 | [Gnoscan](https://gnoscan.io/transactions/details?txhash=FQQB6bX80fZV2%2BNkdiSHRkLZjRqRdiXXfL9p8fYAbLo%3D&chainId=onyx-1), [RPC](https://rpc.onyx.testnets.gno.land/tx?hash=0x150401e9b5fcd1f655dbe3647624874642d98d1a917625d77cbf69f1f6006cba) |
| 2.6 | `Resolve 0000007 complete 1` | `("ok v2" string)` | 1686490 | [Gnoscan](https://gnoscan.io/transactions/details?txhash=md5cngx%2Fuv3EE7tUhcL9%2FmJjrPE1ibqGq8vPEMseIQY%3D&chainId=onyx-1), [RPC](https://rpc.onyx.testnets.gno.land/tx?hash=0x99de5c9e0c7fbafdc413bb5485c2fdfe6263acf13589ba86abcbcf10cb1e2106) |
| 2.7 | `CreateWorkflow Review ...` | `("0000002" string)` | 1686491 | [Gnoscan](https://gnoscan.io/transactions/details?txhash=mbtZEB4Vf6kuksQeM20tIl74WEvQMBunK6IvOj0ny80%3D&chainId=onyx-1), [RPC](https://rpc.onyx.testnets.gno.land/tx?hash=0x99bb59101e157fa92e92c41e336d2d225ef8584bd0301ba72ba22f3a3d27cbcd) |

The key ran short of test GNOT halfway, because the page did not say what Part 2 costs. It was topped up twice with 1 GNOT from another test key (block 1686477: [Gnoscan](https://gnoscan.io/transactions/details?txhash=MLkNb7vNYiYRnb6gJZzS8JOMJCGIFB7BfpuR3uR4X2Q%3D&chainId=onyx-1), [RPC](https://rpc.onyx.testnets.gno.land/tx?hash=0x30b90d6fbbcd6226119dbea0259cd2f0938c242188141ec17e9b91dee4785f64); block 1686487: [Gnoscan](https://gnoscan.io/transactions/details?txhash=xEZRsUz5grvub0NWmqLwfTUXictehgLAO8wlBFsAEpw%3D&chainId=onyx-1), [RPC](https://rpc.onyx.testnets.gno.land/tx?hash=0xc44651b14cf982bbee6f43569aa2f07d351789cb5e8602c03bcc25045b00129c)), and the two calls that had failed (the second `StartInstance`, then `Resolve` and `CreateWorkflow`) were sent again and passed. Failed calls write nothing on chain.

Corrections made to this page after the run:

- 2.2 now says Part 2 costs about 2.5 test GNOT, and why: each call also locks a storage deposit (about 0.71 GNOT for `StartInstance` and `CreateWorkflow`, about 0.09 GNOT for a move), and names the error you see when it runs out.
- 2.3 said `GAS USED` is about 10M; this run used 9.5M to 13.1M. It now says 10M to 13M and mentions the `STORAGE FEE` line.
- The tools line now says how to put `gnokey` on `PATH`: a fresh shell did not find it after `go install`. The README Install section says the same.
- 1.2: the `WorkflowCount` output now notes that the count goes up each time someone runs 2.7.

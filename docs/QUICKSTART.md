# clockwork quick start on onyx-1

This guide takes about 10 minutes. Part 1 needs no key and no test coins: it only reads the live realm. Part 2 sends your own transactions.

The live app is `gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_v2` (one link, clicks only: [TRY-IT.md](TRY-IT.md)). The earlier version `.../clockwork` stays live with its own instances.

Tools: `gnokey` from gno v1.8.1 (see [Install](../README.md#install)). Every output in Part 1 is real, copied from a run on 2026-12-07 against clockwork_v2. Lists grow as people use the realm, so yours may be longer.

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

The faucet limits requests per IP address. If it refuses, see [Troubleshooting](../README.md#troubleshooting).

### 2.3 Start an instance

The registry ships one workflow, Handshake (id `0000001`): `accept` and `reject` need a participant, `complete` needs the owner. The owner counts as a participant, so you can run every step alone. Pass `""` for no participants, or a comma-separated list of g1 addresses.

```sh
gnokey maketx call -pkgpath $PKG -func StartInstance -args 0000001 -args "" \
  -gas-fee 30000ugnot -gas-wanted 30000000 -chainid onyx-1 -remote $R -broadcast mykey
```

The first line of the output is the new instance id, for example `("0000004" string)`. The output also shows `OK!`, `GAS USED` (about 10M) and `TX HASH`. Paste the hash into Gnoscan with `&chainId=onyx-1`, or into `https://rpc.onyx.testnets.gno.land/tx?hash=0x<hash as hex>`.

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

# clockwork quick start on onyx-1

This guide takes about 10 minutes. Part 1 needs no key and no funds: it reads the live realm. Part 2 sends your own transactions.

The live app is now `gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_v2` (one link, clicks only: [TRY-IT.md](TRY-IT.md)). The outputs below were recorded on the earlier version, `.../clockwork`, which stays live, so every command here still works as shown; for your own instance set `PKG` to `.../clockwork_v2`.

Tools: `gnokey` from gno v1.8.1 (see [Install](../README.md#install)). Every output shown in Part 1 is real, copied from a run on 2026-12-07. Counts and lists grow as people use the realm, so your numbers may be higher.

```sh
R=https://rpc.onyx.testnets.gno.land:443
PKG=gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork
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
$ gnokey query vm/qpkgmeta_json -data "gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork" -remote https://rpc.onyx.testnets.gno.land:443
height: 0
data: {"path":"gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork","status":"live","creator":"g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20","height":1679973,"max_deposit":"100000000ugnot"}
```

```
$ gnokey query vm/qpkgmeta_json -data "gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_escrow" -remote https://rpc.onyx.testnets.gno.land:443
height: 0
data: {"path":"gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_escrow","status":"live","creator":"g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20","height":1680185,"max_deposit":"100000000ugnot"}
```

`status` is `live`, `inert` (just deployed, not enabled yet) or `absent`.

### 1.2 Read state with vm/qeval

`InstanceState` returns state, version and the "needs review" flag.

```
$ gnokey query vm/qeval -data 'gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork.InstanceState("0000001")' -remote https://rpc.onyx.testnets.gno.land:443
height: 0
data: ("proposed" string)
(0 int)
(false bool)
```

```
$ gnokey query vm/qeval -data 'gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork.InstanceState("0000003")' -remote https://rpc.onyx.testnets.gno.land:443
height: 0
data: ("done" string)
(2 int)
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
$ gnokey query vm/qeval -data 'gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork.WorkflowCount()' -remote https://rpc.onyx.testnets.gno.land:443
height: 0
data: (1 int)
```

### 1.3 Read pages with vm/qrender

The same Markdown gnoweb shows. The diagram is a base64 data URL; it is cut short here.

```
$ gnokey query vm/qrender -data 'gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork:i/0000003' -remote https://rpc.onyx.testnets.gno.land:443
height: 0
data: # Clockwork instance
...
## Instance 0000003
Workflow: **Handshake** | State: **Done** | Version: **2**
Owner: g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20
Participants: g1jc2vtecxxn0tymrvc0anqmqyjq2nq7funac56t
This instance is finished.
| 0 | start in proposed | g1sg7v…fx20 | 1679995 |
| 1 | **accept**: proposed → accepted | g1jc2v…c56t | 1679996 |
| 1 | conflict on **reject** (stale version), flagged in accepted | g1jc2v…c56t | 1679997 |
| 2 | resolve via **complete**: accepted → done | g1sg7v…fx20 | 1679999 |
```

```
$ gnokey query vm/qrender -data 'gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork:' -remote https://rpc.onyx.testnets.gno.land:443
height: 0
data: # Clockwork
...
## Workflows (1)
- [Handshake](:w/0000001): 4 states, 3 transitions
...
- [0000003](:i/0000003): Handshake, state **done**, v2
- [0000002](:i/0000002): Handshake, state **done**, v2
- [0000001](:i/0000001): Handshake, state **proposed**, v0
```

### 1.4 The same pages in a browser

- Registry: https://onyx.testnets.gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork
- Instance 0000003 with its diagram: https://onyx.testnets.gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork:i/0000003
- Escrow deal 0000001: https://onyx.testnets.gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_escrow:d/0000001
- A real tx on Gnoscan (the stale `reject` that flagged 0000003): https://gnoscan.io/transactions/details?txhash=%2BSmVmMTrwEn2XlYT%2FUkNlSDMsYFt%2F56dx2ZK32WxqIc%3D&chainId=onyx-1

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

Or open `https://onyx.testnets.gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork:i/<your id>`.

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
# returns the new workflow id; open .../clockwork:w/<id> to see its diagram
```

States: `id`, `id*` (terminal) or `id=Label`; the first one is the initial state. Transitions: `name: from > to @role`, role `owner`, `participant` (default) or `any`.

The registry page also has a "Create a workflow" link that opens gnoweb's call form with these values filled in.

# clockwork

Workflows as data on Gno.land: declare a state machine once, run many instances of it on chain, and watch each one move in a live SVG diagram in gnoweb.

> **Gnoland Message:** p/clockwork: declare a workflow once as data, run many instances of it on chain with compare-and-set conflict review instead of silent overwrites, and watch each one move as a live SVG diagram in plain gnoweb.

[![Demo video still: a stale withdraw lands, the instance is flagged for review and nothing is overwritten](docs/video/poster.png)](https://github.com/Tharun2075/clockwork-gno/raw/main/docs/video/clockwork-demo.mp4)

**[Demo video (2:41, 4 MB mp4)](https://github.com/Tharun2075/clockwork-gno/raw/main/docs/video/clockwork-demo.mp4)**: five live onyx-1 transactions, including a stale click that is flagged instead of overwriting, and the owner resolving it. Captions burned in; [subtitles](docs/video/clockwork-demo.srt).

**Try it from one link (computer with Chrome, clicks only):** https://onyx.testnets.gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_v2. Steps with pictures: [docs/TRY-IT.md](docs/TRY-IT.md).

![Handshake workflow diagram: current state ringed, last transition in copper](docs/img/diagram-handshake.svg)

The diagram above is the Handshake workflow after `accept`. The ring marks the current state. The copper arrow is the last transition taken. The live realm draws the same diagram for every instance.

## Test runs

[![Walkthrough still: instance 0000005 accepted on clockwork_v2, with its diagram](docs/video/walkthrough-poster.png)](https://github.com/Tharun2075/clockwork-gno/raw/main/docs/video/walkthrough.mp4)

**[Walkthrough video (1:30, 1.3 MB mp4)](https://github.com/Tharun2075/clockwork-gno/raw/main/docs/video/walkthrough.mp4)**: one uncut take on a Windows PC, from the one link to an accepted instance with the Adena wallet.

Runs on clockwork_v2, oldest first (every tx, with Gnoscan and raw RPC links: [docs/TEST-RUNS.md](docs/TEST-RUNS.md)):

- a: instance [0000002](https://onyx.testnets.gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_v2:i/0000002), start + accept, `ok v1`.
- b: instance [0000003](https://onyx.testnets.gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_v2:i/0000003), a tester's own start + accept from the one link, `ok v1`.
- c: instance [0000004](https://onyx.testnets.gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_v2:i/0000004), start + accept + a stale `reject`: flagged **Needs review**, nothing overwritten.
- d: instance [0000005](https://onyx.testnets.gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_v2:i/0000005), the walkthrough video above, `ok v1`.
- e: instances [0000006](https://onyx.testnets.gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_v2:i/0000006) and [0000007](https://onyx.testnets.gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_v2:i/0000007) and workflow 0000002: the whole quick start from a clean clone on 2026-12-07, 8 txs, all `Error: null` ([Quick start re-run](docs/QUICKSTART.md#quick-start-re-run-2026-12-07-0939z-clean-clone-clockwork-team)).

**Testers:** `g1u729svdcskj70z42jn9ehqfmx4s6080ujm3g0j` started instance 0000003 ([tx](https://gnoscan.io/transactions/details?txhash=dRUx21lZL8vvH1%2B8PRVL6gTkD4ikVuBHHT2F1wPBUrE%3D&chainId=onyx-1)) and instance 0000005 ([tx](https://gnoscan.io/transactions/details?txhash=wSd%2ByIrOkDlCsFt68U8oMXetBMCquHzt49Pw8AwlnHg%3D&chainId=onyx-1)).

Contents: [Test runs](#test-runs) | [Live on onyx-1](#live-on-onyx-1) | [Why this is new](#why-this-is-new) | [Install](#install) | [Quick start](#quick-start-on-onyx-1) | [Worked examples](#worked-examples) | [API](#pclockwork-api) | [Deploy your own](#deploy-your-own) | [Tests](#test-output) | [Troubleshooting](#troubleshooting) | [One look](#one-look) | [Licence](#licence-and-attribution)

## Live on onyx-1

Chain id `onyx-1`. RPC `https://rpc.onyx.testnets.gno.land:443`. All three packages report `"status":"live"` (checked 2026-12-07 with `vm/qpkgmeta_json`).

| package | what it is | gnoweb | Gnoscan |
|---|---|---|---|
| `gno.land/p/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork` | pure engine, no state | [source](https://onyx.testnets.gno.land/p/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork) | [package](https://gnoscan.io/realms/details?path=gno.land%2Fp%2Fg1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20%2Fclockwork&chainId=onyx-1) |
| `gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_v2` | public registry: anyone declares workflows and runs instances | [live page](https://onyx.testnets.gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_v2) | [realm](https://gnoscan.io/realms/details?path=gno.land%2Fr%2Fg1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20%2Fclockwork_v2&chainId=onyx-1) |
| `gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_escrow` | second realm that imports the engine: a testnet escrow | [live page](https://onyx.testnets.gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_escrow) | [realm](https://gnoscan.io/realms/details?path=gno.land%2Fr%2Fg1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20%2Fclockwork_escrow&chainId=onyx-1) |

The earlier version of the registry, `gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork`, stays live; the tx records below that name it were made there.

Gnoscan serves onyx-1 when the link carries `chainId=onyx-1`. Each tx below also has a raw RPC link (`/tx?hash=0x<hex>`) that returns the JSON result, events included.

Signer keys: `clockwork` = `g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20` ([Gnoscan](https://gnoscan.io/account/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20?chainId=onyx-1)), `clockwork2` = `g1jc2vtecxxn0tymrvc0anqmqyjq2nq7funac56t` ([Gnoscan](https://gnoscan.io/account/g1jc2vtecxxn0tymrvc0anqmqyjq2nq7funac56t?chainId=onyx-1)).

The 25 transactions these two keys signed on onyx-1. Every one has `Error: null` in its RPC result. Rows 21-25 are the ones shown in the demo video; row 20 is a first take of the same call that landed on chain but was not recorded.

| # | realm | call and result | signer key | height | tx hash |
|---|---|---|---|---|---|
| 1 | setup | bank send 100 GNOT to clockwork2 | clockwork | 1679860 | [`XihsCmTDND...`](https://gnoscan.io/transactions/details?txhash=XihsCmTDNDgJEIQnpQORH6On28YEVCcxetXazpELFtc%3D&chainId=onyx-1) ([RPC](https://rpc.onyx.testnets.gno.land/tx?hash=0x5e286c0a64c3343809108427a503911fa3a7dbc6045427317ad5dace910b16d7)) |
| 2 | deploy | addpkg p/clockwork | clockwork | 1679959 | [`1waeELzcqj...`](https://gnoscan.io/transactions/details?txhash=1waeELzcqjscJ2LX4JNMl92ZmomVVEyei4%2F4DQmKMnc%3D&chainId=onyx-1) ([RPC](https://rpc.onyx.testnets.gno.land/tx?hash=0xd7069e10bcdcaa3b1c2762d7e0934c97dd999a8995544c9e8b8ff80d098a3277)) |
| 3 | deploy | addpkg r/clockwork | clockwork | 1679973 | [`SWaYZe0G/J...`](https://gnoscan.io/transactions/details?txhash=SWaYZe0G%2FJUIFWmQKb%2Bx8PcnulCI%2F9ZvnjCUPUBW%2FSs%3D&chainId=onyx-1) ([RPC](https://rpc.onyx.testnets.gno.land/tx?hash=0x49669865ed06fc950815699029bfb1f0f727ba5088ffd66f9e30943d4056fd2b)) |
| 4 | r/clockwork | StartInstance(0000001, clockwork2) -> 0000002 | clockwork | 1679989 | [`rc7Xyu0r7K...`](https://gnoscan.io/transactions/details?txhash=rc7Xyu0r7KyWg9dcUEhQlT0oqtWlKFVDGKt4W7GpPUQ%3D&chainId=onyx-1) ([RPC](https://rpc.onyx.testnets.gno.land/tx?hash=0xadced7caed2becac9683d75c504850953d28aad5a528554318ab785bb1a93d44)) |
| 5 | r/clockwork | Transition(0000002, accept, 0) -> ok v1 | clockwork2 | 1679991 | [`4V6GqifADX...`](https://gnoscan.io/transactions/details?txhash=4V6GqifADXefzdHa9Gd4BV%2BRtnkfjKAleJQ7tYOl8bc%3D&chainId=onyx-1) ([RPC](https://rpc.onyx.testnets.gno.land/tx?hash=0xe15e86aa27c00d779fcdd1daf46778055f91b6791f8ca02578943bb583a5f1b7)) |
| 6 | r/clockwork | Transition(0000002, complete, 1) -> ok v2 | clockwork | 1679992 | [`yqVvYzk/nO...`](https://gnoscan.io/transactions/details?txhash=yqVvYzk%2FnO8%2BDrIeAlHeFnvhwQxELkdhp2qeOPte15o%3D&chainId=onyx-1) ([RPC](https://rpc.onyx.testnets.gno.land/tx?hash=0xcaa56f63393f9cef3e0eb21e0251de167be1c10c442e4761a76a9e38fb5ed79a)) |
| 7 | r/clockwork | StartInstance(0000001, clockwork2) -> 0000003 | clockwork | 1679995 | [`IdUOuosAN+...`](https://gnoscan.io/transactions/details?txhash=IdUOuosAN%2BgEY%2BFrw1Krs3WDuuv45mQdmVrUJX597TY%3D&chainId=onyx-1) ([RPC](https://rpc.onyx.testnets.gno.land/tx?hash=0x21d50eba8b0037e80463e16bc352abb37583baebf8e6641d995ad4257e7ded36)) |
| 8 | r/clockwork | Transition(0000003, accept, 0) -> ok v1 | clockwork2 | 1679996 | [`Fk/OTjPq3z...`](https://gnoscan.io/transactions/details?txhash=Fk%2FOTjPq3ztFQcmHhbPcmFbPgcLUAawlB8DGD%2FNgO7g%3D&chainId=onyx-1) ([RPC](https://rpc.onyx.testnets.gno.land/tx?hash=0x164fce4e33eadf3b4541c98785b3dc9856cf81c2d401ac2507c0c60ff3603bb8)) |
| 9 | r/clockwork | Transition(0000003, reject, 0) stale -> conflict | clockwork2 | 1679997 | [`+SmVmMTrwE...`](https://gnoscan.io/transactions/details?txhash=%2BSmVmMTrwEn2XlYT%2FUkNlSDMsYFt%2F56dx2ZK32WxqIc%3D&chainId=onyx-1) ([RPC](https://rpc.onyx.testnets.gno.land/tx?hash=0xf9299598c4ebc049f65e5613fd490d9520ccb1816dff9e9dc7664adf65b1a887)) |
| 10 | r/clockwork | Resolve(0000003, complete, 1) -> ok v2 | clockwork | 1679999 | [`P61BGzymZb...`](https://gnoscan.io/transactions/details?txhash=P61BGzymZbJ7z85vAe8Eq6Q8CWIi6hyGsX%2FDKwSrXMI%3D&chainId=onyx-1) ([RPC](https://rpc.onyx.testnets.gno.land/tx?hash=0x3fad411b3ca665b27bcfce6f01ef04aba43c096222ea1c86b17fc32b04ab5cc2)) |
| 11 | deploy | addpkg r/clockwork_escrow | clockwork | 1680185 | [`ATDAxEyX1M...`](https://gnoscan.io/transactions/details?txhash=ATDAxEyX1MzVJiFfLk8QD5rOXUflBnjeaWuYyuCWBV4%3D&chainId=onyx-1) ([RPC](https://rpc.onyx.testnets.gno.land/tx?hash=0x0130c0c44c97d4ccd526215f2e4f100f9ace5d47e50678de696b98cae096055e)) |
| 12 | escrow | Open(clockwork2, 1000000) -> deal 0000001 | clockwork | 1680197 | [`TBDi9t8nY5...`](https://gnoscan.io/transactions/details?txhash=TBDi9t8nY5%2FrLft7o5ioqpC%2FF5%2Bk6IwlWqvVAovX6i8%3D&chainId=onyx-1) ([RPC](https://rpc.onyx.testnets.gno.land/tx?hash=0x4c10e2f6df27639feb2dfb7ba398a8aa90bf179fa4e88c255aabd5028bd7ea2f)) |
| 13 | escrow | Transition(0000001, deposit, 0) -send 1000000ugnot -> ok v1 | clockwork2 | 1680198 | [`k/o13GrJB0...`](https://gnoscan.io/transactions/details?txhash=k%2Fo13GrJB0oVb3kqTkD%2BeOU4u6V7YPmFgZDtp7Ni5xY%3D&chainId=onyx-1) ([RPC](https://rpc.onyx.testnets.gno.land/tx?hash=0x93fa35dc6ac9074a156f792a4e40fe78e538bba57b60f9858190eda7b362e716)) |
| 14 | escrow | Transition(0000001, deliver, 1) -> ok v2 | clockwork | 1680199 | [`liLeZLf7i4...`](https://gnoscan.io/transactions/details?txhash=liLeZLf7i4nFFEGlLSIQxKrshLGmFn%2FaXM6EFvjCHwg%3D&chainId=onyx-1) ([RPC](https://rpc.onyx.testnets.gno.land/tx?hash=0x9622de64b7fb8b89c51441a52d2210c4aaec84b1a6167fda5cce8416f8c21f08)) |
| 15 | escrow | Transition(0000001, release, 2) -> ok v3, Paid to seller | clockwork2 | 1680200 | [`UNtlLZyrEr...`](https://gnoscan.io/transactions/details?txhash=UNtlLZyrErpKz7Kx4TiVrNUXVAxYsZ%2FtaeJQGjRZic8%3D&chainId=onyx-1) ([RPC](https://rpc.onyx.testnets.gno.land/tx?hash=0x50db652d9cab12ba4acfb2b1e13895acd517540c58b19fed69e2501a345989cf)) |
| 16 | escrow | Open(clockwork2, 1000000) -> deal 0000002 | clockwork | 1680201 | [`Vt9DFZ8RK6...`](https://gnoscan.io/transactions/details?txhash=Vt9DFZ8RK6n0lG%2Fz%2BJcKDIzX720%2BxmaAit884TfqtAI%3D&chainId=onyx-1) ([RPC](https://rpc.onyx.testnets.gno.land/tx?hash=0x56df43159f112ba9f4946ff3f8970a0c8cd7ef6d3ec666808adf3ce137eab402)) |
| 17 | escrow | Transition(0000002, deposit, 0) -send 1000000ugnot -> ok v1 | clockwork2 | 1680202 | [`HKEBYhI2+R...`](https://gnoscan.io/transactions/details?txhash=HKEBYhI2%2BRVEANOYwI3lugGEZKbqdWLmlcrae7wJH%2Fo%3D&chainId=onyx-1) ([RPC](https://rpc.onyx.testnets.gno.land/tx?hash=0x1ca101621236f9154400d398c08de5ba018464a6ea7562e695cada7bbc091ffa)) |
| 18 | escrow | Transition(0000002, refund, 1) -> ok v2, Paid to buyer | clockwork | 1680203 | [`6wsDrGQC8U...`](https://gnoscan.io/transactions/details?txhash=6wsDrGQC8UKORNvbTlX0ke1361N2F%2BjLCvxgpRKN5kQ%3D&chainId=onyx-1) ([RPC](https://rpc.onyx.testnets.gno.land/tx?hash=0xeb0b03ac6402f1428e44dbdb4e55f491ed77eb537617e8cb0afc60a5128de644)) |
| 19 | r/clockwork | StartInstance(0000001, clockwork2) -> 0000004 | clockwork | 1680483 | [`DYSJkKErzX...`](https://gnoscan.io/transactions/details?txhash=DYSJkKErzXw1ksaHBPj4wozSElJV85k91Ciiv09IllQ%3D&chainId=onyx-1) ([RPC](https://rpc.onyx.testnets.gno.land/tx?hash=0x0d848990a12bcd7c3592c68704f8f8c28cd2125255f3993dd428a2bf4f489654)) |
| 20 | r/clockwork | CreateWorkflow(Review, ...) -> 0000002 (first video take, not recorded) | clockwork | 1680538 | [`RR0dmGlGQU...`](https://gnoscan.io/transactions/details?txhash=RR0dmGlGQUR%2B%2BbOhZGhH2im9llVvDxXqXwzNDgTZUR0%3D&chainId=onyx-1) ([RPC](https://rpc.onyx.testnets.gno.land/tx?hash=0x451d1d98694641447ef9b3a1646847da29bd96556f0f15ea5f0ccd0e04d9511d)) |
| 21 | r/clockwork | CreateWorkflow(Review, ...) -> 0000003 (video) | clockwork | 1680582 | [`84ZTnn0rH/...`](https://gnoscan.io/transactions/details?txhash=84ZTnn0rH%2FQToMoqzElnmlIJkTUDe9hf3naAuB4Ejmo%3D&chainId=onyx-1) ([RPC](https://rpc.onyx.testnets.gno.land/tx?hash=0xf386539e7d2b1ff413a0ca2acc49679a52099135037bd85fde7680b81e048e6a)) |
| 22 | r/clockwork | StartInstance(0000003, clockwork2) -> 0000005 (video) | clockwork | 1680598 | [`cMu5nMgMq6...`](https://gnoscan.io/transactions/details?txhash=cMu5nMgMq6ONP14hNBjBXzxcHZOgB1QnEBc0b8kl3FI%3D&chainId=onyx-1) ([RPC](https://rpc.onyx.testnets.gno.land/tx?hash=0x70cbb99cc80caba38d3f5e213418c15f3c5c1d93a00754271017346fc925dc52)) |
| 23 | r/clockwork | Transition(0000005, submit, 0) -> ok v1 (video) | clockwork2 | 1680612 | [`Ocb17/xgtb...`](https://gnoscan.io/transactions/details?txhash=Ocb17%2Fxgtbi3ULaNof6SLQWvMO4FFI7%2BD7Rg%2F1%2FzHY4%3D&chainId=onyx-1) ([RPC](https://rpc.onyx.testnets.gno.land/tx?hash=0x39c6f5effc60b5b8b750b68da1fe922d05af30ee05148efe0fb460ff5ff31d8e)) |
| 24 | r/clockwork | Transition(0000005, withdraw, 0) stale -> conflict (video) | clockwork2 | 1680627 | [`TX1ysYbT2T...`](https://gnoscan.io/transactions/details?txhash=TX1ysYbT2TOF%2BUxuAaISjf%2BKOf77GU2D5%2B8SQEh8Xw8%3D&chainId=onyx-1) ([RPC](https://rpc.onyx.testnets.gno.land/tx?hash=0x4d7d72b186d3d93385f94c6e01a2128dff8a39fefb194d83e7ef1240487c5f0f)) |
| 25 | r/clockwork | Resolve(0000005, approve, 1) -> ok v2 (video) | clockwork | 1680645 | [`ZyIdnQsxco...`](https://gnoscan.io/transactions/details?txhash=ZyIdnQsxcoo5kOs6GULu2HAhUnjz%2FGNNmPMc%2FOzuBQw%3D&chainId=onyx-1) ([RPC](https://rpc.onyx.testnets.gno.land/tx?hash=0x67221d9d0b31728a3990eb3a1942eed870215278f3fc634d98f31cfcecee050c)) |

Rows 4-10 are two Handshake instances on `r/clockwork`; rows 12-18 are two escrow deals on `r/clockwork_escrow`. The worked examples below walk through them.

## Why this is new

Three ideas, together, in one importable package:

1. **Workflows as data.** A workflow is a list of states and named transitions with a required role, declared in one string (`accept: proposed > accepted; complete: accepted > done @owner`). The registry lets anyone declare one in a transaction; another realm declares its own in Go and reuses the same engine (`r/clockwork_escrow` declares its whole deal lifecycle in one `cw.Parse` call, `r/clockwork_escrow/escrow.gno:33-47`).
2. **A "needs review" conflict state.** Every transition is a compare-and-set on the instance version. A member who acts on a stale view does not overwrite anything: the instance is stored flagged "needs review" and only its owner can clear it with `Resolve` (`p/clockwork/clockwork.gno:320-376`, test `TestConflictNeedsReviewOwnerResolves`).
3. **A live SVG diagram.** Every instance page draws the state machine with the current state ringed and the last transition in copper, as a Markdown data-URL image that plain gnoweb shows with no front end (`p/clockwork/svg.gno`, test `TestSVGGoldenHandshake`).

The closest existing code in the gno.land examples at v1.8.1 (searched for state machine, fsm, workflow, escrow, status types):

| package | what it does | what it lacks next to clockwork |
|---|---|---|
| [`r/demo/defi/atomicswap`](https://github.com/gnolang/gno/tree/296f29ac3a70e2110bdc84c0975aa43625b31132/examples/gno.land/r/demo/defi/atomicswap) | hash time-locked swap | one fixed lifecycle held in two bools, `claimed` and `refunded` (`swap.gno:17-18`); no declared states, no version check, no diagram |
| [`p/nt/commondao/v0`](https://github.com/gnolang/gno/tree/296f29ac3a70e2110bdc84c0975aa43625b31132/examples/gno.land/p/nt/commondao/v0) | DAO proposals | proposal status is a fixed set of six constants (`proposal.gno:11-16`); a user cannot declare new states or transitions |
| [`p/samcrew/daokit`](https://github.com/gnolang/gno/tree/296f29ac3a70e2110bdc84c0975aa43625b31132/examples/quarantined/gno.land/p/samcrew/daokit) (quarantined) | DAO toolkit | its own header says "Status state machine is incomplete" with no path out of a stuck state (`daokit.gno:20-24`); no conflict handling |

None of the three is deployed on onyx-1 (`vm/qpkgmeta_json` answers `"status":"absent"` for each).

## Install

clockwork was built and tested with the gno tools at tag `v1.8.1` (commit `296f29ac3a70`), the version onyx-1 runs. The gno repo at that tag asks for Go 1.25.9 or newer (`go.mod`); we built with Go 1.27.2.

```sh
git clone https://github.com/gnolang/gno
cd gno
git checkout v1.8.1
go install ./gnovm/cmd/gno
go install ./gno.land/cmd/gnokey
(cd contribs/gnodev && go install .)
```

`make install` in the same folder runs the same `go install` steps. A build from source prints `gno version: develop`. `go install` puts the tools in `$(go env GOPATH)/bin`; add that folder to `PATH` if `gno` or `gnokey` is not found.

Then get this repo and run its tests:

```sh
git clone <this repo> clockwork-gno
cd clockwork-gno
gno test ./... -v
```

## Quick start on onyx-1

No terminal? Open https://onyx.testnets.gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_v2 and follow its **Try it** box; [docs/TRY-IT.md](docs/TRY-IT.md) shows each click in Chrome with the Adena wallet.

The long version, with every output, is [docs/QUICKSTART.md](docs/QUICKSTART.md). Short version:

```sh
R=https://rpc.onyx.testnets.gno.land:443
PKG=gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_v2

# 1. A key (prints your g1 address; keep the 24 words it shows offline)
gnokey add mykey

# 2. Test GNOT: open https://faucet.gno.land, pick "Onyx Faucet", paste your g1 address
gnokey query bank/balances/<your g1 address> -remote $R

# 3. Start an instance of the Handshake workflow (id 0000001); "" = no participants
gnokey maketx call -pkgpath $PKG -func StartInstance -args 0000001 -args "" \
  -gas-fee 30000ugnot -gas-wanted 30000000 -chainid onyx-1 -remote $R -broadcast mykey
# -> ("0000008" string)   your new instance id (the number depends on how many exist)
ID=0000008   # put the id YOUR call printed here; every step below uses $ID

# 4. Move it. The last argument is the version you last saw (0 for a new instance).
gnokey maketx call -pkgpath $PKG -func Transition -args "$ID" -args accept -args 0 \
  -gas-fee 30000ugnot -gas-wanted 30000000 -chainid onyx-1 -remote $R -broadcast mykey
# -> ("ok v1" string)

# 5. Read it back
gnokey query vm/qeval -data "$PKG.InstanceState(\"$ID\")" -remote $R
gnokey query vm/qrender -data "$PKG:i/$ID" -remote $R
```

Then open `https://onyx.testnets.gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_v2:i/<your id>` to see the diagram with your state ringed. The owner of an instance also counts as a participant, so you can run `accept` and `complete` alone.

Read-only check you can run right now, no key needed (real output, 2026-12-07):

```
$ gnokey query vm/qeval -data 'gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_v2.InstanceState("0000002")' -remote https://rpc.onyx.testnets.gno.land:443
height: 0
data: ("accepted" string)
(1 int)
(false bool)
```

## Worked examples

All calls below ran on onyx-1 on 2026-12-07. Results are copied from the call output and from the chain. Key names are local gnokey names; addresses are in [Live on onyx-1](#live-on-onyx-1).

### (a) Handshake, happy path (workflow 0000001, instance 0000002)

Workflow 0000001 is seeded at deploy: `proposed > accepted` by `accept` (participant), `proposed > rejected` by `reject` (participant), `accepted > done` by `complete` (owner).

```sh
# clockwork starts an instance with clockwork2 as participant      -> ("0000002" string)   tx rc7Xyu0r7K...
gnokey maketx call -pkgpath $PKG -func StartInstance -args 0000001 -args g1jc2vtecxxn0tymrvc0anqmqyjq2nq7funac56t ... clockwork
# clockwork2 accepts, having seen version 0                         -> ("ok v1" string)      tx 4V6GqifADX...
gnokey maketx call -pkgpath $PKG -func Transition -args 0000002 -args accept -args 0 ... clockwork2
# clockwork (owner) completes, having seen version 1                -> ("ok v2" string)      tx yqVvYzk/nO...
gnokey maketx call -pkgpath $PKG -func Transition -args 0000002 -args complete -args 1 ... clockwork
```

`...` stands for `-gas-fee 30000ugnot -gas-wanted 30000000 -chainid onyx-1 -remote $R -broadcast`. Read back:

```
$ gnokey query vm/qrender -data "$PKG:i/0000002" -remote $R
...
Workflow: **Handshake** | State: **Done** | Version: **2**
...
| ver | move | by | block |
|---|---|---|---|
| 0 | start in proposed | g1sg7v…fx20 | 1679989 |
| 1 | **accept**: proposed → accepted | g1jc2v…c56t | 1679991 |
| 2 | **complete**: accepted → done | g1sg7v…fx20 | 1679992 |
```

### (b) Stale version -> needs review -> owner Resolve (instance 0000003)

```sh
# clockwork starts 0000003 with clockwork2 as participant           -> ("0000003" string)     tx IdUOuosAN+...
# clockwork2 accepts at version 0                                   -> ("ok v1" string)       tx Fk/OTjPq3z...
# clockwork2 sends reject, still at version 0 (stale view):
gnokey maketx call -pkgpath $PKG -func Transition -args 0000003 -args reject -args 0 ... clockwork2
# -> ("conflict: instance 0000003 needs review by its owner" string)                         tx +SmVmMTrwE...
# The tx succeeds and stores the flag; event "Conflict". Every other call on 0000003 is now refused.
# clockwork (owner) resolves by taking the "complete" branch at version 1:
gnokey maketx call -pkgpath $PKG -func Resolve -args 0000003 -args complete -args 1 ... clockwork
# -> ("ok v2" string)                                                                         tx P61BGzymZb...
```

Read back (the conflict line keeps version 1; the resolve bumps it to 2):

```
$ gnokey query vm/qrender -data "$PKG:i/0000003" -remote $R
...
| ver | move | by | block |
|---|---|---|---|
| 0 | start in proposed | g1sg7v…fx20 | 1679995 |
| 1 | **accept**: proposed → accepted | g1jc2v…c56t | 1679996 |
| 1 | conflict on **reject** (stale version), flagged in accepted | g1jc2v…c56t | 1679997 |
| 2 | resolve via **complete**: accepted → done | g1sg7v…fx20 | 1679999 |
```

While flagged, the diagram draws the current-state ring dashed in the warn colour. `Resolve` with branch `""` keeps the state and only clears the flag.

### (c) Escrow: deal 0000001 released, deal 0000002 refunded

`r/clockwork_escrow` declares `open > funded` (deposit, buyer), `funded > delivered` (deliver, seller), `delivered > released` (release, buyer), `funded > refunded` (refund, seller). The seller is `clockwork`, the buyer is `clockwork2`. The deposit must carry exactly the deal amount.

```sh
EPKG=gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_escrow
# Deal A
gnokey maketx call -pkgpath $EPKG -func Open -args g1jc2vtecxxn0tymrvc0anqmqyjq2nq7funac56t -args 1000000 ... clockwork   # ("0000001" string)
gnokey maketx call -pkgpath $EPKG -func Transition -args 0000001 -args deposit -args 0 -send 1000000ugnot ... clockwork2  # ("ok v1" string)
gnokey maketx call -pkgpath $EPKG -func Transition -args 0000001 -args deliver -args 1 ... clockwork                      # ("ok v2" string)
gnokey maketx call -pkgpath $EPKG -func Transition -args 0000001 -args release -args 2 ... clockwork2                     # ("ok v3" string)
# Deal B
gnokey maketx call -pkgpath $EPKG -func Open -args g1jc2vtecxxn0tymrvc0anqmqyjq2nq7funac56t -args 1000000 ... clockwork   # ("0000002" string)
gnokey maketx call -pkgpath $EPKG -func Transition -args 0000002 -args deposit -args 0 -send 1000000ugnot ... clockwork2  # ("ok v1" string)
gnokey maketx call -pkgpath $EPKG -func Transition -args 0000002 -args refund -args 1 ... clockwork                       # ("ok v2" string)
```

Events on chain, from the RPC result of each final tx:

- release, tx [`UNtlLZyrEr...`](https://rpc.onyx.testnets.gno.land/tx?hash=0x50db652d9cab12ba4acfb2b1e13895acd517540c58b19fed69e2501a345989cf): `/bank.TransferEvent` 1000000ugnot from the realm `g1xl43nsqy7dpyjgf76fz0rz6u0us07xv7w3lvww` to the seller; `Paid {deal: 0000001, to: g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20, amount: 1000000}`; `DealMoved {deal: 0000001, state: released, version: 3}`.
- refund, tx `6wsDrGQC8U...` (row 18 above): `/bank.TransferEvent` 1000000ugnot from the realm to the buyer; `Paid {deal: 0000002, to: g1jc2vtecxxn0tymrvc0anqmqyjq2nq7funac56t, amount: 1000000}`; `DealMoved {deal: 0000002, state: refunded, version: 2}`.

Read back:

```
$ gnokey query vm/qeval -data "$EPKG.DealState(\"0000001\")" -remote $R
data: ("released" string)
(3 int)
(false bool)
$ gnokey query vm/qeval -data "$EPKG.DealState(\"0000002\")" -remote $R
data: ("refunded" string)
(2 int)
(false bool)
$ gnokey query bank/balances/g1xl43nsqy7dpyjgf76fz0rz6u0us07xv7w3lvww -remote $R
data: ""
```

The realm holds nothing after both deals: every coin it took in was paid out once.

## p/clockwork API

Generated from the non-test files in `p/clockwork/`. Import path `gno.land/p/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork`. The package holds no state and never reads the caller; the importing realm passes the caller and stores instances.

Functions and methods:

| signature | what it does |
|---|---|
| `func NewWorkflow(id, name, initial string, states []State, transitions []Transition) (Workflow, error)` | copies its inputs into a Workflow and validates it |
| `func Parse(id, name, statesSpec, transitionsSpec string) (Workflow, error)` | builds a Workflow from two text specs, e.g. `"proposed=Proposed, accepted, done*=Done"` and `"accept: proposed > accepted; complete: accepted > done @owner"`; never sets guards |
| `func (w Workflow) Validate() error` | reports the first problem: bad or duplicate ids, missing initial state, unknown states or roles, an edge leaving a terminal state |
| `func (w Workflow) StateByID(id string) (State, bool)` | the state with that id |
| `func (w Workflow) TransitionByName(name string) (Transition, bool)` | the transition with that name |
| `func (w Workflow) Next(in Instance) []Transition` | transitions leaving the instance's current state, in definition order |
| `func (w Workflow) IsTerminal(in Instance) bool` | whether the instance sits in a terminal state |
| `func Start(w Workflow, id string, owner address, participants []address, height int64) (Instance, error)` | new instance in the initial state at version 0 |
| `func HasRole(in Instance, role string, caller address) bool` | whether caller holds role on the instance |
| `func IsMember(in Instance, caller address) bool` | whether caller is the owner or a participant |
| `func Apply(w Workflow, in Instance, name string, caller address, expected uint, height int64) (Instance, error)` | fires a transition as a compare-and-set on `expected`; checks review lock, transition, role, version, from-state, guard in that order; a stale version from a member returns the instance flagged NeedsReview with `ErrVersionConflict` |
| `func Resolve(w Workflow, in Instance, branch string, caller address, expected uint, height int64) (Instance, error)` | owner clears a flagged instance via a branch transition, or `""` to stay; runs the branch guard, ignores roles, bumps the version |
| `func RenderWorkflow(w Workflow) string` | Markdown view of states and transitions, user strings sanitised |
| `func RenderInstance(w Workflow, in Instance, realmPath string) string` | Markdown view of one instance: state, next-move links, log |
| `func RenderSVG(w Workflow, in Instance) string` | state diagram as a Markdown image with a base64 SVG data URL (gnoweb shows it inline) |
| `func RenderSVGWidth(w Workflow, in Instance, width int) string` | the same diagram at a given display width |
| `func DiagramSVG(w Workflow, in Instance) string` | the same diagram as raw SVG markup, for tests and tools |

Types:

| type | fields or shape |
|---|---|
| `State` | `ID string`, `Label string`, `Terminal bool` |
| `Transition` | `Name, From, To, Role string`, `Guard Guard` (optional) |
| `Workflow` | `ID, Name, Initial string`, `States []State`, `Transitions []Transition` |
| `Instance` | `ID, Workflow, State string`, `Version uint`, `Owner address`, `Participants []address`, `NeedsReview bool`, `Log []Event` |
| `Event` | `Kind, Transition, From, To string`, `Caller address`, `Version uint`, `Height int64` |
| `GuardInput` | `Workflow, Instance, Transition, From, To string`, `Caller address`, `Version uint`, `Height int64` |
| `Guard` | `func(in GuardInput) error`; an error or a panic refuses the transition |

Errors (all wrapped so `errors.Is` works): `ErrInvalidWorkflow`, `ErrUnknownTransition`, `ErrWrongState`, `ErrRoleRejected`, `ErrVersionConflict`, `ErrNeedsReview`, `ErrNotInReview`, `ErrNotOwner`, `ErrGuardRejected`, `ErrLogFull`, `ErrInvalidInstance`.

Constants: roles `RoleOwner`, `RoleParticipant`, `RoleAny`; event kinds `KindStart`, `KindTransition`, `KindConflict`, `KindResolve`; limits `MaxStates` 16, `MaxTransitions` 32, `MaxParticipants` 8, `MaxIDLen` 32, `MaxLabelLen` 48, `MaxLogEvents` 64, `MaxSpecLen` 1024.

Realm functions on `r/clockwork`: `CreateWorkflow(cur realm, name, statesSpec, transitionsSpec string) string`, `StartInstance(cur realm, workflowID, participantsCSV string) string`, `Transition(cur realm, instanceID, name string, expectedVersion int) string`, `Resolve(cur realm, instanceID, branch string, expectedVersion int) string`, read-only `InstanceState`, `WorkflowCount`, `InstanceCount`, `Render` (paths `""`, `w/<id>`, `i/<id>`, `i/<id>/svg`). On `r/clockwork_escrow`: `Open(cur realm, buyer address, amount int) string`, `Transition`, `Resolve`, read-only `DealState`, `Render` (paths `""`, `d/<id>`).

## Deploy your own

1. Pick your namespace: `gno.land/p/<your g1 address>/clockwork` and `gno.land/r/<your g1 address>/clockwork` need no registration.
2. Set `module` in each `gnomod.toml` to your path, change the `cw` import in `r/clockwork/clockwork.gno` and `r/clockwork_escrow/escrow.gno` to your `p/` path, and set `admin` in `r/clockwork/clockwork.gno` to your address.
3. Deploy the package first, then each realm. These gas numbers are what worked on onyx-1 (the `p/` addpkg used 85.6M gas, `r/clockwork` 33.2M, `r/clockwork_escrow` 30.7M):

```sh
R=https://rpc.onyx.testnets.gno.land:443
ME=<your g1 address>
gnokey maketx addpkg -pkgpath gno.land/p/$ME/clockwork -pkgdir p/clockwork \
  -gas-fee 120000ugnot -gas-wanted 120000000 -max-deposit 100000000ugnot \
  -chainid onyx-1 -remote $R -broadcast mykey
gnokey maketx addpkg -pkgpath gno.land/r/$ME/clockwork -pkgdir r/clockwork \
  -gas-fee 150000ugnot -gas-wanted 150000000 -max-deposit 100000000ugnot \
  -chainid onyx-1 -remote $R -broadcast mykey
```

4. onyx-1 stores new code "inert" and enables it after a check. It took about 30-40 s for each of our packages. Wait for `live` before you deploy a realm that imports the package, or call it:

```
$ gnokey query vm/qpkgmeta_json -data "gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork" -remote $R
height: 0
data: {"path":"gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork","status":"live","creator":"g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20","height":1679973,"max_deposit":"100000000ugnot"}
```

Calls: `-gas-fee 30000ugnot -gas-wanted 30000000` (each call used 8.4M-11.0M gas). The fee must be at least gas-wanted / 1000 ugnot.

## Test output

`gno test ./... -v` with gno at v1.8.1, run 2026-12-07 09:35Z. Full log: [docs/test-output.txt](docs/test-output.txt).

```
ok      ./r/clockwork_escrow 	1.27s
ok      ./p/clockwork 	1.40s
ok      ./r/clockwork_v2 	1.68s
```

| package | tests passed | failed |
|---|---|---|
| `p/clockwork` | 52 | 0 |
| `r/clockwork_v2` (the live registry) | 33 | 0 |
| `r/clockwork_escrow` | 17 | 0 |
| total | 102 | 0 |

`gno lint ./...` and `gno fmt -diff ./...` exit 0 with no output. `./scripts/audit.sh` prints `audit: 9 files checked, 0 violations`. The review-guide checklist with evidence per item is in [REVIEW.md](REVIEW.md).

## Troubleshooting

| symptom | fix |
|---|---|
| `gnokey ... -insecure-password-stdin` fails with a bare `EOF` | the piped password has no trailing newline. Pipe `{ <your secret command>; echo; }` instead, or drop the flag and type it at the prompt |
| tx fails with out of gas on addpkg | the gas wanted is too low (20M failed for `p/clockwork`). Use `-gas-wanted 120000000 -gas-fee 120000ugnot` for `p/`, `150000000` / `150000ugnot` for `r/` |
| a call right after addpkg fails, or gnoweb shows no page | the package is still inert. Poll `gnokey query vm/qpkgmeta_json -data <pkgpath> -remote $R` until `"status":"live"` (about 30-40 s) |
| faucet answers `unable to verify IP request, invalid number of requests` | the faucet limits requests per IP. Request from another network, or wait and try again; solve the hCaptcha in a normal browser |
| fee rejected as too low | the fee must be at least gas-wanted / 1000 ugnot (gas price 1ugnot per 1000 gas) |
| `Transition` returns `conflict: ... needs review by its owner` | you sent a stale version. Read the current version with `InstanceState`; the owner clears the flag with `Resolve` |

## One look

The SVG diagram, the README images, the logo and the video cards share one palette and one signature: an accent ring on the current state and a copper arrow for the last move. The palette is [BRAND.lock](BRAND.lock); every colour in the shipped code is a token from it, checked by `brand-check` ([docs/brand-check.txt](docs/brand-check.txt): PASS on `p/clockwork/svg.gno` and the repo).

## Licence and attribution

On-chain code is released under the GNO Network General Public License v6 with its Strong Attribution terms (see [LICENSE](LICENSE)). Every page this realm renders ends with the attribution link.

This project was written with AI assistance; every file is reviewed by a human before commit.

Testnet only. Not a financial product. Provided AS IS.

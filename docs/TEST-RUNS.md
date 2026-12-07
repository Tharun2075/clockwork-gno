# Test runs on clockwork_v2

Every run below is on the onyx-1 testnet against `gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_v2`, oldest first. Each tx has a Gnoscan link and a raw RPC link; the RPC answer shows `"error": null` and the result string the realm returned.

Check any tx yourself: open the RPC link and look at `result.tx_result.ResponseBase.Error` (null) and `Data` (the base64 of the result string).

## Run a: instance 0000002

- Date: 2026-12-07 UTC, 07:07:51 to 07:08:01
- Signer: `g15ut5xtjc0tedd6jurxxsn554ckgxe5h2jmk5t0`
- Instance page: https://onyx.testnets.gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_v2:i/0000002

First run after the clockwork_v2 deploy. A test account started an instance of the Handshake workflow and accepted it.

| tx | block | time (UTC) | Gnoscan | RPC | result |
|---|---|---|---|---|---|
| StartInstance | 1684025 | 07:07:51 | [view](https://gnoscan.io/transactions/details?txhash=%2FbFVPZ45ai0KbZ%2FXRAGY2qw4TyBxvv7cSY2gF1HwrOo%3D&chainId=onyx-1) | [raw](https://rpc.onyx.testnets.gno.land/tx?hash=0xfdb1553d9e396a2d0a6d9fd7440198daac384f2071befedc498da01751f0acea) | `("0000002" string)` |
| Transition accept | 1684028 | 07:08:01 | [view](https://gnoscan.io/transactions/details?txhash=MsCJNzzieSSixBGCmfllJIPqUZFwn6n1s6Svh5KRa8o%3D&chainId=onyx-1) | [raw](https://rpc.onyx.testnets.gno.land/tx?hash=0x32c089373ce27924a2c4118299f9652483ea5191709fa9f5b3a4af8792916bca) | `("ok v1" string)` |

## Run b: instance 0000003

- Date: 2026-12-07 UTC, 07:19:37 to 07:20:11
- Signer: `g1u729svdcskj70z42jn9ehqfmx4s6080ujm3g0j`
- Instance page: https://onyx.testnets.gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_v2:i/0000003

A tester on a Windows PC opened the one link ([TRY-IT.md](TRY-IT.md)), started an instance and accepted it with their own clicks in the Adena wallet.

| tx | block | time (UTC) | Gnoscan | RPC | result |
|---|---|---|---|---|---|
| StartInstance | 1684216 | 07:19:37 | [view](https://gnoscan.io/transactions/details?txhash=dRUx21lZL8vvH1%2B8PRVL6gTkD4ikVuBHHT2F1wPBUrE%3D&chainId=onyx-1) | [raw](https://rpc.onyx.testnets.gno.land/tx?hash=0x751531db59592fcbef1f5fbc3d154bea04e40f88a456e0471d3d85d703c152b1) | `("0000003" string)` |
| Transition accept | 1684226 | 07:20:11 | [view](https://gnoscan.io/transactions/details?txhash=vND%2FfMw1DuS9evYk2bm881Y2cR9n09p5RcEwVbSVlYk%3D&chainId=onyx-1) | [raw](https://rpc.onyx.testnets.gno.land/tx?hash=0xbcd0ff7ccc350ee4bd7af624d9b9bcf35636711f67d3da7945c13055b4959589) | `("ok v1" string)` |

## Run c: instance 0000004

- Date: 2026-12-07 UTC, 08:09:53 to 08:10:01
- Signer: `g18lt7px0unj60c4rf9pf87snq5zxwt7l8n2vnww`
- Instance page: https://onyx.testnets.gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_v2:i/0000004

Conflict test. A test account started an instance, accepted it (version 0 to 1), then sent `reject` still carrying version 0. The realm did not move the instance: it logged the conflict and flagged the instance **Needs review**, which only its creator can clear with `Resolve`.

| tx | block | time (UTC) | Gnoscan | RPC | result |
|---|---|---|---|---|---|
| StartInstance | 1685034 | 08:09:53 | [view](https://gnoscan.io/transactions/details?txhash=jbpeAK7Ym7mhtB20r8O%2FD11m%2BPq%2FXiNUuiojFBaNP%2Fw%3D&chainId=onyx-1) | [raw](https://rpc.onyx.testnets.gno.land/tx?hash=0x8dba5e00aed89bb9a1b41db4afc3bf0f5d66f8fabf5e2354ba2a2314168d3ffc) | `("0000004" string)` |
| Transition accept | 1685035 | 08:09:58 | [view](https://gnoscan.io/transactions/details?txhash=aIUkvVOQKU4WdMH4JI9KE2dwiEToLsAynJ%2B74swlHqk%3D&chainId=onyx-1) | [raw](https://rpc.onyx.testnets.gno.land/tx?hash=0x688524bd5390294e1674c1f8248f4a1367708844e82ec0329c9fbbe2cc251ea9) | `("ok v1" string)` |
| Transition reject (stale version 0) | 1685036 | 08:10:01 | [view](https://gnoscan.io/transactions/details?txhash=xqY7eflXDRC%2B4ziTuHyO%2FmiNpC2kxKKSa0t8tBN5AoA%3D&chainId=onyx-1) | [raw](https://rpc.onyx.testnets.gno.land/tx?hash=0xc6a63b79f9570d10bee33893b87c8efe688da42da4c4a2926b4b7cb413790280) | `("conflict: instance 0000004 needs review by its owner" string)` |

## Run d: instance 0000005

- Date: 2026-12-07 UTC, 09:17:21 to 09:18:00
- Signer: `g1u729svdcskj70z42jn9ehqfmx4s6080ujm3g0j`
- Instance page: https://onyx.testnets.gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_v2:i/0000005

The walkthrough video: one uncut 90 s take on a Windows PC, from the one link to an accepted instance, with the Adena wallet. Watch it: [walkthrough.mp4](https://github.com/Tharun2075/clockwork-gno/raw/main/docs/video/walkthrough.mp4).

| tx | block | time (UTC) | Gnoscan | RPC | result |
|---|---|---|---|---|---|
| StartInstance | 1686125 | 09:17:21 | [view](https://gnoscan.io/transactions/details?txhash=wSd%2ByIrOkDlCsFt68U8oMXetBMCquHzt49Pw8AwlnHg%3D&chainId=onyx-1) | [raw](https://rpc.onyx.testnets.gno.land/tx?hash=0xc1277ec88ace903942b05b7af14f283177ad04c0aab87cede3d3f0f00c259c78) | `("0000005" string)` |
| Transition accept | 1686135 | 09:18:00 | [view](https://gnoscan.io/transactions/details?txhash=hIfJzCzkwzfU6ABd5Vr%2FDmKxpVFyvVATou0IDtNaoyc%3D&chainId=onyx-1) | [raw](https://rpc.onyx.testnets.gno.land/tx?hash=0x8487c9cc2ce4c337d4e8005de55aff0e62b1a55172bd5013a2ed080ed35aa327) | `("ok v1" string)` |

## Summary

| run | instance | txs | final state |
|---|---|---|---|
| a | 0000002 | 2 | accepted, v1 |
| b | 0000003 | 2 | accepted, v1 |
| c | 0000004 | 3 | accepted, v1, needs review |
| d | 0000005 | 2 | accepted, v1 |

All 9 txs returned `Error: null`. The `conflict:` result in run c is the realm working as designed: a stale move is recorded and refused, never applied.

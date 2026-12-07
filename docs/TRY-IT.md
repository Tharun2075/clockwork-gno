# Try Clockwork in 10 minutes

Clockwork is a small app on the Gno test network (called **onyx-1**). You will start a "handshake" and then accept it, so you sign 2 transactions with your own test wallet. Nothing here costs real money: test coins (GNOT) are free and worth nothing.

**Safety first:** your wallet gives you a secret phrase of 12 or 24 words. Write it on paper. **Never send it to anyone, including us.** We will never ask for it.

**You need a laptop or desktop computer with Chrome, Brave or Firefox.** Phones and tablets don't work yet: the Adena wallet has no Android or iOS version.

---

## Path A — Chrome on a computer (recommended)

**1. Install the Adena wallet (2 min)**
Open https://chromewebstore.google.com/detail/adena/oefglhbffgfkcpboeackfgdagmlnihnh and click **Add to Chrome**. In the pop-up "Add Adena?", click **Add extension**.
*If this goes wrong:* search "Adena" in the Chrome Web Store. The publisher is **Onbloc**. Firefox works too: https://addons.mozilla.org/firefox/addon/adena/ (desktop Firefox only).

**2. Create your wallet (3–4 min)**
Adena opens a "Welcome to Adena" tab by itself. In that tab:
**Standard Wallets** → **Create New Wallet** → **Next** → **Next** → answer the 3-question safety quiz (1: *Nobody*, 2: *Ignore the request and end the conversation*, 3: *A Secure Offline Environment*) → **Next**.
Tick the small box under the words ("This phrase will only be shown on this device"). Only then does **Reveal Seed Phrase** work. Write the words on paper, then **Next**, and set a password.
Then click the network name at the top of Adena and pick **Onyx** (testnet). Click your account name to copy your address. It starts with `g1...`.
*If this goes wrong:* if you don't see "Onyx", open Adena settings, go to Change Network, and choose Onyx (chain id `onyx-1`). To pin Adena, use the puzzle-piece icon at the top right of Chrome.

**3. Get free test coins (1–2 min)**
Open https://faucet.gno.land and choose **Onyx Faucet**. Paste your `g1...` address, pick any amount, solve the captcha and submit.
![A3-faucet](try-it/A3-faucet.png)
*If this goes wrong:* the faucet sometimes says "invalid number of requests". If it does, send us your `g1...` address (only the address) and we will send you 5 GNOT within a few hours. 5 GNOT is more than enough.

**4. Start a handshake: transaction 1 (1 min)**
Open this link (it already has the right values filled in):
https://onyx.testnets.gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork$help&func=StartInstance&workflowID=0000001&participantsCSV=
Check that **workflowID** says `0000001` and that **participantsCSV** is empty. Click **⚡ Execute** at the top right of the "StartInstance" box. Adena opens. Click **Approve**.
![A4-start-instance](try-it/A4-start-instance.png)
After it confirms, Adena shows a transaction link: **copy it** and note the result, a 7-digit number like `0000012`. That number is your **instance id**.
*If this goes wrong:* if you have no id, open https://onyx.testnets.gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork. The newest instance started by your address is yours. If you see "insufficient funds", step 3 didn't arrive yet, so wait a minute.

**5. Accept it: transaction 2 (1 min)**
Open this link, replacing `PUT-ID-HERE` with your instance id:
https://onyx.testnets.gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork$help&func=Transition&instanceID=PUT-ID-HERE&name=accept&expectedVersion=0
Check the 3 boxes: **instanceID** = your id, **name** = `accept`, **expectedVersion** = `0`. Click **⚡ Execute**, then **Approve** in Adena. Copy the transaction link again.
![A5-transition](try-it/A5-transition.png)
*If this goes wrong:* "unknown instance" means the id was typed wrong. "needs review" means the version wasn't `0`; tell us, it is part of what we test.

**6. See the ring move (optional, 30 s)**
Open https://onyx.testnets.gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork:i/PUT-ID-HERE
The state should be **accepted**, with 2 rows in the history: "start in proposed" and "accept: proposed → accepted".
![A6-instance-page](try-it/A6-instance-page.png)

---

## Path B — terminal (only if Path A fails)

You need `gnokey` (see https://docs.gno.land). Then:

```
R=https://rpc.onyx.testnets.gno.land:443
gnokey add mykey            # write the secret words on paper; never send them
gnokey list                 # shows your g1... address -> faucet as in step 3
P=gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork
gnokey maketx call -pkgpath $P -func StartInstance -args 0000001 -args "" \
  -gas-fee 30000ugnot -gas-wanted 30000000 -chainid onyx-1 -remote $R -broadcast mykey
# note the id in the output, e.g. ("0000012" string)
gnokey maketx call -pkgpath $P -func Transition -args PUT-ID-HERE -args accept -args 0 \
  -gas-fee 30000ugnot -gas-wanted 30000000 -chainid onyx-1 -remote $R -broadcast mykey
# expect ("ok v1" string)
```
Each command prints a `TX HASH`. Your tx link is
`https://gnoscan.io/transactions/details?txhash=<HASH>&chainId=onyx-1`
(replace `+` with `%2B`, `/` with `%2F` and `=` with `%3D` in the hash).

---

## Send back
Your g1 address, the 2 tx links, minutes taken, one sentence on what was confusing.

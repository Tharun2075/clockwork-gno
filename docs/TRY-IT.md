# Try Clockwork in 10 minutes, from one link

Clockwork is a small app on the Gno test network (called **onyx-1**). You start a "handshake" and then accept it, so you sign 2 transactions with your own test wallet. Nothing here costs real money: test coins (GNOT) are free and worth nothing.

**The one link:** https://onyx.testnets.gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_v2

After you set up the wallet, everything happens on that page by clicking. You never copy or paste anything.

**Safety first:** your wallet gives you a secret phrase of 12 or 24 words. Write it on paper. **Never send it to anyone, including us.** We will never ask for it.

**You need a laptop or desktop computer with Chrome, Brave or Firefox.** Phones and tablets don't work yet: the Adena wallet has no Android or iOS version.

---

## Part 1: set up the wallet (once, about 6 minutes)

**1. Install Adena (1 min).** Open https://chromewebstore.google.com/detail/adena/oefglhbffgfkcpboeackfgdagmlnihnh and click **Add to Chrome**. Chrome asks "Add Adena?" with Cancel selected: click **Add extension**.
*If this goes wrong:* search "Adena" in the Chrome Web Store; the publisher is **Onbloc**. Firefox: https://addons.mozilla.org/firefox/addon/adena/

**2. Create or import a wallet (3–4 min).** Adena opens a "Welcome to Adena" tab by itself.
- *New wallet:* **Standard Wallets** → **Create New Wallet** → **Next** → **Next** → answer the 3-question quiz (1: *Nobody*, 2: *Ignore the request and end the conversation*, 3: *A Secure Offline Environment*) → **Next**. Tick the small box "This phrase will only be shown on this device"; **Reveal Seed Phrase** stays grey until you do. Write the words on paper → **Next**.
- *You already have words:* **Import Existing Wallet**, pick 12 or 24 words, fill one box per word, and tick the small box "This will only be stored on this device"; **Next** stays grey until you do.
- Set a password, tick **I agree to the Terms of Use**, then **Save**.

**3. Switch to Onyx (30 s).** Adena starts on Mainnet. Click the network name at the top, turn on **Testnet Mode**, then choose **Onyx**.

**4. Get free test coins (1–2 min).** Click your account name in Adena (this copies your `g1...` address; this is the only paste in the whole guide, and it goes into the faucet, not into Clockwork). Open https://faucet.gno.land, choose **Onyx Faucet**, paste the address, pick any amount, solve the picture puzzle (hCaptcha) and submit. Wait until Adena shows a balance.
![A3-faucet](try-it/A3-faucet.png)
*If this goes wrong:* if the puzzle or the faucet fails ("invalid number of requests"), send us your `g1...` address (only the address) and we send you 5 GNOT within a few hours.

---

## Part 2: the handshake (2 minutes, clicks only)

**5. Open the one link.** https://onyx.testnets.gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_v2 shows a **Try it (2 minutes)** box at the top.
![B1-home](try-it/B1-home.png)

**6. Click "Start a handshake".** A form opens with the values already filled in. Click **⚡ Execute**. The first time, Adena asks to connect to onyx.testnets.gno.land: click **Connect**, then **Approve**. Adena may show the number backwards (`1000000`); it is the same value `0000001`. Adena then shows "Transaction Submitted" and a **View on GnoScan** button (you don't need it).
![B2-start-form](try-it/B2-start-form.png)

**7. Go back to the realm page and reload it.** Your handshake is the **top line** of **Started just now**, with your short address (for example `g15ut5…k5t0`) and its block. Click its number.

**8. Click "accept".** On your instance page, click the **accept** link. The form opens filled in. Click **⚡ Execute**, then **Approve** in Adena.
![B5-accept-form](try-it/B5-accept-form.png)

**9. Reload your instance page: done.** The state is **accepted**, the ring has moved on the diagram, and the history has 2 rows. Under **On GnoScan** there is one link per transaction.
![B4-instance-page](try-it/B4-instance-page.png)
*If this goes wrong:* "insufficient funds" means the coins from step 4 have not arrived yet; wait a minute. "needs review" means someone else moved the same instance first; tell us, it is part of what we test.

---

## Send back
The address of your instance page (it shows your address and the blocks of both moves), the minutes it took, and one sentence on what was confusing.

---

## Path B: terminal (only if Part 2 fails)

You need `gnokey` (see https://docs.gno.land). Then:

```
R=https://rpc.onyx.testnets.gno.land:443
gnokey add mykey            # write the secret words on paper; never send them
gnokey list                 # shows your g1... address -> faucet as in step 4
P=gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork_v2
gnokey maketx call -pkgpath $P -func StartInstance -args 0000001 -args "" \
  -gas-fee 1200000ugnot -gas-wanted 12000000 -chainid onyx-1 -remote $R -broadcast mykey
# note the id in the output, e.g. ("0000012" string)
gnokey maketx call -pkgpath $P -func Transition -args PUT-ID-HERE -args accept -args 0 \
  -gas-fee 1200000ugnot -gas-wanted 12000000 -chainid onyx-1 -remote $R -broadcast mykey
# expect ("ok v1" string)
```

The earlier version of this app lives at `gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork`; use the one link above.

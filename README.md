# clockwork

Workflows as data: declare a state machine once, run it on chain, and read it in gnoweb.

Built on [Gno.land](https://gno.land).

- `p/clockwork` (`gno.land/p/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork`): pure engine.
  Workflows are states plus named transitions with a required role (owner, participant, any)
  and an optional guard. `Apply` is a pure function with an expected-version compare-and-set;
  a stale version flags the instance "needs review" and only its owner can `Resolve` it.
- `r/clockwork` (`gno.land/r/g1sg7vrq6fcf7uk0fzl9hw5hn9fwdujy88x8fx20/clockwork`): public registry.
  `CreateWorkflow`, `StartInstance`, `Transition`, `Resolve`; pages `/`, `/w/<id>`, `/i/<id>`.

Status: phase 1 (engine, registry, Markdown pages, tests). Not yet deployed.

## Develop

```sh
gno test ./... -v
gno lint ./...
gno fmt -diff ./...
./scripts/audit.sh
```

## Licence

On-chain code is released under the GNO Network General Public License v6 with its Strong
Attribution terms (see LICENSE). Every page this realm renders ends with the attribution link.

This project was written with AI assistance; every file is reviewed by a human before commit.
Testnet only, provided AS IS, not financial advice.

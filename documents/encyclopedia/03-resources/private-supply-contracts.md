[Encyclopedia](../README.md) / 3 · Resources

# Private Supply Contracts

*A standing agreement between two nations: one delivers a fixed amount of a resource every turn, the other pays per unit delivered.*

| | |
|---|---|
| Comes up | Turn 1, after National Setup |
| Where | Resources → **Private Deals** (also Markets → Trade & investing tools → Trade agreements → **Private Resource Deals**) |
| Host switch | *Allow direct recurring resource trade contracts* (on by default). Unavailable in non-Commerce games. |

## Setting one up

1. Resources → **Private Deals**.
2. Tap the resource.
3. Set the amount with **-1 UNIT** / **+1 UNIT** (1–10 units per turn) and the price with **-5 COMMERCE** / **+5 COMMERCE** (0–500 Commerce per unit; starts at 25).
4. Type in *Search Trade Partner* and tap a nation.
5. Press one of:
   - **SEND OFFER**: *you* will supply the resource and be paid.
   - **REQUEST RESOURCE**: *they* will supply the resource and you will pay.

The other nation sees it under **INCOMING OFFERS** as *"X OFFERS 2 Oil @ 25 Commerce/unit"* or *"X REQUESTS 2 Oil @ 25 Commerce/unit"*, with **ACCEPT** and **REJECT**. Accepting activates the contract immediately.

Pending offers do not expire, and the sender cannot withdraw one; only the recipient can reject it. You can have one pending offer and one pending request per resource with the same nation.

A contract can only be offered if the supplying nation's current **Production** of that resource is at least the contract amount.

## What happens each turn

Contracts are processed at the start of turn processing, after production is counted and **before** anyone's need is applied.

```
delivered = the smallest of:
              the contract amount
              what the supplier has available this turn
              what the buyer can pay for at the contract price
```

- What the supplier has available is its production of that turn, minus what it has already delivered under other contracts, plus anything it has itself received under contracts processed earlier. It never includes the supplier's stockpile.
- What the buyer can pay for is based on the Commerce the buyer holds when processing starts, less its earlier contract payments that turn. A price of 0 has no such limit.
- Delivered units count as available to the buyer for that turn and no longer count for the supplier. These movements are not shown on the Stockpile view; *Last delivered* on this screen is where they appear.
- The buyer pays `delivered × price`; the supplier receives it. Both appear in the turn's [settlement](../01-getting-started/commerce.md#the-per-turn-settlement).
- Contracts are processed in the order they were accepted.
- Deliveries are made before the supplier's own need. A supplier that delivers more than its surplus draws on its own stockpile and can end up short.
- Whatever the buyer does not need that turn is stored in the buyer's stockpile.

The list under **ACTIVE CONTRACTS** shows each contract as *EXPORT* or *IMPORT* with *Last delivered: N*.

## Limits

| Limit | Value |
|---|---|
| Amount | 1–10 units per turn |
| Price | 0–500 Commerce per unit |
| Pending offers and requests you have sent | 20 |
| Active contracts involving one nation | 64 |
| Active contracts per resource from one supplier to one buyer | 1 (cancel it to replace it) |

## Ending a contract

- Either side can press **CANCEL** next to the contract at any time. It ends immediately, with no penalty.
- A contract is removed at the next turn processing after either nation surrenders.
- A declaration of war does **not** end a resource contract.

## Embargoes

While either nation is under a [UN embargo](../08-united-nations/resolutions.md):

- new offers and requests between them are refused;
- active contracts stay in the list but deliver nothing. Deliveries resume when the embargo ends;
- an offer that was sent before the embargo can still be accepted. It delivers nothing until the embargo ends.

## See also

- [Public Resource Market](public-resource-market.md) for one-time trades
- [Production, Need and Stockpile](production-need-and-stockpile.md)
- [Trade Agreements](../05-markets/trade-agreements.md), a different system that pays Commerce and moves no resources

[Encyclopedia](../README.md) / 5 · Markets

# Trade Agreements

*A standing agreement between two nations. Each turn, each side receives Commerce equal to a percentage of the other side's income.*

| | |
|---|---|
| Comes up | Turn 1 between human nations that have finished setup; AI nations become available once Turn 1 has been processed |
| Where | Markets → Trade & investing tools → **Trade agreements** (also Overview → **OPEN TRADE AGREEMENTS**, Diplomacy → **Trade agreements**) |
| Cost | None, and no recurring fee |
| Limit | 3 active agreements per nation (host setting, 1–20) |

## Income

```
your bonus from one partner = partner's base income × trade bonus %     (rounded)
```

- The trade bonus is 10% (host setting *Trade Income Bonus*, 1–50).
- Each side's bonus depends on the **other** side's income, so the two sides usually receive different amounts.
- Nothing is taken from either partner. The Commerce is added by the game.
- It is paid at every turn processing as War.app income labelled *Trade Agreement*.

**Example.** You earn 300 per turn and your partner earns 500. You receive 50 per turn; your partner receives 30.

Overview shows your total under *Automatic trade bonus*, and each agreement's amount is listed under My Agreements.

## Proposing

1. Trade agreements → **Find Partners**.
2. Use the search box and the filters **ALL / PLAYERS / AI / AVAILABLE / EXISTING**. Each nation's card shows its income, the bonus you would receive, and its status.
3. Press **PROPOSE TRADE**.

A proposal is refused if:

- the other nation has not completed National Setup or has surrendered;
- you are at war with each other;
- either of you already has the maximum number of agreements;
- an agreement or a proposal already exists between you, in either direction;
- the pair is on cooldown (below).

**To a human nation:** the proposal waits under their *INCOMING PROPOSALS*. It expires after four turns without an answer. You cannot withdraw it; your side shows *Waiting for response from …*.

**To an AI nation:** the answer comes immediately and may be a refusal. A refusal starts the cooldown.

## Answering

Trade agreements → **My Agreements** → *INCOMING PROPOSALS* → **ACCEPT** or **REJECT**.

Accepting activates the agreement immediately; the first income arrives at the next turn processing. Rejecting starts the cooldown.

## Ending an agreement

| Cause | Result |
|---|---|
| Either side presses **CANCEL AGREEMENT** (My Agreements → *ACTIVE AGREEMENTS*) | Ends immediately; cooldown starts |
| War becomes active between the two nations | Ends automatically; pending proposals between them are removed; no cooldown |
| One nation surrenders | Removed at the next turn processing; no cooldown |
| An AI partner cancels it (possible once the agreement is at least 3 turns old) | Ends; cooldown starts |

Peace does not restore an agreement that a war ended.

## Cooldown

After a rejection or cancellation, the same two nations cannot propose to each other for 3 turns (host setting *Cooldown After Rejection or Cancellation*, 0–10). An expired proposal does not start a cooldown.

## Embargoes

While either partner is under a [UN embargo](../08-united-nations/resolutions.md), the agreement stays in place but pays nothing to either side. UN sanctions do not affect trade agreements.

## Not the same as resource trading

Trade Agreements pay Commerce and move no resources. Recurring resource deliveries are [Private Supply Contracts](../03-resources/private-supply-contracts.md).

## See also

- [Commerce](../01-getting-started/commerce.md)
- [Declaring War](../06-diplomacy/declaring-war.md)

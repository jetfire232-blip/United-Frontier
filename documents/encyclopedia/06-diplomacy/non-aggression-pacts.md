[Encyclopedia](../README.md) / 6 · Diplomacy

# Non-Aggression Pacts

*A three-turn agreement during which two nations cannot declare war on each other.*

| | |
|---|---|
| Comes up | Turn 1, after National Setup |
| Where | Propose: Diplomacy → the nation → **Relations** → **PROPOSE 3-TURN NAP**. Answer: Diplomacy → **NON-AGGRESSION PACT OFFERS** |
| Cost | None |
| Duration | 3 turns, counting the turn it is accepted |

## Proposing

**PROPOSE 3-TURN NAP** appears on a nation's Relations tab when you are not at war and have no pending declaration, pact or alliance with it.

- The other nation must have completed National Setup.
- Only one pact offer can be pending between two nations.

## Answering

Incoming offers appear on the Diplomacy tab under **NON-AGGRESSION PACT OFFERS** with **ACCEPT** and **REJECT**, and as a *NON-AGGRESSION PACT OFFER* pop-up. Accepting starts the pact immediately.

An AI nation answers at the next turn processing and may refuse.

## What a pact does

- Neither nation can [declare war](declaring-war.md) on the other while the pact is active. AI nations follow the same rule.
- A declaration that was already pending when the pact was accepted still becomes active, and removes the pact.
- The Relations status line shows *NAP until Turn N* (the mod's turn counter; see [Turns and Timing](../01-getting-started/turns-and-timing.md#turn-numbers-shown-by-the-mod)).
- A pact has no effect on trade, resources or visibility.

## How a pact ends

- It expires on its own. A pact accepted on Turn *G* covers Turns *G*, *G* + 1 and *G* + 2 and is gone when Turn *G* + 3 opens. When an AI nation accepts, the three turns start with the following turn; a pact accepted during Turn 1 lasts one turn longer. It can then be proposed again.
- There is no button to break a pact early.
- A pact is removed if the two nations end up at war anyway through the **JOIN** buttons under CURRENT WARS, a [Faction War](../07-factions/faction-war.md), or an AI nation joining its ally's war.

## See also

- [Relations](relations.md) · [Alliances](alliances.md) · [Peace](peace.md)

[Encyclopedia](../README.md) / 6 · Diplomacy

# Peace

*A war ends when one side offers peace and the other accepts. A cooldown then blocks a new declaration between the two.*

| | |
|---|---|
| Comes up | Once you are at war |
| Where | Offer: Diplomacy → the nation → **Relations** → **OFFER PEACE**. Answer: Diplomacy → **PEACE OFFERS** |
| Cost | None |
| Cooldown after peace | 3 turns, counting the turn peace is made (host setting *Cooldown After Peace Before War Can Be Declared Again*, 0–10) |

## Offering peace

**OFFER PEACE** appears on a nation's Relations tab while you are at war with it. The offer is sent immediately.

- Only one peace offer can be pending between two nations, in either direction.
- The other nation must have completed National Setup.
- An offer does not expire. It is removed if the war ends another way or one of the nations leaves the game.

## Answering

Incoming offers appear on the Diplomacy tab under **PEACE OFFERS** with **ACCEPT** and **REJECT**, and as a *PEACE OFFER RECEIVED* pop-up.

- **ACCEPT** ends the war immediately.
- **REJECT** removes the offer. The war continues and a new offer can be made.

An AI nation answers at the next turn processing and may refuse. An AI nation does not accept peace until the war has lasted at least 3 turns.

## What peace does

- The two nations are at peace. Attacks between them are skipped again, including attack orders already entered for the current turn.
- A **peace cooldown** starts: neither nation can declare war on the other for 3 turns (default), counting the turn in which the offer was accepted. Peace accepted on Turn *G* allows a new declaration on Turn *G* + 3. When an AI nation accepts, the three turns start with the following turn. Peace made during Turn 1 lasts one turn longer. During the cooldown the server answers *"You recently made peace with this nation. War cannot be declared for another N turn(s)."*
- Trade Agreements that the war ended are not restored. They can be proposed again.
- Peace applies to that pair only. Wars with other nations continue.

## UN ceasefire

A [ceasefire resolution](../08-united-nations/resolutions.md) passed by the Security Council forces peace between two nations at war and sets the no-declaration period to the resolution's duration, replacing the normal cooldown.

## What the cooldown does not block

The cooldown blocks direct declarations of war. It does not prevent a nation from entering a war through the **JOIN** buttons under CURRENT WARS or through a [Faction War](../07-factions/faction-war.md), and it does not stop an AI nation from entering its ally's or Faction-mate's war.

## See also

- [Declaring War](declaring-war.md) · [Relations](relations.md)
- [Non-Aggression Pacts](non-aggression-pacts.md)

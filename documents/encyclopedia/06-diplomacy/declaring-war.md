[Encyclopedia](../README.md) / 6 · Diplomacy

# Declaring War

*The formal step that makes attacks on another nation legal. By default the war begins one turn after it is declared.*

| | |
|---|---|
| Comes up | Turn 1, after National Setup |
| Where | Diplomacy → tap a nation → **Relations** → **DECLARE WAR** |
| Cost | None |
| Delay | 1 turn (host setting *War Declaration Delay*, 0–3) |

## How to declare

1. Diplomacy → tap the nation → **Relations**.
2. Press **DECLARE WAR**.
3. Pick a reason: Territorial Dispute, Resource Security, National Defense / Border Threat, Support an Ally, Economic Conflict or Ideological Conflict.

The reason is a label. It is recorded in the war's history and has no effect on play.

A declaration cannot be cancelled.

## When a declaration is refused

- You are already at war with that nation, or a declaration is already pending between you (in either direction).
- You have an active [Alliance](alliances.md) with it: *"End the Alliance first."*
- You have an active [Non-Aggression Pact](non-aggression-pacts.md) with it.
- A [peace cooldown or UN ceasefire](peace.md) between you has not run out.
- The nation has left the game.

Being in the same [Faction](../07-factions/factions.md) does not prevent a declaration.

## When the war begins

Wars become active at the **end** of a turn's processing, after that turn's attacks have been played.

| Delay setting | You declare during Turn *G* | First turn your attacks are carried out |
|---|---|---|
| 0 | Active immediately | Turn *G* |
| 1 (default) | Active at the end of Turn *G*'s processing | Turn *G* + 1 |
| 2 | Active at the end of Turn *G* + 1's processing | Turn *G* + 2 |
| 3 | Active at the end of Turn *G* + 2's processing | Turn *G* + 3 |

A declaration made during Turn 1 is timed as if it had been made on Turn 2.

Until the war is active, the status line reads *WAR DECLARED - activates Turn N* and attacks between the two nations are still skipped. (*N* is the mod's turn counter; see [Turns and Timing](../01-getting-started/turns-and-timing.md#turn-numbers-shown-by-the-mod).)

If the host has set a later National Setup deadline and either nation still has no setup at the end of a turn's processing, the pending declaration is dropped, even if its delay has not yet run out.

## Who is told

- The target gets a *WAR DECLARATION* pop-up when the declaration is made (not with a delay of 0, where the war begins at once).
- Both nations get a *WAR HAS BEGUN* pop-up when the war is active.
- The declaration is written to DIPLOMACY HISTORY, which everyone can read.

## What changes when the war is active

- Attacks between the two nations are carried out.
- The [Trade Agreement](../05-markets/trade-agreements.md) between them ends, and pending trade proposals between them are removed.
- Any pact, pact offer or peace offer between them is removed.
- Each nation at war starts receiving [War Events](war-events.md).
- Gift Cards between them are skipped (default host setting).

Declaring war carries no Commerce cost and no unrest or confidence penalty. [Private Supply Contracts](../03-resources/private-supply-contracts.md) between the two nations are not ended.

## Current wars and joining

Diplomacy → **CURRENT WARS** shows a card for each conflict: the two sides, the cause, the start turn and duration, running totals of attacks, losses and captured territories, and the Commerce each side has paid for War Events.

A war that began with a declaration is one conflict, and a nation that is not part of it sees two buttons on its card: **JOIN \<side A\>** and **JOIN \<side B\>**. Wars created by a [Faction War](../07-factions/faction-war.md), or by the host's start-at-war option, are shown as one card per pair of nations and have no JOIN buttons.

- Joining puts you at war with **every** nation on the other side, immediately. There is no declaration delay.
- It is refused if you are allied with a nation on the side you would be fighting, or already at war with a nation on the side you would be joining.
- A Non-Aggression Pact or peace cooldown with nations on the other side does not prevent joining; the pact is removed.

No alliance or Faction membership is needed to join a side.

## See also

- [Relations](relations.md) · [Peace](peace.md) · [War Events](war-events.md)
- [Faction War](../07-factions/faction-war.md)

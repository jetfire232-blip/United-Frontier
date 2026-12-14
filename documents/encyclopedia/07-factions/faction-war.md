[Encyclopedia](../README.md) / 7 · Factions

# Faction War

*One press by a Faction leader puts every member of that Faction at war with every member of another.*

| | |
|---|---|
| Comes up | Once at least two Factions exist |
| Where | Factions → **FACTION WAR** → **DECLARE WAR — \<Faction name\>** (leader only) |
| Cost | None |
| Delay | None: the wars are active immediately |

## Declaring

The leader sees one **DECLARE WAR — \<name\>** button for each other Faction. Pressing it declares the war at once. There is no confirmation step and no reason to choose; the notice and DIPLOMACY HISTORY give the cause as *Faction Conflict*.

## What happens

- Every member of the declaring Faction is immediately at war with every member of the target Faction.
- There is **no declaration delay**. Attacks between the members are carried out in the same turn.
- Existing Non-Aggression Pacts, peace cooldowns and alliances between those nations do not prevent the wars. Pacts between them are removed. An alliance between two members of opposing Factions stays in place while they are at war.
- Under CURRENT WARS each pair of nations appears as its own card, without JOIN buttons.
- Each of those wars ends the [Trade Agreement](../05-markets/trade-agreements.md) between that pair, as any war does.
- Every member of both Factions receives a *Faction War* notice, and the declaration is written to DIPLOMACY HISTORY.

## Ending it

A Faction War is a set of ordinary wars between pairs of nations. There is no Faction-level peace. Each pair makes [peace](../06-diplomacy/peace.md) separately, through OFFER PEACE or a UN ceasefire.

## Limits

- Only one Faction War can ever be declared between two Factions, whichever of them declared it. After that the server answers *"These Factions are already at war."*, even if every pair has since made peace.
- Nations that join either Faction later are not added to the wars.
- Members who leave their Faction stay at war until they make peace.

## A war against one member

A normal [declaration of war](../06-diplomacy/declaring-war.md) on one member does not involve the rest of its Faction. Human members are not pulled in. AI members may choose to enter that war on their fellow member's side.

## See also

- [Factions](factions.md)
- [Declaring War](../06-diplomacy/declaring-war.md) · [Peace](../06-diplomacy/peace.md)

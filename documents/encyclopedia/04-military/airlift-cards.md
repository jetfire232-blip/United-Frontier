[Encyclopedia](../README.md) / 4 · Military

# Airlift Cards

*With Airports enabled, War.app's Airlift Card only works between two territories that both have an Airport.*

| | |
|---|---|
| Comes up | When the game's card settings include Airlift Cards and you hold one |
| Where | War.app's normal card interface; the rule is enforced when the turn is processed |
| Host switch | *Enable Airbases* (on by default). When off, Airlift Cards follow normal War.app rules. The rule depends on this switch alone: if it is on in a game where Airports cannot be built, no Airlift can be carried out. |

## The rule

The mod does not add Airlift Cards. They come from the game's own card settings. The mod adds one condition:

> An Airlift is carried out only if the **origin** territory and the **destination** territory each have an [Airport](airports.md) belonging to that territory's owner.

The check happens when the Airlift order is played during turn processing, using ownership at that moment.

- An Airport you bought earlier in the same turn counts, because Airports exist as soon as they are purchased.
- If either end has no Airport, the mod skips the order. War.app treats a skipped order as if it had never been entered and adds a notice to the turn's order list telling you it was skipped.

The same rule applies to AI nations.

## Units

Special Forces, Tank Battalions, Drones and Air Wings can be moved by your own Airlift Card. They cannot be airlifted to a teammate.

## See also

- [Airports](airports.md)
- [How Units Fight](how-units-fight.md)

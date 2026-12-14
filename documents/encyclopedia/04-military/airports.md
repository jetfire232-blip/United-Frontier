[Encyclopedia](../README.md) / 4 · Military

# Airports

<img src="../../../StructureImages/Airbase1.png" alt="Airport map icon" width="96">

*The airfield building. It is required for Drones, Air Wings and Airlift Cards.*

| | |
|---|---|
| Comes up | Turn 2 at the earliest with default settings: it needs Oil and Iron in your stockpile, and every stockpile is empty during Turn 1 |
| Where | Military → **BUILD AIRPORTS** and **YOUR AIRPORTS** |
| Cost | 350 Commerce × the new level. Each level also **requires 1 Oil and 1 Iron in your stockpile**. |
| Upkeep | None |
| Limits | One Airport per territory; maximum Level 4 (host setting, 1–5) |
| Host switches | *Enable United Frontier Military Systems* and *Enable Airbases* (both on by default) |

The game uses two names for the same building. Most menus say **Airport**; host settings, a few menu lines and several server messages say **Airbase**.

## Costs

| Level | Commerce | Required in stock | Air Wing capacity |
|---|---|---|---|
| 1 | 350 | 1 Oil + 1 Iron | 2 |
| 2 | 700 | 1 Oil + 1 Iron | 4 |
| 3 | 1,050 | 1 Oil + 1 Iron | 6 |
| 4 | 1,400 | 1 Oil + 1 Iron | 8 |

The base cost (350) and the Oil and Iron per level (1 each, 0–20) are host settings.

The Oil and Iron must already be in your **stockpile**. On Turn 1 every stockpile is empty; see [Production, Need and Stockpile](../03-resources/production-need-and-stockpile.md#why-you-start-with-an-empty-stockpile).

**In v16** the purchase is refused unless the Oil and Iron are in stock, and the confirmation message reports them as consumed. As the v16 source is written, however, that deduction is not saved: the resources are required but remain in your stockpile after the purchase.

## What an Airport does

| Function | Rule |
|---|---|
| [Airlift Cards](airlift-cards.md) | An Airlift needs an Airport at both the origin and the destination |
| [Drones](drone.md) | A Drone can only be bought on a territory with one of your Airports |
| [Air Wings](air-wing.md) | An Air Wing can only be bought on a territory with one of your Airports, and only while that Airport has free capacity |

**Air Wing capacity** is 2 per Airport level. It counts the Air Wings currently standing on the Airport's territory plus any ordered there this turn. An Air Wing that moves away frees its slot.

## Building

1. Military → under **BUILD AIRPORTS**, press **SELECT TERRITORY — AIRPORT**. The menu closes.
2. Click one of your territories on the map.
3. The *REVIEW PURCHASE* dialog shows *Airport | Level 0 → 1 | 1 Oil + 1 Iron* and the Commerce cost. Press **CONFIRM PURCHASE**.

## Upgrading

Military → **YOUR AIRPORTS** lists each Airport with its level and health. Press **UPGRADE — 700 Commerce + 1 Oil + 1 Iron** (the price shown is for the next level). The upgrade is bought the moment the button is pressed; there is no review dialog.

Clicking a territory that already has an Airport in the build flow also upgrades it by one level.

## Timing

| Moment | What happens |
|---|---|
| You confirm | Commerce is deducted. The Airport exists at its new level **immediately**: Drones and Air Wings can be bought there in the same turn, and it counts for Airlift Cards played that turn. |
| End of the turn's processing | The Airport icon appears on the map or changes to the new level |

An Airport purchase cannot be cancelled or refunded.

## Losing an Airport

An Airport does not change hands. If you do not own its territory at the end of a turn's processing, the Airport is removed. The new owner of the territory does not get it, and nothing is refunded.

## Health

YOUR AIRPORTS shows *Health N/M*, where the maximum is 10 per level. No action in v16 damages an Airport, so health stays at the maximum. A **REPAIR AIRPORT** button only appears for a damaged Airport.

## Who can see your Airports

- The map icon follows War.app's normal fog.
- Another nation sees a count of your Airports (*Known assets: Airbase N*, without location or level) under *KNOWN MILITARY ASSETS* in your Diplomacy profile. An Airport is counted for a nation that owns a territory next to it or is in the same [Faction](../07-factions/factions.md) as you. The count is updated at the end of each turn's processing.

## What can stop the order

| Server message | Meaning |
|---|---|
| *Military expansion is disabled by the host.* / *Airbase is disabled by the host.* | A host switch is off |
| *Select a territory you currently own.* | The clicked territory is not yours |
| *Airbase is already at maximum level here.* | Lv.4 by default |
| *You need N Commerce for Airbase level L.* | Not enough Commerce |
| *Airbase level L requires 1 Oil + 1 Iron. Your Oil stockpile has 0.* | The named resource is missing from your stockpile |

## See also

- [Buying and Deploying Units](buying-and-deploying-units.md)
- [Airlift Cards](airlift-cards.md) · [Drone](drone.md) · [Air Wing](air-wing.md)

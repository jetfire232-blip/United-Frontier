[Encyclopedia](../README.md) / 4 · Military

# Air Wing

<img src="../../../SpecialUnitImages/AirWing.png" alt="Air Wing unit icon" width="60">

*The unit with the highest default combat strength. It is bought at an Airport with free capacity and uses Oil every turn.*

| | |
|---|---|
| Comes up | After you own an [Airport](airports.md) |
| Where | Military → PURCHASE UNITS → **PURCHASE AIR WING** |
| Cost | 200 Commerce (host setting, 25–5000); 150 when a chip is used |
| Stockpile cost | None |
| Upkeep | 1 Oil per turn while the unit is on the map |
| Placed on | A territory you own that has your Airport with a free slot |
| Airport capacity | 2 Air Wings per Airport level |
| National limit | 10 (host setting, 1–100) |
| Combat strength | 25 (host setting, 1–50) |
| Damage order | Last: after armies and all other units |
| Host switches | *Enable Air Wings*; also needs *Enable Airbases* |

## Buying one

1. Military → **PURCHASE AIR WING**. The menu closes.
2. Click a territory that has one of your Airports.
3. **CONFIRM PURCHASE** in the review dialog.

On success the server answers *"Air Wing purchased. Combat strength 25; represents 25 aircraft. The unit will appear on the map when the turn advances. Ongoing maintenance: 1 Oil per turn. 200 Commerce deducted."*

The Air Wing appears on the Airport's territory at the end of the turn's processing, provided you still own the territory and the Airport is still there. The full procedure and the list of refusal messages are in [Buying and Deploying Units](buying-and-deploying-units.md).

"Represents 25 aircraft" is a display label (host setting *Aircraft Represented per Air Wing*). It has no effect on play.

## Airport capacity

An Airport holds 2 Air Wings per level: 2 at Lv.1, up to 8 at Lv.4. The count is the Air Wings **standing on that territory** plus those ordered there this turn.

- An Air Wing that has moved to another territory no longer occupies a slot.
- The capacity only matters when buying. An Air Wing may stand on any territory, with or without an Airport, and several may gather on one territory.

When the Airport is full the server answers *"This Airbase is at Air Wing capacity. Upgrade the Airbase or use another base."*

## Upkeep

From the turn after it arrives, each Air Wing adds 1 Oil to your nation's **Need**. If the need is not covered, the Air Wing stays on the map and your nation takes the Oil [shortage](../03-resources/shortages.md) penalty: −15 readiness per missing unit.

## Chips (optional industry)

If the host has enabled [Power Grids and Chips](power-grids-and-chips.md) and you hold at least one chip, an Air Wing purchase automatically uses one chip and costs 25% less Commerce (150 instead of 200). Without a chip the normal price applies.

## In play

- Adds 25 to an attack it joins and 25 to the defense of its territory; dies when it takes 25 damage. See [How Units Fight](how-units-fight.md).
- Moves between adjacent territories with normal attack and transfer orders, like every other unit. It does not fly to distant territories and has no air-strike action.
- Can be airlifted by you; cannot be gifted or transferred to a teammate.
- Follows normal fog; it does not reveal its territory.

## See also

- [Airports](airports.md) · [Buying and Deploying Units](buying-and-deploying-units.md) · [How Units Fight](how-units-fight.md)
- [Special Forces](special-forces.md) · [Tank Battalion](tank-battalion.md) · [Drone](drone.md)

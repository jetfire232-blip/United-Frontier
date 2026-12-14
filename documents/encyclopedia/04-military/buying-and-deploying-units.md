[Encyclopedia](../README.md) / 4 · Military

# Buying and Deploying Units

*The four special units are bought from the Military tab, placed by clicking a territory, and appear on the map when the turn ends.*

| | |
|---|---|
| Comes up | Turn 1, after National Setup |
| Where | Military → **PURCHASE UNITS** |
| Host switch | *Enable United Frontier Military Systems*, plus one switch per unit type (all on by default) |

## The four units at a glance

All values are defaults. Costs, strengths and limits are host settings.

| Unit | Commerce | From your stockpile | Where it can be placed | National limit | Upkeep per turn | Combat strength |
|---|---|---|---|---|---|---|
| [Special Forces](special-forces.md) | 180 | | Any territory you own | 4 | | 5 |
| [Tank Battalion](tank-battalion.md) | 300 | 1 Oil + 1 Iron | Any territory you own | 10 | 1 Oil + 1 Iron | 8 |
| [Drone](drone.md) | 150 | 1 Oil | A territory you own that has your [Airport](airports.md) | 10 | 1 Oil | 2 |
| [Air Wing](air-wing.md) | 200 | | A territory you own that has your Airport with free capacity | 10 | 1 Oil | 25 |

What combat strength means is in [How Units Fight](how-units-fight.md).

## What you need first

| To buy | You need |
|---|---|
| Special Forces | Commerce |
| Tank Battalion | Commerce, and 1 Oil + 1 Iron **in your stockpile** |
| An Airport | Commerce, and 1 Oil + 1 Iron in your stockpile |
| Drone | An Airport, Commerce, and 1 Oil in your stockpile |
| Air Wing | An Airport with a free slot (2 slots per Airport level), and Commerce |

"In your stockpile" means the **Stock** figure on Resources → Stockpile. Production alone is not enough, and every nation starts the game with 0 in stock. How stock is gained is explained in [Production, Need and Stockpile](../03-resources/production-need-and-stockpile.md#why-you-start-with-an-empty-stockpile).

## Step by step

1. Open the mod menu and go to **Military**.
2. Scroll to **PURCHASE UNITS**. Each unit has a block:
   - the name and price, for example *Tank Battalion — 300 Commerce*;
   - a detail line: combat strength, and for Tank Battalions and Drones also the resource cost and upkeep;
   - *Deployed: N | Pending: M* (for Air Wings and Special Forces, a unit ordered this turn is counted under Deployed straight away and Pending stays 0);
   - a **PURCHASE \<UNIT\>** button.
3. Press **PURCHASE \<UNIT\>**. The mod menu closes. Nothing has been bought yet.
4. **Click the territory** on the map where the unit should appear.
5. A dialog titled *REVIEW PURCHASE — \<territory\>* shows the unit and *Cost: N Commerce*.
6. Press **CONFIRM PURCHASE** (or **CANCEL**).
7. An alert gives the server's answer: either a confirmation or the reason the order was refused. A refused order costs nothing.
8. To buy another unit, reopen the mod menu and repeat. Each purchase is one unit.

The review dialog does not check requirements. Ownership, Commerce, stockpile, limits and Airport rules are all checked by the server when you press CONFIRM PURCHASE.

## When things happen

| Moment | What happens |
|---|---|
| You confirm | Commerce and any Oil or Iron are deducted immediately. The unit is *pending*. |
| The turn's orders are played | The unit is not on the map yet and takes no part |
| End of the turn's processing | The unit appears on the territory you chose |
| Next turn | You can move and attack with it. Its upkeep starts being counted. |

A pending unit cannot be cancelled or refunded.

**If you lose the territory first.** A pending unit is only placed if you still own the chosen territory at the end of the turn's processing. An Air Wing also needs the Airport to still be there. Otherwise the unit is lost and nothing is refunded.

## Limits

Each unit type has a national limit. The count includes units on the map and units you have ordered but not yet received. When a unit is destroyed it stops counting.

## After the unit arrives

- It stands on the territory alongside your armies and is moved with War.app's normal attack and transfer orders. See [How Units Fight](how-units-fight.md).
- Tank Battalions, Drones and Air Wings add to your resource **Need** every turn while they are alive. If the need cannot be covered, the unit is **not** removed; your nation takes the [shortage](../03-resources/shortages.md) penalties instead.
- Resources → Stockpile → *MILITARY RESOURCE UPKEEP* shows how many Tanks, Drones and Air Wings are being counted.

## What can stop the order

| Server message | Applies to | Meaning |
|---|---|---|
| *National Setup is required before you can use…* | All | Finish [National Setup](../02-turn-1-national-setup/national-setup.md) |
| *This unit is disabled by the host.* / *… are disabled by the host.* / *Military systems are disabled.* | All | A host switch is off |
| *Select a territory you currently own.* | Special Forces, Tank, Drone | The clicked territory is not yours |
| *You need N Commerce.* / *You need N Commerce for …* | All | Not enough Commerce |
| *Tank requires 1 Oil + 1 Iron in your stockpile.* | Tank | Stock of Oil or Iron is 0 |
| *Drone requires 1 Oil in your stockpile.* | Drone | Stock of Oil is 0 |
| *Deploy Drones at an owned Airport.* | Drone | The clicked territory has no Airport of yours |
| *Your national limit is 10 Tank units.* / *… Drone units.* | Tank, Drone | Limit reached, counting pending units |
| *Select one of your Airbase territories.* | Air Wing | The clicked territory is not yours |
| *Air Wings must be stationed at an Airbase.* | Air Wing | The clicked territory has no Airport of yours |
| *This Airbase is at Air Wing capacity. Upgrade the Airbase or use another base.* | Air Wing | 2 Air Wings per Airport level are already on that territory |
| *You already have the maximum number of Air Wings.* | Air Wing | Limit reached |
| *You already have the maximum number of Special Forces units.* | Special Forces | Limit reached |

"Airbase" in these messages is the [Airport](airports.md).

## See also

- [How Units Fight](how-units-fight.md)
- [Airports](airports.md) · [Army Recruiters](army-recruiters.md)
- [Turns and Timing](../01-getting-started/turns-and-timing.md)

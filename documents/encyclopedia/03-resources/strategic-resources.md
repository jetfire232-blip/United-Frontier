[Encyclopedia](../README.md) / 3 · Resources

# Strategic Resources

*Eight resources come out of deposits on the map. They are consumed every turn and spent to build military assets.*

| | |
|---|---|
| Comes up | Turn 1 (deposits exist from the start of the game) |
| Where | **Resources** tab |
| Host switch | *Enable Strategic Resources* (on by default). When off, the Resources tab is removed and no resources are produced, consumed or traded. Purchases that need a resource in stock are still checked, so they cannot be made unless the host has set that requirement to 0. |

## The eight resources

| | Resource | Needed in your stockpile to buy | Consumed every turn by | Each unit you are short costs |
|---|---|---|---|---|
| <img src="../../../StructureImages/ResourceOil1.png" alt="Oil map icon" width="40"> | **Oil** | Airport level (1), Tank Battalion (1), Drone (1) | Each Recruiter level, Tank Battalion, Drone and Air Wing (1 each) | −15 readiness |
| <img src="../../../StructureImages/ResourceIron1.png" alt="Iron map icon" width="40"> | **Iron** | Airport level (1), Tank Battalion (1), Chip Manufacturing (1) | Each Recruiter level and Tank Battalion (1 each) | −12 readiness |
| <img src="../../../StructureImages/ResourceFood1.png" alt="Food map icon" width="40"> | **Food** | | Each Recruiter level (1) | −10 readiness, +3 unrest |
| <img src="../../../StructureImages/ResourceGas1.png" alt="Gas map icon" width="40"> | **Gas** | | | −5 readiness, −3% Commerce (default; host setting) |
| <img src="../../../StructureImages/ResourceRareEarths1.png" alt="Rare Earths map icon" width="40"> | **Rare Earths** | 1 per chip produced | | −3 readiness, −1% Commerce |
| <img src="../../../StructureImages/ResourceCoal1.png" alt="Coal map icon" width="40"> | **Coal** | | | −2% Commerce |
| <img src="../../../StructureImages/ResourceCopper1.png" alt="Copper map icon" width="40"> | **Copper** | Power Grid (1) | | −2% Commerce |
| <img src="../../../StructureImages/ResourceLithium1.png" alt="Lithium map icon" width="40"> | **Lithium** | | | −2 readiness, −1% Commerce |

Every resource is *also* consumed each turn by your nation's fixed baseline need, explained in [Production, Need and Stockpile](production-need-and-stockpile.md). That is why resources with an empty "consumed by" cell can still run short.

Coal, Copper and Lithium are the **advanced resources**. The host can switch them off as a group; they then disappear from every screen.

Chips, Power Grids and Chip Manufacturing belong to the optional [industry system](../04-military/power-grids-and-chips.md).

## Deposits

A **deposit** (also called a facility or site) sits on one territory, holds one resource type and has a **level**. A deposit produces units equal to its level each turn for whoever owns the territory.

- One territory can hold deposits of several different resources.
- Deposits never move. Whoever captures the territory owns its deposits from then on.
- You can add new deposits and raise levels. See [Resource Facilities](resource-facilities.md).

### Starting deposits

When the game starts, each nation receives a mix of deposits on territories it owns: between zero and three deposits of each resource, at Level 1 or Level 2. The mix is assigned by the nation's position in the player list, from a table of 38 different mixes, so some nations start with none of a given resource. In games with more than 38 nations the additional nations all receive the same generic mix.

By default deposits are placed on a nation's territories in a fixed order. With the host option *Randomize resource territory placement*, the same deposits are spread over randomly chosen territories of that nation.

Neutral territories start without deposits.

## The Resources tab

The tab opens on **Stockpile**. Buttons at the top switch between views (the button for the view you are on is hidden):

| View | What it is for | Entry |
|---|---|---|
| Stockpile | Production, need, net and stock for each resource; upkeep; national effects | [Production, Need and Stockpile](production-need-and-stockpile.md) |
| Map Sites | Directory of every deposit in the game | below |
| Public Market | One-time buy and sell offers | [Public Resource Market](public-resource-market.md) |
| Develop | Build or upgrade a facility | [Resource Facilities](resource-facilities.md) |
| Private Deals | Recurring contracts with one nation | [Private Supply Contracts](private-supply-contracts.md) |
| Help | The resource sections of How It Works | |

## Map Sites: the resource directory

Every deposit in the game is public. Map Sites lists them 20 per page.

1. Choose whose deposits to list: **MY RESOURCES**, **NEIGHBORS** (deposits on foreign territories that border one of yours), **ALLY / FACTION** or **ALL NATIONS**.
2. Optionally choose a resource type under **FILTER RESOURCE TYPE**.
3. Each row shows the territory, its owner and its deposits, for example *Oil Lv.2 (2/turn)*.
4. **SHOW ON MAP** closes the menu and highlights the territory.
5. On your own rows, **UPGRADE** opens the upgrade choices for that territory.

## Map icons

A territory with deposits shows one resource icon on the map, whatever the number of deposits. The icon is that of the first resource present in this order: Oil, Gas, Iron, Food, Rare Earths, Coal, Copper, Lithium. The icon does not show the level; use Map Sites for levels.

Icons follow War.app's normal fog. The host can turn them off with *Show Resource Icons on Map*; the directory still works.

## See also

- [Production, Need and Stockpile](production-need-and-stockpile.md)
- [Shortages](shortages.md)
- [Buying and Deploying Units](../04-military/buying-and-deploying-units.md)

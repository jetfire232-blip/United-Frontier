[Encyclopedia](../README.md) / 4 · Military

# Power Grids and Chips

<img src="../../../StructureImages/PowerGrid1.png" alt="Power Grid map icon" width="72"> <img src="../../../StructureImages/ChipFab1.png" alt="Chip Manufacturing map icon" width="72">

*An optional production chain: Copper builds a Power Grid, Iron builds Chip Manufacturing, Rare Earths become chips, and a chip makes an Air Wing cheaper.*

| | |
|---|---|
| Comes up | Only in games where the host has enabled it |
| Where | Resources or Military → **POWER GRIDS & CHIPS** |
| Host switch | *Enable Power Grids and Chip Manufacturing (optional)*, **off by default**. Strategic Resources and Military Systems must also be on. |

When the system is unavailable, the Resources and Military tabs show a line starting *"Industry: Off in this game…"* or *"Industry: Unavailable: …"*, and the POWER GRIDS & CHIPS page lists the requirements only.

## The two buildings

| Building | Commerce | From your stockpile | Requirement |
|---|---|---|---|
| Power Grid | 150 | 1 Copper | A territory you own |
| Chip Manufacturing | 250 | 1 Iron | A territory you own, and at least one Power Grid anywhere in your nation |

- One of each per territory. A territory may hold both.
- Neither building has levels or upkeep.
- These costs are fixed; they are not host settings.

## Building

1. Resources (or Military) → **POWER GRIDS & CHIPS**.
2. The page shows *Chips in stock: N / 10*, your Copper, Iron and Rare Earths in stock, and the industry buildings you own.
3. Press **BUILD POWER GRID** or **BUILD CHIP MANUFACTURING** (the second button is disabled until you own a grid). The menu closes.
4. Click one of your territories, then **CONFIRM PURCHASE**.

Commerce and the material are deducted immediately and the building exists at once. Its map icon appears at the end of the turn's processing. The purchase cannot be cancelled.

## Chip production

At the start of each turn's processing, after resources are settled, every Chip Manufacturing building on a territory you own turns **1 Rare Earths from your stockpile into 1 chip**, if all of these hold:

- you own at least one Power Grid;
- you have at least 1 Rare Earths in stock;
- you hold fewer than 10 chips.

One Power Grid powers every factory in the nation. If you lose your last grid, production pauses until you own one again.

## Using chips

A chip has one use. When you buy an [Air Wing](air-wing.md) while holding at least one chip, the purchase automatically consumes one chip and costs 25% less Commerce (150 instead of the default 200). Chips are not required for Air Wings.

## Capture

Power Grids and Chip Manufacturing belong to their territory. Whoever owns the territory owns the building: a captured grid powers the captor's factories, and a captured factory produces chips for the captor.

## What can stop the order

| Server message | Meaning |
|---|---|
| *Industrial supply is disabled.* | A required host switch is off |
| *Select a territory you own.* | The clicked territory is not yours |
| *This territory already has Power Grid.* / *… Chip Manufacturing.* | One of each per territory |
| *Build or capture a Power Grid on any territory you own first.* | Chip Manufacturing needs a grid |
| *You need 150 Commerce.* / *You need 250 Commerce.* | Not enough Commerce |
| *You need 1 Copper in your stockpile.* / *You need 1 Iron in your stockpile.* | The material is missing from your stockpile |

## See also

- [Air Wing](air-wing.md)
- [Strategic Resources](../03-resources/strategic-resources.md) · [Production, Need and Stockpile](../03-resources/production-need-and-stockpile.md)

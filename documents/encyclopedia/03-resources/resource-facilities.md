[Encyclopedia](../README.md) / 3 · Resources

# Resource Facilities

*Build a new deposit on a territory you own, or raise the level of an existing one. Each level is +1 unit per turn.*

| | |
|---|---|
| Comes up | Turn 1, after National Setup |
| Where | Resources → **Develop**, or Resources → Map Sites → **UPGRADE** on one of your rows |
| Cost | Commerce only, deducted immediately |
| Takes effect | Start of the next turn processing |

## Costs

| Action | Cost (default) | Formula |
|---|---|---|
| New facility (the territory has none of that resource) → Lv.1 | 300 Commerce | base cost × 3 |
| Lv.1 → Lv.2 | 200 Commerce | base cost × new level |
| Lv.2 → Lv.3 | 300 Commerce | base cost × new level |

- **Base cost** is 100 (host setting *Base Resource Facility Cost*, 25–1000).
- **Maximum level** is 3 (host setting *Maximum Facility Level*, 1–5). Higher maximums continue the same formula: Lv.4 costs 400, Lv.5 costs 500.
- A facility produces units equal to its level: Lv.1 produces 1 per turn, Lv.2 produces 2, Lv.3 produces 3.

## Rules

- You must own the territory when you order and still own it at the start of that turn's processing.
- A new facility can be built on **any** territory you own, for **any** resource type the host has enabled. The territory does not need an existing deposit.
- A territory can hold facilities for several different resources. Each has its own level and is upgraded separately.
- Only one build or upgrade per resource per territory can be pending at a time.
- Building never changes your baseline need: each new level adds 1 to Production and nothing to Need. See [Production, Need and Stockpile](production-need-and-stockpile.md).

## How to build from Develop

1. Resources → **Develop**.
2. Tap the resource you want. *Selected Resource* updates.
3. Press **SELECT TERRITORY TO BUILD / UPGRADE**. The menu closes.
4. Click one of your territories on the map.
5. A dialog titled *RESOURCE DEVELOPMENT — \<territory\>* lists what is already on the territory and shows the change, for example *Selected: Oil | Lv.1 → Lv.2 | Production 1 → 2/turn (+1)* and the cost.
6. Press **CONFIRM \<RESOURCE\> DEVELOPMENT**, or **CANCEL**.

If the territory has none of the selected resource, the dialog shows *Lv.0 → Lv.1* and the new-facility cost.

## How to upgrade from Map Sites

1. Resources → **Map Sites** → **MY RESOURCES**.
2. Press **UPGRADE** on a territory's row.
3. Tap a line such as *Oil L1 → L2 | +1/turn | 200 Commerce*. The upgrade is ordered at once, without a further confirmation.

Map Sites only offers upgrades of deposits that already exist. New facilities are built from Develop.

## Timing

| Moment | What happens |
|---|---|
| You confirm | The cost is deducted. The server answers *"… scheduled for next turn. Production will increase from X to Y units per turn."* |
| Start of the next turn processing | The level is raised **before** production is counted, so the extra unit is produced in that same processing |
| The following turn | The Stockpile view shows the higher Production |

## Cancelling and refunds

- **Cancel:** Overview → **PENDING ORDERS & ECONOMY ACTIVITY** → **CANCEL & REFUND** next to the order. The full cost is returned immediately. This is possible until the turn advances.
- **Automatic refund:** builds complete at the start of turn processing, before any attack is played. If you no longer own the territory at that moment, the build does not happen and the cost is returned in that turn's [settlement](../01-getting-started/commerce.md#the-per-turn-settlement). If the territory is captured later in the same turn, the new owner gets the completed level and nothing is refunded.

## See also

- [Strategic Resources](strategic-resources.md) · [Production, Need and Stockpile](production-need-and-stockpile.md)
- [Turns and Timing](../01-getting-started/turns-and-timing.md)

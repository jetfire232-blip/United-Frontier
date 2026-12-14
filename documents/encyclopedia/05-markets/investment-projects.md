[Encyclopedia](../README.md) / 5 · Markets

# Investment Projects

*Pooled ventures that lock Commerce for several turns and then succeed or fail on one roll.*

| | |
|---|---|
| Comes up | Turn 1, after National Setup |
| Where | Markets → Trade & investing tools → **Investment projects** (also Overview → **OPEN GLOBAL INVESTMENT MARKET**) |
| Screens | **Project Catalog**, **Open Projects**, **My Projects**, **My Investments**, **Archive** |

## Life of a project

| Stage | What happens |
|---|---|
| 1 · Published | A nation picks a type, sets a funding goal and puts in the first contribution |
| 2 · Funding | Other nations add Commerce. The window is 3 turns. |
| 3 · Active | Once funding reaches the goal, the project runs for its type's duration |
| 4 · Resolved | One roll decides success or failure; every investor is paid; the project moves to the Archive |

If the goal is not reached within the funding window, the project expires and every investor, the creator included, is refunded in full.

## Project types

| Project | Largest goal | Duration (turns) | Success chance | Profit on success | Returned on failure | Risk label |
|---|---|---|---|---|---|---|
| Port Expansion | 1,200 | 3 | 90% | +15% | 90% | Low |
| Agricultural Development | 1,400 | 3 | 86% | +18% | 85% | Low |
| Commercial District | 1,500 | 4 | 82% | +22% | 80% | Low-Medium |
| Infrastructure Corridor | 1,800 | 5 | 78% | +28% | 80% | Medium |
| Logistics & Supply Network | 1,900 | 4 | 76% | +30% | 75% | Medium |
| Industrial Development | 2,000 | 5 | 72% | +35% | 70% | Medium |
| Energy Development | 2,200 | 4 | 70% | +38% | 65% | Medium |
| Resource Development | 2,400 | 4 | 65% | +45% | 55% | Medium-High |
| Defense Industry Expansion | 2,600 | 5 | 64% | +48% | 55% | Medium-High |
| Financial Center | 2,800 | 5 | 60% | +55% | 50% | High |
| Technology Venture | 3,000 | 6 | 55% | +70% | 35% | High |
| Space Exploration | 4,000 | 8 | 45% | +100% | 20% | Very High |

Project names are labels only. A *Resource Development* project does not produce resources and a *Defense Industry Expansion* does not produce units.

## Creating a project

1. Investment projects → **Project Catalog** → **CREATE \<NAME\>**.
2. Set the funding goal, your own contribution and the number of outside investors.
3. Press **PUBLISH PROJECT**.

| Setting | Limits |
|---|---|
| Funding goal | 200 up to the type's largest goal |
| Your contribution | At least 20% of the goal, at most the whole goal |
| Outside investors allowed | 2 to 6 |

Your contribution is deducted immediately. Contributing the full goal starts the project at once. A published project cannot be withdrawn.

## Investing in someone else's project

1. Investment projects → **Open Projects**.
2. Set an amount with **−50 / +50 / MAX** and press **INVEST GOLD**.

- One outside investor can put in at most 25% of the goal in total.
- A new investor needs a free outside-investor slot.
- The amount is deducted immediately and held as a pending investment until the turn is processed.
- Until then it can be withdrawn in full: **My Investments** → **CANCEL PENDING INVESTMENT**.
- At turn processing the amount is added to the project. Anything above what the project still needed is refunded, and all of it is refunded if the project is no longer open.

## Resolution

At the turn processing where the duration has run out, the game rolls 1–100. The project succeeds if the roll is at or below the success chance.

```
success:  payout = amount invested × (1 + profit % × (1 + creator's Investment modifier))
failure:  payout = amount invested × returned %
```

The **Investment modifier** is the project **creator's** combined modifier from ideology, economic strategy and tax policy. It applies to every investor in that project and only changes the profit on success, not the chance.

**Example.** 400 invested in an Industrial Development project (+35%) whose creator has a +10% Investment modifier: profit rate 38.5%, payout 554 on success. On failure the payout is 280.

The **Archive** keeps recent finished projects with the roll and each investor's payout.

## See also

- [National Setup](../02-turn-1-national-setup/national-setup.md#what-the-modifiers-mean) for the Investment modifier
- [Commerce](../01-getting-started/commerce.md)

[Encyclopedia](../README.md) / 1 · Getting started

# Commerce

*Commerce is War.app's gold. Everything in the mod is bought with it, and the mod adds to or subtracts from it once per turn.*

| | |
|---|---|
| Comes up | Turn 1 |
| Where | Overview → **Treasury & income** |

## What it is

Commerce is the same balance War.app calls gold: the money you use for War.app's own purchases in a Commerce game. The mod does not keep a separate currency. "Commerce", "Commerce available" and "gold" on mod screens all mean this one balance.

**Base income** is the income War.app itself calculates for you each turn (territories, bonuses and so on). The mod reads that figure; it does not replace it.

## Spending: deducted immediately

Every mod purchase takes Commerce out of your balance the moment you confirm it, not when the turn advances. This includes facilities, Recruiters, Airports, units, shares, investments, Olympic training and Faction exercise contributions.

War.app's own orders (for example city construction) are paid later, when the turn is processed, from whatever is left. The mod's in-game help warns that War.app may cancel city construction when the remaining Commerce cannot cover it. The mod cannot change that.

### What can be cancelled for a refund

| Order | Where to cancel | Until |
|---|---|---|
| Resource facility build or upgrade | Overview → **PENDING ORDERS & ECONOMY ACTIVITY** → **CANCEL & REFUND** | The turn advances |
| Army Recruiter build or upgrade | Same screen | The turn advances |
| Investment in a project | Markets → Trade & investing tools → Investment projects → My Investments → **CANCEL PENDING INVESTMENT** | The turn advances |
| Public Resource Market offer | Resources → Public Market → My Offers → **Cancel Offer** (a buy offer returns its Commerce, a sell offer returns its units) | It is filled or expires |

Airports, units, shares, exercise contributions and Olympic spending cannot be cancelled.

## The per-turn settlement

At the start of turn processing the mod adds up everything below and pays the net amount as a single entry named **United Frontier economy settlement**.

| Source | Effect | Entry |
|---|---|---|
| Ideology, economic strategy and tax policy | + or − a percentage of base income | [National Setup](../02-turn-1-national-setup/national-setup.md) |
| Unrest | − a percentage of base income | [Unrest](../03-resources/unrest.md) |
| Resource shortages and low readiness | − a percentage of base income | [Shortages](../03-resources/shortages.md) |
| Private supply contracts | + for the seller, − for the buyer | [Private Supply Contracts](../03-resources/private-supply-contracts.md) |
| Refunds for builds that could not finish | + | [Resource Facilities](../03-resources/resource-facilities.md), [Army Recruiters](../04-military/army-recruiters.md) |
| Expired Public Market buy offers | + (the reserved Commerce is returned) | [Public Resource Market](../03-resources/public-resource-market.md) |
| Dividends and ETF payouts | + | [Dividends](../05-markets/dividends.md), [Global ETF](../05-markets/global-etf.md) |
| Investment project payouts and refunds | + | [Investment Projects](../05-markets/investment-projects.md) |
| War Event choice | − | [War Events](../06-diplomacy/war-events.md) |
| UN sanctions | − 10% of base income | [Resolutions](../08-united-nations/resolutions.md) |
| UN aid | + | [Resolutions](../08-united-nations/resolutions.md) |
| Olympic prizes, refunds, bet payouts, medal boost | + | [Olympics](../09-olympics/olympics.md) |
| AI Manager: reserved payment returned, share sales, purchases | + and − | [AI Manager](../05-markets/ai-manager.md) |

[Trade Agreement](../05-markets/trade-agreements.md) income is paid separately, right after the settlement, as War.app income labelled *Trade Agreement*.

### The policy adjustment

```
modifier % = tax policy + ideology + economic strategy − unrest penalty
adjustment = base income × modifier % / 100     (rounded to the nearest whole Commerce)
```

The adjustment only applies to nations that have completed National Setup. With no unrest the modifier ranges from −16% to +22% depending on the three policy choices.

**Example.** Base income 400, High taxes (+10), Socialist (+5), Balanced (0), unrest 25 (−3): modifier +12%, adjustment +48 Commerce.

## What Overview shows

Under **Treasury & income**:

| Line | Meaning |
|---|---|
| Commerce available / spendable | Your balance right now |
| Commerce prepaid in pending mod orders | Already deducted for facilities, Recruiters and investments that have not resolved yet |
| Base income | War.app's income figure |
| Automatic trade bonus | Total from your active Trade Agreements |
| Expected income before other adjustments | Base income + trade bonus only |

"Expected income before other adjustments" does not include the policy adjustment, unrest, shortages, sanctions, dividends or anything else from the settlement table.

**PENDING ORDERS & ECONOMY ACTIVITY** lists your prepaid orders. Under *RECENT ECONOMY ACTIVITY* it lists investment reservations and the refunds of cancelled investments and constructions. Other spending, such as share trades and unit purchases, is not itemised there.

## See also

- [Turns and Timing](turns-and-timing.md)
- [Tax Policy](../02-turn-1-national-setup/tax-policy.md)
- [Trade Agreements](../05-markets/trade-agreements.md)

[Encyclopedia](../README.md) / 3 · Resources

# Military Readiness

*A percentage from 50 to 100 that scales Army Recruiter output. It falls while resources are short, and for two turns after one of the War Event choices.*

| | |
|---|---|
| Comes up | Turn 1 (starts at 100%) |
| Where | Overview → **Readiness & stability** → *Military readiness*; Resources → Stockpile → *NATIONAL EFFECTS* |
| Recalculated | From scratch at the start of every turn processing |

## How it is calculated

```
readiness = 100 − (sum of readiness penalties from this turn's shortages, at most 50)
```

The penalties per uncovered unit are: Oil 15, Iron 12, Food 10, Gas 5, Rare Earths 3, Lithium 2. Coal and Copper do not affect readiness. See [Shortages](shortages.md).

A [War Event](../06-diplomacy/war-events.md) choice then adds +10 or +5, or subtracts 8, for two turns. The result is always kept between 50 and 100.

Readiness has no memory. A turn with no shortage and no War Event modifier gives 100%, whatever last turn's value was.

## What it affects

| Effect | Rule |
|---|---|
| Army Recruiter output | Multiplied by readiness %. See [Army Recruiters](../04-military/army-recruiters.md). |
| Commerce | A *Mobilization* penalty of (100 − readiness) × 0.30 percent of base income, at most 15%. See [Shortages](shortages.md#commerce). |
| United Nations ranking | Each readiness point adds 2 to your nation's power score. See [United Nations](../08-united-nations/united-nations.md). |

## What it does not affect

Readiness does not change the combat strength of armies or units, does not remove anything from the map, and does not limit movement or purchases.

## See also

- [Shortages](shortages.md) · [Unrest](unrest.md)
- [Production, Need and Stockpile](production-need-and-stockpile.md)

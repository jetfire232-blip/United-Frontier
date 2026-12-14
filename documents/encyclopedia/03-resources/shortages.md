[Encyclopedia](../README.md) / 3 · Resources

# Shortages

*When a turn's need cannot be covered by production plus stockpile, each missing unit carries a penalty for that turn.*

| | |
|---|---|
| Comes up | The first turn processing in which a resource's Net is negative and its Stock runs out |
| Where | Resources → Stockpile (red *SHORTAGE* on the line; *NATIONAL EFFECTS* at the bottom); Overview → *RESOURCE ALERT* |

## When a shortage exists

At the start of turn processing, for each resource:

```
missing   = Need − Available            (only if positive)
uncovered = missing − Stock used        (the stockpile is emptied first)
```

`uncovered` is the shortage. It is counted **per unit**: being 2 Oil short is twice the penalty of being 1 Oil short.

A shortage is worked out fresh every turn. Nothing accumulates except unrest.

## Penalty per uncovered unit

| Resource | Readiness | Commerce | Unrest |
|---|---|---|---|
| Oil | −15 | | |
| Iron | −12 | | |
| Food | −10 | | +3 |
| Gas | −5 | −3% (default; host setting *Shortage Penalty per Essential Resource*, 0–10) | |
| Rare Earths | −3 | −1% | |
| Lithium | −2 | −1% | |
| Coal | | −2% | |
| Copper | | −2% | |

## How the penalties are applied

### Readiness

All readiness penalties are added up, capped at 50, and subtracted from 100. See [Military Readiness](military-readiness.md).

### Commerce

Two percentages are taken from your base income in the turn's settlement:

| Part | Calculation | Cap |
|---|---|---|
| **Commerce Penalty** | The sum of the Commerce column above | 15% |
| **Mobilization** | (100 − readiness) × 0.30, rounded | 15% |
| Both together | | 25% |

The Stockpile view shows both under *NATIONAL EFFECTS*: `Readiness: 63% | Commerce Penalty: -0% | Mobilization: -11% | Unrest: 3`.

### Unrest

- Each uncovered Food unit adds 3 unrest.
- If Food is covered but any other resource is short, unrest rises by 1 for the turn (in total, not per unit).
- If nothing is short, unrest falls by 2.

See [Unrest](unrest.md). The host can switch these three unrest rules off with *Allow sustained shortages to create national unrest*.

## What a shortage does not do

- It does not remove armies, units, Recruiters, Airports or facilities.
- It does not stop units from moving or fighting.
- It does not block purchases, except that a purchase needing a resource from your stockpile fails while the stockpile is empty.

## Worked example

A nation with no surplus and an empty stockpile builds one Lv.1 Army Recruiter. The Recruiter adds 1 Oil, 1 Food and 1 Iron to Need, so each is 1 unit short.

| Effect | Calculation | Result |
|---|---|---|
| Readiness | 100 − (15 + 10 + 12) | 63% |
| Mobilization | (100 − 63) × 0.30 = 11.1 | −11% of base income |
| Commerce Penalty | No Gas, Coal, Copper, Rare Earths or Lithium shortage | −0% |
| Unrest | 1 Food uncovered | +3 this turn |
| Recruiter output | 4 armies × 63% = 2.52, rounded (with a 0% ideology modifier) | 3 armies instead of 4 |

Readiness, Mobilization and the +3 unrest repeat every turn until Need is covered again. Because unrest accumulates, it reaches 21 at the seventh such turn; from then on the 20–39 [unrest](unrest.md) tier applies as well (−3% Commerce, −5% Recruiter output, which rounds this Recruiter down to 2 armies).

## Ending a shortage

A shortage ends in the first turn processing where Available plus Stock covers Need. The ways to change either side are listed in [Production, Need and Stockpile](production-need-and-stockpile.md#why-you-start-with-an-empty-stockpile). Readiness returns to its normal value in that same processing; unrest starts falling by 2 per turn.

## See also

- [Military Readiness](military-readiness.md) · [Unrest](unrest.md)
- [Commerce](../01-getting-started/commerce.md)

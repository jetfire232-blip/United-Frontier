[Encyclopedia](../README.md) / 5 · Markets

# Company Confidence

*A 0–100 score on your flagship company. It nudges the share price up or down every turn.*

| | |
|---|---|
| Comes up | Turn 1, when your flagship is created (base value 50) |
| Where | Overview → **Readiness & stability** → *Company confidence* and *Stock move from confidence*; each company's page |
| Recalculated | At every turn processing |

## How it is calculated

```
confidence = base
           + tax policy points
           + ideology points
           + economic strategy points
           − 1 for every full 10 points of unrest
           − 10 while a War.app Sanctions card is active on your nation
           − 10 while UN sanctions are active on your nation
```

The result is kept between 0 and 100. During an [Economic Reform](../10-later-in-the-game/economic-reform.md) period it is then multiplied by 0.85.

| Term | Values |
|---|---|
| Base | 50. Raised by 8 (to at most 100) each time your company completes an [acquisition](acquisitions.md). |
| Tax policy | Low +5, Standard 0, High −5 |
| Ideology | Free Market +2, Capitalist +3, Social Democratic +2, State Capitalist +4, Socialist +1, Communist 0, Fascist +3, Nationalist +2 |
| Economic strategy | Growth +2, Balanced 0, Conservative +4 |
| Sanctions card | A flat −10 however many cards are active. It stacks with the UN penalty for −20 in total. |

**Example.** Standard taxes (0), State Capitalist (+4), Conservative (+4), unrest 27 (−2): 50 + 8 − 2 = 56.

## What it does

Confidence adds `(confidence − 50) × 0.06` percentage points to the company's price change each turn, limited to ±3.

| Confidence | Effect on the turn's price change |
|---|---|
| 0 | −3.0 points |
| 40 | −0.6 |
| 50 | 0 |
| 60 | +0.6 |
| 100 | +3.0 |

It is one of four parts of the price change; see [Stock Market](stock-market.md#how-the-price-moves). A low confidence does not by itself mean the price falls.

Confidence has no other direct effect on your nation. AI nations and the AI Manager also look at a company's confidence when choosing shares to buy or sell.

## See also

- [Stock Market](stock-market.md)
- [Unrest](../03-resources/unrest.md) · [Resolutions](../08-united-nations/resolutions.md)

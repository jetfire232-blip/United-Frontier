[Encyclopedia](../README.md) / 2 · Turn 1: National Setup

# Flagship Company

*Steps 4 and 5 of National Setup create your nation's publicly traded company.*

| | |
|---|---|
| Comes up | Turn 1, National Setup steps 4 (name) and 5 (company strategy) |
| Limit | One company per nation |
| Change later | Strategy: [Economic Reform](../10-later-in-the-game/economic-reform.md). Name: cannot be changed. |

## What gets created

When you confirm National Setup, your flagship is listed on the [Stock Market](../05-markets/stock-market.md) straight away.

| Property | Value |
|---|---|
| Name | What you typed: 2–40 characters on one line, and no other company may have the same name (upper/lower case is ignored) |
| Total shares | 100 |
| Founder shares | 20, placed in your portfolio at no cost (default; host setting *Founder Starting Ownership*, 5–50%) |
| Public shares | The remaining 80, available for anyone to buy |
| Starting confidence | 50 out of 100 |
| Starting price | See below |

### Starting price

```
reference price = 15 + 2 × √(your base income)      (kept between 10 and 150)
starting price  = reference price × strategy multiple (rounded)
```

**Example.** Base income 100 gives a reference price of 35. A Growth company lists at 44, a Balanced company at 35, a Dividend company at 23.

## Company strategy

| | Growth | Balanced | Dividend |
|---|---|---|---|
| Listing price multiple | ×1.25 | ×1.00 | ×0.65 |
| Dividend pool (share of your base income per turn) | 2% | 4% | 5%, rising to 6% or 7% |
| How strongly your income changes move the price | ×1.35 | ×1.00 | ×0.45 |
| Size of the random price swing | ×0.30 | ×0.25 | ×0.15 |
| Founder's proceeds on early share purchases | 100% of the price | 85% | 70% |

- The Dividend strategy's pool is 6% when your income grew by at least 5% since last turn and 7% when it grew by at least 15%.
- The last row applies to the first 80 shares of your company bought in total (the number of public shares at listing). See [Stock Market](../05-markets/stock-market.md#buying) for the exact rule.

How prices move is in [Stock Market](../05-markets/stock-market.md); how the pool is paid out is in [Dividends](../05-markets/dividends.md).

## Owning the company

As the owner you get extra controls on your company's page (Markets → Buy shares & funds → Buy shares → **VIEW / TRADE COMPANY** on your own company):

- **Issue shares** in blocks of 10, 25 or 50. See [Stock Market](../05-markets/stock-market.md#issuing-shares).
- **Turn acquisition offers on or off.** See [Acquisitions](../05-markets/acquisitions.md).

Your policies and condition feed into the company through [Company Confidence](../05-markets/company-confidence.md).

## Losing the company

The only way to lose your flagship is to accept an [acquisition](../05-markets/acquisitions.md) offer. After a waiting period you can found a replacement from the Markets tab.

## Where you see it

- Overview → **YOUR NATION** → *Flagship Company* and *Company Strategy*
- Overview → **COMMAND DASHBOARD** → flagship price line
- Markets → Buy shares & funds → Buy shares

## See also

- [Stock Market](../05-markets/stock-market.md) · [Dividends](../05-markets/dividends.md) · [Company Confidence](../05-markets/company-confidence.md)

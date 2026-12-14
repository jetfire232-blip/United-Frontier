[Encyclopedia](../README.md) / 5 · Markets

# Dividends

*Every turn each company pays Commerce to whoever holds its shares. The size of the payment follows the owner's income.*

| | |
|---|---|
| Comes up | The first turn processing after you hold shares |
| Where | Paid in the per-turn [settlement](../01-getting-started/commerce.md#the-per-turn-settlement); totals under Markets → **My portfolio** |
| Paid | Every turn |

## The dividend pool

```
pool = owner's base income × pool rate × payout scale
     + acquired-business earnings
```

| Term | Value |
|---|---|
| Pool rate | By company strategy: Growth 2%, Balanced 4%, Dividend 5%. A Dividend company's rate is 6% when its owner's income grew by at least 5% since last turn, and 7% when it grew by at least 15%. |
| Payout scale | 100% (host setting *Dividend Payout Scale*, 25–300%) |
| Acquired-business earnings | Added permanently by each [acquisition](acquisitions.md) the company has made |

The pool is created by the game. It is **not** taken out of the owner's Commerce.

## Your share of it

```
dividend per share = pool ÷ total shares
your payment       = shares you hold × dividend per share
```

- Payments are whole Commerce. Any fraction is carried over and added to your next payment from the same company.
- Shares that nobody holds (still in the available pool) receive nothing; their part of the pool is not redistributed.
- Founder shares count like any others: the owner is paid for the shares the owner holds.

**Example.** A Balanced company whose owner earns 500 per turn has a pool of 20. With 100 total shares that is 0.20 per share. A holder of 10 shares accrues 2 Commerce per turn; a holder of 3 shares accrues 0.6 per turn and is paid 1 Commerce on the second turn, with 0.2 carried forward.

## Where to see it

- A company's page shows its last dividend yield.
- Markets → Rankings & news → **Stock leaders and prices** lists the *Top 5 Dividend* companies by dividend per share.
- **My portfolio** shows your total dividends received.

## See also

- [Flagship Company](../02-turn-1-national-setup/flagship-company.md) for the company strategies
- [Stock Market](stock-market.md) · [Global ETF](global-etf.md)

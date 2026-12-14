[Encyclopedia](../README.md) / 5 · Markets

# Global ETF

*One fund that tracks the five largest companies. Its shares are bought and sold like a company's.*

| | |
|---|---|
| Comes up | Turn 2 (the fund is created when Turn 1 is processed) |
| Where | Markets → Buy shares & funds → **Global ETF** |
| Cost | The ETF share price; no fees |

## The fund

There is one fund in the game, the **Global Market ETF**. It starts at a price of 100 with 1,000 shares.

- **Holdings:** the five companies with the largest market value (price × total shares), or fewer if fewer companies are listed.
- **Rebalance:** the holdings are chosen again every 5 turns. A rebalance appears in the news feed. A holding that is acquired in between stays in the list until the next rebalance.

The screen and the Market Overview both show the current *Top 5 ETF Holdings*.

## Price

Each turn the ETF price changes by the **average** percentage price change of its holdings that turn. The price is kept to two decimals and never goes below 1.

## Payments to holders

| Payment | When | Amount |
|---|---|---|
| ETF dividend | Every turn | `shares × ETF price × average dividend yield of the holdings`, where a holding's yield is its dividend per share ÷ its price. Rounded to whole Commerce. |
| Rebalance bonus | At each rebalance (every 5 turns) | 1% of the value of your ETF shares at the price before that turn's update, rounded, at least 1 Commerce |

Both are created by the game and paid in the per-turn [settlement](../01-getting-started/commerce.md#the-per-turn-settlement).

## Buying and selling

On the Global ETF screen, set the number of shares and press **BUY ETF** or **SELL ETF**.

- Buying costs `shares × price`, rounded, and is limited by the shares available in the fund.
- Selling pays the same value back and returns the shares to the fund.
- Both are immediate. There is no fee and no holding period.

During Turn 1 the fund does not exist yet, so a purchase does nothing.

## See also

- [Stock Market](stock-market.md) · [Dividends](dividends.md)
- [Rankings and News](rankings-and-news.md)

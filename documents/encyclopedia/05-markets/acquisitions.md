[Encyclopedia](../README.md) / 5 · Markets

# Acquisitions

*One nation's flagship buys another's outright. The target's shareholders are cashed out and the target company is delisted.*

| | |
|---|---|
| Comes up | Once two nations have flagships and the target's owner has switched acquisition offers on |
| Where | The target company's page → **FLAGSHIP ACQUISITION** |

## Opening your company to offers

Acquisition is opt-in. On your own company's page, in the **FLAGSHIP ACQUISITION** section, press **TURN ACQUISITION OFFERS ON** (or **OFF**). A company whose owner has not switched offers on cannot receive any.

Switching offers off blocks new offers only. Offers already received stay listed and can still be accepted or rejected.

## Making an offer

On the target's page press **MAKE ACQUISITION OFFER**. You must own an active flagship yourself.

```
offer price = target's market value × acquisition premium
market value = share price × total shares
```

The premium is 150% (host setting *Flagship Acquisition Premium*). The price, and the market value used for the effects below, are fixed when the offer is made.

- You need the full price in Commerce to make the offer, but nothing is deducted or reserved yet.
- A buyer has at most one offer on a company. Making another offer on the same company replaces the earlier one at the current price.
- An offer does not expire and cannot be withdrawn by the buyer.

## Answering an offer

The target's owner sees each offer on the company page with **ACCEPT** and **REJECT**. Rejecting deletes the offer.

## What happens on ACCEPT

Everything is immediate.

| Who | What happens |
|---|---|
| Buyer | Pays the offer price. If the buyer no longer has enough Commerce, or no longer has an active flagship, ACCEPT fails and nothing changes. |
| Every shareholder of the target | Is paid `offer price × shares held ÷ total shares` (rounded down) and the shares are removed |
| Seller (the target's owner) | Is paid for the shares the seller held, plus whatever is left of the offer price after all shareholders are paid |
| Target company | Becomes inactive and is delisted. All other offers on it are cleared. |
| Buyer's flagship | See below |

The acquisition appears in the news feed.

### Effect on the buyer's flagship

| | Change |
|---|---|
| Share price | Rises by `target's market value at the time of the offer ÷ buyer's total shares`, rounded |
| Base confidence | +8, up to 100 |
| Dividend pool | Permanently larger by 5% of that same market value per turn (host setting *Acquired Business Dividend Pool*, 0–10%) |

The buyer does not get a second company. The larger dividend pool is paid out to the buyer flagship's shareholders like any other [dividend](dividends.md); it is not national income.

**Example.** A target priced at 30 with 100 shares has a market value of 3,000. At a 150% premium the offer is 4,500, or 45 per share. An investor holding 20 shares receives 900. A buyer flagship with 100 shares gains 30 on its share price and 150 Commerce per turn in its dividend pool (1.50 per share).

## After being acquired

The seller's nation has no flagship. During a waiting period of 3 turns (host setting *Replacement Flagship Cooldown*) its Markets tab shows *Replacement flagship available on Turn N.*, where N is the mod's turn counter. Afterwards the tab shows *YOUR NATION DOES NOT CURRENTLY CONTROL A FLAGSHIP COMPANY* and an **ESTABLISH NEW FLAGSHIP** button.

Press it, enter a name and a company strategy (Balanced unless changed), and press **CREATE FLAGSHIP**. The new company is created immediately: 100 shares, founder shares, and a starting price from your current income. It starts with acquisition offers switched off. Unlike those of the original flagship, its founder shares cannot be sold.

## AI-owned companies

An offer can be sent to an AI nation's company that has offers switched on, but AI nations do not accept acquisition offers in v16.

## See also

- [Flagship Company](../02-turn-1-national-setup/flagship-company.md) · [Stock Market](stock-market.md)
- [Company Confidence](company-confidence.md) · [Dividends](dividends.md)

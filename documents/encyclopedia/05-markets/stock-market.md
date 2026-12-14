[Encyclopedia](../README.md) / 5 · Markets

# Stock Market

*Every nation's flagship company is listed here. Anyone can buy and sell its shares, and its price moves once per turn.*

| | |
|---|---|
| Comes up | Turn 1 for human companies; AI companies are listed once Turn 1 has been processed |
| Where | Markets → Buy shares & funds → **Buy shares** |
| Cost | The share price; no fees |

## The Markets tab

| Button | Leads to |
|---|---|
| **Buy shares & funds** | **Buy shares** (the company list) and **Global ETF** |
| **My portfolio** | Your holdings, their value, profit and loss, dividends received |
| **Rankings & news** | Stock leaders, rankings, the news feed. See [Rankings and News](rankings-and-news.md). |
| **Trade & investing tools** | [Trade agreements](trade-agreements.md), [Investment projects](investment-projects.md), [AI Manager](ai-manager.md) |
| **How It Works** | The in-game rules summary |

## A company

Each nation has at most one company: its [flagship](../02-turn-1-national-setup/flagship-company.md). Press **VIEW / TRADE COMPANY** in the company list to open its page, which shows price, shares available, confidence, dividend information and the list of shareholders.

A company starts with 100 shares. *Shares available* is the pool that can be bought right now.

## Buying

On the company page, set the number of shares with **−1 / +1 / +5** and press **BUY SHARES**.

- Cost: `shares × current price`, deducted immediately. The shares are yours immediately.
- You can buy as many shares as are available and you can pay for.
- You can buy shares of any company, including your own and those of nations you are at war with.

**Where the Commerce goes.** A flagship founded through National Setup, or as a replacement flagship, starts with a *founder's allowance* equal to its public shares at listing (80 by default).

- Every share bought uses up one unit of the allowance, whether the share is original, resold or newly issued.
- For shares covered by the allowance, the founder receives part of the price: 100% for a Growth company, 85% for Balanced, 70% for Dividend.
- If the founder is the buyer, the allowance is used up and nothing is paid.
- Once the allowance reaches 0, purchases pay no one. Issuing shares and stock splits do not refill it.
- Companies that were set up automatically (those of AI nations, and of nations assigned a setup at the deadline) have no allowance.

## Selling

On the company page, set the number and press **SELL SHARES**.

- You receive `shares × current price` immediately, with no fee. The shares return to the available pool.
- **Two-turn hold.** After buying shares of a company on Turn *N*, you can sell shares of that company from Turn *N* + 2 (from Turn 4 if you bought on Turn 1). Each new purchase restarts the wait. Until then the server answers *"You must hold newly purchased shares for at least 2 turns before selling."*
- **Founder shares.** The founder shares of a replacement flagship, and of a company that was set up automatically, cannot be sold (*"… Founder shares are protected."*). The founder shares of a flagship founded through National Setup can be sold.

## How the price moves

At each turn processing the price changes by a percentage built from four parts:

| Part | Calculation | Range |
|---|---|---|
| Owner's income | Half of the owner's base-income change since last turn, in percent, then × the company-strategy factor (Growth 1.35, Balanced 1.00, Dividend 0.45) | ±8 before the factor |
| Demand | (shares bought − shares sold this turn) ÷ total shares × 25 | ±5 |
| Random | A random whole number between −volatility and +volatility, × the company-strategy factor (Growth 0.30, Balanced 0.25, Dividend 0.15) | Volatility is 10 (host setting *Base Stock Market Volatility*, 1–30) |
| Confidence | (confidence − 50) × 0.06 | ±3 |

Then:

1. The four parts are added and the sum is limited to **±15%**.
2. The owner's combined **Market modifier** (ideology + economic strategy + tax policy) is applied: a gain is multiplied by (1 + modifier), a loss by (1 − modifier).
3. The new price is rounded to a whole number and never goes below 1.

**Example.** Income +10% (part: +5, Balanced), 10 more shares bought than sold out of 100 (+2.5), random +1.0, confidence 60 (+0.6): +9.1%. With a Market modifier of +10% the move is +10.0%. A price of 40 becomes 44.

## Issuing shares

The owner's page has **FLAGSHIP OWNER CONTROLS** with **+10**, **+25** and **+50**.

- The new shares are added to the company's total and to the pool available for purchase.
- The owner receives no Commerce for issuing, and issuing does not add to the founder's allowance described under Buying.
- A company that issued on Turn *N* can issue again on Turn *N* + 5 (on Turn 7 if it issued on Turn 1).

**In v16**, if a flagship founded through National Setup issues shares in the same turn it was founded, before any turn has been processed, the game records only the issued block (10, 25 or 50) as the company's total number of shares.

Issuing increases the total number of shares, so each existing share is a smaller fraction of the company and of its [dividend](dividends.md) pool.

## Stock splits

If a price reaches 700 or more after the turn's update, the stock splits 2-for-1: the price is halved and every holding, and the available pool, is doubled.

## Your portfolio

**My portfolio** lists each holding with shares, value and unrealised profit or loss, your ETF position, and totals for dividends received and realised profit.

Holdings are public. Every company page lists its shareholders, and Diplomacy → any player → **Portfolio** shows that nation's company holdings and their value.

## See also

- [Flagship Company](../02-turn-1-national-setup/flagship-company.md) · [Company Confidence](company-confidence.md) · [Dividends](dividends.md)
- [Global ETF](global-etf.md) · [Acquisitions](acquisitions.md)

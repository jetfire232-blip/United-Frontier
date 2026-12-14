[Encyclopedia](../README.md) / 5 · Markets

# AI Manager

*An optional assistant for human players. At each turn processing it spends part of your Commerce on market and development purchases within a budget you set.*

| | |
|---|---|
| Comes up | Turn 1, after National Setup |
| Where | Overview → **AI MANAGER**, or Markets → Trade & investing tools → **AI Manager** |
| Host switch | *Allow human players to enable the AI Manager* (on by default) |
| Default state | Off |

## Controls

| Control | What it does |
|---|---|
| **RECURRING BUDGET** + **UPDATE / ACTIVATE** | Switches the manager on and sets how much it may spend each turn (minimum 25; presets 100 / 250 / 500 / 1000 / 2500). This is a spending limit on your own Commerce. Nothing is deducted in advance. |
| **ONE-TIME EXTRA BUDGET** + **PAY & RESERVE FOR NEXT TURN** | Deducts the amount now (minimum 25; presets 500 / 1000 / 2500 / 5000) and reserves it for the next turn processing only. Only one such payment can be pending. It also switches the manager on. |
| **PAUSE MANAGER NEXT TURN** | Shown while the manager is on. Schedules it to switch off at the next turn processing. (Pressed during Turn 1, the manager still acts once when Turn 1 is processed.) |

The screen also shows the manager's status, both budgets, the amount reserved, and last turn's spending split into Markets, Economy and Resources/Military.

## How the budget works

At the start of turn processing:

1. Any reserved one-time payment is returned to your balance.
2. The manager's budget for the turn is `recurring budget + one-time amount`, limited to the Commerce you have.
3. The manager spends up to that budget. Its purchases are deducted like your own.
4. Whatever it does not spend simply stays in your balance. The one-time amount does not carry over to later turns.

**Example.** You have 1,000 Commerce and pay 500 as a one-time budget: 500 available, 500 reserved. If the manager spends 300 next turn, you have 700 afterwards, before any other income or spending.

## What it can do

Each turn the manager goes through these in order, as far as the budget allows:

1. Share trading, at most once every two turns: sell up to 2 shares of one holding or, if it sold nothing, buy up to 3 shares of one company.
2. Publish an [investment project](investment-projects.md), if you have none funding or running. It uses seven of the twelve project types and contributes 25% of the goal.
3. Invest in another nation's open project.
4. If at least 50 of the budget is left, spend up to 80% of the remainder on: upgrading resource facilities for resources you are short of, building Army Recruiters, building an Airport, and, while you are at war, Air Wings, Airport and Recruiter upgrades, Tank Battalions and Drones.

Conditions:

- Step 4 is skipped in games with 25 or more active nations, and when the host has switched Military Systems off.
- Steps 2 and 3 also require the host settings *Allow AI nations to create investment projects* and *Allow AI nations to invest in projects*.
- Once step 4 has found your nation at war, the manager stops buying shares, publishing projects and investing. It still sells shares and runs step 4.
- For shares and projects the manager leaves part of your Commerce untouched (40% by default, the host's *AI Base Treasury Reserve*).

The manager pays the same prices as you and obeys the same limits, with two differences: its share trades neither start nor respect the [two-turn hold](stock-market.md#selling), and its project investments are applied at once, so they cannot be cancelled as pending investments.

## What it never does

The manager does not declare war or make peace, answer proposals, change your policies, sign Trade Agreements, buy ETF shares, make acquisition offers, vote in the United Nations, or give movement and attack orders.

## See also

- [Commerce](../01-getting-started/commerce.md)
- [Stock Market](stock-market.md) · [Investment Projects](investment-projects.md)

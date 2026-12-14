[Encyclopedia](../README.md) / 2 · Turn 1: National Setup

# National Setup

*Five choices that define your nation. Nothing else in the mod works for you until they are confirmed.*

| | |
|---|---|
| Comes up | Turn 1, as soon as you open the mod menu |
| Where | The mod menu opens on it; later: Overview → **OPEN NATIONAL SETUP** |
| Deadline | End of Turn 1 (default; host setting, 1–10) |
| Cost | None |

## The wizard

The screen is titled **Build your nation** and walks through five steps and a review page. Use **Continue** and **Back** to move between them.

| Step | You choose | Entry |
|---|---|---|
| 1 · Ideology | One of eight ideologies | [Ideology](ideology.md) |
| 2 · Economic strategy | Growth, Balanced or Conservative | [Economic Strategy](economic-strategy.md) |
| 3 · Taxes | Low, Standard or High (Standard is pre-selected) | [Tax Policy](tax-policy.md) |
| 4 · Flagship company | A company name, 2–40 characters, not used by any other company | [Flagship Company](flagship-company.md) |
| 5 · Company strategy | Growth, Balanced or Dividend | [Flagship Company](flagship-company.md) |
| Review | Check the five choices, then **Confirm setup** | |

Tap an option to select it (a `✓` appears) and read its one-line description.

### Projected impact

Every step except the name step shows a **Projected impact** block that recalculates as you tap options:

| Line | What it previews |
|---|---|
| Commerce / turn: A → B | Your base income before and after the combined Commerce modifier |
| Lv. 3 recruiter example | Armies per turn from one Level 3 Recruiter before and after the ideology modifier |
| Share price reference • Market ±% | The listing price your company would get with the company strategy currently selected (Balanced until you pick one), and the combined Market modifier |
| Example after a +5% move | What a +5% price move becomes with that Market modifier |
| Example payout on 100 | A sample investment payout with the combined Investment modifier |
| Company confidence: ± points | The combined confidence points from your choices |

The preview does not include unrest or shortages.

## What the modifiers mean

Each policy option carries some of these modifiers. They add together across ideology, economic strategy and tax policy.

| Modifier | What it changes |
|---|---|
| Commerce % | A percentage of your base income added or removed every turn. See [Commerce](../01-getting-started/commerce.md). |
| Market % | Scales your flagship's price movement each turn: gains are multiplied by (1 + %), losses by (1 − %). See [Stock Market](../05-markets/stock-market.md). |
| Investment % | Scales the profit of successful investment projects **you created**, for every investor in them. See [Investment Projects](../05-markets/investment-projects.md). |
| Confidence | Points added to your flagship's [Company Confidence](../05-markets/company-confidence.md). |
| Recruiter % | Ideology only. Added to your [Army Recruiter](../04-military/army-recruiters.md) output. |

## Before you confirm

Until setup is confirmed:

- Every mod action is refused with *"National Setup is required before you can use Trade Agreements, Investments, Diplomacy, Economic Reform, or other Global Economy systems."* The only exceptions are the Olympics actions.
- Your attacks on other nations' territories are skipped in any turn that is processed while you still have no setup. Attacks on neutral territories and transfers work normally. (On the deadline turn the automatic setup below is assigned before orders are played, so that turn's attacks fall under the normal [war rule](../06-diplomacy/relations.md#the-attack-rule).)
- Other nations cannot send you trade proposals, peace offers or Non-Aggression Pact offers.
- You receive no policy Commerce adjustment and no Trade Agreement income.
- Resources are still produced and consumed for you, and shortages still apply.

You can still browse every tab.

## If you miss the deadline

At the start of processing for the deadline turn (Turn 1 by default), every nation that has not confirmed is given a complete setup automatically: all five choices are assigned together and the company is named *"\<your name\> Holdings"* (shortened to 40 characters; your player number is added if the name is taken).

The assigned combination is one of these five. Which one is determined by your player number and base income:

| Ideology | Economic strategy | Taxes | Company strategy |
|---|---|---|---|
| Free Market | Growth | Low | Growth |
| Capitalist | Growth | Standard | Balanced |
| Social Democratic | Balanced | Standard | Dividend |
| State Capitalist | Balanced | High | Balanced |
| Socialist | Conservative | High | Dividend |

AI nations receive their setup the same way the first time a turn is processed, so during Turn 1 they have no ideology and no company yet.

## Changing your choices later

Ideology, economic strategy, taxes and company strategy can be changed after setup through [Economic Reform](../10-later-in-the-game/economic-reform.md). The company name cannot be changed.

## See also

- [Ideology](ideology.md) · [Economic Strategy](economic-strategy.md) · [Tax Policy](tax-policy.md) · [Flagship Company](flagship-company.md)
- [Relations](../06-diplomacy/relations.md) for the rule that attacks require a declared war

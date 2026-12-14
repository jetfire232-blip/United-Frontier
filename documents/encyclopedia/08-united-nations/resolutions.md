[Encyclopedia](../README.md) / 8 · United Nations

# Resolutions

*The five things the Security Council can do to a nation.*

| | |
|---|---|
| Comes up | Once the United Nations is active (Turn 3 by default) |
| Where | United Nations → **PROPOSE RESOLUTION** |
| Takes effect | In the turn processing where the vote closes and the resolution passes (per-turn charges start at the following one) |

How to propose and how votes are counted is in [Proposing and Voting](proposing-and-voting.md).

## At a glance

| Type | Proposer chooses | Effect on the target | Lasts |
|---|---|---|---|
| [Sanctions](#sanctions) | Duration, 2–6 turns | −10% of base income and +5 unrest each turn; −10 company confidence | The chosen duration |
| [Embargo](#embargo) | Nothing | Trade Agreement income and resource trading are suspended | 3–4 turns (see below) |
| [Aid](#aid) | Amount, 50–1,000 Commerce | Receives the amount | One payment |
| [Condemnation](#condemnation) | Nothing | +5 unrest | One time |
| [Ceasefire](#ceasefire) | Duration, 2–6 turns | Peace with the proposer; no new declaration between the two | The chosen duration |

A passed resolution cannot be repealed or ended early. A second sanctions, embargo or ceasefire resolution against the same nation replaces the end date of the first, which can shorten it as well as extend it. Each aid resolution pays again, and each condemnation adds its unrest again.

## Sanctions

**Proposer chooses:** a duration from 2 to 6 turns (host settings *Sanctions Minimum / Maximum Duration*).

At each turn processing for the chosen number of turns, starting with the one after the resolution passes, the target:

- loses Commerce equal to **10% of its base income**. The Commerce is removed from the game, not given to anyone;
- gains **5 unrest** (if the host's unrest setting is on). See [Unrest](../03-resources/unrest.md).

While the sanctions are active, the target's flagship has **−10 [company confidence](../05-markets/company-confidence.md)**.

Sanctions do not affect the target's Trade Agreements, resource trading or ability to act.

This is separate from War.app's **Sanctions card**. The card works as War.app defines it, and the mod adds a −10 company confidence penalty while a card is active on a nation. Card and UN sanctions together give −20.

## Embargo

**Proposer chooses:** nothing. The duration is fixed.

While the embargo is active, for the target:

| Area | Effect |
|---|---|
| [Trade Agreements](../05-markets/trade-agreements.md) | No income is paid to **either** side of any agreement involving the target. The agreements themselves stay in place. |
| [Private Supply Contracts](../03-resources/private-supply-contracts.md) | Deliveries to and from the target are paused. The contracts stay in place and resume afterwards. New offers and requests involving the target are refused. |
| [Public Resource Market](../03-resources/public-resource-market.md) | The target cannot post or fill offers, and nobody can fill the target's offers. The target can still cancel its own. |

Trade Agreement income is withheld in the turn processing where the embargo passes and in the next three. Contract deliveries are paused for the next three. The Public Resource Market and new contract offers are blocked during the four turns after the resolution passes.

## Aid

**Proposer chooses:** an amount from 50 to 1,000 Commerce in steps of 50 (all three are host settings).

When the resolution passes, the target receives the amount once, in that turn's [settlement](../01-getting-started/commerce.md#the-per-turn-settlement). The Commerce is created by the game; it is not taken from the proposer or from Council members.

Because a resolution's target cannot be the proposer, a nation cannot propose aid for itself.

## Condemnation

**Proposer chooses:** nothing.

When the resolution passes, the target gains **5 unrest**, once. There is no other effect.

## Ceasefire

**Proposer chooses:** a duration from 2 to 6 turns (host settings *Ceasefire Minimum / Maximum Duration*). The target must be a nation the proposer is **currently at war with**; the form only lists such nations.

If the proposer and the target are still at war when the resolution passes:

- peace is made between **those two nations** (other wars are not affected);
- neither of the two can [declare war](../06-diplomacy/declaring-war.md) on the other for the chosen number of turns. This period **replaces** the normal [peace cooldown](../06-diplomacy/peace.md) rather than adding to it.

If they have already made peace, the resolution is recorded as passed and has no effect.

Like the normal cooldown, the ceasefire blocks direct declarations. It does not prevent the two nations from ending up at war through the JOIN buttons under CURRENT WARS, through a [Faction War](../07-factions/faction-war.md), or through an AI nation entering its partner's war.

## Seeing what is in force

The United Nations tab shows resolutions under vote and the list of results, but not what is currently in force. Signs that a resolution is acting on your nation:

- **Sanctions:** your company's page shows the UN sanctions confidence penalty, and your Commerce settlement and unrest change each turn.
- **Embargo:** resource trading buttons answer *"A UN embargo currently blocks…"* and Trade Agreement income stops arriving. The *Automatic trade bonus* line on Overview keeps showing the usual figure.

## See also

- [United Nations](united-nations.md) · [Proposing and Voting](proposing-and-voting.md)
- [Unrest](../03-resources/unrest.md) · [Company Confidence](../05-markets/company-confidence.md)

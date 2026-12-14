[Encyclopedia](../README.md) / 6 · Diplomacy

# Relations

*Every pair of nations is either at peace or at war. Attacks on another nation only work during an official war.*

| | |
|---|---|
| Comes up | Turn 1: all nations start at peace (the host can start everyone at war instead) |
| Where | **Diplomacy** tab |

## Peace and war

Two nations have exactly one of two statuses: **PEACE** or **WAR**. Everything else is a condition layered on top of peace:

| Condition | Meaning | Entry |
|---|---|---|
| War declared, not yet active | Still peace until the declaration delay has passed | [Declaring War](declaring-war.md) |
| Non-Aggression Pact | Peace, and neither side can declare war | [Non-Aggression Pacts](non-aggression-pacts.md) |
| Alliance | Peace, and neither side can declare war | [Alliances](alliances.md) |
| Peace cooldown or UN ceasefire | Peace, and neither side can declare war for some turns | [Peace](peace.md) |

## The attack rule

When the turn's orders are played, the mod checks every attack:

| Your order | Result |
|---|---|
| Attack on a **neutral** territory | Carried out normally |
| Transfer between your own territories | Carried out normally |
| Attack on a nation you are **at war** with | Carried out normally |
| Attack on a nation you are **not** at war with | **Skipped** |
| Any attack on another nation in a turn processed while you have no National Setup | **Skipped** (only possible if the host has moved the setup deadline past Turn 1; see [National Setup](../02-turn-1-national-setup/national-setup.md#before-you-confirm)) |

A skipped order is treated by War.app as if it had never been entered: no armies move and nothing is lost. War.app adds a notice to the turn's order list telling you the order was skipped.

In v16 this rule is always on. The host option *Require an official declaration of war…* does not switch it off.

## Cards

| Card | Rule added by the mod |
|---|---|
| Gift Card | A gift to a nation you are at war with is skipped (host setting *Block Gift Cards sent directly between nations officially at war*, on by default). Gifts at peace are allowed. |
| Airlift Card | Needs an Airport at both ends when the host has Airports enabled. See [Airlift Cards](../04-military/airlift-cards.md). |
| Sanctions Card | Works as in War.app. In addition, the target's flagship loses 10 [confidence](../05-markets/company-confidence.md) while the card is active. |
| Other cards | No change. They can be played on nations you are at peace with. |

## The Diplomacy tab

From top to bottom:

1. Shortcut buttons **Trade agreements** and **Factions**.
2. Filters **ALL / PLAYERS / AI / AT WAR / AT PEACE** and a search box.
3. One button per nation still playing. Tapping it opens that nation's profile.
4. **CURRENT WARS**: one card per conflict. See [Declaring War](declaring-war.md#current-wars-and-joining).
5. A pending [War Event](war-events.md), if you have one.
6. Incoming **PEACE OFFERS**, **NON-AGGRESSION PACT OFFERS** and **ALLIANCE OFFERS**, each with **ACCEPT** and **REJECT**.
7. **DIPLOMACY HISTORY**: the ten most recent public events.

There is no list of the offers you have sent, and the buttons that send them give no confirmation. Each offer is recorded as a line in DIPLOMACY HISTORY, which every nation can read. A second offer of the same kind to the same nation is refused while the first is pending.

## A nation's profile

| Tab | Shows |
|---|---|
| **Summary** | Relationship, Commerce per turn, ideology, tax policy, economic strategy, company strategy, flagship company name, pact and alliance status, known military assets, recent history with that nation |
| **Portfolio** | The company shares that nation holds and their value |
| **Relations** | A status line and the action buttons below |

### Action buttons

| Button | Shown when | Entry |
|---|---|---|
| **DECLARE WAR** | Not at war, and no pending declaration, pact or alliance | [Declaring War](declaring-war.md) |
| **PROPOSE 3-TURN NAP** | Same | [Non-Aggression Pacts](non-aggression-pacts.md) |
| **PROPOSE ALLIANCE** | Same | [Alliances](alliances.md) |
| **END ALLIANCE** | Allied and not at war | [Alliances](alliances.md) |
| **INVITE TO FACTION** | You lead a Faction, they are in none, and you are not at war | [Factions](../07-factions/factions.md) |
| **OFFER PEACE** | At war | [Peace](peace.md) |

## AI nations

AI nations use the same rules. They answer peace, pact and alliance proposals at the next turn processing, and the answer may be a refusal. They can also make these proposals themselves and can declare war, with the same declaration delay as players.

An AI nation that is allied with, or in the same Faction as, a nation at war may enter that war on its partner's side. That war is active immediately, without a declaration delay.

## See also

- [Declaring War](declaring-war.md) · [Peace](peace.md)
- [Factions](../07-factions/factions.md) · [United Nations](../08-united-nations/united-nations.md)

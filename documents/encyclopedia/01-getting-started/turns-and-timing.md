[Encyclopedia](../README.md) / 1 · Getting started

# Turns and Timing

*What happens the moment you press a button, and what waits for the turn to advance.*

| | |
|---|---|
| Comes up | Turn 1 and every turn after |

## The three moments

Every rule in this encyclopedia resolves at one of three moments.

| Moment | When exactly | Examples |
|---|---|---|
| **Immediately** | As soon as the server answers your button press, while you are still planning your turn | Commerce is deducted for any purchase; shares are bought and sold; Airports exist; proposals are sent; a Public Market trade completes |
| **Start of turn processing** | After every player has committed, *before* War.app plays out deployments, attacks and transfers | Resource facilities finish; Recruiters finish and produce armies; resources are produced and consumed; shortages are applied; United Nations votes close; stock prices move; the Commerce settlement is paid |
| **End of turn processing** | *After* War.app has played out all attacks and transfers | Purchased units appear on the map; pending wars become active; map icons are refreshed; Airports on territories you lost are removed |

When an entry says "at the next turn advance" without more detail, it means the start of turn processing.

## Order at the start of turn processing

1. Housekeeping: surrendered nations are marked inactive; AI nations and any nation past the setup deadline receive National Setup; finished reform periods end; expired Non-Aggression Pacts lapse.
2. Olympics results and medal boosts.
3. Expired Public Market offers are returned, and a reserved AI Manager payment is released.
4. Pending resource facilities are completed.
5. Pending Army Recruiters are completed.
6. Resources: production, private contracts, need, stockpile, shortages, [readiness](../03-resources/military-readiness.md), [unrest](../03-resources/unrest.md).
7. Chip production (if the optional industry is enabled).
8. Army Recruiters add their armies to the map.
9. Faction exercises that have run out are closed.
10. United Nations: sanctions, votes, new resolutions take effect.
11. Company confidence is recalculated. Trade Agreements and proposals that can no longer stand are removed, and AI nations answer and send diplomatic offers.
12. War Events are resolved.
13. Investment projects, stock prices, the ETF, dividends.
14. AI nations and the AI Manager spend.
15. The policy Commerce adjustment is calculated.
16. All Commerce gains and losses from the steps above are paid as **one** entry, *United Frontier economy settlement*.
17. Trade Agreement income is added.

After that, War.app plays the turn's orders as usual. During that phase the mod checks each attack, Gift Card and Airlift Card (see [Relations](../06-diplomacy/relations.md) and [Airlift Cards](../04-military/airlift-cards.md)). It also limits how many armies an AI nation deploys on a border with a nation it is at peace with.

## Order at the end of turn processing

1. Pending war declarations whose delay has passed become active.
2. Trade and diplomacy offers involving nations that are gone are cleaned up.
3. Resource ownership is refreshed, so captured deposits show under their new owner.
4. Airports on territories their builder no longer owns are removed.
5. Purchased Air Wings and Special Forces are placed.
6. Purchased Tank Battalions and Drones are placed.
7. Map icons for Airports, resources, Recruiters and industry are synchronised.
8. Public rankings are updated.

## What this means in practice

- A Recruiter ordered this turn produces its first armies at the start of *this* turn's processing.
- A unit bought this turn appears at the end of this turn's processing. You can give it orders next turn.
- A resource facility ordered this turn raises production for this turn's processing. The extra unit first goes toward your need; whatever is left over is in your stockpile when the next turn opens.
- The Resources screen shows the need and shortages of the *last* processing, not a forecast of the next one.

## Turn numbers shown by the mod

The mod keeps its own turn counter, which counts the turns the server has processed (territory picking does not count). From Turn 2 on it is **one lower** than the turn number War.app shows.

| War.app turn | Number on most mod screens |
|---|---|
| 1 | 0 or 1 (depends on the screen) |
| 2 | 1 |
| 3 | 2 |
| *n* | *n* − 1 |

This applies to texts such as *"NAP until Turn N"*, *"WAR DECLARED - activates Turn N"*, *"ACTIVE through Turn N"*, *"Voting closes Turn N"* and the United Nations tab's *"Current turn"*.

The **Olympics** tab is the exception. It uses the same turn number War.app shows.

## Large games

When 25 or more nations (human and AI) have not surrendered, the mod runs in a reduced mode to keep turn processing within War.app's time limit. Rules for players do not change. In this mode:

- AI nations do not buy resource facilities, Recruiters, Airports or units, and review diplomacy and trade every second turn;
- history lists keep fewer entries;
- the [AI Manager](../05-markets/ai-manager.md) does not buy resources or military assets.

## See also

- [Commerce](commerce.md)
- [Production, Need and Stockpile](../03-resources/production-need-and-stockpile.md)
- [Buying and Deploying Units](../04-military/buying-and-deploying-units.md)

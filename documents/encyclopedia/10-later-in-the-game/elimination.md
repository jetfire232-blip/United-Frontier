[Encyclopedia](../README.md) / 10 · Later in the game

# Elimination

*What happens to a nation's place in the mod's systems once it is out of the game.*

| | |
|---|---|
| Comes up | When a nation surrenders |
| Checked | At each turn processing |

## When a nation is marked inactive

At the start of each turn processing the mod checks every nation. A nation that War.app reports as surrendered is marked as no longer active, and the news feed records *"\<name\> is no longer economically active."*

The mod does not separately check whether a nation has lost all its territories.

## What stops for that nation

| System | Effect |
|---|---|
| Mod actions | All refused: *"This nation is not eligible to use the Global Economy."* |
| Commerce | No policy adjustment |
| Resources | No production, need, shortage or stockpile processing |
| Army Recruiters | Produce nothing for it |
| Trade Agreements | Its agreements and proposals are removed |
| Private Supply Contracts | Its contracts are dropped |
| Public Resource Market | Its open offers are removed; what they had reserved is not returned |
| Diplomacy | Its pending war declarations and offers are removed |
| United Nations | It loses its Council seat, which is refilled. See [United Nations](../08-united-nations/united-nations.md). |
| Olympics | It is no longer eligible. Its training is refunded when results are drawn and its team is not counted. |

## What stays

| Thing | What happens to it |
|---|---|
| Its flagship company | Stays listed. The price keeps moving, with confidence frozen at its last value. Shareholders keep their shares. Dividends are still calculated from the departed owner's War.app income, so they shrink or stop when that income does. |
| Shares it held in other companies | Remain in its name |
| Deposits, Recruiters and industry buildings on its former territories | Belong to whoever owns each territory |
| Its Faction membership | Remains. If it was the leader, the Faction has no working leader; see [Factions](../07-factions/factions.md#the-leader). |

## For the nations still playing

A Trade Agreement or Private Supply Contract with the departed nation ends, so its income or deliveries stop from the next turn processing.

## See also

- [Trade Agreements](../05-markets/trade-agreements.md) · [Stock Market](../05-markets/stock-market.md)
- [Factions](../07-factions/factions.md)

[Encyclopedia](../README.md) / 9 · Olympics

# Olympic Betting

*Between training and results, nations can stake Commerce on which team wins gold in a sport they did not enter.*

| | |
|---|---|
| Comes up | Turn 5 with the pre-filled schedule (the turns between the last training turn and the results turn) |
| Where | Olympics tab → a sport, while the phase is **Betting open** |
| Needs | The host ticked *Allow betting with in-game Commerce* when publishing the schedule |
| Currency | In-game Commerce only |

## When betting is open

The schedule line on the Olympics tab shows *Betting: Turns A–B*. If the host left the betting turns blank, betting is open on every turn after the last training turn and before the results turn. If the host set a narrower window, the other turns show *Training locked*.

## Placing a bet

1. Olympics tab → tap a sport.
2. Press **Back \<nation\>** for the team you are backing to win gold.
3. Enter an amount under *Bet amount (Commerce)*.
4. Press **PLACE GOLD-MEDAL BET**. The amount is deducted immediately.

| Rule | |
|---|---|
| Sports you entered | You cannot bet on a sport your own team is in |
| Teams per sport | One. After your first bet on a sport you can only add to the same team. |
| Amount | Any whole amount you can afford, from 1 Commerce |
| Withdrawing | Not possible |
| Minimum teams | Betting on a sport is closed while it has fewer eligible teams than its minimum |

## What the screen shows

For each team: its chance of gold (from training, fixed once training is locked) and the current return multiplier, for example *Nation | 26.7% gold | 2.40× return*.

- The multiplier is `total staked on the sport ÷ total staked on that team`. It changes whenever anyone bets.
- **REFRESH BETTING ODDS** fetches the current pool.
- Before you place a bet, the preview shows *if gold, estimated return N Commerce including your stake*.

More bets on a team lower its multiplier. They do not change its chance of winning.

## Settlement

Bets are settled when the medals are drawn.

```
your return = whole betting pool of that sport × your stake ÷ total staked on the gold winner
```

- Bettors who backed the gold winner share the **entire** pool for that sport in proportion to their stakes. The return includes your own stake. (Stakes that are refunded because their team's nation left the game are not part of the pool.)
- Bettors who backed another team receive nothing.
- Silver and bronze do not pay.

**Refunds.** Every bet on a sport is returned in full if the sport is cancelled or if nobody backed the gold winner. A bet on a team whose nation left the game before the results is also returned.

Payouts and refunds arrive in the same [settlement](../01-getting-started/commerce.md#the-per-turn-settlement) as the prizes. After results, the sport's page shows *Your bet: N | Returned: M Commerce*, or *Refund: M* when all bets on the sport were returned.

**Example.** The pool on a sport is 900 Commerce: 300 on Team A, 600 on Team B. You staked 100 of the 300 on Team A. If Team A wins gold you receive 900 × 100 ÷ 300 = 300. If Team B wins you receive nothing.

## See also

- [Olympics](olympics.md)

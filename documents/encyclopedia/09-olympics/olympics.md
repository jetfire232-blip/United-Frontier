[Encyclopedia](../README.md) / 9 · Olympics

# Olympics

*A scheduled event. Nations pay Commerce to train teams, medals are drawn by weighted chance, and medalists win prize money and a short boost.*

| | |
|---|---|
| Comes up | **Turn 1** for the host (scheduling); training on Turns 3–4 and results on Turn 6 with the pre-filled schedule |
| Where | **Olympics** tab |
| Needs | A Commerce game, and a schedule published by the host on Turn 1 |
| Turn numbers | The Olympics tab uses War.app's turn numbers, unlike most mod screens |

## Scheduling (host, Turn 1 only)

Only the game's creator can schedule the Olympics, and only during Turn 1. If Turn 1 passes without a schedule, the tab reads *"The host did not schedule Olympics on Turn 1."* and there are no Olympics in that game.

On the Olympics tab the host sets:

| Field | Pre-filled value | Rule |
|---|---|---|
| Training opens on turn | 3 | |
| Last training turn | 4 | Not before the opening turn |
| Medal results turn | 6 | After the last training turn; at least two turns after it while betting is allowed |
| Allow betting with in-game Commerce | On | See [Olympic Betting](olympic-betting.md) |
| First / last betting turn | Blank | Blank means every turn between training and results |
| Sports | Track & Field and Swimming ticked | Also available: Football, Cycling, Rowing, Basketball |
| Base prize (per sport) | 1,000 | 0–10,000 Commerce |
| Min teams (per sport) | 4 | At least 2, and not more than the number of active human nations |
| Max teams (per sport) | 0 | 0 means no limit; otherwise at least the minimum |

Then **PREVIEW SCHEDULE** and **PUBLISH PREVIEWED SCHEDULE**. Publishing locks the schedule for the rest of the game.

The base prize is created by the game. It is not deducted from the host.

## Phases

The tab's header shows the current phase.

| Phase | Meaning |
|---|---|
| Awaiting host setup | Nothing has been published |
| Scheduled | Published; training has not opened |
| Training open | Nations can commit Commerce to teams |
| Training locked | Training is over; betting is not open this turn |
| Betting open | See [Olympic Betting](olympic-betting.md) |
| Results | Medals have been drawn |

## Training

During **Training open**, pick a sport, enter an amount under *Additional training spend (Commerce)* and press **COMMIT TRAINING**.

- Any whole amount you can afford, from 1 Commerce up. It is deducted immediately.
- Your first commitment to a sport enters your team in it. You can add more as often as you like until training closes.
- Training cannot be withdrawn.
- If the sport has a maximum number of teams and all spots are taken, new teams cannot enter; teams already entered can still add training.
- You can enter any number of the scheduled sports.

Any active human nation can train, including one that has not finished National Setup. AI nations are listed on the roster but do not train or bet in v16.

Before you commit, the tab shows an estimate such as *Estimated chance of gold: 22.4%. If held now: gold +350 | silver +50 | bronze −100 | no medal −400 Commerce.* (here: 400 trained, prize pool 1,500) The estimate uses the teams and training entered so far and changes as others train. While the sport has fewer teams than its minimum, the line reads *Need N teams to run. Training is refunded if cancelled.* instead.

## How medals are drawn

Each team has a **draw weight**:

```
weight = √(total Commerce trained) + 20
```

- Gold is drawn at random, each team's chance being its weight divided by the sum of all weights.
- Silver is drawn the same way from the remaining teams, then bronze.
- A team wins at most one medal per sport.

**Example.** Four teams trained 100, 100, 400 and 900 Commerce. Their weights are 30, 30, 40 and 50 (sum 150), so their chances of gold are 20%, 20%, 26.7% and 33.3%.

The **ROSTER** on each sport's page lists every nation, whether it is in the event, its training and its current chance of gold.

## Prizes

```
prize pool = base prize + all training spent on that sport by eligible teams
```

| Teams in the event | Gold | Silver | Bronze |
|---|---|---|---|
| 3 or more | 50% | 30% | 20% |
| Exactly 2 | 60% | 40% | none |

Amounts are whole Commerce: the shares are rounded down and the last medal receives the remainder.

**Cancelled events.** If a sport has fewer eligible teams than its minimum when results are drawn, it is cancelled: all training and all bets on it are refunded. A nation that has left the game is not eligible; its training is refunded and its team is not counted.

## Results

Medals are drawn during the turn processing just before the results turn, so they are visible when the results turn opens. Prize money arrives in that processing's [settlement](../01-getting-started/commerce.md#the-per-turn-settlement).

Each sport's page shows all its medals at once. **REPLAY MEDAL REVEAL** hides them and lets you step through **REVEAL BRONZE**, **REVEAL SILVER** and **REVEAL GOLD**. The reveal is presentation only and never changes the result. A **MEDAL TABLE** totals medals per nation.

## Medal boost

For the two turn processings after the results, each medalist receives:

| Best medal | Commerce | Army Recruiter output |
|---|---|---|
| Gold | +10% of base income | +15% |
| Silver | +6% | +10% |
| Bronze | +3% | +5% |

Only your best medal counts; boosts from several medals do not add up. The Recruiter bonus is added inside the [Recruiter formula](../04-military/army-recruiters.md#output-formula) and does nothing for a nation without Recruiters.

## See also

- [Olympic Betting](olympic-betting.md)
- [Commerce](../01-getting-started/commerce.md) · [Army Recruiters](../04-military/army-recruiters.md)

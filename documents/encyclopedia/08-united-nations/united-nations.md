[Encyclopedia](../README.md) / 8 · United Nations

# United Nations

*A Security Council of the nations with the highest power scores votes on resolutions that sanction, embargo, aid or condemn a nation, or force a ceasefire.*

| | |
|---|---|
| Comes up | **Turn 3** with default settings (the host's start turn is 2 on the mod's turn counter) |
| Where | **United Nations** tab |
| Host switch | *Enable the United Nations* (on by default). When off, the tab is removed. |

## Activation

Until the United Nations is active, the tab shows only:

> The United Nations becomes active on Turn 2. Current turn: 1

"Current turn" is the mod's own counter (0 during Turn 1), which is one lower than War.app's turn number (see [Turns and Timing](../01-getting-started/turns-and-timing.md#turn-numbers-shown-by-the-mod)). The start turn is a host setting (*Turn the United Nations Becomes Active*, 1–10). With the default of 2, the Security Council is seated when Turn 2 is processed and the tab is fully usable from Turn 3.

[Factions](../07-factions/factions.md) and all two-nation diplomacy are available before this.

## The Security Council

The Council is the only UN body. It has two kinds of seat:

| Seat | Number (default) | Votes | Veto |
|---|---|---|---|
| Permanent | 5 (host setting, 1–10) | Yes | Yes |
| Rotating | 10 (host setting, 0–50) | Yes | No |

Human and AI nations are both eligible. A nation that has left the game is not.

### Power score

Seats go to the nations with the highest **power score**:

```
power score = base income
            + 15% of the Commerce you hold
            + 2 × military readiness
```

Ties go to the lower player ID. This score is used only for Council seats; it is not the ranking shown under [Rankings and News](../05-markets/rankings-and-news.md).

### Permanent seats

- When the Council is first seated, the permanent seats go to the highest power scores.
- A permanent member keeps its seat for as long as it stays in the game, whatever happens to its score. (This holds for automatic seats. Seats the host assigned to specific positions are re-evaluated every turn and take priority.)
- When a permanent member leaves the game, its seat is refilled at the next turn processing, by default with the highest-scoring nation that is not already permanent.
- The host can assign permanent seats to specific player slots and can choose how empty seats are refilled.

### Rotating seats

- The rotating seats go to the highest power scores among nations without a permanent seat.
- They are re-ranked every 5 turns. Between re-rankings members keep their seats, and a seat that falls empty is filled from the ranking.

### Chair and Vice Chair

The tab shows *Chair: X | Vice Chair: Y*. These are titles given to the first two rotating members. They carry no powers in v16.

## Who can do what

| Action | Who |
|---|---|
| Propose a resolution | **Any** nation that has completed National Setup, on the Council or not |
| Vote | Council members only (*"Only current Security Council members may vote."*) |
| Veto | Permanent members, by voting NO |

See [Proposing and Voting](proposing-and-voting.md).

## The United Nations tab

1. **SECURITY COUNCIL**: *Permanent Members (veto)*, *Rotating Members*, Chair and Vice Chair.
2. **ACTIVE RESOLUTIONS**: resolutions currently under vote, with the vote buttons for Council members.
3. **PROPOSE RESOLUTION**: the proposal form.
4. **RECENT UN HISTORY**: the latest results as *PASSED*, *VETOED* or *FAILED*.

The tab lists resolutions under vote and past results. It does not list sanctions or embargoes that are currently in force.

## No pop-ups

The United Nations raises no pop-up alerts. A new resolution, an open vote, a result, or a resolution aimed at your nation is only visible by opening the tab.

## See also

- [Proposing and Voting](proposing-and-voting.md) · [Resolutions](resolutions.md)
- [Military Readiness](../03-resources/military-readiness.md)

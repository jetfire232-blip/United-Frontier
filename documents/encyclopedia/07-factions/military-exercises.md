[Encyclopedia](../README.md) / 7 · Factions

# Military Exercises

*A Faction event. While it runs, each member can pay once for a percentage bonus to their own Army Recruiter output.*

| | |
|---|---|
| Comes up | Once you are in a Faction and its leader starts one |
| Where | Factions → **MILITARY EXERCISE** |
| Started by | The Faction leader, at no cost |
| Duration | 3 turns (host setting *Faction Military Exercise Duration*, 1–10) |
| Cooldown | 5 turns after an exercise ends (host setting, 1–20) |

## Starting one

The leader presses **START MILITARY EXERCISE**. The exercise is active immediately and the section shows *ACTIVE through Turn N* for every member (N is the mod's turn counter; see [Turns and Timing](../01-getting-started/turns-and-timing.md#turn-numbers-shown-by-the-mod)).

Only one exercise can run at a time. After it ends, the leader cannot start another until the cooldown has passed.

## Contributing

While the exercise is active, each member sees one button per tier:

| Tier | Commerce | Recruiter bonus |
|---|---|---|
| 1 | 50 | +10% |
| 2 | 100 | +20% |
| 3 | 200 | +40% |
| 4 | 300 | +60% |

All eight numbers are host settings.

Each button shows the result for **your** nation, for example *100 Commerce | 8 → 10 troops/turn (+2)*: your current total Recruiter output and what it becomes with that tier. The figure is an estimate. Actual output is rounded separately for each Recruiter and also includes any Olympic medal bonus.

- Pressing a button deducts the Commerce immediately.
- You can contribute **once** per exercise. The tier cannot be changed afterwards and the Commerce is not refunded.
- The bonus is yours only. A member who does not contribute gets no bonus.
- The leader contributes like any other member.

## How the bonus is applied

The bonus is added to the other percentages in the Recruiter formula:

```
multiplier % = 100 + ideology − unrest penalty + exercise bonus + Olympic medal bonus
```

See [Army Recruiters](../04-military/army-recruiters.md#output-formula). It has no effect on a nation with no Recruiters.

## Which turns are boosted

Recruiters produce at the start of each turn's processing. The bonus applies to every production that happens while the exercise is still listed as active.

With the default duration of 3, for an exercise the leader starts during Turn *G*:

| Turn | Can you contribute? | Is that turn's production boosted? |
|---|---|---|
| *G* | Yes | Yes, if you have contributed |
| *G* + 1 | Yes | Yes, if you have contributed |
| *G* + 2 | Yes | No: the exercise is closed when this turn is processed |

So a 3-turn exercise covers **two** rounds of Recruiter production, and a contribution made on its last listed turn is charged without boosting anything. In general an exercise covers (duration − 1) rounds. An exercise started on Turn 1 is the exception and covers the full duration.

## See also

- [Factions](factions.md)
- [Army Recruiters](../04-military/army-recruiters.md)

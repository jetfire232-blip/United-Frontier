[Encyclopedia](../README.md) / 4 · Military

# Army Recruiters

<img src="../../../StructureImages/ArmyRecruiter1.png" alt="Army Recruiter map icon, level 1" width="72">

*A building on one of your territories that adds free armies to that territory every turn, in exchange for Oil, Food and Iron upkeep.*

| | |
|---|---|
| Comes up | Turn 1, after National Setup |
| Where | Military → **RECRUITMENT** |
| Cost | 250 Commerce × the new level (default; host setting, 25–2000) |
| Upkeep | 1 Oil + 1 Food + 1 Iron per level, every turn |
| Limits | 3 Recruiter territories per nation (host setting, 1–10); maximum Level 3 (host setting, 1–5) |
| Host switch | *Enable Army Recruiters* (on by default) |

## Costs and base output

| Level | Cost to reach it | Base armies per turn | Upkeep per turn |
|---|---|---|---|
| 1 | 250 | 4 | 1 Oil, 1 Food, 1 Iron |
| 2 | 500 | 8 | 2 Oil, 2 Food, 2 Iron |
| 3 | 750 | 12 | 3 Oil, 3 Food, 3 Iron |

Base output is 4 armies per level (host setting *Recruiter: Armies per Level per Turn*, 1 or more).

## Output formula

Each Recruiter territory is calculated on its own:

```
multiplier % = 100 + ideology − unrest penalty + exercise bonus + Olympic medal bonus
armies       = base × level × readiness % × multiplier %      (rounded to the nearest whole army)
```

| Term | Source |
|---|---|
| ideology | −15% to +15%. See [Ideology](../02-turn-1-national-setup/ideology.md). |
| unrest penalty | 0, 5, 10, 20 or 35%. See [Unrest](../03-resources/unrest.md). |
| exercise bonus | Your contribution tier while a Faction exercise is active. See [Military Exercises](../07-factions/military-exercises.md). |
| Olympic medal bonus | +15, +10 or +5% for two turns. See [Olympics](../09-olympics/olympics.md). |
| readiness % | 50–100%. See [Military Readiness](../03-resources/military-readiness.md). |

**Example.** A Lv.2 Recruiter, Socialist (+10%), unrest 45 (−10%), readiness 85%, no exercise or medal: `4 × 2 × 0.85 × 1.00 = 6.8`, so 7 armies.

The **RECRUITMENT** screen shows an estimate for one level under *LIVE PER LEVEL: 4 -> N*. The estimate uses ideology, readiness and unrest only; it leaves out exercise and medal bonuses, and the game rounds each Recruiter's total rather than each level. The armies actually produced last turn are shown under *Last full-turn production*.

## Building and upgrading

1. Military → **RECRUITMENT**.
2. Press **SELECT TERRITORY TO BUILD / UPGRADE**. The menu closes.
3. Click one of your territories on the map.
4. The *REVIEW PURCHASE* dialog shows *Recruiter | Level N → N+1* and the cost. Press **CONFIRM PURCHASE**.

Existing Recruiters are listed under *YOUR RECRUITING STATIONS* (and at the top of the Military tab), each with **SHOW** and an **UPGRADE L2 — 500 gold** style button. That button orders the upgrade at once, without a review dialog.

Clicking a territory that already has a Recruiter upgrades it by one level. Clicking one without a Recruiter builds a new Lv.1 Recruiter, which counts toward the territory limit.

## Timing

| Moment | What happens |
|---|---|
| You confirm | The cost is deducted. The level is reserved, and its upkeep counts from this turn's processing. |
| Start of this turn's processing | Construction completes and the Recruiter's map icon appears or changes to the new level. Resources and readiness are calculated, then the Recruiter produces at its new level. The armies are added to the Recruiter's territory before any player's orders are played. |

## Cancelling and refunds

- **Cancel:** Overview → **PENDING ORDERS & ECONOMY ACTIVITY** → **CANCEL & REFUND**, until the turn advances. The cost is returned immediately and the level is released.
- **Automatic refund:** construction completes at the start of turn processing, before any attack is played. If you no longer own the territory at that moment, the order is undone and the cost is returned in that turn's settlement. If the territory is captured later in the same turn, the Recruiter goes with it and nothing is refunded.

## Capture

A Recruiter belongs to its territory. Whoever owns the territory when a turn is processed receives its armies and pays its upkeep. A nation can hold more Recruiter territories than the limit by capturing them; the limit only stops it from **building** another while it is at or above the limit.

## What can stop the order

| Server message | Meaning |
|---|---|
| *Army Recruiters are disabled by the host.* | The host switched the system off |
| *Select a territory you currently own.* | The clicked territory is not yours |
| *This Army Recruiter is already at maximum level.* | Lv.3 by default |
| *You already control the maximum of 3 Army Recruiter territories.* | Applies to new Recruiters only; upgrades are still possible |
| *You need N Commerce for Army Recruiter level L.* | Not enough Commerce |

## See also

- [Production, Need and Stockpile](../03-resources/production-need-and-stockpile.md) for what the upkeep does to your resources
- [Shortages](../03-resources/shortages.md)
- [Buying and Deploying Units](buying-and-deploying-units.md)

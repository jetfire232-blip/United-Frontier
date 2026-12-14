[Encyclopedia](../README.md) / 2 · Turn 1: National Setup

# Ideology

*Step 1 of National Setup. The only policy that changes Army Recruiter output.*

| | |
|---|---|
| Comes up | Turn 1, National Setup step 1 |
| Change later | [Economic Reform](../10-later-in-the-game/economic-reform.md) (counts as a major reform) |

## The eight ideologies

| Ideology | Commerce | Market | Investment | Confidence | Recruiters |
|---|---|---|---|---|---|
| Free Market | −3% | +8% | +6% | +2 | −15% |
| Capitalist | −2% | +6% | +5% | +3 | −10% |
| Social Democratic | +2% | +2% | +3% | +2 | 0% |
| State Capitalist | +4% | +1% | +5% | +4 | +5% |
| Socialist | +5% | −5% | +1% | +1 | +10% |
| Communist | +7% | −9% | −2% | 0 | +15% |
| Fascist | +3% | −2% | +1% | +3 | +10% |
| Nationalist | +2% | −1% | 0% | +2 | +5% |

What each column does is explained in [National Setup](national-setup.md#what-the-modifiers-mean). These values are fixed; the host cannot change them.

## How the Recruiter column is applied

The Recruiter percentage is added to the other percentage modifiers on Recruiter output, not multiplied on top of them:

```
multiplier % = 100 + ideology − unrest penalty + exercise bonus + Olympic medal bonus
```

The full formula is in [Army Recruiters](../04-military/army-recruiters.md).

## Ideology groups

Ideologies are also grouped into four blocs. AI nations use the blocs when they decide whether to form or join a [Faction](../07-factions/factions.md) and whether to propose an [Alliance](../06-diplomacy/alliances.md).

| Bloc | Ideologies |
|---|---|
| Market | Free Market, Capitalist |
| Mixed | Social Democratic, State Capitalist |
| Left | Socialist, Communist |
| National | Fascist, Nationalist |

The Factions directory shows each Faction's *Alignment*, which is its leader's ideology.

## Where you see it

- Overview → **YOUR NATION** → *Ideology*
- Overview → **Readiness & stability** → *Recruiter Ideology: … % troop production*
- Diplomacy → any player → **Summary** shows that nation's ideology

## See also

- [Economic Strategy](economic-strategy.md) · [Tax Policy](tax-policy.md)
- [Army Recruiters](../04-military/army-recruiters.md)

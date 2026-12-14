[Encyclopedia](../README.md) / 3 · Resources

# Production, Need and Stockpile

*How resources are gained, used up and stored. You start with nothing in store and only a surplus fills it.*

| | |
|---|---|
| Comes up | Turn 1; recalculated at the start of every turn's processing |
| Where | Resources → **Stockpile** → *NATIONAL RESOURCE STATUS* |

## Reading a line

Each resource has one line:

```
Oil | Production: 3 | Available: 3 | Need: 2 | Net: +1/turn | Stock: 4
```

| Field | Meaning |
|---|---|
| **Production** | The sum of the levels of all deposits of that resource on territories you own |
| **Available** | On this screen, the same figure as Production. Deliveries under [private contracts](private-supply-contracts.md) are applied when the turn is processed but are not shown here; see *Last delivered* under Private Deals. |
| **Need** | What your nation consumes each turn: baseline need + military upkeep (both below) |
| **Net** | Available − Need, as displayed |
| **Stock** | Your stockpile: units stored from earlier turns |
| **SHORTAGE** | Shown in red when Need could not be covered even with the stockpile |

Production reflects the territories you own now, including gains and losses in the turn just played. Need, SHORTAGE and the national effects are those of the last turn processing; they are not a forecast of the next one. Stock is current.

## The two parts of Need

### 1. Baseline need (never changes)

When the game starts, the mod records how much of each resource your starting deposits produce. That amount is your **baseline need** for the rest of the game.

- If your starting deposits produce 4 Oil, your nation needs 4 Oil every turn, permanently.
- If you start with no Lithium deposits, your baseline Lithium need is 0.
- Building facilities or capturing deposits later does **not** raise the baseline.
- Losing a starting deposit does **not** lower it.

### 2. Military upkeep (changes with what you own)

| You own | Oil | Food | Iron |
|---|---|---|---|
| Each Army Recruiter **level** | 1 | 1 | 1 |
| Each Tank Battalion on the map | 1 | | 1 |
| Each Drone on the map | 1 | | |
| Each Air Wing on the map | 1 | | |
| Each Special Forces unit | | | |

- Recruiter levels count from the turn you order them. Only Recruiters on territories you currently own count.
- Units count once they are on the map. A unit that has been ordered but not yet deployed costs no upkeep, and a destroyed unit stops costing upkeep.
- The Stockpile view lists the totals under *MILITARY RESOURCE UPKEEP*.

## What happens each turn

At the start of turn processing, for every resource:

1. **Production** is counted from the deposits you own at that moment. Facilities you ordered this turn are already included.
2. **Private contracts** move units between nations. What you have after deliveries out and in is what is actually available that turn.
3. **Net = available − Need.**
   - **Net is zero or positive:** the surplus is added to your stockpile.
   - **Net is negative:** the missing units are taken from your stockpile. Anything the stockpile cannot cover is a **shortage** for this turn. See [Shortages](shortages.md).

There is no limit on how much a stockpile can hold, and stored units do not decay.

The Net shown on the Stockpile view leaves out contract deliveries. A nation that imports or exports under contract sees its Stock change by the displayed Net plus what it received and minus what it delivered.

## Why you start with an empty stockpile

On Turn 1, Production equals baseline Need for every resource, so Net is 0 and Stock is 0. It stays that way until something changes one side of the balance.

**Ways to gain stock**

| Source | Arrives |
|---|---|
| Upgrade a deposit or build a new facility ([Resource Facilities](resource-facilities.md)): +1 production per level, with no change to Need | In the stockpile after the next turn processing, then every turn |
| Capture a territory that has deposits | Counted at the next turn processing, then every turn |
| Receive deliveries under a [private contract](private-supply-contracts.md) | At each turn processing |
| Buy on the [Public Resource Market](public-resource-market.md) | Immediately, straight into the stockpile |

**Ways stock goes down**

| Use | Leaves |
|---|---|
| Buying a Tank Battalion or a Drone (and, with optional industry, a Power Grid or Chip Manufacturing) | Immediately |
| Chip production (optional industry): 1 Rare Earths per factory per turn | At turn processing |
| Covering a negative Net | At turn processing |
| Posting a sell offer on the Public Market | Immediately (returned if the offer is cancelled or expires) |
| Selling into someone's buy offer on the Public Market | Immediately |

One-time purchase costs are taken **from the stockpile only**. Production cannot be spent directly: a unit that needs 1 Oil cannot be bought while your Oil Stock reads 0, whatever your Production is.

An [Airport](../04-military/airports.md) level also requires Oil and Iron to be in stock; see that entry for how v16 handles the deduction.

## Worked example

A nation starts with Oil deposits producing 2 per turn. The table follows Oil only and assumes the nation has the Iron that the Turn 3 purchase also requires.

| Moment | What happens | Production | Need | Net | Stock |
|---|---|---|---|---|---|
| Turn 1, planning | Nothing has been processed yet | 2 | 2 | 0 | 0 |
| Turn 1, planning | You order an Oil upgrade, Lv.1 → Lv.2 | | | | |
| Turn 1 is processed | The upgrade completes; the surplus is stored | 3 | 2 | +1 | 1 |
| Turn 2, planning | You order a Lv.1 Army Recruiter (upkeep 1 Oil, 1 Food, 1 Iron) | | | | |
| Turn 2 is processed | The Recruiter's upkeep is added to Need | 3 | 3 | 0 | 1 |
| Turn 3, planning | You buy a Tank Battalion: 1 Oil is taken from Stock now | | | | 0 |
| Turn 3 is processed | The Tank is not on the map until the end of this processing, so no upkeep yet | 3 | 3 | 0 | 0 |
| Turn 4 is processed | The Tank is on the map: upkeep +1; nothing in store | 3 | 4 | −1 | 0, **shortage 1** |

The same purchases also touch other resources. The Recruiter needs 1 Food and 1 Iron each turn from Turn 2, and the Tank costs 1 Iron when bought and 1 Iron per turn afterwards. Each of those follows the same arithmetic on its own line: with no surplus and no stock, that resource is short.

## Losing territory

If you lose a territory that holds deposits, your Production drops at the next processing but your baseline Need does not. The gap is drawn from your stockpile, and becomes a shortage when the stockpile is empty.

## See also

- [Strategic Resources](strategic-resources.md) for what each resource is used for
- [Resource Facilities](resource-facilities.md) · [Shortages](shortages.md)
- [Army Recruiters](../04-military/army-recruiters.md) · [Buying and Deploying Units](../04-military/buying-and-deploying-units.md)

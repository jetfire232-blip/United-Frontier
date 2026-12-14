[Encyclopedia](../README.md) / 3 · Resources

# Unrest

*A score from 0 to 100. Unlike readiness it carries over from turn to turn, and higher tiers cut Commerce and Army Recruiter output.*

| | |
|---|---|
| Comes up | Starts at 0; first changes when a shortage, a sanction, a condemnation or a War Event choice occurs |
| Where | Overview → **Readiness & stability** → *Unrest: N/100* and *Unrest effects*; Resources → Stockpile → *NATIONAL EFFECTS* |

## What raises and lowers it

| Source | Change | When |
|---|---|---|
| Food shortage | +3 per uncovered Food unit | Each turn processing |
| Any other shortage, with Food covered | +1 | Each turn processing |
| No shortage at all | −2 | Each turn processing |
| Active [UN sanctions](../08-united-nations/resolutions.md) on your nation | +5 | Each turn processing while they last |
| A [UN condemnation](../08-united-nations/resolutions.md) passes against your nation | +5 | Once |
| [War Event](../06-diplomacy/war-events.md): Full Mobilization | +2 | Once, at the next turn processing |
| War Event: Ration Supplies | +5 | Once, at the next turn processing |
| War Event: Protect Economy | −2 | Once, at the next turn processing |

Unrest never goes below 0 or above 100.

The host setting *Allow sustained shortages to create national unrest* (on by default) controls the first four rows. Condemnations and War Events change unrest regardless.

The −2 recovery is part of resource processing. In a game where the host has disabled Strategic Resources it does not happen.

## Effects by tier

| Unrest | Commerce | Army Recruiter output |
|---|---|---|
| 0–19 | no effect | no effect |
| 20–39 | −3% | −5% |
| 40–59 | −7% | −10% |
| 60–79 | −12% | −20% |
| 80–100 | −20% | −35% |

- The Commerce percentage is part of the policy adjustment in the per-turn settlement. See [Commerce](../01-getting-started/commerce.md#the-policy-adjustment).
- The Recruiter percentage is subtracted inside the Recruiter formula. See [Army Recruiters](../04-military/army-recruiters.md).

In addition, every full 10 points of unrest lowers your flagship's [Company Confidence](../05-markets/company-confidence.md) by 1 point.

## Example

Unrest stands at 38 and the nation has no shortages and no sanctions.

| Turn processing | Unrest | Tier |
|---|---|---|
| 1st | 36 | −3% Commerce, −5% Recruiters |
| … | … | |
| 9th | 20 | −3% Commerce, −5% Recruiters |
| 10th | 18 | no effect |

## See also

- [Shortages](shortages.md) · [Military Readiness](military-readiness.md)
- [Resolutions](../08-united-nations/resolutions.md)

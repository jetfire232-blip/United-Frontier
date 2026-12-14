[Encyclopedia](../README.md) / 8 · United Nations

# Proposing and Voting

*Any nation can put a resolution before the Security Council. Council members then have two turns to vote.*

| | |
|---|---|
| Comes up | Once the United Nations is active (Turn 3 by default) |
| Where | United Nations → **PROPOSE RESOLUTION** and **ACTIVE RESOLUTIONS** |
| Cost to propose | None |

## Proposing

1. United Nations → **PROPOSE RESOLUTION**.
2. Press a type: **SANCTIONS**, **EMBARGO**, **AID**, **CONDEMN** or **CEASEFIRE**. What each does is in [Resolutions](resolutions.md).
3. For sanctions and ceasefires, set the duration with **-1 TURN** / **+1 TURN**. For aid, set the amount with the **-50** / **+50** buttons (the step is a host setting).
4. Type in *Search Target Nation* and tap the target.
5. The *RESULT IF PASSED* line states the effect. Press **SUBMIT TO SECURITY COUNCIL**.

The resolution opens for voting immediately.

| Rule | Value |
|---|---|
| Target | Required. It cannot be your own nation. |
| Resolutions under vote at once, whole game | 3 (host setting, 1–10) |
| Your next proposal | 2 turns after your last one (host setting *UN Proposal Cooldown*, 0–10). The form shows *Proposal Cooldown: READY* or the turns remaining. |

Resolutions that have been decided do not count toward the limit of 3, even while their effects last.

## Voting

Council members see three buttons under each resolution in **ACTIVE RESOLUTIONS**:

| Button | Meaning |
|---|---|
| **YES** | In favour |
| **NO** (shown as **NO / VETO** to permanent members) | Against. From a permanent member, it blocks the resolution. |
| **ABSTAIN** | Recorded as neither YES nor NO |

- A vote is recorded immediately and can be changed at any time until voting closes.
- Voting stays open for 2 turns (host setting *UN Voting Duration*, 1–10). The resolution's line shows *Voting closes Turn N* (the mod's turn counter).
- The proposer and the target vote like anyone else, if they hold a seat. A proposer who is not on the Council has no vote.

## How the result is decided

Votes are counted at the turn processing where voting closes.

```
PASSED  if  no permanent member's NO stands as a veto
        and  YES votes ÷ all Council members ≥ 60%
```

- The 60% is a host setting (*UN Resolution YES Vote Requirement*, 50–100%).
- The count is against **all** current Council members, not against votes cast. An abstention is not a YES and therefore counts against passing. A member who has not voted is given an automatic vote (below), which may be YES or NO.
- Exactly reaching the requirement passes.

**Example.** A full default Council has 15 members. A resolution needs 9 YES votes and no veto.

| Result | Meaning |
|---|---|
| **PASSED** | Its effect starts in that same turn processing. Sanctions make their first Commerce and unrest charge, and an embargo pauses its first contract delivery, at the following one. |
| **VETOED** | A permanent member's NO stood |
| **FAILED** | Not enough YES votes |

## Automatic votes

| Member | When a vote is filled in automatically |
|---|---|
| AI member | At the first turn processing after the proposal |
| Human member who has not voted | At the turn processing where voting closes |

An automatic vote follows this rule, in order: the **target** of the resolution votes NO; any other member votes YES on **aid**; a member **at war with the target** votes YES; otherwise the game decides YES or NO.

Two details:

- An automatic NO cast for a **human** permanent member who missed the vote does **not** count as a veto. A human veto must be cast by pressing NO / VETO. An AI permanent member's automatic NO does veto.
- ABSTAIN is a vote. A member who pressed ABSTAIN is not given an automatic vote.

The YES / NO / ABSTAIN totals shown under a resolution count the votes recorded so far.

## See also

- [United Nations](united-nations.md) · [Resolutions](resolutions.md)

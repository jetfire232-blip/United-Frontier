[Encyclopedia](../README.md) / 6 · Diplomacy

# War Events

*While your nation is at war, the game periodically asks you to choose one of three wartime responses.*

| | |
|---|---|
| Comes up | While you are at war with at least one nation |
| Where | Diplomacy → **CURRENT WARS** → *WAR EVENT - DECISION REQUIRED* (also announced by a pop-up) |
| Frequency | One event every 3 turns per nation at war (host setting *Turns Between Wartime Decision Events*, 1–10) |
| Host switch | *Enable interactive wartime national events* (on by default) |

## The decision

There is one kind of event, with three choices. It is titled *WARTIME STRATEGY DECISION*, or *WAR MOBILIZATION DECISION* when it arrives in the same turn processing in which the war began.

| Button | Commerce | Military readiness | Unrest |
|---|---|---|---|
| **CHOOSE FULL MOBILIZATION** | −8% of your base income (at least 25) | +10 for 2 turns | +2 |
| **CHOOSE RATION SUPPLIES** | −3% of your base income (at least 10) | +5 for 2 turns | +5 |
| **CHOOSE PROTECT ECONOMY** | none | −8 for 2 turns | −2 |

If you have not chosen by the time the turn is processed, the game resolves the event for you:

| | Commerce | Military readiness | Unrest |
|---|---|---|---|
| No choice made | −3% of your base income (at least 10) | +5 for 2 turns | no change |

AI nations always receive this automatic result.

## How the effects apply

- Your choice is recorded immediately. The Commerce cost and the unrest change apply at the **next turn processing**; the cost is part of that turn's [settlement](../01-getting-started/commerce.md#the-per-turn-settlement).
- The readiness change applies to the **two turn processings after that one**. It is added on top of the readiness worked out from your resources, and the total stays between 50 and 100. A bonus has no visible effect while readiness is already 100. See [Military Readiness](../03-resources/military-readiness.md).
- A readiness below 100 carries its usual *Mobilization* Commerce penalty (see [Shortages](../03-resources/shortages.md#commerce)). This includes readiness lowered by PROTECT ECONOMY.
- The unrest change is applied once. See [Unrest](../03-resources/unrest.md).
- The readiness part only applies in games with Strategic Resources enabled.

## How often

A nation has at most one pending event at a time, however many wars it is in. After an event is resolved, the next one comes 3 turns later (default) if the nation is still at war. An event that is already pending is resolved, with its cost, even if peace is made first.

## Pop-ups

A pending event raises a pop-up when the turn starts. The pop-up can be switched off under **Customize Tabs** → *Show War Event Pop-up Alerts*. Switching it off does not remove the event or its automatic result.

## See also

- [Declaring War](declaring-war.md)
- [Military Readiness](../03-resources/military-readiness.md) · [Unrest](../03-resources/unrest.md)

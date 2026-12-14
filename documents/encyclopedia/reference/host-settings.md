[Encyclopedia](../README.md) / Reference

# Host Settings

*The options the game's creator sets when adding United Frontier to a game. They are fixed once the game is created.*

Every number in this encyclopedia is the **default**. This page lists which numbers a host can change, the allowed range, and the entry each one affects. Setting names are written as they appear on the configuration screen.

## Diplomacy

| Setting | Default | Range | Affects |
|---|---|---|---|
| Start all nations at WAR instead of PEACE | Off | | [Relations](../06-diplomacy/relations.md) |
| War Declaration Delay (turns) | 1 | 0–3 | [Declaring War](../06-diplomacy/declaring-war.md) |
| Cooldown After Peace Before War Can Be Declared Again | 3 | 0–10 | [Peace](../06-diplomacy/peace.md) |
| Enable interactive wartime national events | On | | [War Events](../06-diplomacy/war-events.md) |
| Turns Between Wartime Decision Events | 3 | 1–10 | [War Events](../06-diplomacy/war-events.md) |
| Block Gift Cards sent directly between nations officially at war | On | | [Relations](../06-diplomacy/relations.md#cards) |

## Trade Agreements

| Setting | Default | Range | Affects |
|---|---|---|---|
| Maximum Active Trade Agreements Per Nation | 3 | 1–20 | [Trade Agreements](../05-markets/trade-agreements.md) |
| Trade Income Bonus (%) | 10 | 1–50 | [Trade Agreements](../05-markets/trade-agreements.md) |
| Cooldown After Rejection or Cancellation (turns) | 3 | 0–10 | [Trade Agreements](../05-markets/trade-agreements.md) |

## Markets

| Setting | Default | Range | Affects |
|---|---|---|---|
| Founder Starting Ownership (%) | 20 | 5–50 | [Flagship Company](../02-turn-1-national-setup/flagship-company.md) |
| Base Stock Market Volatility (%) | 10 | 1–30 | [Stock Market](../05-markets/stock-market.md#how-the-price-moves) |
| Dividend Payout Scale (%) | 100 | 25–300 | [Dividends](../05-markets/dividends.md) |
| Flagship Acquisition Premium (%) | 150 | 110–300 (slider) | [Acquisitions](../05-markets/acquisitions.md) |
| Acquired Business Dividend Pool (% value/turn) | 5 | 0–10 | [Acquisitions](../05-markets/acquisitions.md) |
| Replacement Flagship Cooldown (turns) | 3 | 0–10 (slider) | [Acquisitions](../05-markets/acquisitions.md) |
| Allow human players to enable the AI Manager | On | | [AI Manager](../05-markets/ai-manager.md) |

## United Nations

| Setting | Default | Range | Affects |
|---|---|---|---|
| Enable the United Nations | On | | [United Nations](../08-united-nations/united-nations.md) |
| Turn the United Nations Becomes Active | 2 | 1–10 | [United Nations](../08-united-nations/united-nations.md#activation) |
| UN Voting Duration (turns) | 2 | 1–10 | [Proposing and Voting](../08-united-nations/proposing-and-voting.md) |
| UN Resolution YES Vote Requirement (%) | 60 | 50–100 | [Proposing and Voting](../08-united-nations/proposing-and-voting.md) |
| UN Proposal Cooldown (turns) | 2 | 0–10 | [Proposing and Voting](../08-united-nations/proposing-and-voting.md) |
| Maximum Simultaneous Active UN Resolutions | 3 | 1–10 | [Proposing and Voting](../08-united-nations/proposing-and-voting.md) |
| Sanctions Minimum / Maximum Duration (turns) | 2 / 6 | 1–20 | [Resolutions](../08-united-nations/resolutions.md#sanctions) |
| Ceasefire Minimum / Maximum Duration (turns) | 2 / 6 | 1–20 | [Resolutions](../08-united-nations/resolutions.md#ceasefire) |
| UN Aid Minimum / Maximum / Adjustment Step (Commerce) | 50 / 1,000 / 50 | 1–10,000 / 1–50,000 / 1–5,000 | [Resolutions](../08-united-nations/resolutions.md#aid) |
| Enable UN Chair, Vice Chair, elections, and leadership succession | On | | Shows or hides the Chair and Vice Chair titles |
| Permanent Security Council Seats | 5 | 1–10 | [United Nations](../08-united-nations/united-nations.md#the-security-council) |
| Rotating Security Council Seats | 10 | 0–50 | [United Nations](../08-united-nations/united-nations.md#the-security-council) |
| Permanent Seat Replacement Mode (1-3) | 1 | 1–3 | How an empty permanent seat is refilled |
| Permanent Seat 1–5 Slot (0 = Auto) | 0 | 0–400 | Gives a permanent seat to the Nth nation in the mod's list of active nations ordered by player ID |

## National Setup and Army Recruiters

| Setting | Default | Range | Affects |
|---|---|---|---|
| National Setup Auto-Assignment Deadline (turn) | 1 | 1–10 | [National Setup](../02-turn-1-national-setup/national-setup.md#if-you-miss-the-deadline) |
| Enable Army Recruiters | On | | [Army Recruiters](../04-military/army-recruiters.md) |
| Army Recruiter Base Cost (Commerce) | 250 | 25–2,000 | [Army Recruiters](../04-military/army-recruiters.md) |
| Maximum Recruiter Territories per Player | 3 | 1–10 | [Army Recruiters](../04-military/army-recruiters.md) |
| Recruiter: Armies per Level per Turn | 4 | 1 or more (slider to 100; larger values can be typed) | [Army Recruiters](../04-military/army-recruiters.md) |
| Maximum Recruiter Level | 3 | 1–5 | [Army Recruiters](../04-military/army-recruiters.md) |
| Faction Military Exercise Duration (turns) | 3 | 1–10 | [Military Exercises](../07-factions/military-exercises.md) |
| Faction Military Exercise Cooldown (turns) | 5 | 1–20 | [Military Exercises](../07-factions/military-exercises.md) |
| Exercise Tier 1–4 Commerce | 50 / 100 / 200 / 300 | 0–5,000 | [Military Exercises](../07-factions/military-exercises.md) |
| Exercise Tier 1–4 Recruiter Bonus (%) | 10 / 20 / 40 / 60 | 0–200 | [Military Exercises](../07-factions/military-exercises.md) |

## Military

| Setting | Default | Range | Affects |
|---|---|---|---|
| Enable United Frontier Military Systems | On | | Airports, all four unit types, Power Grids and Chips. It does not control the Airlift Card rule, which follows *Enable Airbases* alone. |
| Enable Power Grids and Chip Manufacturing (optional) | **Off** | | [Power Grids and Chips](../04-military/power-grids-and-chips.md) |
| Enable Airbases | On | | [Airports](../04-military/airports.md), [Airlift Cards](../04-military/airlift-cards.md) |
| Airbase Base Cost (Commerce) | 350 | 25–5,000 | [Airports](../04-military/airports.md) |
| Airbase Maximum Level | 4 | 1–5 | [Airports](../04-military/airports.md) |
| Airbase Oil / Iron Required per Build/Upgrade | 1 / 1 | 0–20 | [Airports](../04-military/airports.md) |
| Enable Air Wings | On | | [Air Wing](../04-military/air-wing.md) |
| Air Wing Cost (Commerce) | 200 | 25–5,000 | [Air Wing](../04-military/air-wing.md) |
| Air Wing Combat Strength | 25 | 1–50 | [Air Wing](../04-military/air-wing.md) |
| Aircraft Represented per Air Wing | 25 | 1–500 | Display text only |
| Maximum Air Wings per Player | 10 | 1–100 | [Air Wing](../04-military/air-wing.md) |
| Enable Special Forces Infantry | On | | [Special Forces](../04-military/special-forces.md) |
| Special Forces Cost (Commerce) | 180 | 25–5,000 | [Special Forces](../04-military/special-forces.md) |
| Army Strength Represented per Special Forces Unit | 5 | 1–50 | [Special Forces](../04-military/special-forces.md) |
| Maximum Special Forces Units per Player | 4 | 1–25 | [Special Forces](../04-military/special-forces.md) |
| Enable Tanks | On | | [Tank Battalion](../04-military/tank-battalion.md) |
| Tank Cost (Commerce) | 300 | 25–5,000 | [Tank Battalion](../04-military/tank-battalion.md) |
| Tank Combat Strength | 8 | 1–50 | [Tank Battalion](../04-military/tank-battalion.md) |
| Maximum Tanks per Player | 10 | 1–100 | [Tank Battalion](../04-military/tank-battalion.md) |
| Enable Drones | On | | [Drone](../04-military/drone.md) |
| Drone Cost (Commerce) | 150 | 25–5,000 | [Drone](../04-military/drone.md) |
| Drone Combat Strength | 2 | 1–50 | [Drone](../04-military/drone.md) |
| Maximum Drones per Player | 10 | 1–100 | [Drone](../04-military/drone.md) |

The resource costs of Tank Battalions and Drones, and all upkeep amounts, are not host settings.

## Strategic Resources

| Setting | Default | Range | Affects |
|---|---|---|---|
| Enable Strategic Resources | On | | All of [chapter 3](../README.md#3--resources) |
| Randomize resource territory placement | Off | | [Strategic Resources](../03-resources/strategic-resources.md#starting-deposits) |
| Enable advanced resources (Coal, Copper, Lithium) | On | | [Strategic Resources](../03-resources/strategic-resources.md) |
| Allow direct recurring resource trade contracts | On | | [Private Supply Contracts](../03-resources/private-supply-contracts.md), [Public Resource Market](../03-resources/public-resource-market.md) |
| Base Resource Facility Cost (gold) | 100 | 25–1,000 | [Resource Facilities](../03-resources/resource-facilities.md) |
| Maximum Facility Level | 3 | 1–5 | [Resource Facilities](../03-resources/resource-facilities.md) |
| Shortage Penalty per Essential Resource (%) | 3 | 0–10 | The Commerce penalty per missing **Gas** unit. See [Shortages](../03-resources/shortages.md). |
| Allow sustained shortages to create national unrest | On | | [Unrest](../03-resources/unrest.md) |
| Show Resource Icons on Map | On | | [Strategic Resources](../03-resources/strategic-resources.md#map-icons) |

## AI nations

The configuration screen also has settings that tune how AI nations trade, invest and hold Commerce in reserve (for example *Legacy AI Trade Proposal Activity*, *AI Base Treasury Reserve*, *AI Maximum Idle Commerce*). They change the behaviour of AI nations and of the optional [AI Manager](../05-markets/ai-manager.md). They change no rule for actions a player takes directly.

## Settings with no effect in v16

The following appear on the configuration screen, but the v16 game code does not read them. Changing them changes nothing in play.

| Setting | What the game does regardless |
|---|---|
| Opening Period Before Full Global Economy Activates (turns) | No opening period; every system is available once National Setup is done (the United Nations has its own start turn) |
| Show consolidated player reports at the beginning of each new turn | No consolidated report is shown |
| Generate Global Economy world-news headlines | Headlines are always recorded |
| Require an official declaration of war before nations may attack each other | A declared war is always required |
| Enable Non-Aggression Pacts | Pacts are always available |
| Allow AI nations to officially declare war on human nations / on other AI nations | AI nations can declare war on both |
| Project Funding Window (turns) | Always 3 turns |
| Legacy AI Investment Gold Reserve (%) | No effect |
| Enable an international participation bonus…, Success Chance Bonus Per Additional Participating Nation, Maximum International Participation Success Bonus | No participation bonus |
| Enable the Stock Market | The stock market is always on |
| Maximum Public Companies Per Nation | One company per nation |
| Enable stock dividends, Dividend Payment Frequency (turns) | Dividends are paid every turn |
| Enable the Global ETF, Number of Companies in the Global ETF | One ETF with five holdings |
| ETF Membership Market Confidence Bonus, Enable additional prestige for companies that remain in the ETF… | No ETF membership bonus |
| Enable nation-issued bonds, Minimum / Maximum Bond Maturity | There are no bonds |
| Enable domestic taxation, Tax Policy Change Cooldown (turns) | Tax policy always applies; no cooldown |
| Allow AI nations to propose UN resolutions | AI nations do not propose resolutions |
| Enable Public Enemy designation and consequences | There is no Public Enemy system |
| Show Military Infrastructure Details | No effect |
| Enable Smart Economic & Diplomatic AI, AI Economic Aggressiveness, AI War Aggressiveness, Allow Smart AI to buy and sell individual stocks / invest in the ETF / issue and purchase bonds / dynamically manage taxation | No effect |

## See also

- [Encyclopedia index](../README.md)

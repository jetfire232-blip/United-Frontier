[Encyclopedia](../README.md) / 7 · Factions

# Factions

*A named group of nations with one leader. Members share a chat, can run Military Exercises together, and can be taken to war as a group.*

| | |
|---|---|
| Comes up | Turn 1, after National Setup (no turn requirement; Factions are available before the United Nations) |
| Where | **Factions** tab, or Diplomacy → **Factions** |
| Cost | None |
| Limits | One Faction per nation. No limit on the number of Factions or members. |

## The Factions tab

| Section | Who sees it | What it is for |
|---|---|---|
| Notice with **ACKNOWLEDGE** | Anyone with an unread Faction notice | Join requests, membership decisions, Faction wars |
| **FACTION DIRECTORY** | Everyone | Every Faction: name, leader, member count, *Alignment* (the leader's ideology), member names |
| **CREATE A FACTION** | Nations in no Faction | Found a new Faction |
| **YOUR FACTION** / **MEMBERS** | Members | The member list; the leader also gets **PROMOTE** and **REMOVE** |
| **INVITE NATION**, **JOIN REQUESTS**, **FACTION WAR** | The leader | Leader actions |
| **MILITARY EXERCISE** | Members | See [Military Exercises](military-exercises.md) |
| **FACTION CHAT** | Members | Messages between members |
| **LEAVE FACTION** / **DISBAND FACTION** | Members / the leader | |

## Creating a Faction

Under **CREATE A FACTION**, type a name and press **CREATE**. The name must be 1–30 characters and not already used. You become the leader and only member. It takes effect immediately.

## Joining a Faction

1. In the **FACTION DIRECTORY**, press **REQUEST TO JOIN** under the Faction. The button is shown under every Faction while you are in none; you may have requests pending with several.
2. The leader gets a *Join Request* notice and sees you under **JOIN REQUESTS** with **ACCEPT** and **DECLINE**.
3. You get a *Membership* notice with the decision. If accepted, you are a member immediately.

### Invitations

The leader can invite a nation with **INVITE NATION** on the Factions tab, or with **INVITE TO FACTION** on that nation's Relations tab. The nation must be in no Faction and not at war with the leader.

- An invited **AI nation** decides at the next turn processing.
- An invited **human nation** gets a *FACTION INVITATION RECEIVED* pop-up. In v16 the Factions tab has no button to accept an invitation, so a human joins through **REQUEST TO JOIN** and the leader's **ACCEPT**.

Factions led by an AI nation do not answer join requests in v16. Together with the missing accept button, this means a human nation cannot join an AI-led Faction in v16.

## The leader

| Action | Button | Notes |
|---|---|---|
| Accept or decline a join request | **ACCEPT** / **DECLINE** | |
| Invite a nation | **INVITE NATION** | |
| Transfer leadership | **PROMOTE** next to a member | The former leader stays on as a member |
| Remove a member | **REMOVE** next to a member | |
| Start a Military Exercise | **START MILITARY EXERCISE** | See [Military Exercises](military-exercises.md) |
| Declare war on another Faction | **DECLARE WAR — \<name\>** | See [Faction War](faction-war.md) |
| Dissolve the Faction | **DISBAND FACTION** | Removes the Faction and all memberships |

The leader has no **LEAVE FACTION** button. To leave, the leader first promotes another member, or disbands the Faction.

If the leader's nation leaves the game, the Faction remains but nobody can use the leader actions. Members can still chat and leave.

## Leaving

A member presses **LEAVE FACTION**. It takes effect immediately. A contribution already paid to a Military Exercise is not refunded.

## What membership does

| Effect | Detail |
|---|---|
| Military Exercises | Members can pay for a temporary Recruiter bonus. See [Military Exercises](military-exercises.md). |
| Faction War | The leader can put every member at war with every member of another Faction. See [Faction War](faction-war.md). |
| Chat | **FACTION CHAT**: type a message (up to 180 characters) and press **SEND**. The last six messages are shown. |
| Shared Airport information | Members' [Airports](../04-military/airports.md) are counted in each other's Diplomacy profiles under *KNOWN MILITARY ASSETS* (as *Airbase N*), from the end of the next turn processing. Airports of other nations that one member knows about become known to all members. |
| Resource directory filter | Members' deposits are listed under Resources → Map Sites → **ALLY / FACTION** |
| AI members | An AI member may enter a fellow member's wars on that member's side, immediately and without a declaration delay |

## What membership does not do

- It does not stop members from declaring war on each other.
- It does not share map vision, Commerce, resources or income.
- It does not bring **human** members into another member's war. Only a Faction War does that.

## See also

- [Military Exercises](military-exercises.md) · [Faction War](faction-war.md)
- [Alliances](../06-diplomacy/alliances.md), the two-nation agreement
- [Ideology](../02-turn-1-national-setup/ideology.md#ideology-groups)

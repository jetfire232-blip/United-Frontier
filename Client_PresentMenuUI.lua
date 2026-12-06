require("UF_Olympics");
local Olympics = UF_Olympics;
ContentArea = nil;
local MAX_VISIBLE_HISTORY = 40;

-- Safe local-player helpers. War.app can open mod UI in reviewer/spectator
-- contexts where game.Us is nil; player-specific screens must not crash.
local function GetLocalPlayerID(game)
    if game ~= nil and game.Us ~= nil then
        return game.Us.ID;
    end
    return nil;
end

local function IsViewerMode(game)
    return GetLocalPlayerID(game) == nil;
end

local function ShowViewerModeNotice(area, text)
    UI.CreateLabel(area).SetText(
        text or "Viewer mode: this screen requires an active player."
    );
end

-- Spectators/reviewers can browse the mod UI, but War.app does not allow
-- them to send game custom messages. Route every player action through this
-- guard so a visible action can never crash spectator mode.
local function SafeSendGameCustomMessage(game, message, payload, callback)
    if IsViewerMode(game) then
        UI.Alert("Viewer mode: game actions are unavailable while spectating.");
        return;
    end
    game.SendGameCustomMessage(message, payload, callback);
end

-- War.app can collapse text fields to only a few pixels in some layouts.
-- Give every mod text input a sensible preferred width while still allowing
-- the layout engine to size it for smaller screens.
local function CreateWideTextInput(parent, width)
    return UI.CreateTextInputField(parent).SetPreferredWidth(width or 260);
end

InvestmentProjectTypes = {
    {
        id = "port",
        name = "Port Expansion",
        maxGoal = 1200,
        duration = 3,
        successReturn = 15,
        failureRecovery = 90,
        successChance = 90,
        risk = "Low"
    },
    {
        id = "commercial",
        name = "Commercial District",
        maxGoal = 1500,
        duration = 4,
        successReturn = 22,
        failureRecovery = 80,
        successChance = 82,
        risk = "Low-Medium"
    },
    {
        id = "infrastructure",
        name = "Infrastructure Corridor",
        maxGoal = 1800,
        duration = 5,
        successReturn = 28,
        failureRecovery = 80,
        successChance = 78,
        risk = "Medium"
    },
    {
        id = "industrial",
        name = "Industrial Development",
        maxGoal = 2000,
        duration = 5,
        successReturn = 35,
        failureRecovery = 70,
        successChance = 72,
        risk = "Medium"
    },
    {
        id = "resource",
        name = "Resource Development",
        maxGoal = 2400,
        duration = 4,
        successReturn = 45,
        failureRecovery = 55,
        successChance = 65,
        risk = "Medium-High"
    },
    {
        id = "technology",
        name = "Technology Venture",
        maxGoal = 3000,
        duration = 6,
        successReturn = 70,
        failureRecovery = 35,
        successChance = 55,
        risk = "High"
    },
    {
        id = "space",
        name = "Space Exploration",
        maxGoal = 4000,
        duration = 8,
        successReturn = 100,
        failureRecovery = 20,
        successChance = 45,
        risk = "Very High"
    },

    {
        id = "agriculture",
        name = "Agricultural Development",
        maxGoal = 1400,
        duration = 3,
        successReturn = 18,
        failureRecovery = 85,
        successChance = 86,
        risk = "Low"
    },

    {
        id = "energy",
        name = "Energy Development",
        maxGoal = 2200,
        duration = 4,
        successReturn = 38,
        failureRecovery = 65,
        successChance = 70,
        risk = "Medium"
    },

    {
        id = "defense",
        name = "Defense Industry Expansion",
        maxGoal = 2600,
        duration = 5,
        successReturn = 48,
        failureRecovery = 55,
        successChance = 64,
        risk = "Medium-High"
    },

    {
        id = "finance",
        name = "Financial Center",
        maxGoal = 2800,
        duration = 5,
        successReturn = 55,
        failureRecovery = 50,
        successChance = 60,
        risk = "High"
    },

    {
        id = "logistics",
        name = "Logistics & Supply Network",
        maxGoal = 1900,
        duration = 4,
        successReturn = 30,
        failureRecovery = 75,
        successChance = 76,
        risk = "Medium"
    }
};

function GetClientSetting(name, defaultValue)

    local settings =
        Mod.Settings or {};

    if settings[name] == nil then
        return defaultValue;
    end

    return settings[name];
end

function ClientMaxAgreements()

    return GetClientSetting(
        "MaxTradeAgreements",
        3
    );
end

function ClientTradeBonusPercent()

    return GetClientSetting(
        "TradeBonusPercent",
        10
    );
end

function ClientTradeCooldownTurns()

    return GetClientSetting(
        "TradeCooldownTurns",
        3
    );
end


PlayerTabVisibility = PlayerTabVisibility or {
    investments = true,
    markets = true,
    taxation = true,
    resources = true,
    unitedNations = true,
    globalEconomy = true,
    howItWorks = true
};

if PlayerTabVisibility.resources == nil then PlayerTabVisibility.resources = true; end
if PlayerTabVisibility.unitedNations == nil then PlayerTabVisibility.unitedNations = true; end
if PlayerTabVisibility.military == nil then PlayerTabVisibility.military = true; end

ActiveMainTab = ActiveMainTab or "overview";
MainTabsArea = nil;
UFMenuClose = UFMenuClose or nil;
ResourceCatalogFilter = ResourceCatalogFilter or "My Resources";
ResourceCatalogType = ResourceCatalogType or "All";
ResourceCatalogPage = ResourceCatalogPage or 1;
MilitaryIntelFilter = MilitaryIntelFilter or "My Infrastructure";
TradePartnerFilter = TradePartnerFilter or "ALL";
DiplomacyPlayerFilter = DiplomacyPlayerFilter or "ALL";
MarketNewsFilter = MarketNewsFilter or "ALL";
StrategicReportFilter = StrategicReportFilter or "ALL";


function MainTabText(key, label)

    if ActiveMainTab == key then
        return "▶ " .. label;
    end

    return label;
end

function GetPlayerUIColor(
    game,
    playerID,
    fallback
)

    local defaultColor =
        fallback
        or "#FFFFFF";

    if game == nil
        or game.Game == nil
        or game.Game.Players == nil
    then
        return defaultColor;
    end

    local player =
        game.Game.Players[
            playerID
        ];

    if player == nil
        or player.Color == nil
        or player.Color.HtmlColor == nil
    then
        return defaultColor;
    end

    local color =
        tostring(
            player.Color.HtmlColor
        );

    if color == "" then
        return defaultColor;
    end

    if string.sub(color, 1, 1) ~= "#" then
        color = "#" .. color;
    end

    return color;
end


function ShowComingSoonSection(
    parent,
    title,
    description
)

    local area =
        CreateContentArea(parent);

    UI.CreateLabel(area)
        .SetText(title);

    UI.CreateLabel(area)
        .SetText(
            "----------------------------------------"
        );

    UI.CreateLabel(area)
        .SetText(description);

    UI.CreateLabel(area)
        .SetText(
            "\nThis section is now part of the new Global Economy interface. Its gameplay engine will be connected during the next build stages."
        );
end


function ShowWarDeclarationReasonMenu(parent, game, targetPlayerID)
    local area = CreateContentArea(parent);
    UI.CreateLabel(area).SetText("DECLARE WAR");
    UI.CreateLabel(area).SetText("Target: " .. tostring(GetPlayerName(game, targetPlayerID)));
    UI.CreateLabel(area).SetText("Select the official reason for war. The cause will be recorded in Current Wars and diplomatic history.");

    local reasons = {
        "Territorial Dispute",
        "Resource Security",
        "National Defense / Border Threat",
        "Support an Ally",
        "Economic Conflict",
        "Ideological Conflict"
    };

    for _, reason in ipairs(reasons) do
        local capturedReason = reason;
        UI.CreateButton(area).SetText(capturedReason).SetOnClick(function()
            SafeSendGameCustomMessage(game, 
                "Declaring war...",
                {type="declareWar", targetPlayerID=targetPlayerID, reason=capturedReason},
                function(result)
                    if result ~= nil and result.message ~= nil then UI.Alert(result.message); end
                    ShowDiplomacyMenu(parent, game);
                end
            );
        end);
    end

    UI.CreateButton(area).SetText("CANCEL").SetOnClick(function()
        ShowDiplomacyMenu(parent, game);
    end);
end



function ShowFactionMenu(parent, game)
    local area = CreateContentArea(parent);
    local data = Mod.PublicGameData or {};
    local economy = data.globalEconomy or {};
    local diplomacy = economy.diplomacy or {};
    local factions = diplomacy.factions or {};
    local pendingFactionInvites = diplomacy.pendingFactionInvites or {};
    local playerFaction = diplomacy.playerFaction or {};
    local ourID = GetLocalPlayerID(game);
    local ourFactionID = ourID ~= nil and playerFaction[ourID] or nil;
    local ourFaction = ourFactionID ~= nil and factions[ourFactionID] or nil;

    UI.CreateLabel(area).SetText("FACTION COMMAND").SetColor("#D4AF37");
    UI.CreateLabel(area).SetText("Faction membership, leadership, invitations and Military Exercises are managed here.").SetColor("#9CCBFF");
    UI.CreateButton(area).SetText("← BACK TO DIPLOMACY").SetOnClick(function() ShowDiplomacyMenu(parent,game); end);

-- =====================================================
-- FACTIONS
-- =====================================================

UI.CreateLabel(area)
    .SetText(
        "\nFACTIONS"
    );


UI.CreateLabel(area).SetText("Coordinate trade, military exercises, diplomacy and support with your Faction.").SetColor("#9CCBFF");

if ourFaction == nil then

    UI.CreateLabel(area)
        .SetText(
            "Your nation does not currently belong to a Faction."
        );


    local factionNameInput =
        CreateWideTextInput(
            area
        )
            .SetPlaceholderText(
                "Enter Faction name..."
            );


    UI.CreateButton(area)
        .SetText(
            "CREATE FACTION"
        )
        .SetInteractable(not IsViewerMode(game))
        .SetOnClick(function()

            local factionName =
                factionNameInput.GetText();


            SafeSendGameCustomMessage(game, 
                "Creating Faction...",
                {

                    type =
                        "createFaction",

                    factionName =
                        factionName

                },

                function(result)

                    if result ~= nil
                        and result.message ~= nil then

                        UI.Alert(
                            result.message
                        );

                    end


                    ShowFactionMenu(
                        parent,
                        game
                    );

                end
            );

        end);


else

    UI.CreateLabel(area)
        .SetText(
            "Faction: " ..
            tostring(
                ourFaction.name
                or "Unnamed Faction"
            )
        );


    local leaderName =
        GetPlayerName(
            game,
            ourFaction.leaderPlayerID
        );


    UI.CreateLabel(area)
        .SetText(
            "Leader: " ..
            leaderName
        );


    UI.CreateLabel(area)
        .SetText(
            "Members:"
        );


    for memberID, isMember in pairs(
        ourFaction.members
        or {}
    ) do

        if isMember == true then

            local memberName =
                GetPlayerName(
                    game,
                    memberID
                );


            local memberGroup =
                UI.CreateHorizontalLayoutGroup(
                    area
                );


            local memberText =
                memberName;


            if memberID
                == ourFaction.leaderPlayerID then

                memberText =
                    memberText ..
                    " | LEADER";

            end


            UI.CreateLabel(memberGroup)
                .SetText(
                    memberText
                );


            if ourFaction.leaderPlayerID
                == ourID
                and memberID
                ~= ourID then

                local removableID =
                    memberID;


                UI.CreateButton(memberGroup).SetText("PROMOTE TO LEADER").SetOnClick(function()
                    SafeSendGameCustomMessage(game,"Transferring Faction leadership...",{type="promoteFactionLeader",targetPlayerID=removableID},function(result) if result and result.message then UI.Alert(result.message); end; ShowFactionMenu(parent,game); end);
                end);

                UI.CreateButton(memberGroup)
                    .SetText(
                        "REMOVE"
                    )
                    .SetOnClick(function()

                        SafeSendGameCustomMessage(game, 
                            "Removing Faction member...",
                            {

                                type =
                                    "removeFactionMember",

                                targetPlayerID =
                                    removableID

                            },

                            function(result)

                                if result ~= nil
                                    and result.message ~= nil then

                                    UI.Alert(
                                        result.message
                                    );

                                end


                                ShowFactionMenu(
                                    parent,
                                    game
                                );

                            end
                        );

                    end);

            end

        end

    end


    UI.CreateLabel(area).SetText("FACTION MILITARY EXERCISE").SetColor("#D4AF37");
    local function ExerciseTroopsPerTurn(memberID, bonusPercent)
        local memberNation=(economy.nations or {})[memberID] or {}; local readiness=math.max(0,math.min(100,tonumber(memberNation.resourceMilitaryReadiness) or 100)); local unrest=math.max(0,math.min(100,tonumber(memberNation.resourceUnrest) or 0));
        local penalty=(unrest>=80 and 35) or (unrest>=60 and 20) or (unrest>=40 and 10) or (unrest>=20 and 5) or 0; local ideologyBonus=GetClientIdeologyRecruiterModifierPercent(memberNation); local base=math.max(1,math.floor(tonumber(GetClientSetting("ArmyRecruiterArmiesPerTurn",4)) or 4)); local total=0;
        local recruiters=((economy.armyRecruiters or {}).territories or {}); local standing=game.LatestStanding;
        for tid,lvl in pairs(recruiters) do local ntid=tonumber(tid) or tid; local terr=standing and standing.Territories and standing.Territories[ntid] or nil; if terr and terr.OwnerPlayerID==memberID then local mult=math.max(0,100+ideologyBonus-penalty+(tonumber(bonusPercent) or 0)); total=total+math.max(0,math.floor(base*(tonumber(lvl) or 0)*readiness/100*mult/100+0.5)); end end
        return total;
    end
    local ex=ourFaction.militaryExercise or {}; local turn=tonumber((economy or {}).currentEconomyTurn or (Mod.PublicGameData or {}).tradeTurn) or 0;
    if ex.active==true and turn<=tonumber(ex.endTurn or 0) then
        UI.CreateLabel(area).SetText("ACTIVE | Ends Turn "..tostring(ex.endTurn).." | Recruiter boosts apply only to members who contribute.").SetColor("#79D279");
        local mine=(ex.contributions or {})[ourID];
        if mine then local normal=ExerciseTroopsPerTurn(ourID,0); local boosted=ExerciseTroopsPerTurn(ourID,mine.bonusPercent); UI.CreateLabel(area).SetText("Your contribution: "..tostring(mine.commerce).." Commerce | +"..tostring(mine.bonusPercent).."% | CURRENT Recruiter output "..tostring(normal).." -> "..tostring(boosted).." troops/turn (+"..tostring(math.max(0,boosted-normal))..")").SetColor("#8FD694");
        else
            UI.CreateLabel(area).SetText("Choose once per exercise. Buttons show your CURRENT exact Recruiter output after Readiness and Unrest.").SetColor("#FFFFFF");
            local cr=UI.CreateVerticalLayoutGroup(area); for _,tier in ipairs({{50,10},{100,20},{200,40},{300,60}}) do local a=tier[1]; local pct=tier[2]; local normal=ExerciseTroopsPerTurn(ourID,0); local boosted=ExerciseTroopsPerTurn(ourID,pct); UI.CreateButton(cr).SetText(tostring(a).." Commerce | +"..tostring(pct).."% | "..tostring(normal).." -> "..tostring(boosted).." troops/turn (+"..tostring(math.max(0,boosted-normal))..")").SetOnClick(function() SafeSendGameCustomMessage(game,"Contributing to Faction exercise...",{type="contributeFactionExercise",amount=a},function(r) if r and r.message then UI.Alert(r.message); end; ShowFactionMenu(parent,game); end); end); end
        end
        UI.CreateLabel(area).SetText("MEMBER PARTICIPATION").SetColor("#FFD166");
        for memberID,isMember in pairs(ourFaction.members or {}) do if isMember then local c=(ex.contributions or {})[memberID]; local normal=ExerciseTroopsPerTurn(memberID,0); local boosted=c and ExerciseTroopsPerTurn(memberID,c.bonusPercent) or normal; UI.CreateLabel(area).SetText(GetPlayerName(game,memberID).." | "..(c and (tostring(c.commerce).." Commerce | +"..tostring(c.bonusPercent).."% | "..tostring(normal).." -> "..tostring(boosted).." troops/turn") or ("No contribution | Current "..tostring(normal).." troops/turn"))).SetColor(c and "#8FD694" or "#AAAAAA"); end end
    else
        local cd=tonumber(ex.cooldownUntilTurn or 0); if cd>turn then UI.CreateLabel(area).SetText("COOLDOWN | Next exercise available Turn "..tostring(cd)).SetColor("#FFB366"); elseif ourFaction.leaderPlayerID==ourID then UI.CreateButton(area).SetText("START MILITARY EXERCISE").SetOnClick(function() SafeSendGameCustomMessage(game,"Starting Faction military exercise...",{type="startFactionExercise"},function(r) if r and r.message then UI.Alert(r.message); end; ShowFactionMenu(parent,game); end); end); else UI.CreateLabel(area).SetText("No active exercise. The Faction leader may start one when cooldown is ready.").SetColor("#888888"); end
    end

    if ourFaction.leaderPlayerID
        ~= ourID then

        UI.CreateButton(area)
            .SetText(
                "LEAVE FACTION"
            )
            .SetOnClick(function()

                SafeSendGameCustomMessage(game, 
                    "Leaving Faction...",
                    {

                        type =
                            "leaveFaction"

                    },

                    function(result)

                        if result ~= nil
                            and result.message ~= nil then

                            UI.Alert(
                                result.message
                            );

                        end


                        ShowFactionMenu(
                            parent,
                            game
                        );

                    end
                );

            end);

    else

        UI.CreateLabel(area)
            .SetText(
                "As Faction leader, you manage invitations and membership."
            );



    UI.CreateButton(area)
        .SetText(
            "DISBAND FACTION"
        )
        .SetOnClick(function()

            SafeSendGameCustomMessage(game, 
                "Disbanding Faction...",
                {

                    type =
                        "disbandFaction"

                },

                function(result)

                    if result ~= nil
                        and result.message ~= nil then

                        UI.Alert(
                            result.message
                        );

                    end


                    ShowFactionMenu(
                        parent,
                        game
                    );

                end
            );

        end);

end
    end



-- =====================================================
-- INCOMING FACTION INVITATIONS
-- =====================================================

UI.CreateLabel(area)
    .SetText(
        "\nFACTION INVITATIONS"
    );


local foundFactionInvite =
    false;


for _, invite in ipairs(
    pendingFactionInvites
) do

    if invite.toPlayerID
        == ourID then

        foundFactionInvite =
            true;


        local faction =
            factions[
                invite.factionID
            ];


        local factionName =
            faction ~= nil
            and faction.name
            or "Unknown Faction";


        local inviterName =
            GetPlayerName(
                game,
                invite.fromPlayerID
            );


        local inviteGroup =
            UI.CreateVerticalLayoutGroup(
                area
            );


        UI.CreateLabel(inviteGroup)
            .SetText(
                inviterName ..
                " invited you to join \"" ..
                tostring(
                    factionName
                ) ..
                "\"."
            );


        local buttons =
            UI.CreateHorizontalLayoutGroup(
                inviteGroup
            );


        local selectedFactionID =
            invite.factionID;


        UI.CreateButton(buttons)
            .SetText(
                "ACCEPT"
            )
            .SetOnClick(function()

                SafeSendGameCustomMessage(game, 
                    "Accepting Faction invitation...",
                    {

                        type =
                            "acceptFactionInvite",

                        factionID =
                            selectedFactionID

                    },

                    function(result)

                        if result ~= nil
                            and result.message ~= nil then

                            UI.Alert(
                                result.message
                            );

                        end


                        ShowFactionMenu(
                            parent,
                            game
                        );

                    end
                );

            end);


        UI.CreateButton(buttons)
            .SetText(
                "REJECT"
            )
            .SetOnClick(function()

                SafeSendGameCustomMessage(game, 
                    "Rejecting Faction invitation...",
                    {

                        type =
                            "rejectFactionInvite",

                        factionID =
                            selectedFactionID

                    },

                    function(result)

                        if result ~= nil
                            and result.message ~= nil then

                            UI.Alert(
                                result.message
                            );

                        end


                        ShowFactionMenu(
                            parent,
                            game
                        );

                    end
                );

            end);

    end

end


if not foundFactionInvite then

    UI.CreateLabel(area)
        .SetText(
            "No incoming Faction invitations."
        );

end



    UI.CreateButton(area).SetText("← BACK TO DIPLOMACY").SetOnClick(function() ShowDiplomacyMenu(parent,game); end);
end

function ShowDiplomacyMenu(
    parent,
    game,
    focusPlayerID,
    profilePage
)

    local area;
    if focusPlayerID then
        area = UI.CreateVerticalLayoutGroup(parent);
    else
        area = CreateContentArea(parent);
    end


    local data =
        Mod.PublicGameData
        or {};


    local economy =
        data.globalEconomy
        or {};


    local diplomacy =
        economy.diplomacy
        or {};

    local playerSearchInput =
    nil;

local playerSearchResults =
    nil;

local playerSearchResultsHost =
    nil;

local playerFilterButtons =
    {};

    local selectedDiplomacyPlayerID =
    focusPlayerID;

local selectedDiplomacyPlayerName =
    focusPlayerID and GetPlayerName(game, focusPlayerID) or nil;

    local selectedDiplomacyPlayerLabel =
    nil;

    local selectedDiplomacyOverviewGroup =
    nil;

    local selectedDiplomacyOverviewHost =
    nil;

    local relationships =
        diplomacy.relationships
        or {};


    local pendingWarDeclarations =
        diplomacy.pendingWarDeclarations
        or {};


    local pendingPeaceOffers =
        diplomacy.pendingPeaceOffers
        or {};


    local pendingNAPOffers =
        diplomacy.pendingNAPOffers
        or {};
    
    local pendingAllianceOffers =
    diplomacy.pendingAllianceOffers
    or {};

    local alliances =
    diplomacy.alliances
    or {};

local pendingHeadquartersShareRequests =
    diplomacy.pendingHeadquartersShareRequests
    or {};

local factions =
    diplomacy.factions
    or {};

local pendingFactionInvites =
    diplomacy.pendingFactionInvites
    or {};

local playerFaction =
    diplomacy.playerFaction
    or {};

    local nonAggressionPacts =
        diplomacy.nonAggressionPacts
        or {};


    local history =
        diplomacy.history
        or {};


    local ourID =
        GetLocalPlayerID(game);

    if ourID == nil then
        ShowViewerModeNotice(
            area,
            "Viewer mode: diplomacy information is available, but create/join/propose actions are disabled while spectating."
        );
    end

    if focusPlayerID then
        profilePage=profilePage or "Summary";
        UI.CreateLabel(area).SetText(GetPlayerName(game,focusPlayerID)).SetColor("#67D5FF");
        local row=UI.CreateHorizontalLayoutGroup(area);
        for _,label in ipairs({"Summary","Portfolio","Relations"}) do
            local tab=label;
            UI.CreateButton(row).SetText((profilePage==tab and "✓ " or "")..tab).SetPreferredHeight(38).SetOnClick(function()
                UI.Destroy(area); ShowDiplomacyMenu(parent,game,focusPlayerID,tab);
            end);
        end
        if profilePage=="Portfolio" then
            local target=(economy.nations or {})[focusPlayerID] or {};
            local listings=(economy.market or {}).companies or {};
            local holdings,total={},0;
            for id,shares in pairs(target.stockHoldings or {}) do
                local company=listings[id];
                if company and shares>0 then
                    local worth=shares*(tonumber(company.currentPrice or company.startingPrice) or 0);
                    holdings[#holdings+1]={name=tostring(company.name or "Company"),shares=shares,worth=worth};
                    total=total+worth;
                end
            end
            table.sort(holdings,function(a,b) return a.name<b.name; end);
            UI.CreateLabel(area).SetText(string.format("Holdings value: %.2f Commerce",total)).SetColor("#8FD694");
            if #holdings==0 then UI.CreateLabel(area).SetText("No share holdings to display."); end
            for _,h in ipairs(holdings) do
                UI.CreateLabel(area).SetText(h.name).SetColor("#FFD166");
                UI.CreateLabel(area).SetText(string.format("%d shares  •  %.2f Commerce",h.shares,h.worth));
            end
            return;
        end
    else
        local row=UI.CreateHorizontalLayoutGroup(area);
        UI.CreateButton(row).SetText("Trade agreements").SetOnClick(function() ShowTradeAgreementsMenu(parent,game); end);
        UI.CreateButton(row).SetText("Factions").SetOnClick(function() ShowFactionMenu(parent,game); end);
    end

local ourFactionID =
    playerFaction[
        ourID
    ];

local ourFaction =
    nil;

if ourFactionID ~= nil then

    ourFaction =
        factions[
            ourFactionID
        ];

end


local function RefreshSelectedDiplomacyOverview()

    if selectedDiplomacyOverviewHost == nil then

        return;

    end

if selectedDiplomacyOverviewGroup ~= nil
    and not UI.IsDestroyed(
        selectedDiplomacyOverviewGroup
    )
then

    UI.Destroy(
        selectedDiplomacyOverviewGroup
    );

end

selectedDiplomacyOverviewGroup =
    UI.CreateVerticalLayoutGroup(
        selectedDiplomacyOverviewHost
    );

    if selectedDiplomacyPlayerID == nil then

        UI.CreateLabel(
            selectedDiplomacyOverviewGroup
        )
            .SetText(
                "Select a player to view their overview."
            );

        return;
    end


    local targetID =
        selectedDiplomacyPlayerID;

    local targetName =
        selectedDiplomacyPlayerName
        or GetPlayerName(
            game,
            targetID
        );


    local a =
        tostring(
            ourID
        );

    local b =
        tostring(
            targetID
        );

    local key;

    if a < b then

        key =
            a ..
            "|" ..
            b;

    else

        key =
            b ..
            "|" ..
            a;

    end


    local relationship =
        relationships[
            key
        ];

    local status =
        "peace";

    if relationship ~= nil
        and relationship.status ~= nil then

        status =
            relationship.status;

    end


    local activeNAP =
        nonAggressionPacts[
            key
        ];

    local activeAlliance =
        alliances[
            key
        ];

    local hasNAP =
        activeNAP ~= nil
        and activeNAP.active == true;

    local isAllied =
        activeAlliance ~= nil
        and activeAlliance.active == true;


    local targetNation =
        (
            economy.nations
            and economy.nations[
                targetID
            ]
        )
        or {};


    local targetColor =
        GetPlayerUIColor(
            game,
            targetID,
            "#FFFFFF"
        );

    local overviewTitle =
        UI.CreateLabel(
            selectedDiplomacyOverviewGroup
        )
            .SetText(
                "PLAYER OVERVIEW - " ..
                tostring(targetName)
            );

    overviewTitle.SetColor(
        targetColor
    );

    -- Short vertical lines remain readable on mobile screens.
    UI.CreateLabel(selectedDiplomacyOverviewGroup).SetText(
        "Relationship: "..string.upper(tostring(status)).." | Commerce/Turn: "..tostring(GetPlayerIncome(game,targetID))
    ).SetColor(status=="war" and "#FF7B7B" or "#8FD694");
    UI.CreateLabel(selectedDiplomacyOverviewGroup).SetText(
        "Ideology: "..tostring(targetNation.ideology or "Unknown").." | Tax: "..tostring(targetNation.taxPolicy or "Unknown")
    );
    UI.CreateLabel(selectedDiplomacyOverviewGroup).SetText(
        "Economy: "..tostring(targetNation.economicStrategy or "Unknown").." | Company: "..tostring(targetNation.companyStrategy or "Unknown")
    );
    UI.CreateLabel(selectedDiplomacyOverviewGroup).SetText(
        "NAP: "..(hasNAP and "ACTIVE" or "NONE").." | Alliance: "..(isAllied and "ACTIVE" or "NONE")
    ).SetColor((hasNAP or isAllied) and "#62B6FF" or "#BBBBBB");

    UI.CreateLabel(
        selectedDiplomacyOverviewGroup
    )
        .SetText(
            "Flagship Company: " ..
            tostring(
                targetNation.flagshipCompanyName
                or "None"
            )
        );

UI.CreateLabel(selectedDiplomacyOverviewGroup).SetText("KNOWN MILITARY ASSETS").SetColor("#FFD166");
UI.CreateLabel(selectedDiplomacyOverviewGroup).SetText("Only information your nation has legitimately discovered is shown.").SetColor("#888888");
local playerData=Mod.PlayerGameData or {};
local strategicIntel=playerData.strategicIntel or {};
local knownCounts={}; local knownTotal=0;
for _,item in pairs(strategicIntel.knownMilitary or {}) do
    if item and item.ownerPlayerID==targetID then
        local kind=tostring(item.kind or "Asset");
        knownCounts[kind]=(knownCounts[kind] or 0)+1;
        knownTotal=knownTotal+1;
    end
end
if knownTotal==0 then
    UI.CreateLabel(selectedDiplomacyOverviewGroup).SetText("Known strategic assets: None discovered.").SetColor("#888888");
else
    local knownParts={};
    for kind,count in pairs(knownCounts) do table.insert(knownParts,kind.." "..tostring(count)); end
    table.sort(knownParts);
    UI.CreateLabel(selectedDiplomacyOverviewGroup).SetText("Known assets: "..table.concat(knownParts," | ")).SetColor("#62B6FF");
end
UI.CreateLabel(
    selectedDiplomacyOverviewGroup
)
    .SetText(
        "\nRECENT DIPLOMACY HISTORY"
    );

local matchingEvents =
    {};

for i =
    #history,
    1,
    -1 do

    local event =
        history[
            i
        ];

    if event ~= nil
        and (
            event.player1 == targetID
            or event.player2 == targetID
        )
    then

        table.insert(
            matchingEvents,
            event
        );

        if #matchingEvents >= 10 then
            break;
        end

    end

end

if #matchingEvents == 0 then

    UI.CreateLabel(
        selectedDiplomacyOverviewGroup
    )
        .SetText(
            "No diplomacy history with this player yet."
        );

else

    for _, event
        in ipairs(
            matchingEvents
        ) do

        UI.CreateLabel(
            selectedDiplomacyOverviewGroup
        )
            .SetText(
                "Turn " ..
                tostring(
                    event.turn
                    or "?"
                ) ..
                " - " ..
                tostring(
                    event.message
                    or event.type
                    or "Diplomacy event"
                )
            );

    end

end

end

local function RefreshPlayerSearchResults()

    if playerSearchResultsHost == nil
        or playerSearchInput == nil
    then
        return;
    end

    if playerSearchResults ~= nil
        and not UI.IsDestroyed(
            playerSearchResults
        )
    then

        UI.Destroy(
            playerSearchResults
        );

    end

    playerSearchResults =
        UI.CreateVerticalLayoutGroup(
            playerSearchResultsHost
        );

    local searchText =
        string.lower(
            playerSearchInput.GetText()
            or ""
        );

    local matches =
        {};

    for filterKey, filterButton in pairs(playerFilterButtons) do
        if filterButton ~= nil and not UI.IsDestroyed(filterButton) then
            local labels = {
                ALL = "ALL",
                PLAYERS = "PLAYERS",
                AI = "AI",
                WAR = "AT WAR",
                PEACE = "AT PEACE"
            };
            filterButton.SetText(
                (DiplomacyPlayerFilter == filterKey and "▶ " or "") ..
                tostring(labels[filterKey] or filterKey)
            );
        end
    end

    for playerID, player
        in pairs(
            game.Game.Players
            or {}
        )
    do

        if playerID ~= ourID
            and player.State == WL.GamePlayerState.Playing
        then

            local playerName =
                player.DisplayName(
                    nil,
                    false
                );

            local lowerName =
                string.lower(
                    playerName
                    or ""
                );

            local relationshipStatus = "peace";
            if ourID ~= nil then
                local a = tostring(ourID);
                local b = tostring(playerID);
                local relationshipKey = a < b and (a .. "|" .. b) or (b .. "|" .. a);
                local relationship = relationships[relationshipKey];
                if relationship ~= nil and relationship.status ~= nil then
                    relationshipStatus = relationship.status;
                end
            end

            local matchesFilter =
                DiplomacyPlayerFilter == "ALL"
                or (DiplomacyPlayerFilter == "PLAYERS" and player.IsAI ~= true)
                or (DiplomacyPlayerFilter == "AI" and player.IsAI == true)
                or (DiplomacyPlayerFilter == "WAR" and ourID ~= nil and relationshipStatus == "war")
                or (DiplomacyPlayerFilter == "PEACE" and ourID ~= nil and relationshipStatus ~= "war");

            if matchesFilter
                and (searchText == ""
                or string.find(
                    lowerName,
                    searchText,
                    1,
                    true
                ) ~= nil)
            then

                table.insert(
                    matches,
                    {
                        id = playerID,
                        name = playerName
                    }
                );

            end

        end

    end

    table.sort(
        matches,
        function(a, b)

            return string.lower(
                tostring(a.name)
            ) < string.lower(
                tostring(b.name)
            );

        end
    );

    if #matches == 0 then

        UI.CreateLabel(
            playerSearchResults
        )
            .SetText(
                "No players match your search."
            );

        return;
    end

    local row = nil;

    for index, entry
        in ipairs(matches)
    do

        if (index - 1) % 4 == 0 then

            row =
                UI.CreateHorizontalLayoutGroup(
                    playerSearchResults
                );

        end

        local targetID =
            entry.id;

        local targetName =
            entry.name;

        local playerButton =
            UI.CreateButton(row)
                .SetText(
                    tostring(targetName)
                )
                .SetFlexibleWidth(1)
                .SetPreferredHeight(36)
                .SetTextColor(
                    GetPlayerUIColor(
                        game,
                        targetID,
                        "#FFFFFF"
                    )
                );

        if selectedDiplomacyPlayerID == targetID then

            playerButton.SetColor(
                "#606060"
            );

        else

            playerButton.SetColor(
                "#BABABC"
            );

        end

        playerButton.SetOnClick(function()

            game.CreateDialog(function(root, setMaxSize, setScrollable, dialogGame, closeDialog)
                setMaxSize(850, 650);
                setScrollable(true);
                local wrap=UI.CreateVerticalLayoutGroup(root);
                ShowDiplomacyMenu(wrap, dialogGame, targetID);
                UI.CreateButton(wrap).SetText("CLOSE").SetOnClick(function()
                    closeDialog();
                end);
            end);

        end);

    end

end

    if not focusPlayerID then
    UI.CreateLabel(area)
        .SetText(
            "DIPLOMACY"
        );

    UI.CreateLabel(area)
        .SetText(
            "Filter, search, or tap a player to open their overview."
        );

    local function AddPlayerFilterButton(row, key, label)
        local button = UI.CreateButton(row)
            .SetText((DiplomacyPlayerFilter == key and "▶ " or "") .. label)
            .SetFlexibleWidth(1)
            .SetPreferredHeight(38);
        playerFilterButtons[key] = button;
        button.SetOnClick(function()
            DiplomacyPlayerFilter = key;
            RefreshPlayerSearchResults();
        end);
    end

    local filterRowOne = UI.CreateHorizontalLayoutGroup(area);
    AddPlayerFilterButton(filterRowOne, "ALL", "ALL");
    AddPlayerFilterButton(filterRowOne, "PLAYERS", "PLAYERS");
    AddPlayerFilterButton(filterRowOne, "AI", "AI");

    local filterRowTwo = UI.CreateHorizontalLayoutGroup(area);
    AddPlayerFilterButton(filterRowTwo, "WAR", "AT WAR");
    AddPlayerFilterButton(filterRowTwo, "PEACE", "AT PEACE");

    playerSearchInput =
        CreateWideTextInput(
            area
        )
            .SetPlaceholderText(
                "Search players..."
            )
            .SetOnValueChanged(function()

                RefreshPlayerSearchResults();

            end);

    playerSearchResultsHost =
        UI.CreateVerticalLayoutGroup(
            area
        );

    playerSearchResults =
        UI.CreateVerticalLayoutGroup(
            playerSearchResultsHost
        );

    selectedDiplomacyPlayerLabel =
        UI.CreateLabel(area)
            .SetText(
                "Selected Player: None"
            );

    selectedDiplomacyOverviewHost =
        UI.CreateVerticalLayoutGroup(
            area
        );

    selectedDiplomacyOverviewGroup =
        UI.CreateVerticalLayoutGroup(
            selectedDiplomacyOverviewHost
        );

    else
        selectedDiplomacyOverviewHost = UI.CreateVerticalLayoutGroup(area);
    end
    RefreshPlayerSearchResults();
    if not focusPlayerID or profilePage=="Summary" then RefreshSelectedDiplomacyOverview(); end
    if focusPlayerID and profilePage=="Summary" then return; end

    if not focusPlayerID then
    UI.CreateLabel(area)
        .SetText(
            "----------------------------------------"
        );

    -- =====================================================
    -- CURRENT WARS / WAR EVENT CENTER
    -- =====================================================

    UI.CreateLabel(area)
        .SetText("CURRENT WARS")
        .SetColor("#FFB347");

    -- Current Wars is conflict-first rather than pair-first.  A coalition war
    -- is rendered once with every participant, its original cause, aggregate
    -- statistics, and any Join War actions available to the viewing nation.
    local conflicts = diplomacy.warConflicts or {};
    local ourFactionIDForWars = (diplomacy.playerFaction or {})[ourID];
    local ourFactionForWars = ourFactionIDForWars and (diplomacy.factions or {})[ourFactionIDForWars] or nil;
    local warStats = diplomacy.warStats or {};
    local currentTurn = data.tradeTurn or economy.currentEconomyTurn or 0;
    local activeWarCount = 0;
    local renderedRelationshipKeys = {};

    local function CurrentWarsPairKey(player1, player2)
        local a = tostring(player1);
        local b = tostring(player2);
        if a < b then
            return a .. "|" .. b;
        end
        return b .. "|" .. a;
    end

    local function SortedWarParticipantIDs(side)
        local ids = {};
        for participantID, participating in pairs(side or {}) do
            if participating == true then
                table.insert(ids, participantID);
            end
        end
        table.sort(ids, function(a, b)
            return tostring(GetPlayerName(game, a)) < tostring(GetPlayerName(game, b));
        end);
        return ids;
    end

    local function WarParticipantNames(ids)
        local names = {};
        for _, participantID in ipairs(ids or {}) do
            table.insert(names, GetPlayerName(game, participantID));
        end
        return table.concat(names, ", ");
    end

    local function IsOurActiveAlly(participantID)
        local alliance = (alliances or {})[CurrentWarsPairKey(ourID, participantID)];
        return alliance ~= nil and alliance.active == true;
    end

    local function IsOurFactionMate(participantID)
        if ourFactionForWars == nil then return false; end
        return (ourFactionForWars.members or {})[participantID] == true;
    end

    local function HasWarAgainstSide(side)
        for participantID, participating in pairs(side or {}) do
            if participating == true then
                local rel = relationships[CurrentWarsPairKey(ourID, participantID)];
                if rel ~= nil and rel.status == "war" then
                    return true;
                end
            end
        end
        return false;
    end

    local function HasAllianceWithSide(side)
        for participantID, participating in pairs(side or {}) do
            if participating == true and IsOurActiveAlly(participantID) then
                return true;
            end
        end
        return false;
    end

    local function CanJoinWarSide(side, opposingSide)
        if (side or {})[ourID] == true or (opposingSide or {})[ourID] == true then
            return false;
        end
        if HasWarAgainstSide(side) or HasAllianceWithSide(opposingSide) then
            return false;
        end
        for participantID, participating in pairs(side or {}) do
            if participating == true
                and participantID ~= ourID
                and (IsOurFactionMate(participantID) or IsOurActiveAlly(participantID))
            then
                return true;
            end
        end
        return false;
    end

    local function AddAmount(target, playerID, amount)
        local key = tostring(playerID);
        target[key] = (target[key] or 0) + math.max(0, math.floor(tonumber(amount) or 0));
    end

    local function ParticipantTotalsText(ids, totals, unit)
        local parts = {};
        local suffix = unit and (" " .. tostring(unit)) or "";
        for _, participantID in ipairs(ids or {}) do
            table.insert(
                parts,
                GetPlayerName(game, participantID) .. " " .. tostring(totals[tostring(participantID)] or 0) .. suffix
            );
        end
        return table.concat(parts, " | ");
    end

    local conflictIDs = {};
    for conflictID, conflict in pairs(conflicts) do
        if conflict ~= nil and conflict.active ~= false then
            table.insert(conflictIDs, conflictID);
        end
    end
    table.sort(conflictIDs, function(a, b)
        return (tonumber(a) or 0) < (tonumber(b) or 0);
    end);

    for _, conflictID in ipairs(conflictIDs) do
        local conflict = conflicts[conflictID];
        local sideA = conflict.sideA or {};
        local sideB = conflict.sideB or {};
        local sideAIDs = SortedWarParticipantIDs(sideA);
        local sideBIDs = SortedWarParticipantIDs(sideB);

        if #sideAIDs > 0 and #sideBIDs > 0 then
            local hasActivePair = false;
            for _, playerA in ipairs(sideAIDs) do
                for _, playerB in ipairs(sideBIDs) do
                    local relationship = relationships[CurrentWarsPairKey(playerA, playerB)];
                    if relationship ~= nil and relationship.status == "war" then
                        hasActivePair = true;
                        break;
                    end
                end
                if hasActivePair then break; end
            end

            if hasActivePair then
                activeWarCount = activeWarCount + 1;

            local totalAttacks = 0;
            local totalCasualties = {};
            local totalCaptures = {};
            local totalEconomicImpact = {};
            local earliestStartTurn = conflict.startTurn or currentTurn;

            for _, playerA in ipairs(sideAIDs) do
                for _, playerB in ipairs(sideBIDs) do
                    local relationshipKey = CurrentWarsPairKey(playerA, playerB);
                    local relationship = relationships[relationshipKey];
                    if relationship ~= nil and relationship.status == "war" then
                        renderedRelationshipKeys[relationshipKey] = true;
                        local stats = warStats[relationshipKey] or {};
                        totalAttacks = totalAttacks + math.max(0, math.floor(tonumber(stats.attacks) or 0));
                        earliestStartTurn = math.min(
                            earliestStartTurn,
                            tonumber(stats.startTurn or relationship.sinceTurn or earliestStartTurn) or earliestStartTurn
                        );
                        for participantKey, amount in pairs(stats.casualties or {}) do
                            AddAmount(totalCasualties, participantKey, amount);
                        end
                        for participantKey, amount in pairs(stats.territoriesCaptured or {}) do
                            AddAmount(totalCaptures, participantKey, amount);
                        end
                        for participantKey, amount in pairs(stats.economicImpact or {}) do
                            AddAmount(totalEconomicImpact, participantKey, amount);
                        end
                    end
                end
            end

            local duration = math.max(1, currentTurn - earliestStartTurn + 1);
            local allParticipantIDs = {};
            for _, participantID in ipairs(sideAIDs) do table.insert(allParticipantIDs, participantID); end
            for _, participantID in ipairs(sideBIDs) do table.insert(allParticipantIDs, participantID); end

            local warNameRow = UI.CreateHorizontalLayoutGroup(area);
            local function AddColoredWarNames(row, ids)
                for index, participantID in ipairs(ids or {}) do
                    if index > 1 then UI.CreateLabel(row).SetText(", ").SetColor("#B8B8B8"); end
                    UI.CreateLabel(row)
                        .SetText(GetPlayerName(game, participantID))
                        .SetColor(GetPlayerUIColor(game, participantID, "#FFFFFF"));
                end
            end
            AddColoredWarNames(warNameRow, sideAIDs);
            UI.CreateLabel(warNameRow).SetText("  VS  ").SetColor("#FFFFFF");
            AddColoredWarNames(warNameRow, sideBIDs);

            -- Keep the cause directly underneath the fight it belongs to.
            UI.CreateLabel(area)
                .SetText("Cause: " .. tostring(conflict.cause or "Territorial Dispute") .. " | Conflict #" .. tostring(conflictID))
                .SetColor("#D4AF37");

            UI.CreateLabel(area)
                .SetText("Started Turn " .. tostring(earliestStartTurn) .. " | Duration: " .. tostring(duration) .. " turn(s)" .. " | Attacks: " .. tostring(totalAttacks))
                .SetColor("#9BC7FF");

            UI.CreateLabel(area)
                .SetText("Combat losses: " .. ParticipantTotalsText(allParticipantIDs, totalCasualties))
                .SetColor("#FF8A8A");

            UI.CreateLabel(area)
                .SetText("Territories captured: " .. ParticipantTotalsText(allParticipantIDs, totalCaptures))
                .SetColor("#7EDC8B");

            UI.CreateLabel(area)
                .SetText("Direct wartime decision cost: " .. ParticipantTotalsText(allParticipantIDs, totalEconomicImpact, "gold"))
                .SetColor("#FFD166");

            local joinConflictID = conflictID;
            local alreadyInConflict = sideA[ourID] == true or sideB[ourID] == true;
            if not alreadyInConflict then
                UI.CreateLabel(area)
                    .SetText("JOIN WAR: Choose the side your nation will support.");

                UI.CreateButton(area)
                    .SetText("JOIN " .. WarParticipantNames(sideAIDs))
                    .SetOnClick(function()
                        SafeSendGameCustomMessage(game, 
                            "Joining war...",
                            {type="joinWar", conflictID=joinConflictID, side="A"},
                            function(result)
                                if result and result.message then UI.Alert(result.message); end
                                if focusPlayerID then UI.Destroy(area); ShowDiplomacyMenu(parent, game, focusPlayerID, profilePage); else ShowDiplomacyMenu(parent, game); end;
                            end
                        );
                    end);

                UI.CreateButton(area)
                    .SetText("JOIN " .. WarParticipantNames(sideBIDs))
                    .SetOnClick(function()
                        SafeSendGameCustomMessage(game, 
                            "Joining war...",
                            {type="joinWar", conflictID=joinConflictID, side="B"},
                            function(result)
                                if result and result.message then UI.Alert(result.message); end
                                if focusPlayerID then UI.Destroy(area); ShowDiplomacyMenu(parent, game, focusPlayerID, profilePage); else ShowDiplomacyMenu(parent, game); end;
                            end
                        );
                    end);
            end

            UI.CreateLabel(area)
                .SetText(
                    "----------------------------------------"
                );
            end
        end
    end

    -- Backward-compatibility fallback: older saves or wars created before
    -- coalition tracking may only have pairwise relationship data.  Render
    -- those once, but skip pairs already represented by a conflict card.
    for relationshipKey, relationship in pairs(relationships) do
        if relationship ~= nil
            and relationship.status == "war"
            and relationship.player1 ~= nil
            and relationship.player2 ~= nil
            and renderedRelationshipKeys[tostring(relationshipKey)] ~= true
        then
            activeWarCount = activeWarCount + 1;

            local player1 = relationship.player1;
            local player2 = relationship.player2;
            local key = tostring(relationshipKey);
            local stats = warStats[key] or {};
            local startTurn = stats.startTurn or relationship.sinceTurn or currentTurn;
            local duration = math.max(1, currentTurn - startTurn + 1);
            local casualties = stats.casualties or {};
            local captures = stats.territoriesCaptured or {};
            local economicImpact = stats.economicImpact or {};

            local row = UI.CreateHorizontalLayoutGroup(area);
            UI.CreateLabel(row)
                .SetText(GetPlayerName(game, player1))
                .SetColor(GetPlayerUIColor(game, player1, "#FFFFFF"))
                .SetFlexibleWidth(1);
            UI.CreateLabel(row).SetText("vs");
            UI.CreateLabel(row)
                .SetText(GetPlayerName(game, player2))
                .SetColor(GetPlayerUIColor(game, player2, "#FFFFFF"))
                .SetFlexibleWidth(1);

            UI.CreateLabel(area)
                .SetText(
                    "Cause: " .. tostring(stats.reason or relationship.warReason or "Territorial Dispute")
                );

            UI.CreateLabel(area)
                .SetText(
                    "Started Turn " .. tostring(startTurn)
                    .. " | Duration: " .. tostring(duration) .. " turn(s)"
                    .. " | Attacks: " .. tostring(stats.attacks or 0)
                );

            UI.CreateLabel(area)
                .SetText(
                    "Combat losses: "
                    .. GetPlayerName(game, player1) .. " " .. tostring(casualties[tostring(player1)] or 0)
                    .. " | "
                    .. GetPlayerName(game, player2) .. " " .. tostring(casualties[tostring(player2)] or 0)
                );

            UI.CreateLabel(area)
                .SetText(
                    "Territories captured: "
                    .. GetPlayerName(game, player1) .. " " .. tostring(captures[tostring(player1)] or 0)
                    .. " | "
                    .. GetPlayerName(game, player2) .. " " .. tostring(captures[tostring(player2)] or 0)
                );

            UI.CreateLabel(area)
                .SetText(
                    "Direct wartime decision cost: "
                    .. GetPlayerName(game, player1) .. " " .. tostring(economicImpact[tostring(player1)] or 0) .. " gold"
                    .. " | "
                    .. GetPlayerName(game, player2) .. " " .. tostring(economicImpact[tostring(player2)] or 0) .. " gold"
                );

            UI.CreateLabel(area)
                .SetText(
                    "----------------------------------------"
                );
        end
    end

    if activeWarCount == 0 then
        UI.CreateLabel(area)
            .SetText(
                "No active wars."
            );
    end

    local ourNation =
        (economy.nations or {})[
            ourID
        ]
        or {};

    local pendingWarEvent =
        ourNation.pendingWarEvent;

    if pendingWarEvent ~= nil then

        UI.CreateLabel(area)
            .SetText(
                "WAR EVENT - DECISION REQUIRED"
            );

        local otherName =
            pendingWarEvent.otherPlayerID ~= nil
            and GetPlayerName(
                game,
                pendingWarEvent.otherPlayerID
            )
            or "Unknown Nation";

        UI.CreateLabel(area)
            .SetText(
                tostring(pendingWarEvent.title or "Wartime Strategy Decision")
                .. "\nWar opponent: " .. tostring(otherName)
                .. "\nChoose one response. The selected consequence is applied on the next economy turn."
            );

        local ourCommerce =
            math.max(
                1,
                GetPlayerIncome(
                    game,
                    ourID
                )
            );

        local fullCost =
            math.max(
                25,
                math.floor(
                    ourCommerce * 0.08 + 0.5
                )
            );

        local rationCost =
            math.max(
                10,
                math.floor(
                    ourCommerce * 0.03 + 0.5
                )
            );

        UI.CreateLabel(area)
            .SetText(
                "FULL MOBILIZATION\n-"
                .. tostring(fullCost)
                .. " gold next turn | +10 Military Readiness for 2 turns | +2 Unrest"
            );

        UI.CreateButton(area)
            .SetText(
                "CHOOSE FULL MOBILIZATION"
            )
            .SetOnClick(function()
                SafeSendGameCustomMessage(game, 
                    "Resolving war event...",
                    {
                        type = "resolveWarEvent",
                        eventID = pendingWarEvent.id,
                        choice = "FULL_MOBILIZATION"
                    },
                    function(result)
                        if result ~= nil and result.message ~= nil then
                            UI.Alert(result.message);
                        end
                        if focusPlayerID then UI.Destroy(area); ShowDiplomacyMenu(parent, game, focusPlayerID, profilePage); else ShowDiplomacyMenu(parent, game); end;
                    end
                );
            end);

        UI.CreateLabel(area)
            .SetText(
                "RATION SUPPLIES\n-"
                .. tostring(rationCost)
                .. " gold next turn | +5 Military Readiness for 2 turns | +5 Unrest"
            );

        UI.CreateButton(area)
            .SetText(
                "CHOOSE RATION SUPPLIES"
            )
            .SetOnClick(function()
                SafeSendGameCustomMessage(game, 
                    "Resolving war event...",
                    {
                        type = "resolveWarEvent",
                        eventID = pendingWarEvent.id,
                        choice = "RATION_SUPPLIES"
                    },
                    function(result)
                        if result ~= nil and result.message ~= nil then
                            UI.Alert(result.message);
                        end
                        if focusPlayerID then UI.Destroy(area); ShowDiplomacyMenu(parent, game, focusPlayerID, profilePage); else ShowDiplomacyMenu(parent, game); end;
                    end
                );
            end);

        UI.CreateLabel(area)
            .SetText(
                "PROTECT ECONOMY\nNo direct gold cost | -8 Military Readiness for 2 turns | -2 Unrest"
            );

        UI.CreateButton(area)
            .SetText(
                "CHOOSE PROTECT ECONOMY"
            )
            .SetOnClick(function()
                SafeSendGameCustomMessage(game, 
                    "Resolving war event...",
                    {
                        type = "resolveWarEvent",
                        eventID = pendingWarEvent.id,
                        choice = "PROTECT_ECONOMY"
                    },
                    function(result)
                        if result ~= nil and result.message ~= nil then
                            UI.Alert(result.message);
                        end
                        if focusPlayerID then UI.Destroy(area); ShowDiplomacyMenu(parent, game, focusPlayerID, profilePage); else ShowDiplomacyMenu(parent, game); end;
                    end
                );
            end);

    else

        UI.CreateLabel(area)
            .SetText(
                "War Events: No decision currently pending."
            );

    end

    UI.CreateLabel(area)
        .SetText(
            "----------------------------------------"
        );


    UI.CreateLabel(area)
        .SetText(
            "Official Peace / War relationships control when nations may attack each other."
        );


    end
    -- =====================================================
    -- RELATIONS
    -- =====================================================

    UI.CreateLabel(area)
        .SetText(
            "\nRELATIONS"
        );


    local foundRelation =
        false;


    for playerID, player
        in pairs(
            game.Game.Players
        ) do


        if playerID
            ~= ourID
            and focusPlayerID ~= nil and playerID == focusPlayerID
            and player.State
            == WL.GamePlayerState.Playing then


            foundRelation =
                true;


local otherName =
    GetPlayerName(
        game,
        playerID
    );

local targetID =
    playerID;

local a =
    tostring(
        ourID
    ); 

            local a =
                tostring(
                    ourID
                );


            local b =
                tostring(
                    playerID
                );


            local key;


            if a < b then

                key =
                    a ..
                    "|" ..
                    b;

            else

                key =
                    b ..
                    "|" ..
                    a;

            end


            local relationship =
                relationships[
                    key
                ];


            local status =
                "peace";


            if relationship ~= nil
                and relationship.status
                ~= nil then


                status =
                    relationship.status;
            end


            local activeNAP =
                nonAggressionPacts[
                    key
                ];
            
            local activeAlliance =
    alliances[
        key
    ];

            local isAllied =
    activeAlliance ~= nil
    and activeAlliance.active == true;

            local row =
                UI.CreateVerticalLayoutGroup(
                    area
                );


            local statusText =
                otherName ..
                " | " ..
                string.upper(
                    status
                );
if isAllied then

    statusText =
        statusText ..
        " | ALLIED";

end

            if activeNAP ~= nil
                and activeNAP.active
                == true then


                local currentTurn =
                    economy.currentEconomyTurn
                    or data.tradeTurn
                    or 1;


                if currentTurn
                    < (
                        activeNAP.endTurn
                        or currentTurn
                    ) then


                    statusText =
                        statusText ..
                        " | NAP until Turn " ..
                        tostring(
                            activeNAP.endTurn
                        );
                end
            end


            local pendingWar =
                pendingWarDeclarations[
                    key
                ];


            if pendingWar ~= nil then


                statusText =
                    statusText ..
                    " | WAR DECLARED - activates Turn " ..
                    tostring(
                        pendingWar.activatesTurn
                        or "?"
                    );
            end


            local relationLabel =
                UI.CreateLabel(row)
                    .SetText(
                        statusText
                    );

            relationLabel.SetColor(
                GetPlayerUIColor(
                    game,
                    playerID,
                    "#FFFFFF"
                )
            );


            row = UI.CreateHorizontalLayoutGroup(row);
            -- =================================================
            -- PEACE ACTIONS
            -- =================================================

            if status
                ~= "war" then


if pendingWar == nil
    and activeNAP == nil
    and not isAllied then


                    UI.CreateButton(row)
                        .SetText(
                            "DECLARE WAR"
                        )
                        .SetOnClick(function()
                            ShowWarDeclarationReasonMenu(
                                parent,
                                game,
                                playerID
                            );
                        end);
                end


if activeNAP == nil
    and pendingWar == nil
    and not isAllied then


                    UI.CreateButton(row)
                        .SetText(
                            "PROPOSE 3-TURN NAP"
                        )
                        .SetOnClick(function()


                            SafeSendGameCustomMessage(game, 
                                "Sending Non-Aggression Pact proposal...",
                                {

                                    type =
                                        "sendNAPOffer",

                                    targetPlayerID =
                                        playerID,

                                    duration =
                                        3
                                },

                                function(
                                    result
                                )

                                    if focusPlayerID then UI.Destroy(area); ShowDiplomacyMenu(parent, game, focusPlayerID, profilePage); else ShowDiplomacyMenu(parent, game); end;

                                end
                            );
                        end);
UI.CreateButton(row)
    .SetText(
        "PROPOSE ALLIANCE"
    )
    .SetOnClick(function()

        SafeSendGameCustomMessage(game, 
            "Sending Alliance proposal...",
            {

                type =
                    "proposeAlliance",

                targetPlayerID =
                    playerID

            },

            function(
                result
            )

                if focusPlayerID then UI.Destroy(area); ShowDiplomacyMenu(parent, game, focusPlayerID, profilePage); else ShowDiplomacyMenu(parent, game); end;

            end
        );

    end);
                        
                end

if isAllied then

    local alliedPlayerID =
        playerID;

    UI.CreateButton(row)
        .SetText(
            "END ALLIANCE"
        )
        .SetOnClick(function()

            SafeSendGameCustomMessage(game, 
                "Ending Alliance...",
                {

                    type =
                        "endAlliance",

                    otherPlayerID =
                        alliedPlayerID
                },

                function(result)

                    if result ~= nil
                        and result.message ~= nil then

                        UI.Alert(
                            result.message
                        );

                    end


                    if focusPlayerID then UI.Destroy(area); ShowDiplomacyMenu(parent, game, focusPlayerID, profilePage); else ShowDiplomacyMenu(parent, game); end;

                end
            );

        end);

end

if ourFaction ~= nil
    and ourFaction.leaderPlayerID == ourID
    and playerFaction[
        targetID
    ] == nil
    and status ~= "war" then


    UI.CreateButton(row)
        .SetText(
            "INVITE TO FACTION"
        )
        .SetOnClick(function()

            SafeSendGameCustomMessage(game, 
                "Sending Faction invitation...",
                {

                    type =
                        "inviteToFaction",

                    targetPlayerID =
                        targetID

                },

                function(result)

                    if result ~= nil
                        and result.message ~= nil then

                        UI.Alert(
                            result.message
                        );

                    end


                    if focusPlayerID then UI.Destroy(area); ShowDiplomacyMenu(parent, game, focusPlayerID, profilePage); else ShowDiplomacyMenu(parent, game); end;

                end
            );

        end);

end

            -- =================================================
            -- WAR ACTIONS
            -- =================================================

            else


                UI.CreateButton(row)
                    .SetText(
                        "OFFER PEACE"
                    )
                    .SetOnClick(function()


                        SafeSendGameCustomMessage(game, 
                            "Sending peace offer...",
                            {

                                type =
                                    "sendPeaceOffer",

                                targetPlayerID =
                                    playerID
                            },

                            function(
                                result
                            )

                                if focusPlayerID then UI.Destroy(area); ShowDiplomacyMenu(parent, game, focusPlayerID, profilePage); else ShowDiplomacyMenu(parent, game); end;

                            end
                        );

                    end);
            end


            UI.CreateLabel(area)
                .SetText(
                    " "
                );

        end

    end


    if not foundRelation then


        UI.CreateLabel(area)
            .SetText(
                focusPlayerID and "This player is no longer active." or "Click a player above to open their overview and actions."
            );
    end


    if focusPlayerID then return; end

    -- =====================================================
    -- INCOMING PEACE OFFERS
    -- =====================================================

    UI.CreateLabel(area)
        .SetText(
            "\nPEACE OFFERS"
        );


    local foundPeaceOffer =
        false;


    for _, offer
        in ipairs(
            pendingPeaceOffers
        ) do


        if offer.toPlayerID
            == ourID then


            foundPeaceOffer =
                true;


            local fromPlayer =
                game.Game.Players[
                    offer.fromPlayerID
                ];


local fromName =
    GetPlayerName(
        game,
        offer.fromPlayerID
    );


            local group =
                UI.CreateVerticalLayoutGroup(
                    area
                );


            UI.CreateLabel(group)
                .SetText(
                    fromName ..
                    " is offering peace."
                );


            local buttons =
                UI.CreateHorizontalLayoutGroup(
                    group
                );


            local fromID =
                offer.fromPlayerID;


            UI.CreateButton(buttons)
                .SetText(
                    "ACCEPT"
                )
                .SetOnClick(function()


                    SafeSendGameCustomMessage(game, 
                        "Accepting peace offer...",
                        {

                            type =
                                "acceptPeaceOffer",

                            fromPlayerID =
                                fromID
                        },

                        function(
                            result
                        )

                            if focusPlayerID then UI.Destroy(area); ShowDiplomacyMenu(parent, game, focusPlayerID, profilePage); else ShowDiplomacyMenu(parent, game); end;

                        end
                    );

                end);


            UI.CreateButton(buttons)
                .SetText(
                    "REJECT"
                )
                .SetOnClick(function()


                    SafeSendGameCustomMessage(game, 
                        "Rejecting peace offer...",
                        {

                            type =
                                "rejectPeaceOffer",

                            fromPlayerID =
                                fromID
                        },

                        function(
                            result
                        )

                            if focusPlayerID then UI.Destroy(area); ShowDiplomacyMenu(parent, game, focusPlayerID, profilePage); else ShowDiplomacyMenu(parent, game); end;

                        end
                    );

                end);

        end

    end


    if not foundPeaceOffer then


        UI.CreateLabel(area)
            .SetText(
                "No incoming peace offers."
            );
    end


    -- =====================================================
    -- INCOMING NAP OFFERS
    -- =====================================================

    UI.CreateLabel(area)
        .SetText(
            "\nNON-AGGRESSION PACT OFFERS"
        );


    local foundNAPOffer =
        false;


    for _, offer
        in ipairs(
            pendingNAPOffers
        ) do


        if offer.toPlayerID
            == ourID then


            foundNAPOffer =
                true;


            local fromPlayer =
                game.Game.Players[
                    offer.fromPlayerID
                ];




local fromName =
    GetPlayerName(
        game,
        offer.fromPlayerID
    );

local group =
    UI.CreateVerticalLayoutGroup(
        area
    );

UI.CreateLabel(group)
                .SetText(
                    fromName ..
                    " proposed a " ..
                    tostring(
                        offer.duration
                        or 3
                    ) ..
                    "-turn Non-Aggression Pact."
                );


            local buttons =
                UI.CreateHorizontalLayoutGroup(
                    group
                );


            local fromID =
                offer.fromPlayerID;


            UI.CreateButton(buttons)
                .SetText(
                    "ACCEPT"
                )
                .SetOnClick(function()


                    SafeSendGameCustomMessage(game, 
                        "Accepting Non-Aggression Pact...",
                        {

                            type =
                                "acceptNAPOffer",

                            fromPlayerID =
                                fromID
                        },

                        function(
                            result
                        )

                            if focusPlayerID then UI.Destroy(area); ShowDiplomacyMenu(parent, game, focusPlayerID, profilePage); else ShowDiplomacyMenu(parent, game); end;

                        end
                    );

                end);


            UI.CreateButton(buttons)
                .SetText(
                    "REJECT"
                )
                .SetOnClick(function()


                    SafeSendGameCustomMessage(game, 
                        "Rejecting Non-Aggression Pact...",
                        {

                            type =
                                "rejectNAPOffer",

                            fromPlayerID =
                                fromID
                        },

                        function(
                            result
                        )

                            if focusPlayerID then UI.Destroy(area); ShowDiplomacyMenu(parent, game, focusPlayerID, profilePage); else ShowDiplomacyMenu(parent, game); end;

                        end
                    );

                end);

        end

    end


    if not foundNAPOffer then


        UI.CreateLabel(area)
            .SetText(
                "No incoming Non-Aggression Pact offers."
            );
    end

-- =====================================================
-- INCOMING ALLIANCE OFFERS
-- =====================================================

UI.CreateLabel(area)
    .SetText(
        "\nALLIANCE OFFERS"
    );


local foundAllianceOffer =
    false;


for _, offer
    in ipairs(
        pendingAllianceOffers
    ) do


    if offer.toPlayerID
        == ourID then


        foundAllianceOffer =
            true;


        local fromName =
            GetPlayerName(
                game,
                offer.fromPlayerID
            );


        local group =
            UI.CreateVerticalLayoutGroup(
                area
            );


        UI.CreateLabel(group)
            .SetText(
                fromName ..
                " proposed an Alliance."
            );


        local buttons =
            UI.CreateHorizontalLayoutGroup(
                group
            );


        local fromID =
            offer.fromPlayerID;


        UI.CreateButton(buttons)
            .SetText(
                "ACCEPT"
            )
            .SetOnClick(function()


                SafeSendGameCustomMessage(game, 
                    "Accepting Alliance proposal...",
                    {

                        type =
                            "acceptAllianceOffer",

                        fromPlayerID =
                            fromID
                    },

                    function(result)

                        if result ~= nil
                            and result.message ~= nil then

                            UI.Alert(
                                result.message
                            );

                        end


                        if focusPlayerID then UI.Destroy(area); ShowDiplomacyMenu(parent, game, focusPlayerID, profilePage); else ShowDiplomacyMenu(parent, game); end;

                    end
                );

            end);


        UI.CreateButton(buttons)
            .SetText(
                "REJECT"
            )
            .SetOnClick(function()


                SafeSendGameCustomMessage(game, 
                    "Rejecting Alliance proposal...",
                    {

                        type =
                            "rejectAllianceOffer",

                        fromPlayerID =
                            fromID
                    },

                    function(result)

                        if result ~= nil
                            and result.message ~= nil then

                            UI.Alert(
                                result.message
                            );

                        end


                        if focusPlayerID then UI.Destroy(area); ShowDiplomacyMenu(parent, game, focusPlayerID, profilePage); else ShowDiplomacyMenu(parent, game); end;

                    end
                );

            end);

    end

end


if not foundAllianceOffer then

    UI.CreateLabel(area)
        .SetText(
            "No incoming Alliance offers."
        );

end

-- Faction management moved to the dedicated FACTIONS tab.

    -- =====================================================
    -- DIPLOMACY HISTORY
    -- =====================================================

    UI.CreateLabel(area)
        .SetText(
            "\nDIPLOMACY HISTORY"
        );


    if #history == 0 then


        UI.CreateLabel(area)
            .SetText(
                "No diplomacy events yet."
            );


    else


        local startIndex =
            math.max(
                1,
                #history - 9
            );


        for i =
            #history,
            startIndex,
            -1 do


            local event =
                history[
                    i
                ];


            UI.CreateLabel(area)
                .SetText(
                    "Turn " ..
                    tostring(
                        event.turn
                        or "?"
                    ) ..
                    " - " ..
                    tostring(
                        event.message
                        or event.type
                        or "Diplomacy event"
                    )
                );

        end

    end
end


function ShowTradeAgreementsMenu(parent, game)

    local area =
        CreateContentArea(parent);
    if not IsViewerMode(game) and GetClientSetting("ResourcesEnabled",true)==true and GetClientSetting("ResourceTradingEnabled",true)==true
        and not (game.Settings and game.Settings.CommerceGame==false) then
        UI.CreateButton(area).SetText("Private Resource Deals").SetOnClick(function() ShowResourcesMenu(parent,game,"contracts"); end);
    end

    UI.CreateLabel(area)
        .SetText(
            "TRADE AGREEMENTS"
        );

    UI.CreateLabel(area)
        .SetText(
            "Stable recurring income based on the Commerce strength of your partners."
        );

    UI.CreateLabel(area)
        .SetText(
            "----------------------------------------"
        );

    local nav =
        UI.CreateHorizontalLayoutGroup(area);

    UI.CreateButton(nav)
        .SetText(
            "Find Partners"
        )
        .SetOnClick(function()

            ShowFindPartners(
                parent,
                game
            );

        end);

    UI.CreateButton(nav)
        .SetText(
            "My Agreements"
        )
        .SetOnClick(function()

            ShowMyAgreements(
                parent,
                game
            );

        end);

    UI.CreateLabel(area)
        .SetText(
            "\nUse Find Partners to review nations and send proposals. Use My Agreements to manage incoming, outgoing, and active agreements."
        );
end


function ShowMarketsMenu(
    parent,
    game,
    marketPage
)

    local area =
        CreateContentArea(
            parent
        );

    UI.CreateLabel(area)
        .SetText(
            "MARKETS"
        );

    local function menu(label, action)
        UI.CreateButton(area).SetText(label).SetPreferredHeight(40).SetOnClick(action);
    end
    local data=Mod.PublicGameData or {};
    local trendEconomy=data.globalEconomy or {};
    local market=trendEconomy.market or {};
    if marketPage then
        menu("Back to Markets",function() ShowMarketsMenu(parent,game); end);
        if marketPage=="trade" then
            menu("Trade agreements",function() ShowTradeAgreementsMenu(parent,game); end);
            menu("Investment projects",function() ShowInvestments(parent,game); end);
            menu("AI Manager",function() ShowAIManagerMenu(parent,game); end);
        elseif marketPage=="stocks" then
            menu("Buy shares",function() ShowStockMarket(parent,game); end);
            menu("Global ETF",function() ShowMarketETF(parent,game); end);
        else
            menu("Stock leaders and prices",function() ShowMarketOverview(parent,game); end);
            menu("News and economy",function() ShowMarketNews(parent,game); end);
            local row=UI.CreateHorizontalLayoutGroup(area);
            for _,entry in ipairs({{"Military","military"},{"Commerce reserves","commerce"}}) do
                local key=entry[2];
                UI.CreateButton(row).SetText((marketPage==key and "✓ " or "")..entry[1]).SetOnClick(function() ShowMarketsMenu(parent,game,key); end);
            end
            local ranks=market.rankings or {};
            local military=marketPage~="commerce";
            local ids=military and (ranks.strongestMilitaries or {}) or (ranks.commerceReserves or {});
            local bands=military and (ranks.militaryBands or {}) or (ranks.commerceBands or {});
            UI.CreateLabel(area).SetText(military and "Top 10 militaries • estimated armies" or "Top 10 reserves • estimated Commerce").SetColor("#67D5FF");
            if #ids==0 then UI.CreateLabel(area).SetText("Rankings appear after the first economy update."); end
            for i,id in ipairs(ids) do
                local band=bands[i];
                local estimate=band and (band[1].."–"..band[2]) or "Estimate pending";
                UI.CreateLabel(area).SetText(i..". "..GetPlayerName(game,id).."  •  "..estimate).SetColor("#E4EAF0");
            end
        end
        return;
    end
    menu("Buy shares & funds",function() ShowMarketsMenu(parent,game,"stocks"); end);
    menu("My portfolio",function() ShowStockPortfolio(parent,game); end);
    menu("Rankings & news",function() ShowMarketsMenu(parent,game,"military"); end);
    menu("Trade & investing tools",function() ShowMarketsMenu(parent,game,"trade"); end);
    menu("How It Works",function() ShowHowItWorks(parent); end);
    
    local ourNationForMarket = GetOurNationState(game) or {};
    local marketTurn = trendEconomy.currentEconomyTurn or data.tradeTurn or 1;
    if ourNationForMarket.setupComplete==true and (ourNationForMarket.flagshipCompanyID==nil or ourNationForMarket.flagshipCompanyCreated~=true) then
        local readyTurn=tonumber(ourNationForMarket.flagshipRebuildAvailableTurn) or 0;
        if marketTurn>=readyTurn then
            UI.CreateLabel(area).SetText("YOUR NATION DOES NOT CURRENTLY CONTROL A FLAGSHIP COMPANY").SetColor("#FFB366");
            UI.CreateButton(area).SetText("ESTABLISH NEW FLAGSHIP").SetOnClick(function()
                game.CreateDialog(function(root,setMaxSize,setScrollable,dialogGame,closeDialog)
                    setMaxSize(520,430); setScrollable(true);
                    UI.CreateLabel(root).SetText("ESTABLISH REPLACEMENT FLAGSHIP").SetColor("#D4AF37");
                    UI.CreateLabel(root).SetText("Choose a new company name and strategy. Your ideology, taxes and national economic policy stay unchanged.").SetColor("#BBBBBB");
                    local nameInput=UI.CreateTextInputField(root).SetPreferredWidth(260);
                    nameInput.SetPlaceholderText("New flagship name...");
                    local selectedStrategy="Balanced";
                    local stratLabel=UI.CreateLabel(root).SetText("Strategy: Balanced");
                    local sr=UI.CreateHorizontalLayoutGroup(root);
                    for _,st in ipairs({"Growth","Balanced","Dividend"}) do local strategy=st; UI.CreateButton(sr).SetText(st).SetOnClick(function() selectedStrategy=strategy; stratLabel.SetText("Strategy: "..strategy); end); end
                    UI.CreateButton(root).SetText("CREATE FLAGSHIP").SetOnClick(function()
                        local nm=tostring(nameInput.GetText() or "");
                        SafeSendGameCustomMessage(dialogGame,"Creating replacement flagship...",{type="rebuildFlagship",companyName=nm,companyStrategy=selectedStrategy},function(result)
                            if result and result.message then UI.Alert(result.message); end
                            closeDialog();
                        end);
                    end);
                end);
            end);
        else
            UI.CreateLabel(area).SetText("Replacement flagship available on Turn "..tostring(readyTurn)..".").SetColor("#FFB366");
        end
        UI.CreateLabel(area).SetText("----------------------------------------");
    end


end



-- =========================================================
-- SHARED TAX / IDEOLOGY PREVIEW
-- =========================================================

function GetClientIdeologyRecruiterModifierPercent(ideologyOrNation)
    local ideology=type(ideologyOrNation)=="table" and ideologyOrNation.ideology or ideologyOrNation;
    ideology=ideology or "Social Democratic";
    if ideology=="Free Market" then return -15;
    elseif ideology=="Capitalist" then return -10;
    elseif ideology=="Social Democratic" then return 0;
    elseif ideology=="State Capitalist" then return 5;
    elseif ideology=="Socialist" then return 10;
    elseif ideology=="Communist" then return 15;
    elseif ideology=="Fascist" then return 10;
    elseif ideology=="Nationalist" then return 5;
    end
    return 0;
end

function GetPolicyPreviewData(game, taxPolicy, ideology, economicStrategy, companyStrategy)
    local taxCommerce,taxMarket,taxInvestment,taxConfidence=0,0,0,0;
    if taxPolicy=="Low" then taxCommerce=-10; taxMarket=10; taxInvestment=10; taxConfidence=5;
    elseif taxPolicy=="High" then taxCommerce=10; taxMarket=-10; taxInvestment=-10; taxConfidence=-5; end
    local ideologyEffects={
        ["Free Market"]={-3,8,6,2}, ["Capitalist"]={-2,6,5,3}, ["Social Democratic"]={2,2,3,2},
        ["State Capitalist"]={4,1,5,4}, ["Socialist"]={5,-5,1,1}, ["Communist"]={7,-9,-2,0},
        ["Fascist"]={3,-2,1,3}, ["Nationalist"]={2,-1,0,2}
    };
    local ie=ideologyEffects[ideology] or {0,0,0,0};
    local strategyEffects={Growth={5,4,5,2},Balanced={0,0,0,0},Conservative={-3,-2,-3,4}};
    local se=strategyEffects[economicStrategy] or {0,0,0,0};
    local commerce=taxCommerce+ie[1]+se[1]; local market=taxMarket+ie[2]+se[2]; local investment=taxInvestment+ie[3]+se[3]; local confidence=taxConfidence+ie[4]+se[4];
    local currentCommerce=0; if game and game.Us then currentCommerce=GetPlayerIncome(game,GetLocalPlayerID(game)) or 0; end
    local projected=math.max(0,math.floor(currentCommerce*(1+commerce/100)+0.5));

    local issueMultiple=companyStrategy=="Growth" and 1.25 or companyStrategy=="Dividend" and 0.65 or 1;
    local currentPrice=math.floor(math.max(10,math.min(150,15+math.sqrt(math.max(0,currentCommerce))*2))*issueMultiple+0.5);
    local nation=GetOurNationState(game) or {};
    local economy=((Mod.PublicGameData or {}).globalEconomy or {}); local companies=((economy.market or {}).companies or {});
    for _,company in pairs(companies) do
        if company and (company.id==nation.flagshipCompanyID or company.ownerPlayerID==GetLocalPlayerID(game)) and company.active==true and company.delisted~=true then
            currentPrice=tonumber(company.currentPrice or company.startingPrice) or currentPrice; break;
        end
    end
    -- A fixed +5% base move makes the selected Market modifier readable. The
    -- actual turn still uses live income, demand, confidence and volatility.
    local baseMarketMove=5; local modifiedMarketMove=baseMarketMove*(1+market/100);
    local baseMarketPrice=currentPrice*(1+baseMarketMove/100); local modifiedMarketPrice=currentPrice*(1+modifiedMarketMove/100);
    local baseInvestmentReturn=25; local modifiedInvestmentReturn=baseInvestmentReturn*(1+investment/100);
    local recruiterBase=math.max(1,math.floor(tonumber(GetClientSetting("ArmyRecruiterArmiesPerTurn",4)) or 4)); local recruiterLevel=3;
    local recruiterModifier=GetClientIdeologyRecruiterModifierPercent(ideology);
    local recruiterBaseOutput=recruiterBase*recruiterLevel;
    local recruiterOutput=math.max(0,math.floor(recruiterBaseOutput*(1+recruiterModifier/100)+0.5));
    return {
        commerce=commerce,currentCommerce=currentCommerce,projectedCommerce=projected,
        market=market,currentPrice=currentPrice,baseMarketMove=baseMarketMove,modifiedMarketMove=modifiedMarketMove,
        baseMarketPrice=baseMarketPrice,modifiedMarketPrice=modifiedMarketPrice,
        investment=investment,baseInvestmentReturn=baseInvestmentReturn,modifiedInvestmentReturn=modifiedInvestmentReturn,
        confidence=confidence,recruiterModifier=recruiterModifier,recruiterBase=recruiterBase,recruiterLevel=recruiterLevel,recruiterBaseOutput=recruiterBaseOutput,recruiterOutput=recruiterOutput,
        strategyEffects=se,companyStrategy=companyStrategy,economicStrategy=economicStrategy
    };
end

function GetPolicyPreviewText(game, taxPolicy, ideology, economicStrategy, companyStrategy)
    local p=GetPolicyPreviewData(game,taxPolicy,ideology,economicStrategy,companyStrategy);
    local function sg(v,suf) return (v>0 and "+" or "")..tostring(v)..(suf or ""); end
    local companyText="Select a company strategy";
    if companyStrategy=="Growth" then companyText="Growth Company: price fundamentals x1.35 | dividend pool 2% of owner income | random volatility scale 30%";
    elseif companyStrategy=="Balanced" then companyText="Balanced Company: price fundamentals x1.00 | dividend pool 4% of owner income | random volatility scale 25%";
    elseif companyStrategy=="Dividend" then companyText="Dividend Company: price fundamentals x0.45 | dividend pool 5%–7% of owner income | random volatility scale 15%"; end
    return "LIVE NUMERICAL PREVIEW\n"..
        "COMMERCE: "..tostring(p.currentCommerce).." -> "..tostring(p.projectedCommerce).." /turn ("..sg(p.commerce,"%")..")\n"..
        "MARKET LIVE PRICE: "..string.format("%.2f",p.currentPrice).." | example +5.00% move: "..string.format("%.2f",p.baseMarketPrice).." -> "..string.format("%.2f",p.modifiedMarketPrice).." ("..sg(p.market,"%").." modifier)\n"..
        "INVESTMENT: 100 at 25% base return pays "..string.format("%.2f",100+p.baseInvestmentReturn).." -> "..string.format("%.2f",100+p.modifiedInvestmentReturn).." total ("..sg(p.investment,"%")..")\n"..
        "RECRUITER LEVEL "..tostring(p.recruiterLevel).." EXAMPLE: "..tostring(p.recruiterBaseOutput).." -> "..tostring(p.recruiterOutput).." armies/turn (Ideology "..sg(p.recruiterModifier,"%")..")\n"..
        "CONFIDENCE MODIFIER: "..sg(p.confidence,"").."\n"..
        "Economic Strategy: "..tostring(economicStrategy or "None").." => Commerce "..sg(p.strategyEffects[1],"%")..", Market "..sg(p.strategyEffects[2],"%")..", Investment "..sg(p.strategyEffects[3],"%")..", Confidence "..sg(p.strategyEffects[4],"").."\n"..
        companyText;
end

function ShowTaxationMenu(
    parent,
    game
)

    local area =
        CreateContentArea(
            parent
        );

    local nation =
        GetOurNationState(
            game
        );


    UI.CreateLabel(area)
        .SetText(
            "TAXATION & IDEOLOGY"
        );


    if nation == nil
        or nation.setupComplete ~= true then

        UI.CreateLabel(area)
            .SetText(
                "Complete National Setup to access taxation and ideology details."
            );

        return;
    end


    UI.CreateLabel(area)
        .SetText(
            "Current Tax Policy: " ..
            tostring(
                nation.taxPolicy
                or "Standard"
            )
        );


    UI.CreateLabel(area)
        .SetText(
            "Current Ideology: " ..
            tostring(
                nation.ideology
                or "Unknown"
            )
        );


    UI.CreateLabel(area)
        .SetText(
            "--------------------------------"
        );


    UI.CreateLabel(area)
        .SetText(
            GetPolicyPreviewText(
                game,
                nation.taxPolicy
                    or "Standard",
                nation.ideology
                    or "Social Democratic",
                nation.economicStrategy or "Balanced",
                nation.companyStrategy or "Balanced"
            )
        );


    UI.CreateLabel(area)
        .SetText(
            "--------------------------------"
        );


    UI.CreateLabel(area)
        .SetText(
            "Low Tax\n" ..
            "-10% Commerce | +10% Market | +10% Investment | +5 Confidence\n\n" ..

            "Standard Tax\n" ..
            "0% Commerce | 0% Market | 0% Investment | 0 Confidence\n\n" ..

            "High Tax\n" ..
            "+10% Commerce | -10% Market | -10% Investment | -5 Confidence"
        );

end


function ShowUnitedNationsMenu(parent, game)

    local area =
        CreateContentArea(
            parent
        );

    local data =
        Mod.PublicGameData
        or {};

    local economy =
        data.globalEconomy
        or {};

    local un =
        economy.unitedNations
        or data.unitedNations
        or {};

    UI.CreateLabel(area)
        .SetText(
            "UNITED NATIONS / SECURITY COUNCIL"
        );

    if GetClientSetting(
        "UnitedNationsEnabled",
        true
    ) ~= true
        or un.enabled == false
    then

        UI.CreateLabel(area)
            .SetText(
                "The host has disabled the United Nations."
            );

        return;
    end

    local currentTurn =
        data.tradeTurn
        or 0;

    local proposalCooldownTurns =
        GetClientSetting(
            "UNProposalCooldownTurns",
            2
        );

    local lastProposalTurn =
        (un.lastProposalTurnByPlayer or {})[
            GetLocalPlayerID(game)
        ];

    local proposalCooldownRemaining = 0;
    if lastProposalTurn ~= nil then
        proposalCooldownRemaining =
            math.max(
                0,
                proposalCooldownTurns
                - (currentTurn - lastProposalTurn)
            );
    end

    local startTurn =
        GetClientSetting(
            "UnitedNationsStartTurn",
            2
        );

    if currentTurn < startTurn then

        UI.CreateLabel(area)
            .SetText(
                "The United Nations becomes active on Turn "
                .. tostring(startTurn)
                .. ". Current turn: "
                .. tostring(currentTurn)
            );

        return;
    end

    local function ContainsPlayer(
        list,
        playerID
    )

        for _, value
            in ipairs(
                list
                or {}
            )
        do

            if value == playerID then
                return true;
            end
        end

        return false;
    end

    local permanent =
        un.permanentMembers
        or {};

    local rotating =
        un.rotatingMembers
        or {};

    local usID =
        game ~= nil
        and game.Us ~= nil
        and GetLocalPlayerID(game)
        or nil;

    local usPermanent =
        usID ~= nil
        and ContainsPlayer(
            permanent,
            usID
        );

    local usCouncil =
        usPermanent
        or (
            usID ~= nil
            and ContainsPlayer(
                rotating,
                usID
            )
        );

    UI.CreateLabel(area)
        .SetText(
            "SECURITY COUNCIL"
        );

    local function AddMemberGrid(
        title,
        members
    )

        UI.CreateLabel(area)
            .SetText(
                title
            );

        local row =
            nil;

        for index, playerID
            in ipairs(
                members
                or {}
            )
        do

            if (
                index - 1
            )
                % 3
                == 0
            then

                row =
                    UI.CreateHorizontalLayoutGroup(
                        area
                    );

            end

            UI.CreateLabel(row)
                .SetText(
                    GetPlayerName(
                        game,
                        playerID
                    )
                )
                .SetColor(
                    GetPlayerUIColor(
                        game,
                        playerID,
                        "#FFFFFF"
                    )
                );

        end

        if #(
            members
            or {}
        ) == 0 then

            UI.CreateLabel(area)
                .SetText(
                    "No seats assigned yet."
                );

        end
    end

    AddMemberGrid(
        "Permanent Members (veto)",
        permanent
    );

    AddMemberGrid(
        "Rotating Members",
        rotating
    );

    if un.chairPlayerID ~= nil then

        UI.CreateLabel(area)
            .SetText(
                "Chair: "
                .. GetPlayerName(
                    game,
                    un.chairPlayerID
                )
                .. " | Vice Chair: "
                .. (
                    un.viceChairPlayerID ~= nil
                    and GetPlayerName(
                        game,
                        un.viceChairPlayerID
                    )
                    or "None"
                )
            );

    end

    UI.CreateLabel(area)
        .SetText(
            "----------------------------------------"
        );

    UI.CreateLabel(area)
        .SetText(
            "ACTIVE RESOLUTIONS"
        );

    local active =
        un.activeResolutions
        or {};

    if #active == 0 then

        UI.CreateLabel(area)
            .SetText(
                "No active Security Council resolutions."
            );

    end

    for _, resolution
        in ipairs(
            active
        )
    do

        local targetName =
            resolution.targetPlayerID ~= nil
            and GetPlayerName(
                game,
                resolution.targetPlayerID
            )
            or "None";

        local proposerName =
            resolution.proposerPlayerID ~= nil
            and GetPlayerName(
                game,
                resolution.proposerPlayerID
            )
            or "Unknown";

        local yesVotes =
            0;

        local noVotes =
            0;

        local abstainVotes =
            0;

        for _, vote
            in pairs(
                resolution.votes
                or {}
            )
        do

            if vote == "YES" then
                yesVotes = yesVotes + 1;
            elseif vote == "NO" then
                noVotes = noVotes + 1;
            else
                abstainVotes = abstainVotes + 1;
            end
        end

        UI.CreateLabel(area)
            .SetText(
                "#"
                .. tostring(
                    resolution.id
                )
                .. " "
                .. string.upper(
                    tostring(
                        resolution.resolutionType
                        or "resolution"
                    )
                )
                .. " | Target: "
                .. targetName
                .. "\nProposed by: "
                .. proposerName
                .. " | Voting closes Turn "
                .. tostring(
                    resolution.voteEndsTurn
                    or "?"
                )
                .. ((resolution.effectDurationTurns ~= nil) and (" | Effect: " .. tostring(resolution.effectDurationTurns) .. " turn(s)") or "")
                .. "\nYES "
                .. tostring(yesVotes)
                .. " | NO "
                .. tostring(noVotes)
                .. " | ABSTAIN "
                .. tostring(abstainVotes)
            );

        if usCouncil then

            local row =
                UI.CreateHorizontalLayoutGroup(
                    area
                );

            local resolutionID =
                resolution.id;

            local function Vote(
                vote
            )

                SafeSendGameCustomMessage(game, 
                    "Submitting UN vote...",
                    {
                        type =
                            "voteUNResolution",

                        resolutionID =
                            resolutionID,

                        vote =
                            vote
                    },
                    function(result)

                        if result ~= nil
                            and result.message ~= nil
                        then

                            UI.Alert(
                                result.message
                            );

                        end

                        ShowUnitedNationsMenu(
                            parent,
                            game
                        );

                    end
                );

            end

            UI.CreateButton(row)
                .SetText(
                    "YES"
                )
                .SetOnClick(
                    function()
                        Vote("YES");
                    end
                );

            UI.CreateButton(row)
                .SetText(
                    usPermanent
                    and "NO / VETO"
                    or "NO"
                )
                .SetOnClick(
                    function()
                        Vote("NO");
                    end
                );

            UI.CreateButton(row)
                .SetText(
                    "ABSTAIN"
                )
                .SetOnClick(
                    function()
                        Vote("ABSTAIN");
                    end
                );

        end
    end

    UI.CreateLabel(area)
        .SetText(
            "----------------------------------------"
        );

    UI.CreateLabel(area)
        .SetText(
            "PROPOSE RESOLUTION"
        );

    local selectedType =
        "sanctions";

    local selectedTargetID =
        nil;

    local proposalLabel =
        UI.CreateLabel(area);

    local effectLabel =
        UI.CreateLabel(area);

    local sanctionMinTurns = math.max(1, math.floor(tonumber(GetClientSetting("UNSanctionMinTurns", 2)) or 2));
    local sanctionMaxTurns = math.max(sanctionMinTurns, math.floor(tonumber(GetClientSetting("UNSanctionMaxTurns", 6)) or 6));
    local ceasefireMinTurns = math.max(1, math.floor(tonumber(GetClientSetting("UNCeasefireMinTurns", 2)) or 2));
    local ceasefireMaxTurns = math.max(ceasefireMinTurns, math.floor(tonumber(GetClientSetting("UNCeasefireMaxTurns", 6)) or 6));
    local selectedEffectDuration = sanctionMinTurns;
    local aidMin=math.max(1,math.floor(tonumber(GetClientSetting("UNAidMinimumCommerce",50)) or 50));
    local aidMax=math.max(aidMin,math.floor(tonumber(GetClientSetting("UNAidMaximumCommerce",1000)) or 1000));
    local aidStep=math.max(1,math.floor(tonumber(GetClientSetting("UNAidStepCommerce",50)) or 50));
    local selectedAidAmount=aidMin;

    local function UNResolutionEffectText(resolutionType)
        if resolutionType == "sanctions" then
            local unrest=GetClientSetting("ResourceUnrestEnabled",true)==true and " and gains 5 unrest points" or "";
            return "RESULT IF PASSED: Target loses 10% of Commerce income" .. unrest .. " each turn for " .. tostring(selectedEffectDuration) .. " turn(s).";
        elseif resolutionType == "embargo" then
            return "RESULT IF PASSED: Trade Agreement income and Resource Trade deliveries involving the target are paused for 3 turns.";
        elseif resolutionType == "aid" then
            return "RESULT IF PASSED: Target immediately receives "..tostring(selectedAidAmount).." Commerce.";
        elseif resolutionType == "condemnation" then
            return "RESULT IF PASSED: Target is formally condemned for 3 turns and gains +5 Unrest when the unrest system is active.";
        elseif resolutionType == "ceasefire" then
            return "RESULT IF PASSED: Forces peace and prevents a new war declaration for " .. tostring(selectedEffectDuration) .. " turn(s).";
        end
        return "";
    end

    local function RefreshProposalLabel()

        local durationText = "";
        if selectedType == "sanctions" or selectedType == "ceasefire" then
            durationText = " | Duration: " .. tostring(selectedEffectDuration) .. " turn(s)";
        elseif selectedType == "aid" then
            durationText = " | Aid: "..tostring(selectedAidAmount).." Commerce";
        end
        proposalLabel.SetText(
            "Type: "
            .. string.upper(
                selectedType
            )
            .. " | Target: "
            .. (
                selectedTargetID ~= nil
                and GetPlayerName(
                    game,
                    selectedTargetID
                )
                or "None"
            )
            .. durationText
        );

        effectLabel.SetText(
            UNResolutionEffectText(
                selectedType
            )
        );

    end

    RefreshProposalLabel();

    UI.CreateLabel(area)
        .SetText(
            "Proposal Cooldown: "
            .. (
                proposalCooldownRemaining > 0
                and (tostring(proposalCooldownRemaining) .. " turn(s) remaining")
                or "READY"
            )
            .. " | Host setting: "
            .. tostring(proposalCooldownTurns)
            .. " turn(s) between proposals per player."
        );

    UI.CreateLabel(area)
        .SetText(
            "A permanent member’s manual NO or an AI permanent member’s NO can veto. If you miss the deadline, the game votes for you without using your veto. Vote ABSTAIN if you prefer to sit out."
        );

    local typeRow1 =
        UI.CreateHorizontalLayoutGroup(
            area
        );

    local typeRow2 =
        UI.CreateHorizontalLayoutGroup(
            area
        );

    local RefreshTargetSearch = nil;

    local function AddTypeButton(
        row,
        label,
        value
    )

        UI.CreateButton(row)
            .SetText(
                label
            )
            .SetOnClick(
                function()

                    selectedType =
                        value;
                    if selectedType == "ceasefire" then
                        selectedEffectDuration = ceasefireMinTurns;
                    elseif selectedType == "sanctions" then
                        selectedEffectDuration = sanctionMinTurns;
                    end

                    selectedTargetID = nil;
                    RefreshProposalLabel();
                    if RefreshTargetSearch ~= nil then RefreshTargetSearch(); end

                end
            );

    end

    AddTypeButton(typeRow1, "SANCTIONS", "sanctions");
    AddTypeButton(typeRow1, "EMBARGO", "embargo");
    AddTypeButton(typeRow1, "AID", "aid");
    AddTypeButton(typeRow2, "CONDEMN", "condemnation");
    AddTypeButton(typeRow2, "CEASEFIRE", "ceasefire");

    UI.CreateLabel(area).SetText("SANCTION / CEASEFIRE DURATION").SetColor("#FFD166");
    local durationRow = UI.CreateHorizontalLayoutGroup(area);
    UI.CreateButton(durationRow).SetText("-1 TURN").SetOnClick(function()
        local minTurns = selectedType == "ceasefire" and ceasefireMinTurns or sanctionMinTurns;
        selectedEffectDuration = math.max(minTurns, selectedEffectDuration - 1);
        RefreshProposalLabel();
    end);
    UI.CreateButton(durationRow).SetText("+1 TURN").SetOnClick(function()
        local maxTurns = selectedType == "ceasefire" and ceasefireMaxTurns or sanctionMaxTurns;
        selectedEffectDuration = math.min(maxTurns, selectedEffectDuration + 1);
        RefreshProposalLabel();
    end);
    UI.CreateLabel(area).SetText(
        "Host limits | Sanctions: " .. tostring(sanctionMinTurns) .. "-" .. tostring(sanctionMaxTurns)
        .. " turns | Ceasefire: " .. tostring(ceasefireMinTurns) .. "-" .. tostring(ceasefireMaxTurns) .. " turns"
    ).SetColor("#B0BEC5");
    UI.CreateLabel(area).SetText("AID AMOUNT").SetColor("#79D279");
    local aidRow=UI.CreateHorizontalLayoutGroup(area);
    UI.CreateButton(aidRow).SetText("-"..tostring(aidStep)).SetOnClick(function() selectedAidAmount=math.max(aidMin,selectedAidAmount-aidStep); RefreshProposalLabel(); end);
    UI.CreateButton(aidRow).SetText("+"..tostring(aidStep)).SetOnClick(function() selectedAidAmount=math.min(aidMax,selectedAidAmount+aidStep); RefreshProposalLabel(); end);
    UI.CreateLabel(area).SetText("Host limits | Aid: "..tostring(aidMin).."-"..tostring(aidMax).." Commerce | Step: "..tostring(aidStep)).SetColor("#B0BEC5");

    UI.CreateLabel(area)
        .SetText(
            "Search Target Nation"
        );

    local targetSearch =
        CreateWideTextInput(
            area
        );

    local searchHost =
        UI.CreateVerticalLayoutGroup(
            area
        );

    RefreshTargetSearch = function()

        if not UI.IsDestroyed(
            searchHost
        ) then

            UI.Destroy(
                searchHost
            );

        end

        searchHost =
            UI.CreateVerticalLayoutGroup(
                area
            );

        local query =
            string.lower(
                targetSearch.GetText()
                or ""
            );

        local matches =
            {};

        for playerID, player
            in pairs(
                game.Game.Players
                or {}
            )
        do

            if playerID ~= usID
                and player.Surrendered ~= true
            then

                local name =
                    GetPlayerName(
                        game,
                        playerID
                    );

                local eligibleTarget = true;
                if selectedType == "ceasefire" then
                    local sa,sb=tostring(usID),tostring(playerID);
                    local relKey = sa < sb and (sa.."|"..sb) or (sb.."|"..sa);
                    local rel = (((economy or {}).diplomacy or {}).relationships or {})[relKey];
                    eligibleTarget = rel ~= nil and rel.status == "war";
                end

                if eligibleTarget and (
                    query == ""
                    or string.find(
                        string.lower(name),
                        query,
                        1,
                        true
                    ) ~= nil
                )
                then

                    table.insert(
                        matches,
                        {
                            id = playerID,
                            name = name
                        }
                    );

                end
            end
        end

        table.sort(
            matches,
            function(a, b)
                return a.name < b.name;
            end
        );

        local row =
            nil;

        for index, item
            in ipairs(
                matches
            )
        do

            if index > 60 then
                break;
            end

            if (
                index - 1
            )
                % 3
                == 0
            then

                row =
                    UI.CreateHorizontalLayoutGroup(
                        searchHost
                    );

            end

            local capturedID =
                item.id;

            UI.CreateButton(row)
                .SetText(
                    item.name
                )
                .SetTextColor(
                    GetPlayerUIColor(
                        game,
                        item.id,
                        "#FFFFFF"
                    )
                )
                .SetOnClick(
                    function()

                        selectedTargetID =
                            capturedID;

                        RefreshProposalLabel();

                    end
                );

        end
    end

    targetSearch.SetOnValueChanged(
        function()
            RefreshTargetSearch();
        end
    );

    RefreshTargetSearch();

    UI.CreateButton(area)
        .SetText(
            "SUBMIT TO SECURITY COUNCIL"
        )
        .SetOnClick(
            function()

                if selectedTargetID == nil then

                    UI.Alert(
                        "Select a target nation first."
                    );

                    return;
                end

                SafeSendGameCustomMessage(game, 
                    "Submitting UN resolution...",
                    {
                        type =
                            "proposeUNResolution",

                        resolutionType =
                            selectedType,

                        targetPlayerID =
                            selectedTargetID,

                        durationTurns =
                            selectedEffectDuration,

                        aidAmount =
                            selectedAidAmount
                    },
                    function(result)

                        if result ~= nil
                            and result.message ~= nil
                        then

                            UI.Alert(
                                result.message
                            );

                        end

                        ShowUnitedNationsMenu(
                            parent,
                            game
                        );

                    end
                );

            end
        );

    UI.CreateLabel(area)
        .SetText(
            "----------------------------------------"
        );

    UI.CreateLabel(area)
        .SetText(
            "RECENT UN HISTORY"
        );

    local history =
        un.resolutionHistory
        or {};

    if #history == 0 then

        UI.CreateLabel(area)
            .SetText(
                "No completed resolutions yet."
            );

    else

        for index = 1,
            math.min(
                10,
                #history
            )
        do

            local item =
                history[index];

            UI.CreateLabel(area)
                .SetText(
                    "#"
                    .. tostring(
                        item.id
                        or "?"
                    )
                    .. " "
                    .. string.upper(
                        tostring(
                            item.resolutionType
                            or "resolution"
                        )
                    )
                    .. " - "
                    .. tostring(
                        item.status
                        or "UNKNOWN"
                    )
                    .. " | Target: "
                    .. (
                        item.targetPlayerID ~= nil
                        and GetPlayerName(
                            game,
                            item.targetPlayerID
                        )
                        or "None"
                    )
                );

        end
    end
end


function ShowCustomizeTabs(
    parent,
    game,
    tabsHost
)

    local area = CreateContentArea(parent);

    UI.CreateLabel(area).SetText("CUSTOMIZE TABS").SetColor("#90A4AE");
    UI.CreateLabel(area).SetText("Choose which optional top-level sections are shown. Hiding a tab does not disable its systems.");
    UI.CreateLabel(area).SetText("Overview and Diplomacy remain available because they contain core national and relationship information.");
    UI.CreateLabel(area).SetText("----------------------------------------");

    local marketsBox = UI.CreateCheckBox(area)
        .SetText("Show Markets")
        .SetIsChecked(PlayerTabVisibility.markets ~= false);

    local resourcesBox = UI.CreateCheckBox(area)
        .SetText("Show Resources")
        .SetIsChecked(PlayerTabVisibility.resources ~= false);

    local militaryBox = UI.CreateCheckBox(area)
        .SetText("Show Military")
        .SetIsChecked(PlayerTabVisibility.military ~= false);

    local unBox = UI.CreateCheckBox(area)
        .SetText("Show United Nations")
        .SetIsChecked(PlayerTabVisibility.unitedNations ~= false);

    local helpBox = UI.CreateCheckBox(area)
        .SetText("Show How It Works")
        .SetIsChecked(PlayerTabVisibility.howItWorks ~= false);

    local data = Mod.PublicGameData or {};
    local economy = data.globalEconomy or {};
    local ourNation = game ~= nil and game.Us ~= nil and (economy.nations or {})[GetLocalPlayerID(game)] or nil;

    local warEventAlertsBox = UI.CreateCheckBox(area)
        .SetText("Show War Event Pop-up Alerts")
        .SetIsChecked(ourNation == nil or ourNation.showWarEventAlerts ~= false);

    UI.CreateLabel(area).SetText("War Event alerts can be hidden without disabling the underlying decision or consequence.");

    UI.CreateButton(area).SetText("APPLY TAB CHANGES").SetOnClick(function()
        PlayerTabVisibility.markets = marketsBox.GetIsChecked();
        PlayerTabVisibility.resources = resourcesBox.GetIsChecked();
        PlayerTabVisibility.military = militaryBox.GetIsChecked();
        PlayerTabVisibility.unitedNations = unBox.GetIsChecked();
        PlayerTabVisibility.howItWorks = helpBox.GetIsChecked();

        -- Legacy standalone tabs are intentionally folded into the new navigation.
        PlayerTabVisibility.investments = false;
        PlayerTabVisibility.taxation = false;
        PlayerTabVisibility.globalEconomy = false;

        SafeSendGameCustomMessage(game,
            "Updating war event alert preference...",
            { type = "setWarEventAlerts", enabled = warEventAlertsBox.GetIsChecked() },
            function(result) end
        );

        BuildMainTabs(tabsHost, parent, game);
        UI.Alert("Menu tabs updated. Hidden sections remain active and can be restored here.");
    end);

    UI.CreateButton(area).SetText("RESET TABS TO DEFAULT").SetOnClick(function()
        PlayerTabVisibility.markets = true;
        PlayerTabVisibility.resources = true;
        PlayerTabVisibility.military = true;
        PlayerTabVisibility.unitedNations = true;
        PlayerTabVisibility.howItWorks = true;
        PlayerTabVisibility.investments = false;
        PlayerTabVisibility.taxation = false;
        PlayerTabVisibility.globalEconomy = false;

        SafeSendGameCustomMessage(game,
            "Restoring war event alerts...",
            { type = "setWarEventAlerts", enabled = true },
            function(result) end
        );

        BuildMainTabs(tabsHost, parent, game);
        UI.Alert("Default United Frontier tabs restored.");
    end);
end


-- =========================================================
-- STRATEGIC RESOURCES UI
-- =========================================================

local RESOURCE_UI_TYPES = {
    "Oil", "Gas", "Iron", "Food", "Rare Earths",
    "Coal", "Copper", "Lithium"
};

local RESOURCE_UI_COLORS = {
    Oil = "#D6A84B",
    Gas = "#64B5F6",
    Iron = "#B0BEC5",
    Food = "#9CCC65",
    ["Rare Earths"] = "#4DD0E1",
    Coal = "#8D8D8D",
    Copper = "#D28B5C",
    Lithium = "#E573C7"
};

local function ResourceUIColor(resourceName)
    return RESOURCE_UI_COLORS[resourceName] or "#FFFFFF";
end

local function ResourceTypeAvailable(resourceName)
    if resourceName == "Coal" or resourceName == "Copper" or resourceName == "Lithium" then
        return GetClientSetting("AdvancedResourcesEnabled", true);
    end
    return true;
end

local function ResourceAmountText(values)
    local parts = {};
    for _, resourceName in ipairs(RESOURCE_UI_TYPES) do
        if ResourceTypeAvailable(resourceName) then
            table.insert(parts, resourceName .. ": " .. tostring((values or {})[resourceName] or 0));
        end
    end
    return table.concat(parts, " | ");
end

local function UFIndustryUnavailableReason()
    if GetClientSetting("IndustrialSupplyEnabled",false)~=true then
        return "Off in this game. The host must enable Power Grids and Chip Manufacturing in Military settings.";
    end
    if GetClientSetting("ResourcesEnabled",true)~=true then return "Unavailable: Strategic Resources is off."; end
    if GetClientSetting("MilitaryExpansionEnabled",true)~=true then return "Unavailable: Military Systems is off."; end
    return nil;
end

local function UFIndustryShortcut(area,parent,game,back)
    local reason=UFIndustryUnavailableReason();
    if reason then
        UI.CreateLabel(area).SetText("Industry: "..reason).SetColor("#FFD166");
    elseif not IsViewerMode(game) then
        local nation=GetOurNationState(game) or {};
        UI.CreateLabel(area).SetText("Chips in stock: "..tostring(nation.industryChips or 0).." / 10").SetColor("#82CFFF");
    end
    UI.CreateButton(area).SetText("POWER GRIDS & CHIPS").SetPreferredHeight(42).SetOnClick(function()
        ShowIndustryMenu(parent,game,back);
    end);
end

local function UFPublicResourceMarket(area,parent,game,resources,nation,pid,resource,side,page)
    resource=resource or "Oil";
    side=side or "sell";
    page=page or 1;
    local function label(s,c) UI.CreateLabel(area).SetText(s).SetColor(c or "#DDDDDD"); end
    local function button(root,s,fn)
        return UI.CreateButton(root).SetText(s).SetPreferredHeight(42).SetOnClick(fn);
    end
    local function open(r,s,p) ShowResourcesMenu(parent,game,"market",r,s,p); end
    local function action(msg,payload)
        SafeSendGameCustomMessage(game,msg,payload,function(r)
            if UI.IsDestroyed(area) then return; end
            if r and r.message then UI.Alert(r.message); end
            open(resource,side,page);
        end);
    end
    label("PUBLIC RESOURCE MARKET","#FFD166");
    label("One-time trades. Each offer is filled in full.");
    local row,count=nil,0;
    for _,r in ipairs(RESOURCE_UI_TYPES) do
        if ResourceTypeAvailable(r) then
            local name=r;
            if count%3==0 then row=UI.CreateHorizontalLayoutGroup(area); end
            count=count+1;
            button(row,name,function() open(name,side); end).SetFlexibleWidth(1);
        end
    end
    label(resource.." in stock: "..tostring((nation.resourceStockpile or {})[resource] or 0),ResourceUIColor(resource));
    local tabs=UI.CreateHorizontalLayoutGroup(area);
    button(tabs,"Buy",function() open(resource,"sell"); end).SetFlexibleWidth(1);
    button(tabs,"Sell",function() open(resource,"buy"); end).SetFlexibleWidth(1);
    button(tabs,"My Offers",function() open(resource,"mine"); end).SetFlexibleWidth(1);
    if pid~=nil then
        button(area,"Create Offer",function()
            game.CreateDialog(function(root,setMaxSize,setScrollable,dialogGame,closeDialog)
                setMaxSize(420,440); setScrollable(false,true);
                local box=UI.CreateVerticalLayoutGroup(root);
                UI.CreateLabel(box).SetText("Create an offer for "..resource);
                local selectedSide=side=="buy" and "sell" or "buy";
                local kind=UI.CreateLabel(box);
                local modes=UI.CreateHorizontalLayoutGroup(box);
                button(modes,"Buy",function() selectedSide="buy";kind.SetText("Buying "..resource); end);
                button(modes,"Sell",function() selectedSide="sell";kind.SetText("Selling "..resource); end);
                kind.SetText((selectedSide=="buy" and "Buying " or "Selling ")..resource);
                UI.CreateLabel(box).SetText("Quantity: 1–10 units");
                local units=CreateWideTextInput(box,160).SetText("1");
                UI.CreateLabel(box).SetText("Commerce per unit: 1–500");
                local price=CreateWideTextInput(box,160).SetText("25");
                local total=UI.CreateLabel(box);
                local function checked()
                    local q,p=tonumber(units.GetText()),tonumber(price.GetText());
                    if q and q>=1 and q<=10 and q==math.floor(q) and p and p>=1 and p<=500 and p==math.floor(p) then return q,p; end
                end
                local function refresh()
                    local q,p=checked();
                    total.SetText(q and ("Total: "..tostring(q*p).." Commerce") or "Enter whole numbers within the limits.");
                end
                units.SetOnValueChanged(function() refresh(); end);
                price.SetOnValueChanged(function() refresh(); end);
                refresh();
                button(box,"Post Offer",function()
                    local q,p=checked(); if not q then refresh(); return; end
                    local payload={type="postPublicResourceOrder",side=selectedSide,resource=resource,qty=q,price=p};
                    closeDialog();action("Posting resource offer...",payload);
                end);
                button(box,"Back",function() closeDialog(); end);
            end);
        end);
    end
    local list={};
    for _,o in ipairs(resources.publicOrders or {}) do
        if (side=="mine" and o.owner==pid) or (side~="mine" and o.resource==resource and o.side==side) then list[#list+1]=o; end
    end
    table.sort(list,function(a,b)
        if side=="sell" and a.price~=b.price then return a.price<b.price; end
        if side=="buy" and a.price~=b.price then return a.price>b.price; end
        return a.id<b.id;
    end);
    local pages=math.max(1,math.ceil(#list/6));
    page=math.max(1,math.min(page,pages));
    label(side=="mine" and "YOUR OPEN OFFERS" or (side=="sell" and ("SELLERS OF "..resource) or ("BUYERS OF "..resource)),"#82CFFF");
    if #list==0 then label("No open offers here."); end
    for i=(page-1)*6+1,math.min(page*6,#list) do
        local o=list[i];
        local total=o.qty*o.price;
        label(GetPlayerName(game,o.owner)..(o.side=="sell" and " sells " or " buys ")..o.qty.." "..o.resource);
        label(o.price.." Commerce/unit | "..total.." total","#FFD166");
        if o.owner==pid then
            button(area,"Cancel Offer",function() action("Canceling offer...",{type="cancelPublicResourceOrder",id=o.id}); end);
        elseif pid~=nil then
            button(area,o.side=="sell" and "Review Purchase" or "Review Sale",function()
                game.CreateDialog(function(root,setMaxSize,setScrollable,dialogGame,closeDialog)
                    setMaxSize(380,250);
                    local box=UI.CreateVerticalLayoutGroup(root);
                    UI.CreateLabel(box).SetText((o.side=="sell" and "Buy " or "Sell ")..o.qty.." "..o.resource.." for "..total.." Commerce?");
                    button(box,"Confirm Trade",function() closeDialog(); action("Completing trade...",{type="fillPublicResourceOrder",id=o.id}); end);
                    button(box,"Back",function() closeDialog(); end);
                end);
            end);
        end
    end
    if pages>1 then
        label("Page "..page.." / "..pages);
        local nav=UI.CreateHorizontalLayoutGroup(area);
        if page>1 then button(nav,"Previous",function() open(resource,side,page-1); end); end
        if page<pages then button(nav,"Next",function() open(resource,side,page+1); end); end
    end
end

function ShowResourcesMenu(parent, game, view, marketResource, marketSide, marketPage)
    local area = CreateContentArea(parent);
    local data = Mod.PublicGameData or {};
    local economy = data.globalEconomy or {};
    local resources = economy.resources or {};
    local ourID = GetLocalPlayerID(game);
    local nation = ourID ~= nil and (economy.nations or {})[ourID] or {};

    UI.CreateLabel(area).SetText("STRATEGIC RESOURCES").SetColor("#67D5FF");
    UI.CreateLabel(area).SetText("Mod purchases deduct Commerce immediately. Keep enough available for War.app city orders.").SetColor("#FFB366");
    UFIndustryShortcut(area,parent,game,ShowResourcesMenu);
    view=view or "stock";
    if GetClientSetting("ResourcesEnabled",true)~=true or resources.enabled==false then
        UI.CreateLabel(area).SetText("The host has disabled Strategic Resources."); return;
    end
    local row=UI.CreateHorizontalLayoutGroup(area);
    local function tab(container,title,key)
        UI.CreateButton(container).SetText(title).SetPreferredHeight(42).SetOnClick(function() ShowResourcesMenu(parent,game,key); end);
    end
    local trading=GetClientSetting("ResourceTradingEnabled",true)==true and not (game.Settings and game.Settings.CommerceGame==false);
    if view~="stock" then tab(row,"Stockpile","stock"); end
    if view~="sites" then tab(row,"Map Sites","sites"); end
    if trading and view~="market" then tab(row,"Public Market","market"); end
    local more=UI.CreateHorizontalLayoutGroup(area);
    if ourID and view~="build" then tab(more,"Develop","build"); end
    if trading and ourID and view~="contracts" then tab(more,"Private Deals","contracts"); end
    UI.CreateButton(more).SetText("Help").SetOnClick(function() ShowHowItWorks(parent,false,function() ShowResourcesMenu(parent,game,view,marketResource,marketSide,marketPage); end); end);
    if view=="market" and trading then
        UFPublicResourceMarket(area,parent,game,resources,nation,ourID,marketResource,marketSide,marketPage);
        return;
    end
    if view=="sites" then
    UI.CreateLabel(area).SetText("RESOURCE DIRECTORY").SetColor("#FFD166");
    UI.CreateLabel(area).SetText("Resource locations and owners are public. Filter the list, then tap SHOW to find a location.").SetColor("#BBBBBB");
    local ownership=resources.owners or {};
    local relations=economy.diplomacy or {}; local ownFaction=(relations.playerFaction or {})[ourID];
    local function allied(pid)
        if pid==nil or pid==ourID then return false; end
        if ownFaction~=nil and (relations.playerFaction or {})[pid]==ownFaction then return true; end
        local a=tostring(ourID);local b=tostring(pid);local key=a<b and (a.."|"..b) or (b.."|"..a);
        return ((relations.alliances or {})[key] or {}).active==true;
    end
    local function neighbor(tid)
        for nid,_ in pairs((((game.Map or {}).Territories or {})[tid] or {}).ConnectedTo or {}) do
            local nt=((game.LatestStanding or {}).Territories or {})[nid];if nt and nt.OwnerPlayerID==ourID then return true; end
        end
        return false;
    end
    local groups={{"My Resources","MY RESOURCES"},{"Neighboring","NEIGHBORS"},{"Allies","ALLY / FACTION"},{"All","ALL NATIONS"}};
    if ResourceCatalogFilter~="My Resources" and ResourceCatalogFilter~="Neighboring" and ResourceCatalogFilter~="Allies" and ResourceCatalogFilter~="All" then ResourceCatalogFilter="My Resources"; end
    local row;
    for i,item in ipairs(groups) do
        if (i-1)%2==0 then row=UI.CreateHorizontalLayoutGroup(area); end
        local value,label=item[1],item[2];
        UI.CreateButton(row).SetText((ResourceCatalogFilter==value and "▶ " or "")..label).SetFlexibleWidth(1).SetPreferredHeight(40).SetOnClick(function() ResourceCatalogFilter=value;ResourceCatalogPage=1;ShowResourcesMenu(parent,game,"sites");end);
    end
    UI.CreateLabel(area).SetText("FILTER RESOURCE TYPE").SetColor("#82CFFF");
    local types={"All"};for _,name in ipairs(RESOURCE_UI_TYPES) do if ResourceTypeAvailable(name) then table.insert(types,name); end end
    for i,name in ipairs(types) do
        if (i-1)%3==0 then row=UI.CreateHorizontalLayoutGroup(area);end
        local value=name;UI.CreateButton(row).SetText((ResourceCatalogType==name and "▶ " or "")..name).SetFlexibleWidth(1).SetPreferredHeight(38).SetOnClick(function()ResourceCatalogType=value;ResourceCatalogPage=1;ShowResourcesMenu(parent,game,"sites");end);
    end
    local matches={};
    for tid,nodes in pairs(resources.territories or {}) do
        tid=tonumber(tid) or tid;local terr=((game.LatestStanding or {}).Territories or {})[tid];
        local owner=ownership[tid] or ownership[tostring(tid)] or (terr and terr.OwnerPlayerID);
        local show=ResourceCatalogFilter=="All" or (ResourceCatalogFilter=="My Resources" and owner==ourID) or (ResourceCatalogFilter=="Neighboring" and owner~=ourID and neighbor(tid)) or (ResourceCatalogFilter=="Allies" and allied(owner));
        local parts={};
        for _,name in ipairs(RESOURCE_UI_TYPES) do if ResourceTypeAvailable(name) and (ResourceCatalogType=="All" or ResourceCatalogType==name) then local level=tonumber(nodes[name]) or 0;if level>0 then table.insert(parts,name.." Lv."..tostring(level).." ("..tostring(level).."/turn)");end end end
        if show and #parts>0 then table.insert(matches,{tid=tid,owner=owner,nodes=nodes,parts=parts});end
    end
    table.sort(matches,function(a,b)return tonumber(a.tid)<tonumber(b.tid);end);
    local pageSize=20;local pages=math.max(1,math.ceil(#matches/pageSize));ResourceCatalogPage=math.max(1,math.min(pages,ResourceCatalogPage));
    UI.CreateLabel(area).SetText(tostring(#matches).." locations | Page "..tostring(ResourceCatalogPage).." / "..tostring(pages)).SetColor("#8FD694");
    for i=(ResourceCatalogPage-1)*pageSize+1,math.min(#matches,ResourceCatalogPage*pageSize) do
        local item=matches[i];local tid=item.tid;local details=((game.Map or {}).Territories or {})[tid];
        UI.CreateLabel(area).SetText(details and details.Name or ("Territory "..tostring(tid))).SetColor("#82CFFF");
        local ownerName=(economy.nations or {})[item.owner] and GetPlayerName(game,item.owner) or "Neutral / Unclaimed";
        UI.CreateLabel(area).SetText("Owner: "..ownerName.." | "..table.concat(item.parts,", ")).SetColor(item.owner==ourID and "#8FD694" or "#BBBBBB");
        local actions=UI.CreateHorizontalLayoutGroup(area);
        UI.CreateButton(actions).SetText("SHOW ON MAP").SetFlexibleWidth(1).SetPreferredHeight(40).SetOnClick(function()if UFMenuClose then UFMenuClose();end;game.HighlightTerritories({tid});end);
        if ourID and item.owner==ourID then
            local upgrades={};local max=math.max(1,math.min(5,tonumber(GetClientSetting("ResourceFacilityMaxLevel",5)) or 5));
            for _,name in ipairs(RESOURCE_UI_TYPES)do local lvl=tonumber(item.nodes[name]) or 0;if ResourceTypeAvailable(name) and lvl>0 and lvl<max then table.insert(upgrades,{name=name,level=lvl});end end
            if #upgrades>0 then UI.CreateButton(actions).SetText("UPGRADE").SetFlexibleWidth(1).SetPreferredHeight(40).SetOnClick(function()
                game.CreateDialog(function(upRoot,setMaxSize,setScrollable,dialogGame,closeDialog)
                    setMaxSize(500,480);setScrollable(false,true);local box=UI.CreateVerticalLayoutGroup(upRoot);
                    UI.CreateLabel(box).SetText("CHOOSE RESOURCE UPGRADE").SetColor("#82CFFF");
                    for _,u in ipairs(upgrades)do local name,level=u.name,u.level;local cost=GetClientSetting("ResourceFacilityBaseCost",100)*(level+1);
                        UI.CreateButton(box).SetText(name.." L"..tostring(level).." → L"..tostring(level+1).." | +1/turn | "..tostring(cost).." Commerce").SetPreferredHeight(40).SetOnClick(function()
                            SafeSendGameCustomMessage(dialogGame,"Upgrading resource...",{type="buildResourceFacility",territoryID=tid,resource=name},function(r)if r and r.message then UI.Alert(r.message);end;closeDialog();end);
                        end);
                    end
                end);
            end);end
        end
    end
    if #matches==0 then UI.CreateLabel(area).SetText("No locations match. Try ALL NATIONS or another resource type.").SetColor("#BBBBBB");end
    if pages>1 then
        local nav=UI.CreateHorizontalLayoutGroup(area);
        UI.CreateButton(nav).SetText("PREVIOUS").SetInteractable(ResourceCatalogPage>1).SetOnClick(function()ResourceCatalogPage=ResourceCatalogPage-1;ShowResourcesMenu(parent,game,"sites");end);
        UI.CreateButton(nav).SetText("NEXT").SetInteractable(ResourceCatalogPage<pages).SetOnClick(function()ResourceCatalogPage=ResourceCatalogPage+1;ShowResourcesMenu(parent,game,"sites");end);
    end
        return;
    end
    if IsViewerMode(game) then
        ShowViewerModeNotice(area,"Viewer mode: browse public listings and map sites.");
        return;
    end
    if view=="build" then
    UI.CreateLabel(area).SetText("DEVELOP RESOURCE FACILITY");
    UI.CreateLabel(area).SetText("Choose a resource, select a territory, then confirm the build or upgrade. Full construction/refund rules are in How It Works.");
    UI.CreateLabel(area).SetText("Production equals facility level: Lv.1 = 1, Lv.2 = 2, Lv.3 = 3 units per turn. Every upgrade adds +1 unit per turn.").SetColor("#8FD694");

    local facilityBaseCost =
        math.max(
            1,
            math.floor(
                tonumber(
                    GetClientSetting(
                        "ResourceFacilityBaseCost",
                        100
                    )
                )
                or 100
            )
        );

    local facilityMaxLevel =
        math.max(
            1,
            math.floor(
                tonumber(
                    GetClientSetting(
                        "ResourceFacilityMaxLevel",
                        3
                    )
                )
                or 3
            )
        );

    local costParts = {
        "New facility: " .. tostring(facilityBaseCost * 3) .. " Commerce"
    };

    for level = 1, facilityMaxLevel - 1 do
        table.insert(
            costParts,
            "Level " .. tostring(level) .. " -> " .. tostring(level + 1)
                .. ": " .. tostring(facilityBaseCost * (level + 1)) .. " Commerce"
        );
    end

    UI.CreateLabel(area).SetText(
        "Development Costs | " .. table.concat(costParts, " | ")
    );

    local selectedResource = "Oil";
    local selectedLabel = UI.CreateLabel(area).SetText("Selected Resource: Oil").SetColor(ResourceUIColor("Oil"));

    local row = nil;
    local visibleIndex = 0;
    for _, resourceName in ipairs(RESOURCE_UI_TYPES) do
        if ResourceTypeAvailable(resourceName) then
            visibleIndex = visibleIndex + 1;
            if (visibleIndex - 1) % 3 == 0 then row = UI.CreateHorizontalLayoutGroup(area); end
            local captured = resourceName;
            UI.CreateButton(row)
                .SetText(captured)
                .SetOnClick(function()
                    selectedResource = captured;
                    selectedLabel.SetText("Selected Resource: " .. captured); selectedLabel.SetColor(ResourceUIColor(captured));
                end);
        end
    end

    local territoryStatus = UI.CreateLabel(area).SetText("");
    UI.CreateButton(area)
        .SetText("SELECT TERRITORY TO BUILD / UPGRADE")
        .SetOnClick(function()
            local chosenResource = selectedResource;
            territoryStatus.SetText("Select one of your territories on the map.");
            UI.InterceptNextTerritoryClick(function(terrDetails)
                if terrDetails == nil then return; end
                local territoryID = terrDetails.ID;
                local territoryName = terrDetails.Name or ("Territory "..tostring(territoryID));
                game.CreateDialog(function(root,setMaxSize,setScrollable,dialogGame,closeDialog)
                    setMaxSize(650,620); setScrollable(false,true);
                    local box=UI.CreateVerticalLayoutGroup(root);
                    UI.CreateLabel(box).SetText("RESOURCE DEVELOPMENT — "..territoryName).SetColor("#67D5FF");
                    UI.CreateLabel(box).SetText("Resources currently present on this territory:").SetColor("#BBBBBB");
                    local rdata=((Mod.PublicGameData or {}).globalEconomy or {}).resources or {};
                    local nodes=(rdata.territories or {})[territoryID] or (rdata.territories or {})[tostring(territoryID)] or {};
                    local any=false;
                    for _,rn in ipairs(RESOURCE_UI_TYPES) do
                        local lvl=tonumber(nodes[rn]) or 0;
                        if lvl>0 then any=true; UI.CreateLabel(box).SetText(rn.." — Lv."..tostring(lvl).." | Produces "..tostring(lvl).."/turn").SetColor(ResourceUIColor(rn)); end
                    end
                    if not any then UI.CreateLabel(box).SetText("No developed resource facilities currently shown here.").SetColor("#888888"); end
                    local current=tonumber(nodes[chosenResource]) or 0;
                    local base=math.max(1,math.floor(tonumber(GetClientSetting("ResourceFacilityBaseCost",100)) or 100));
                    local maxLvl=math.max(1,math.floor(tonumber(GetClientSetting("ResourceFacilityMaxLevel",5)) or 5));
                    local nextLvl=current+1;
                    local cost=current<=0 and base*3 or base*nextLvl;

                    UI.CreateLabel(box).SetText("Selected: "..chosenResource.." | Lv."..tostring(current).." → Lv."..tostring(nextLvl).." | Production "..tostring(current).." → "..tostring(nextLvl).."/turn (+1)").SetColor(ResourceUIColor(chosenResource));
                    if current>=maxLvl then
                        UI.CreateLabel(box).SetText("This facility is already at the host maximum level (Lv."..tostring(maxLvl)..").").SetColor("#FF8A80");
                    else
                        UI.CreateLabel(box).SetText("Cost: "..tostring(cost).." Commerce").SetColor("#FFD166");
                        UI.CreateButton(box).SetText("CONFIRM "..string.upper(chosenResource).." DEVELOPMENT").SetOnClick(function()
                            SafeSendGameCustomMessage(dialogGame,"Scheduling resource facility...",{type="buildResourceFacility",territoryID=territoryID,resource=chosenResource},function(result)
                                if result and result.message then UI.Alert(result.message); end; closeDialog();
                            end);
                        end);
                    end
                    UI.CreateButton(box).SetText("CANCEL").SetOnClick(function() closeDialog(); end);
                end);
            end);
            if UFMenuClose ~= nil then UFMenuClose(); end
        end);

    UI.CreateLabel(area).SetText("----------------------------------------");
        return;
    end
    if view~="contracts" then
    UI.CreateLabel(area).SetText("NATIONAL RESOURCE STATUS").SetColor("#8FD694");
    for _,name in ipairs(RESOURCE_UI_TYPES) do
        if ResourceTypeAvailable(name) then
            local production=(nation.resourceProduction or {})[name] or 0;
            local effective=(nation.resourceEffective or {})[name] or production;
            local need=(nation.resourceRequirements or {})[name] or 0;
            if nation.resourceMilitaryUpkeep~=nil then
                need=need+((nation.resourceMilitaryUpkeep[name]) or 0);
            elseif name=="Oil" or name=="Food" or name=="Iron" then
                need=need+(nation.armyRecruiterLevels or 0);
            end
            local shortage=(nation.resourceShortages or {})[name] or 0;
            local balance=effective-need;
            local line=name
                .." | Production: "..tostring(production)
                .." | Available: "..tostring(effective)
                .." | Need: "..tostring(need)
                .." | Net: "..string.format("%+d",balance).."/turn"
                .." | Stock: "..tostring((nation.resourceStockpile or {})[name] or 0);
            if shortage>0 then line=line.." | SHORTAGE: "..shortage; end
            UI.CreateLabel(area).SetText(line).SetColor(shortage>0 and "#FF6B6B" or ResourceUIColor(name));
        end
    end

    UI.CreateLabel(area).SetText("----------------------------------------");
    local upkeep=nation.resourceMilitaryUpkeep or {};
    local fallbackRecruiters=nation.armyRecruiterLevels or 0;
    UI.CreateLabel(area).SetText("MILITARY RESOURCE UPKEEP").SetColor("#FFD166");
    UI.CreateLabel(area).SetText(
        "Recruiter Levels: "..tostring(upkeep.recruiterLevels or nation.armyRecruiterLevels or 0)..
        " | Tanks: "..tostring(upkeep.tanks or 0)..
        " | Drones: "..tostring(upkeep.drones or 0)..
        " | Air Wings: "..tostring(upkeep.airWings or 0)
    ).SetColor("#BBBBBB");
    UI.CreateLabel(area).SetText(
        "Uses each turn | Oil: "..tostring(upkeep.Oil or fallbackRecruiters)..
        " | Food: "..tostring(upkeep.Food or fallbackRecruiters)..
        " | Iron: "..tostring(upkeep.Iron or fallbackRecruiters)
    ).SetColor("#FFB366");
    UI.CreateLabel(area).SetText("----------------------------------------");
    UI.CreateLabel(area).SetText("NATIONAL EFFECTS").SetColor("#8AB4F8");

    local penalty = nation.resourcePenaltyPercent or 0;
    local readiness = nation.resourceMilitaryReadiness or 100;
    local unrest = nation.resourceUnrest or 0;
    local mobilizationBurden = nation.resourceMobilizationCommercePenaltyPercent or 0;

    UI.CreateLabel(area).SetText(
        "Readiness: " .. tostring(readiness) .. "%"
        .. " | Commerce Penalty: -" .. tostring(penalty) .. "%"
        .. " | Mobilization: -" .. tostring(mobilizationBurden) .. "%"
        .. " | Unrest: " .. tostring(unrest)
    );

        return;
    end
    if GetClientSetting("ResourceTradingEnabled", true) == true then
        UI.CreateLabel(area).SetText("----------------------------------------");
        UI.CreateLabel(area).SetText("PRIVATE SUPPLY CONTRACTS").SetColor("#64B5F6");
        UI.CreateLabel(area).SetText("Create resource-for-Commerce contracts, review incoming offers, and manage active trades. Detailed timing rules are in How It Works.");

        local tradeResource = "Oil";
        local tradeAmount = 1;
        local tradePrice = 25;
        local targetPlayerID = nil;
        local tradeLabel = UI.CreateLabel(area).SetText("Selected: 1 Oil @ 25 Commerce/unit | Partner: None").SetColor(ResourceUIColor("Oil"));

        local function RefreshTradeLabel()
            local targetName = targetPlayerID and GetPlayerName(game, targetPlayerID) or "None";
            tradeLabel.SetText(
                "Selected: " .. tostring(tradeAmount) .. " " .. tradeResource ..
                " @ " .. tostring(tradePrice) .. " Commerce/unit | Partner: " .. targetName
            );
            tradeLabel.SetColor(ResourceUIColor(tradeResource));
        end

        local rrow = nil;
        local resourceButtonIndex = 0;
        for _, resourceName in ipairs({"Oil","Gas","Iron","Food","Rare Earths","Coal","Copper","Lithium"}) do
            if ResourceTypeAvailable(resourceName) then
                resourceButtonIndex = resourceButtonIndex + 1;
                if (resourceButtonIndex - 1) % 3 == 0 then
                    rrow = UI.CreateHorizontalLayoutGroup(area);
                end
                local captured = resourceName;
                UI.CreateButton(rrow).SetText(captured).SetOnClick(function()
                    tradeResource = captured; RefreshTradeLabel();
                end);
            end
        end

        local amountRow = UI.CreateHorizontalLayoutGroup(area);
        UI.CreateButton(amountRow).SetText("-1 UNIT").SetOnClick(function()
            tradeAmount = math.max(1, tradeAmount - 1); RefreshTradeLabel();
        end);
        UI.CreateButton(amountRow).SetText("+1 UNIT").SetOnClick(function()
            tradeAmount = math.min(10, tradeAmount + 1); RefreshTradeLabel();
        end);
        UI.CreateButton(amountRow).SetText("-5 COMMERCE").SetOnClick(function()
            tradePrice = math.max(0, tradePrice - 5); RefreshTradeLabel();
        end);
        UI.CreateButton(amountRow).SetText("+5 COMMERCE").SetOnClick(function()
            tradePrice = math.min(500, tradePrice + 5); RefreshTradeLabel();
        end);

        UI.CreateLabel(area).SetText("Search Trade Partner");
        local searchInput = CreateWideTextInput(area);
        local searchHost = UI.CreateVerticalLayoutGroup(area);

        local function RefreshResourcePartnerSearch()
            if not UI.IsDestroyed(searchHost) then UI.Destroy(searchHost); end
            searchHost = UI.CreateVerticalLayoutGroup(area);
            local query = string.lower(searchInput.GetText() or "");
            local matches = {};
            for playerID, player in pairs(game.Game.Players or {}) do
                if playerID ~= GetLocalPlayerID(game) and not player.Surrendered then
                    local name = GetPlayerName(game, playerID);
                    if query == "" or string.find(string.lower(name), query, 1, true) ~= nil then
                        table.insert(matches, {id=playerID, name=name});
                    end
                end
            end
            table.sort(matches, function(a,b) return a.name < b.name; end);
            local prow = nil;
            for index, item in ipairs(matches) do
                if index > 30 then break; end
                if (index - 1) % 3 == 0 then prow = UI.CreateHorizontalLayoutGroup(searchHost); end
                local capturedID = item.id;
                UI.CreateButton(prow)
                    .SetText(item.name)
                    .SetTextColor(GetPlayerUIColor(game, item.id, "#FFFFFF"))
                    .SetOnClick(function()
                        targetPlayerID = capturedID;
                        RefreshTradeLabel();
                    end);
            end
        end

        searchInput.SetOnValueChanged(function() RefreshResourcePartnerSearch(); end);
        RefreshResourcePartnerSearch();

        local tradeActionRow = UI.CreateHorizontalLayoutGroup(area);
        UI.CreateButton(tradeActionRow).SetText("SEND OFFER").SetOnClick(function()
            if targetPlayerID == nil then UI.Alert("Select a trade partner first."); return; end
            SafeSendGameCustomMessage(game,
                "Sending resource trade offer...",
                {type="proposeResourceTrade", targetPlayerID=targetPlayerID, resource=tradeResource, amount=tradeAmount, pricePerUnit=tradePrice},
                function(result)
                    if result ~= nil and result.message ~= nil then UI.Alert(result.message); end
                    ShowResourcesMenu(parent, game, "contracts");
                end
            );
        end);
        UI.CreateButton(tradeActionRow).SetText("REQUEST RESOURCE").SetOnClick(function()
            if targetPlayerID == nil then UI.Alert("Select a resource partner first."); return; end
            SafeSendGameCustomMessage(game,
                "Sending resource request...",
                {type="requestResourceTrade", targetPlayerID=targetPlayerID, resource=tradeResource, amount=tradeAmount, pricePerUnit=tradePrice},
                function(result)
                    if result ~= nil and result.message ~= nil then UI.Alert(result.message); end
                    ShowResourcesMenu(parent, game, "contracts");
                end
            );
        end);

        UI.CreateLabel(area).SetText("INCOMING OFFERS");
        local foundIncoming = false;
        for _, offer in ipairs(resources.pendingOffers or {}) do
            if offer.toPlayerID == GetLocalPlayerID(game) then
                foundIncoming = true;
                local offerID = offer.id;
                local offerRow = UI.CreateHorizontalLayoutGroup(area);
                local incomingText;
                if offer.kind == "request" then
                    incomingText = GetPlayerName(game, offer.fromPlayerID) .. " REQUESTS " .. tostring(offer.amount) .. " " .. offer.resource
                        .. " @ " .. tostring(offer.pricePerUnit) .. " Commerce/unit";
                else
                    incomingText = GetPlayerName(game, offer.fromPlayerID) .. " OFFERS " .. tostring(offer.amount) .. " " .. offer.resource
                        .. " @ " .. tostring(offer.pricePerUnit) .. " Commerce/unit";
                end
                UI.CreateLabel(offerRow).SetText(incomingText).SetColor(ResourceUIColor(offer.resource));
                UI.CreateButton(offerRow).SetText("ACCEPT").SetOnClick(function()
                    SafeSendGameCustomMessage(game, "Accepting resource trade...", {type="acceptResourceTrade", offerID=offerID}, function(result)
                        if result ~= nil and result.message ~= nil then UI.Alert(result.message); end
                        ShowResourcesMenu(parent, game, "contracts");
                    end);
                end);
                UI.CreateButton(offerRow).SetText("REJECT").SetOnClick(function()
                    SafeSendGameCustomMessage(game, "Rejecting resource trade...", {type="rejectResourceTrade", offerID=offerID}, function(result)
                        if result ~= nil and result.message ~= nil then UI.Alert(result.message); end
                        ShowResourcesMenu(parent, game, "contracts");
                    end);
                end);
            end
        end
        if not foundIncoming then UI.CreateLabel(area).SetText("No incoming resource offers."); end

        UI.CreateLabel(area).SetText("ACTIVE CONTRACTS");
        local foundActive = false;
        for tradeIndex, trade in ipairs(resources.activeTrades or {}) do
            if trade.fromPlayerID == GetLocalPlayerID(game) or trade.toPlayerID == GetLocalPlayerID(game) then
                foundActive = true;
                local capturedIndex = tradeIndex;
                local direction = trade.fromPlayerID == GetLocalPlayerID(game) and "EXPORT" or "IMPORT";
                local otherID = trade.fromPlayerID == GetLocalPlayerID(game) and trade.toPlayerID or trade.fromPlayerID;
                local activeRow = UI.CreateHorizontalLayoutGroup(area);
                UI.CreateLabel(activeRow).SetText(
                    direction .. " " .. tostring(trade.amount) .. " " .. trade.resource ..
                    " with " .. GetPlayerName(game, otherID) .. " @ " .. tostring(trade.pricePerUnit) ..
                    " | Last delivered: " .. tostring(trade.lastTransferred or 0)
                ).SetColor(ResourceUIColor(trade.resource));
                UI.CreateButton(activeRow).SetText("CANCEL").SetOnClick(function()
                    SafeSendGameCustomMessage(game, "Canceling resource contract...", {type="cancelResourceTrade", tradeIndex=capturedIndex}, function(result)
                        if result ~= nil and result.message ~= nil then UI.Alert(result.message); end
                        ShowResourcesMenu(parent, game, "contracts");
                    end);
                end);
            end
        end
        if not foundActive then UI.CreateLabel(area).SetText("No active resource contracts."); end
    end
end


-- =========================================================
-- MILITARY COMMAND UI (UNITED FRONTIER)
-- =========================================================

function UFPrivateMilitaryState()
    return (Mod.PlayerGameData or {}).ownMilitary or {
        airbases={}, airWings={}, specialForces={}, tanks={}, drones={}, assetCondition={}
    };
end

local function UFCountTableEntries(tbl)
    local total=0; for _,v in pairs(tbl or {}) do if (tonumber(v) or 0)>0 then total=total+1; end end; return total;
end



local function UFClientIndustryEnabled()
    return UFIndustryUnavailableReason()==nil;
end

local function UFClientChipPrice(game,base)
    local nation=GetOurNationState(game) or {};
    local useChip=UFClientIndustryEnabled() and (tonumber(nation.industryChips) or 0)>0;
    return useChip and math.ceil(base*0.75) or base,useChip;
end

local function UFShowTerritorySelector(parent,game,waitText,payloadBase)
    if IsViewerMode(game) then UI.Alert("Viewer mode cannot perform military purchases."); return; end
    UI.InterceptNextTerritoryClick(function(terrDetails)
        if terrDetails==nil then return; end
        local tid=terrDetails.ID; local name=terrDetails.Name or tostring(tid);
        game.CreateDialog(function(root,setMaxSize,setScrollable,dialogGame,closeDialog)
            setMaxSize(620,520); setScrollable(false,true);
            local box=UI.CreateVerticalLayoutGroup(root); local state=UFPrivateMilitaryState();
            local action=tostring(payloadBase.type or ""); local kind=tostring(payloadBase.kind or "");
            UI.CreateLabel(box).SetText("REVIEW PURCHASE — "..name).SetColor("#8FD694");
            local cost=0; local text="";
            if action=="buildStrategicMilitary" then
                local map={Airbase="airbases"};
                local level=tonumber((state[map[kind] or ""] or {})[tid]) or 0;
                local base=GetClientSetting("AirbaseBaseCost",350);
                cost=base*(level+1); text="Airport".." | Level "..tostring(level).." → "..tostring(level+1);
                text=text.." | "..tostring(GetClientSetting("AirbaseOilPerLevel",1)).." Oil + "..tostring(GetClientSetting("AirbaseIronPerLevel",1)).." Iron";
            elseif action=="buildIndustrialSite" then
                if kind=="Grid" then cost=150; text="Power Grid • 1 Copper";
                else cost=250; text="Chip Manufacturing • 1 Iron • requires a Power Grid anywhere in your nation"; end
            elseif action=="buildArmyRecruiter" then
                local r=(((Mod.PublicGameData or {}).globalEconomy or {}).armyRecruiters or {}).territories or {};
                local level=tonumber(r[tid] or r[tostring(tid)]) or 0;
                cost=GetClientSetting("ArmyRecruiterBaseCost",250)*(level+1); text="Recruiter | Level "..tostring(level).." → "..tostring(level+1);
            else
                local units={purchaseAirWing={"Air Wing","AirWingBaseCost",200,"Maintenance 1 Oil/turn | Combat strength "..tostring(GetClientSetting("AirWingCombatStrength",25))},purchaseSpecialForces={"Special Forces","SpecialForcesBaseCost",180,"Strength "..tostring(GetClientSetting("SpecialForcesCombatStrength",5))},purchaseTank={"Tank","TankBaseCost",300,"Purchase 1 Oil + 1 Iron | Maintenance 1 Oil + 1 Iron/turn | Strength "..tostring(GetClientSetting("TankCombatStrength",8))},purchaseDrone={"Drone","DroneBaseCost",150,"Purchase 1 Oil | Maintenance 1 Oil/turn | Strength "..tostring(GetClientSetting("DroneCombatStrength",2))}};
                local cfg=units[action]; if cfg then cost=GetClientSetting(cfg[2],cfg[3]); text=cfg[1].." | "..cfg[4]; end
                if action=="purchaseAirWing" then
                    local useChip; cost,useChip=UFClientChipPrice(dialogGame,math.max(25,cost));
                    if useChip then text=text.." • uses 1 chip"; end
                end
            end
            UI.CreateLabel(box).SetText(text).SetColor("#BBBBBB");
            UI.CreateLabel(box).SetText("Cost: "..tostring(cost).." Commerce").SetColor("#FFD166");
            if action=="buildIndustrialSite" then
                UI.CreateLabel(box).SetText("The building appears on the map when the turn advances.").SetColor("#BBBBBB");
            else
                UI.CreateLabel(box).SetText("Units deploy when the turn advances. Server checks ownership, resources, limits and airport requirements before charging.").SetColor("#BBBBBB");
            end
            UI.CreateButton(box).SetText("CONFIRM PURCHASE").SetPreferredHeight(44).SetOnClick(function()
                local payload={}; for k,v in pairs(payloadBase) do payload[k]=v; end; payload.territoryID=tid;
                SafeSendGameCustomMessage(dialogGame,waitText,payload,function(result) if result and result.message then UI.Alert(result.message); end; closeDialog(); end);
            end);
            UI.CreateButton(box).SetText("CANCEL").SetOnClick(function() closeDialog(); end);
        end);
    end);
    if UFMenuClose~=nil then UFMenuClose(); end
end

function UFShowOwnedRecruiterAssets(area,parent,game,onRefresh)
    local economy=(Mod.PublicGameData or {}).globalEconomy or {};
    local ourID=GetLocalPlayerID(game);
    local standing=game.LatestStanding;
    local count=0;
    local maxLevel=math.max(1,math.floor(tonumber(GetClientSetting("ArmyRecruiterMaxLevel",3)) or 3));
    local baseCost=math.max(25,math.floor(tonumber(GetClientSetting("ArmyRecruiterBaseCost",250)) or 250));
    for key,level in pairs((economy.armyRecruiters or {}).territories or {}) do
        local tid=tonumber(key) or key;
        local terr=standing and standing.Territories and (standing.Territories[tid] or standing.Territories[tostring(tid)]);
        local lvl=tonumber(level) or 0;
        if ourID~=nil and terr and terr.OwnerPlayerID==ourID and lvl>0 then
            count=count+1;
            local td=game.Map and game.Map.Territories and (game.Map.Territories[tid] or game.Map.Territories[tostring(tid)]);
            UI.CreateLabel(area).SetText((td and td.Name or tostring(tid)).." | Army Recruiter Lv."..tostring(lvl)).SetColor("#FFB366");
            local row=UI.CreateHorizontalLayoutGroup(area);
            local captured=tid;
            UI.CreateButton(row).SetText("SHOW").SetOnClick(function() if UFMenuClose then UFMenuClose(); end; game.HighlightTerritories({captured}); end);
            if lvl<maxLevel then
                local nextLevel=lvl+1;
                UI.CreateButton(row).SetText("UPGRADE L"..tostring(nextLevel).." — "..tostring(baseCost*nextLevel).." gold").SetInteractable(not IsViewerMode(game) and GetClientSetting("ArmyRecruitersEnabled",true)==true).SetOnClick(function()
                    SafeSendGameCustomMessage(game,"Upgrading Army Recruiter...",{type="buildArmyRecruiter",territoryID=captured},function(result)
                        if result and result.message then UI.Alert(result.message); end;
                        onRefresh(parent,game);
                    end);
                end);
            else UI.CreateLabel(row).SetText("MAX LEVEL").SetColor("#79D279"); end
        end
    end
    return count;
end

function ShowArmyRecruitersMenu(parent, game)
    local area = CreateContentArea(parent);
    local data = Mod.PublicGameData or {};
    local economy = data.globalEconomy or {};
    local ourID = GetLocalPlayerID(game);
    local nation = ourID ~= nil and (economy.nations or {})[ourID] or {};
    UI.CreateLabel(area).SetText("RECRUITING STATIONS").SetColor("#D4AF37");
    if IsViewerMode(game) then ShowViewerModeNotice(area,"Viewer mode: building/upgrading requires an active player."); return; end
    local recruiterCost=math.max(25,math.floor(tonumber(GetClientSetting("ArmyRecruiterBaseCost",250)) or 250));
    local recruiterMax=math.max(1,math.floor(tonumber(GetClientSetting("ArmyRecruiterMaxPerPlayer",3)) or 3));
    local recruiterArmies=math.max(1,math.floor(tonumber(GetClientSetting("ArmyRecruiterArmiesPerTurn",4)) or 4));
    local ideologyRecruiter=GetClientIdeologyRecruiterModifierPercent(nation); local readiness=math.max(0,math.min(100,tonumber(nation.resourceMilitaryReadiness) or 100)); local unrest=math.max(0,math.min(100,tonumber(nation.resourceUnrest) or 0)); local unrestPenalty=(unrest>=80 and 35) or (unrest>=60 and 20) or (unrest>=40 and 10) or (unrest>=20 and 5) or 0;
    local livePerLevel=math.max(0,math.floor(recruiterArmies*readiness/100*math.max(0,100+ideologyRecruiter-unrestPenalty)/100+0.5));
    local sign=ideologyRecruiter>0 and "+" or "";
    UI.CreateLabel(area).SetText("Stations: "..tostring(nation.armyRecruiterCount or 0).."/"..tostring(recruiterMax).." | Base: "..tostring(recruiterArmies).." armies per level/turn");
    UI.CreateLabel(area).SetText("LIVE PER LEVEL: "..tostring(recruiterArmies).." -> "..tostring(livePerLevel).." | Ideology "..sign..tostring(ideologyRecruiter).."% | Readiness "..tostring(math.floor(readiness)).."% | Unrest -"..tostring(unrestPenalty).."%").SetColor(livePerLevel>=recruiterArmies and "#79D279" or "#FF7B7B");
    UI.CreateLabel(area).SetText("Last full-turn production: "..tostring(nation.armyRecruiterArmiesGeneratedThisTurn or 0).." armies from "..tostring(nation.armyRecruiterLevels or 0).." total Recruiter level(s).").SetColor("#67D5FF");
    UI.CreateButton(area).SetText("SELECT TERRITORY TO BUILD / UPGRADE").SetOnClick(function()
        UFShowTerritorySelector(parent,game,"Building Recruiting Station...",{type="buildArmyRecruiter"});
    end);
    UI.CreateLabel(area).SetText("YOUR RECRUITING STATIONS").SetColor("#FFB366");
    if UFShowOwnedRecruiterAssets(area,parent,game,ShowArmyRecruitersMenu)==0 then UI.CreateLabel(area).SetText("No Recruiting Stations on your territories."); end
    UI.CreateButton(area).SetText("BACK TO MILITARY").SetOnClick(function() ShowMilitaryMenu(parent,game); end);
end

local function UFAddStructureAction(area,parent,game,label,kind,cost,maxText,color)
    UI.CreateLabel(area).SetText(label).SetColor(color or "#FFFFFF");
    UI.CreateLabel(area).SetText("Base Cost: "..tostring(cost).." Commerce"..(maxText or ""));
    UI.CreateButton(area).SetText("SELECT TERRITORY TO BUILD / UPGRADE").SetOnClick(function()
        UFShowTerritorySelector(parent,game,"Developing "..label.."...",{type="buildStrategicMilitary",kind=kind});
    end);
end









function ShowOlympicsMenu(parent,game,selected,revealStep,oddsUpdate)
    local area=CreateContentArea(parent);
    if not Olympics then
        UI.CreateLabel(area).SetText("Olympics unavailable: UF_Olympics.lua did not load. Install the full mod update and reopen the game.");
        return;
    end
    local data=Mod.PublicGameData or {};
    local economy=data.globalEconomy or {};
    local pid=GetLocalPlayerID(game);
    local turn=Olympics.turn(data);
    local games=economy.olympics;
    oddsUpdate=oddsUpdate and oddsUpdate.turn==turn and oddsUpdate.phase=="Betting open" and oddsUpdate or nil;
    local function label(message,color)
        return UI.CreateLabel(area).SetText(message).SetColor(color or "#DDDDDD");
    end
    local pending=false;
    local function send(payload)
        if pending then return; end
        pending=true;
        SafeSendGameCustomMessage(game,"Updating Olympics...",payload,function(reply)
            pending=false;
            UI.Alert(reply and reply.message or "No response. Reopen Olympics to check the result.");
            if reply and reply.success and not UI.IsDestroyed(area) then ShowOlympicsMenu(parent,game,selected); end
        end);
    end
    local function numberField(caption,value)
        label(caption);
        local field=CreateWideTextInput(area,160);
        field.SetText(tostring(value));
        return field;
    end
    label("OLYMPICS","#FFD166");
    if game.Settings and game.Settings.CommerceGame==false then label("The Olympics are available in Commerce games."); return; end
    label("Turn "..turn.." | "..Olympics.phase(games,turn),"#82CFFF");
    if not games then
        if turn~=1 then label("The host did not schedule Olympics on Turn 1."); return; end
        if not Olympics.isHost(game,pid) then
            label("The host can schedule the Games here on Turn 1.");
            return;
        end
        label("Choose the sports and base prizes. Publishing locks the schedule.");
        local opens=numberField("Training opens on turn",3);
        local closes=numberField("Last training turn",4);
        local results=numberField("Medal results turn",6);
        local bets=UI.CreateCheckBox(area).SetText("Allow betting with in-game Commerce").SetIsChecked(true);
        local betOpens=numberField("First betting turn (blank = after training)","");
        local betCloses=numberField("Last betting turn (blank = before results)","");
        local choices={};
        for index,sport in ipairs(Olympics.sports) do
            local enabled=UI.CreateCheckBox(area).SetText(sport.name).SetIsChecked(index<=2);
            local row=UI.CreateHorizontalLayoutGroup(area);
            local function sportField(title,value)
                local col=UI.CreateVerticalLayoutGroup(row);
                UI.CreateLabel(col).SetText(title);
                return CreateWideTextInput(col,90).SetText(tostring(value));
            end
            local purse=sportField("Base prize",1000);
            local minTeams=sportField("Min teams",4);
            local maxTeams=sportField("Max (0 = any)",0);
            choices[#choices+1]={sport=sport.id,enabled=enabled,purse=purse,minTeams=minTeams,maxTeams=maxTeams};
        end
        local preview=label("","#82CFFF");
        local previewed;
        UI.CreateButton(area).SetText("PREVIEW SCHEDULE").SetOnClick(function()
            local payload={type="olympicsPublish",opens=opens.GetText(),closes=closes.GetText(),results=results.GetText(),betting=bets.GetIsChecked(),betOpens=betOpens.GetText(),betCloses=betCloses.GetText(),events={}};
            for _,item in ipairs(choices) do
                if item.enabled.GetIsChecked() then
                    payload.events[item.sport]={purse=item.purse.GetText(),minTeams=item.minTeams.GetText(),maxTeams=item.maxTeams.GetText()};
                end
            end
            local draft={};
            local ok,message=Olympics.publish(game,draft,turn,pid,payload);
            if not ok then previewed=nil; preview.SetText(message); return; end
            previewed=payload;
            local lines={"Training: Turns "..draft.olympics.opens.."–"..draft.olympics.closes.." | Results: Turn "..draft.olympics.results};
            local first,last=Olympics.betWindow(draft.olympics);
            if first then lines[#lines+1]="Betting: Turns "..first.."–"..last; end
            for _,event in ipairs(draft.olympics.events) do
                local maxTeams=Olympics.maxTeams(event);
                lines[#lines+1]=event.name..": "..event.purse.." Commerce | Teams: "..Olympics.minTeams(event).." min, "..(maxTeams>0 and maxTeams or "unlimited").." max";
            end
            preview.SetText(table.concat(lines,"\n"));
        end);
        UI.CreateButton(area).SetText("PUBLISH PREVIEWED SCHEDULE").SetOnClick(function()
            if not previewed then UI.Alert("Preview the schedule first."); return; end
            send(previewed);
        end);
        return;
    end
    label("Training: Turns "..games.opens.."–"..games.closes.." | Results: Turn "..games.results);
    local firstBet,lastBet=Olympics.betWindow(games);
    if firstBet then label("Betting: Turns "..firstBet.."–"..lastBet.." | In-game Commerce only."); end
    local commerce,recruit=Olympics.boost(economy,turn,pid);
    if commerce>0 then label("Your active medal boost: +"..commerce.."% Commerce and +"..recruit.."% Recruiter output","#79D279"); end
    if games.settled and revealStep==nil then
        local totals, standings={}, {};
        for _,sport in ipairs(games.events) do
            for rank,medal in ipairs(sport.medals or {}) do
                local record=totals[medal.pid];
                if not record then
                    record={pid=medal.pid,0,0,0}; totals[medal.pid]=record; standings[#standings+1]=record;
                end
                record[rank]=record[rank]+1;
            end
        end
        table.sort(standings,function(a,b)
            for rank=1,3 do if a[rank]~=b[rank] then return a[rank]>b[rank]; end end
            return a.pid<b.pid;
        end);
        label("MEDAL TABLE","#FFD166");
        if #standings==0 then label("No medals awarded."); end
        for _,record in ipairs(standings) do
            label(GetPlayerName(game,record.pid).." | Gold "..record[1].." | Silver "..record[2].." | Bronze "..record[3]);
        end
    end
    local event=games.events[1];
    for _,item in ipairs(games.events) do
        if item.id==selected then event=item; end
        local id=item.id;
        local inEvent=pid and item.training[pid]~=nil and ((item.eligibleAtClose and item.eligibleAtClose[pid]) or (not item.eligibleAtClose and Olympics.eligible(game,economy,pid)));
        local status=pid and (inEvent and " | In: YES" or " | In: NO") or "";
        UI.CreateButton(area).SetText(item.name..status).SetOnClick(function() ShowOlympicsMenu(parent,game,id); end);
    end
    selected=event.id;
    label(event.name,"#FFD166");
    local presentation=Olympics.presentation[event.id];
    if presentation then label(presentation.venue,"#82CFFF"); end
    if not games.settled and turn>games.closes then
        label("ENTRIES LOCKED | Medals revealed on Turn "..games.results,"#FFD166");
    end
    local minTeams,maxTeams=Olympics.minTeams(event),Olympics.maxTeams(event);
    local entries,totalWeight=Olympics.entries(game,economy,event);
    local myTraining=pid and event.training[pid] or 0;
    local function roster()
        local current={};
        for _,entry in ipairs(entries) do current[entry.pid]=entry; end
        local ids={};
        for id in pairs((economy.nations or {})) do ids[#ids+1]=id; end
        table.sort(ids,function(a,b)
            local function inEvent(id)
                if event.eligibleAtClose then return event.eligibleAtClose[id]==true end
                return current[id]~=nil
            end
            if inEvent(a)~=inEvent(b) then return inEvent(a) end
            return GetPlayerName(game,a)<GetPlayerName(game,b);
        end);
        label("ROSTER — IN EVENT?","#82CFFF");
        for _,id in ipairs(ids) do
            local entry=current[id];
            local joined;
            if event.eligibleAtClose then joined=event.eligibleAtClose[id]==true else joined=entry~=nil end
            local detail=joined and "YES" or "NO";
            if joined then
                detail=detail.." | "..tostring(event.training[id]).." Commerce";
                if not games.settled and entry then detail=detail..string.format(" | %.1f%% gold",100*entry.weight/totalWeight); end
            elseif event.training[id] then
                detail=detail.." | Ineligible";
            end
            label(GetPlayerName(game,id)..(id==pid and " (you)" or "").." — "..detail,joined and "#79D279" or "#BBBBBB");
        end
    end
    if event.cancelled then label("Cancelled: fewer than "..minTeams.." eligible nations. Training and bets refunded."); roster(); return; end
    if event.medals then
        label((presentation and presentation.finish or "FINAL RESULTS").." | TURN "..tostring(games.settledTurn or games.results),"#FFD166");
        if presentation then label(presentation.reveal); end
        local shown=revealStep or #event.medals;
        local medalColors={"#FFD166","#DDE6F0","#E5A672"};
        for rank=#event.medals,1,-1 do
            if rank>#event.medals-shown then
                local medal=event.medals[rank];
                label(Olympics.medalNames[rank]..": "..GetPlayerName(game,medal.pid).." | "..medal.prize.." Commerce",medalColors[rank]);
            end
        end
        if shown<#event.medals then
            local rank=#event.medals-shown;
            UI.CreateButton(area).SetText("REVEAL "..string.upper(Olympics.medalNames[rank])).SetOnClick(function()
                ShowOlympicsMenu(parent,game,event.id,shown+1);
            end);
            return;
        end
        UI.CreateButton(area).SetText("REPLAY MEDAL REVEAL").SetOnClick(function()
            ShowOlympicsMenu(parent,game,event.id,0);
        end);
        if pid and event.bets[pid] then
            local payout=(event.betPayouts or {})[pid] or 0;
            label("Your bet: "..event.bets[pid].amount.." | "..(event.betRefunded and "Refund: " or "Returned: ")..payout.." Commerce");
        end
        label("Medal boosts apply for two turns after results. Only your strongest medal counts.");
        roster(); return;
    end
    local phase=Olympics.phase(games,turn);
    local validPot=event.purse;
    for _,entry in ipairs(entries) do validPot=validPot+entry.amount; end
    local prizes=Olympics.prizes(validPot,math.max(minTeams,#entries));
    label("Eligible teams: "..#entries.." | Minimum: "..minTeams.." | Prize pool: "..validPot.." Commerce");
    if maxTeams>0 then label("Spots taken: "..Olympics.occupiedSeats(event).." / "..maxTeams); else label("No maximum team limit."); end
    label("Gold "..prizes[1].." | Silver "..prizes[2]..(prizes[3] and " | Bronze "..prizes[3] or " | No bronze for two teams."));
    if (event.baseTeamWeight or 0)>0 then label("Each team gets a starting chance. More training helps, with diminishing returns."); end
    label("Medal boosts for two turns: Gold +10% Commerce / +15% Recruiters; Silver +6% / +10%; Bronze +3% / +5%.");
    local active=pid and Olympics.eligible(game,economy,pid);
    if active then label("You’re in: "..(myTraining>0 and "YES" or "NO").." | Training: "..myTraining.." | Available: "..(GetPlayerGold(game,pid) or 0)); end
    local full=maxTeams>0 and Olympics.occupiedSeats(event)>=maxTeams;
    if active and phase=="Training open" and full and myTraining==0 then
        label("All team spots are taken.");
    elseif active and phase=="Training open" then
        local amount=numberField("Additional training spend (Commerce)",100);
        local estimate=label("","#82CFFF");
        local function refresh()
            local extra=tonumber(amount.GetText());
            if not extra or extra<1 or extra>1000000000 or extra~=math.floor(extra) then estimate.SetText("Enter a positive whole amount."); return; end
            local commitment=myTraining+extra;
            local weight=Olympics.teamWeight(event,commitment);
            local odds=100*weight/(totalWeight-Olympics.teamWeight(event,myTraining)+weight);
            local count=#entries+(myTraining==0 and 1 or 0);
            local future=Olympics.prizes(validPot+extra,count);
            local net=string.format("If held now: gold %+.0f | silver %+.0f",future[1]-commitment,future[2]-commitment);
            if future[3] then net=net..string.format(" | bronze %+.0f",future[3]-commitment); end
            if count>#future then net=net..string.format(" | no medal −%.0f",commitment); end
            estimate.SetText(count<minTeams and ("Need "..minTeams.." teams to run. Training is refunded if cancelled.") or
                string.format("Estimated chance of gold: %.1f%%. ",odds)..net.." Commerce.");
        end
        amount.SetOnValueChanged(refresh);
        refresh();
        UI.CreateButton(area).SetText("COMMIT TRAINING").SetOnClick(function()
            send({type="olympicsTrain",event=event.id,amount=amount.GetText()});
        end);
    elseif phase=="Betting open" then
        label("Gold chance comes from training. Payout odds change as players place bets.");
        if not IsViewerMode(game) then
            UI.CreateButton(area).SetText("REFRESH BETTING ODDS").SetOnClick(function()
                if pending then return; end
                pending=true;
                SafeSendGameCustomMessage(game,"Checking betting odds...",{type="olympicsOdds",event=event.id},function(reply)
                    pending=false;
                    if UI.IsDestroyed(area) then return; end
                    if not reply or not reply.success then
                        UI.Alert(reply and reply.message or "Could not refresh betting odds.");
                    elseif reply.phase~="Betting open" then
                        UI.Alert("Betting has now closed. Reopen Olympics to see the latest turn.");
                    else
                        ShowOlympicsMenu(parent,game,event.id,nil,reply);
                    end
                end);
            end);
        end
        local eligible={};
        for _,entry in ipairs(entries) do eligible[entry.pid]=true; end
        local function betTotals(pick)
            if not oddsUpdate then return Olympics.betTotals(event,pick,eligible); end
            local total,backed=0,0;
            for team,amount in pairs(oddsUpdate.stakes or {}) do
                local id=tonumber(team);
                if id and eligible[id] then
                    total=total+amount;
                    if id==pick then backed=amount; end
                end
            end
            return total,backed;
        end
        local pool=betTotals(nil);
        label("Current betting pool: "..pool.." Commerce","#82CFFF");
        for _,entry in ipairs(entries) do
            local _,backed=betTotals(entry.pid);
            local quote=backed>0 and string.format("%.2f× return",pool/backed) or "No bets yet";
            label(string.format("%s | %.1f%% gold | %s",GetPlayerName(game,entry.pid),100*entry.weight/totalWeight,quote));
        end
        if #entries<minTeams then label("Fewer than "..minTeams.." eligible nations remain. Stakes will be refunded if the event is cancelled.");
        elseif active and myTraining>0 then label("You cannot bet on an event you entered.");
        elseif active then
            local existing=event.bets[pid];
            if oddsUpdate then existing=oddsUpdate.myBet; end
            local pick=existing and existing.pick or nil;
            local amount=numberField("Bet amount (Commerce)",100);
            local preview=label("Choose a team to win gold.","#82CFFF");
            local function refresh()
                if not pick then return; end
                local n=tonumber(amount.GetText());
                if not n or n<1 or n>1000000000 or n~=math.floor(n) then preview.SetText("Enter a positive whole amount."); return; end
                local pool,backed=betTotals(pick);
                local stake=n+(existing and existing.amount or 0);
                local returned=math.floor((pool+n)*(stake/(backed+n)));
                preview.SetText(GetPlayerName(game,pick)..": if gold, estimated return "..returned.." Commerce including your stake. If this pick loses, you risk "..stake..". The pool can change.");
            end
            amount.SetOnValueChanged(refresh);
            for _,entry in ipairs(entries) do
                local team=entry.pid;
                if not existing or team==existing.pick then
                    UI.CreateButton(area).SetText("Back "..GetPlayerName(game,team)).SetOnClick(function() pick=team; refresh(); end);
                end
            end
            refresh();
            UI.CreateButton(area).SetText("PLACE GOLD-MEDAL BET").SetOnClick(function()
                if not pick then UI.Alert("Choose a team first."); return; end
                send({type="olympicsBet",event=event.id,pick=pick,amount=amount.GetText()});
            end);
        end
    end
    roster();
end

function BuildMainTabs(
    tabsHost,
    contentHost,
    game
)

    if MainTabsArea ~= nil and not UI.IsDestroyed(MainTabsArea) then
        UI.Destroy(MainTabsArea);
    end

    MainTabsArea = UI.CreateVerticalLayoutGroup(tabsHost);
    local tabs = {};

    local function QueueTab(key, label, buttonColor, textColor, onClick)
        table.insert(tabs, {
            key = key,
            label = label,
            buttonColor = buttonColor,
            textColor = textColor,
            onClick = onClick
        });
    end

    QueueTab("overview", "Overview", "#4169E1", "#FFFFFF", function()
        ShowOverview(contentHost, game);
    end);

    if PlayerTabVisibility.markets ~= false then
        QueueTab("markets", "Markets", "#2F6F8F", "#FFFFFF", function()
            ShowMarketsMenu(contentHost, game);
        end);
    end

    if PlayerTabVisibility.resources ~= false and GetClientSetting("ResourcesEnabled", true) then
        QueueTab("resources", "Resources", "#2E8B57", "#FFFFFF", function()
            ShowResourcesMenu(contentHost, game);
        end);
    end

    if PlayerTabVisibility.military ~= false then
        QueueTab("military", "Military", "#556B2F", "#FFFFFF", function()
            ShowMilitaryMenu(contentHost, game);
        end);
    end

    QueueTab("olympics", "Olympics", "#9B6A17", "#FFFFFF", function()
        ShowOlympicsMenu(contentHost, game);
    end);

    QueueTab("diplomacy", "Diplomacy", "#FF7D00", "#FFFFFF", function()
        ShowDiplomacyMenu(contentHost, game);
    end);

    QueueTab("factions", "Factions", "#8A6D1D", "#FFFFFF", function()
        ShowFactionMenu(contentHost, game);
    end);

    if PlayerTabVisibility.unitedNations ~= false and GetClientSetting("UnitedNationsEnabled", true) then
        QueueTab("unitedNations", "United Nations", "#2F4F4F", "#FFFFFF", function()
            ShowUnitedNationsMenu(contentHost, game);
        end);
    end

    if PlayerTabVisibility.howItWorks ~= false then
        QueueTab("help", "How It Works", "#606060", "#FFFFFF", function()
            ShowHowItWorks(contentHost);
        end);
    end

    QueueTab("customize", "Customize Tabs", "#455A64", "#FFFFFF", function()
        ShowCustomizeTabs(contentHost, game, tabsHost);
    end);

    local row = nil;
    for index, tab in ipairs(tabs) do
        if (index - 1) % 2 == 0 then
            row = UI.CreateHorizontalLayoutGroup(MainTabsArea);
        end

        local tabButton = UI.CreateButton(row)
            .SetText(MainTabText(tab.key, tab.label))
            .SetColor(tab.buttonColor)
            .SetTextColor(tab.textColor)
            .SetFlexibleWidth(1)
            .SetPreferredHeight(40)
            .SetOnClick(function()
                ActiveMainTab = tab.key;
                BuildMainTabs(tabsHost, contentHost, game);
                tab.onClick();
            end);

        if ActiveMainTab == tab.key then
            tabButton.SetPreferredHeight(44);
        end
    end
end


function Client_PresentMenuUI(
    rootParent,
    setMaxSize,
    setScrollable,
    game,
    close
)

    ContentArea = nil;
    MainTabsArea = nil;
    ActiveMainTab = "overview";
    UFMenuClose = close;

    setMaxSize(
        1100,
        760
    );

    setScrollable(
        false,
        true
    );

    local main =
        UI.CreateVerticalLayoutGroup(
            rootParent
        );

    local tabsHost =
        UI.CreateVerticalLayoutGroup(
            main
        );

    local contentHost =
        UI.CreateVerticalLayoutGroup(
            main
        );

    BuildMainTabs(
        tabsHost,
        contentHost,
        game
    );

    if IsNationalSetupComplete(
        game
    ) then

        ShowOverview(
            contentHost,
            game
        );

    else

        ShowNationalSetup(
            contentHost,
            game
        );

    end
end


function ClearContent()

    if ContentArea ~= nil then

        if not UI.IsDestroyed(
            ContentArea
        ) then

            UI.Destroy(
                ContentArea
            );
        end

        ContentArea = nil;
    end
end


function CreateContentArea(parent)

    ClearContent();

    ContentArea =
        UI.CreateVerticalLayoutGroup(
            parent
        );

    return ContentArea;
end


function TradePairKey(
    playerA,
    playerB
)

    local a =
        tostring(playerA);

    local b =
        tostring(playerB);

    if a < b then
        return a .. "|" .. b;
    else
        return b .. "|" .. a;
    end
end


function GetCooldownTurnsRemaining(
    data,
    playerA,
    playerB
)

    local cooldowns =
        data.cooldowns or {};

    local currentTurn =
        data.tradeTurn or 0;

    local key =
        TradePairKey(
            playerA,
            playerB
        );

    local untilTurn =
        cooldowns[key];

    if untilTurn == nil then
        return 0;
    end

    local remaining =
        untilTurn
        - currentTurn;

    if remaining < 0 then
        remaining = 0;
    end

    return remaining;
end


function CountOurActiveAgreements(
    data,
    game
)

    local count = 0;

    for _, agreement
        in pairs(
            data.activeAgreements
            or {}
        ) do

        if agreement.player1
            == GetLocalPlayerID(game)

            or agreement.player2
            == GetLocalPlayerID(game) then

            count =
                count + 1;
        end
    end

    return count;
end


function GetPlayerName(
    game,
    playerID
)

    if game == nil or game.Game == nil or playerID == nil then
        return "No Active Player";
    end

    local player =
        game.Game.Players[
            playerID
        ];

    if player == nil then
        return "Unknown Player";
    end

    return player.DisplayName(
        nil,
        false
    );
end


function GetPlayerIncome(
    game,
    playerID
)

    if game == nil or game.Game == nil or playerID == nil then
        return 0;
    end

    local player =
        game.Game.Players[
            playerID
        ];

    if player == nil then
        return 0;
    end

    local info =
        player.Income(
            0,
            game.LatestStanding,
            true,
            false
        );

    if info == nil then
        return 0;
    end

    return info.Total or 0;
end
function GetPlayerGold(
    game,
    playerID
)

    if game == nil or playerID == nil or game.LatestStanding == nil then
        return 0;
    end


    return game.LatestStanding.NumResources(
        playerID,
        WL.ResourceType.Gold
    );

end

function GetPendingEconomyTotal(data, playerID)
    local total=0;
    for _,a in pairs(data.pendingInvestmentActions or {}) do if a.playerID==playerID and a.paid==true then total=total+(tonumber(a.amount) or 0); end end
    local e=data.globalEconomy or {};
    for _,b in ipairs(((e.resources or {}).pendingBuilds) or {}) do if b.playerID==playerID and b.paid==true then total=total+(tonumber(b.cost) or 0); end end
    for _,b in ipairs(((e.armyRecruiters or {}).pendingBuilds) or {}) do if b.playerID==playerID and b.paid==true then total=total+(tonumber(b.cost) or 0); end end
    return math.floor(total+0.5);
end

function ShowPendingEconomyOrders(parent,game)
    local area=CreateContentArea(parent); local data=Mod.PublicGameData or {}; local pid=GetLocalPlayerID(game); local e=data.globalEconomy or {};
    UI.CreateLabel(area).SetText("PENDING MOD ORDERS").SetColor("#67D5FF");
    UI.CreateLabel(area).SetText("These orders are prepaid. Cancelling before turn advancement returns the listed Commerce immediately.").SetColor("#BBBBBB");
    local found=false; local function territoryName(tid) local t=game.Map and game.Map.Territories and game.Map.Territories[tid]; return t and t.Name or ("Territory "..tostring(tid)); end
    for i,b in ipairs(((e.resources or {}).pendingBuilds) or {}) do if b.playerID==pid then found=true; local index=i;
        UI.CreateLabel(area).SetText(tostring(b.resource or "Resource").." facility Lv."..tostring(b.toLevel or "?").." — "..territoryName(b.territoryID).." | "..tostring(b.cost or 0).." Commerce").SetColor("#FFD166");
        UI.CreateButton(area).SetText("CANCEL & REFUND").SetOnClick(function() SafeSendGameCustomMessage(game,"Cancelling construction...",{type="cancelPendingConstruction",kind="resource",index=index},function(r) UI.Alert(r and r.message or "Processed."); ShowPendingEconomyOrders(parent,game); end); end); end end
    for i,b in ipairs(((e.armyRecruiters or {}).pendingBuilds) or {}) do if b.playerID==pid then found=true; local index=i;
        UI.CreateLabel(area).SetText("Army Recruiter Lv."..tostring(b.toLevel or "?").." — "..territoryName(b.territoryID).." | "..tostring(b.cost or 0).." Commerce").SetColor("#FFD166");
        UI.CreateButton(area).SetText("CANCEL & REFUND").SetOnClick(function() SafeSendGameCustomMessage(game,"Cancelling construction...",{type="cancelPendingConstruction",kind="recruiter",index=index},function(r) UI.Alert(r and r.message or "Processed."); ShowPendingEconomyOrders(parent,game); end); end); end end
    for _,a in pairs(data.pendingInvestmentActions or {}) do if a.playerID==pid then found=true; UI.CreateLabel(area).SetText("Investment reservation | "..tostring(a.amount or 0).." Commerce — cancel from My Investments.").SetColor("#BA68C8"); end end
    if not found then UI.CreateLabel(area).SetText("No prepaid mod orders are pending.").SetColor("#8FD694"); end
    UI.CreateLabel(area).SetText("RECENT ECONOMY ACTIVITY").SetColor("#67D5FF"); local shown=0;
    for _,x in ipairs(data.economyActivity or {}) do if x.playerID==pid and shown<12 then shown=shown+1; local sign=(tonumber(x.amount) or 0)>0 and "+" or ""; UI.CreateLabel(area).SetText("T"..tostring(x.turn or "?").." | "..tostring(x.category or "Economy").." | "..sign..tostring(x.amount or 0).." | "..tostring(x.description or "")); end end
    if shown==0 then UI.CreateLabel(area).SetText("No recorded mod transactions yet.").SetColor("#888888"); end
end

function CalculateTradeBonus(
    partnerIncome
)

    local percent =
        ClientTradeBonusPercent();

    return math.floor(
        (
            partnerIncome
            * (
                percent / 100
            )
        )
        + 0.5
    );
end


function CountOutsideProjectInvestors(
    project
)

    local count = 0;

    for _, investment
        in pairs(
            project.investments
            or {}
        ) do

        if investment.playerID
            ~= project.creatorID then

            count =
                count + 1;
        end
    end

    return count;
end


function GetOurProjectInvestment(
    project,
    game
)

    local amount = 0;

    for _, investment
        in pairs(
            project.investments
            or {}
        ) do

        if investment.playerID
            == GetLocalPlayerID(game) then

            amount =
                investment.amount
                or 0;

            break;
        end
    end

    return amount;
end


function GetEventCategory(
    eventType
)

    if eventType
        == "agreement_signed" then

        return "signed";
    end

    if eventType
        == "proposal_sent" then

        return "proposals";
    end

    if eventType
        == "proposal_rejected" then

        return "rejected";
    end

    if eventType
        == "agreement_canceled"

        or eventType
        == "agreement_ended"

        or eventType
        == "agreement_replaced" then

        return "canceled";
    end

    if eventType
        == "investment_created"

        or eventType
        == "investment_made"

        or eventType
        == "investment_funded" then

        return "investments";
    end

    if eventType
        == "investment_success" then

        return "success";
    end

    if eventType
        == "investment_failure"

        or eventType
        == "investment_expired" then

        return "failed";
    end

    if eventType
        == "ai_concern" then

        return "ai";
    end

    return "other";
end


function EventPassesFilter(
    eventType,
    filter
)

    if filter == "all" then
        return true;
    end

    return GetEventCategory(
        eventType
    ) == filter;
end
function ShowOverview(
    parent,
    game
)

    local area =
        CreateContentArea(
            parent
        );


    local data =
        Mod.PublicGameData or {};

    local economy = data.globalEconomy or {};


    local activeCount =
        CountOurActiveAgreements(
            data,
            game
        );


    local incomingCount = 0;
    local outgoingCount = 0;
    local totalBonus = 0;


    for _, proposal
        in pairs(
            data.pendingProposals
            or {}
        ) do


        if proposal.toPlayerID
            == GetLocalPlayerID(game) then

            incomingCount =
                incomingCount + 1;


        elseif proposal.fromPlayerID
            == GetLocalPlayerID(game) then

            outgoingCount =
                outgoingCount + 1;
        end
    end


    for _, agreement
        in pairs(
            data.activeAgreements
            or {}
        ) do


        local otherID = nil;


        if agreement.player1
            == GetLocalPlayerID(game) then

            otherID =
                agreement.player2;


        elseif agreement.player2
            == GetLocalPlayerID(game) then

            otherID =
                agreement.player1;
        end


        if otherID ~= nil then


            totalBonus =
                totalBonus
                + CalculateTradeBonus(
                    GetPlayerIncome(
                        game,
                        otherID
                    )
                );
        end
    end


    local openProjects = 0;
    local activeProjects = 0;


    for _, project
        in pairs(
            data.investmentProjects
            or {}
        ) do


        if project.status
            == "funding" then

            openProjects =
                openProjects + 1;


        elseif project.status
            == "active" then

            activeProjects =
                activeProjects + 1;
        end
    end


    -- =====================================================
    -- NATIONAL SETUP / ECONOMIC REFORM
    -- =====================================================

    local nation =
        GetOurNationState(
            game
        );


    if nation == nil
        or nation.setupComplete ~= true then


        UI.CreateLabel(area)
            .SetText(
                "NATIONAL SETUP REQUIRED"
            ).SetColor("#FFD166");


        UI.CreateLabel(area)
            .SetText(
                "Complete your national economic setup to establish your ideology, economic strategy, tax policy, and flagship company."
            );


        UI.CreateButton(area)
            .SetText(
                "OPEN NATIONAL SETUP"
            )
            .SetOnClick(function()

                ShowNationalSetup(
                    parent,
                    game
                );

            end);


        UI.CreateLabel(area)
            .SetText(
                "----------------------------------------"
            );


    else


        UI.CreateLabel(area)
            .SetText(
                "YOUR NATION"
            ).SetColor("#7FB3FF");


        UI.CreateLabel(area)
            .SetText(
                "Ideology: " ..
                tostring(
                    nation.ideology
                    or "Unknown"
                )
            );


        UI.CreateLabel(area)
            .SetText(
                "Economic Strategy: " ..
                tostring(
                    nation.economicStrategy
                    or "Unknown"
                )
            );


        UI.CreateLabel(area)
            .SetText(
                "Tax Policy: " ..
                tostring(
                    nation.taxPolicy
                    or "Standard"
                )
            );


        UI.CreateLabel(area)
            .SetText(
                "Flagship Company: " ..
                tostring(
                    nation.flagshipCompanyName
                    or "Unknown"
                )
            );


        UI.CreateLabel(area)
            .SetText(
                "Company Strategy: " ..
                tostring(
                    nation.companyStrategy
                    or "Unknown"
                )
            );


        -- =================================================
        -- ACTIVE ECONOMIC REFORM
        -- =================================================

        if nation.reformActive == true then


            local economyData =
                (
                    Mod.PublicGameData
                    or {}
                ).globalEconomy
                or {};


            local currentTurn =
                economyData.currentEconomyTurn
                or 1;


            local reformEndTurn =
                nation.reformEndTurn
                or currentTurn;


            local turnsRemaining =
                reformEndTurn
                - currentTurn;


            if turnsRemaining < 0 then

                turnsRemaining =
                    0;

            end


            UI.CreateLabel(area)
                .SetText(
                    "ECONOMIC REFORM IN PROGRESS"
                );


            UI.CreateLabel(area)
                .SetText(
                    "Temporary Reform Penalty: -15% Economic Confidence"
                );


            UI.CreateLabel(area)
                .SetText(
                    "Turns Remaining: " ..
                    tostring(
                        turnsRemaining
                    )
                );


            UI.CreateLabel(area)
                .SetText(
                    "Your new policies remain in effect after reform. The temporary penalty disappears when the reform period ends."
                );


        else


            UI.CreateButton(area)
                .SetText(
                    "VIEW / REFORM NATIONAL POLICY"
                )
                .SetOnClick(function()

                    ShowNationalSetup(
                        parent,
                        game
                    );

                end);

        end


        if GetClientSetting(
            "PlayerAIManagerEnabled",
            true
        ) == true then

            UI.CreateButton(area)
                .SetText(
                    "AI MANAGER"
                )
                .SetOnClick(function()

                    ShowAIManagerMenu(
                        parent,
                        game
                    );

                end);

        end

        UI.CreateLabel(area)
            .SetText(
                "----------------------------------------"
            );

    end


    -- =====================================================
    -- NATIONAL COMMAND DASHBOARD
    -- =====================================================
    local ourID = GetLocalPlayerID(game);
    if ourID ~= nil and nation ~= nil and nation.setupComplete == true then
        UI.CreateLabel(area).SetText("COMMAND DASHBOARD").SetColor("#67D5FF");
        local commerce = GetPlayerGold(game, ourID) or 0;
        local income = GetPlayerIncome(game, ourID) or 0;
        local reserved = GetPendingEconomyTotal(data,ourID);
        local expectedIncome = income + totalBonus;
        local readiness = tonumber(nation.resourceMilitaryReadiness) or 100;
        local unrest=math.max(0,math.min(100,tonumber(nation.resourceUnrest) or 0));
        local unrestCommercePenalty=(unrest>=80 and 20) or (unrest>=60 and 12) or (unrest>=40 and 7) or (unrest>=20 and 3) or 0;
        local unrestRecruiterPenalty=(unrest>=80 and 35) or (unrest>=60 and 20) or (unrest>=40 and 10) or (unrest>=20 and 5) or 0;
        UI.CreateLabel(area).SetText("Treasury & income").SetColor("#67D5FF");
        UI.CreateLabel(area).SetText(tostring(commerce).." Commerce available / spendable").SetColor("#E4EAF0");
        UI.CreateLabel(area).SetText(tostring(reserved).." Commerce prepaid in pending mod orders").SetColor(reserved>0 and "#FFD166" or "#BBBBBB");
        UI.CreateLabel(area).SetText("Base income: +"..tostring(income).." Commerce/turn").SetColor("#8FD694");
        UI.CreateLabel(area).SetText("Automatic trade bonus: +"..tostring(totalBonus).." Commerce/turn").SetColor("#81C784");
        UI.CreateLabel(area).SetText("Expected income before other adjustments: +"..tostring(expectedIncome).." Commerce/turn").SetColor("#67D5FF");
        UI.CreateLabel(area).SetText("Trade agreements have no recurring fee. Income is applied during turn advancement.").SetColor("#BBBBBB");
        UI.CreateLabel(area).SetText("War.app city orders use your remaining Commerce when the turn processes. Keep enough available after immediate mod purchases.").SetColor("#FFB366");
        UI.CreateButton(area).SetText("PENDING ORDERS & ECONOMY ACTIVITY").SetOnClick(function() ShowPendingEconomyOrders(parent,game); end);
        UI.CreateLabel(area).SetText("Readiness & stability").SetColor("#67D5FF");
        UI.CreateLabel(area).SetText("Military readiness: "..math.floor(readiness+0.5).."%");
        UI.CreateLabel(area).SetText("Unrest: "..unrest.."/100").SetColor(unrest>=20 and "#FFB366" or "#E4EAF0");
        local flagship=(((economy.market or {}).companies or {})[nation.flagshipCompanyID]);
        if flagship then
            local confidence=tonumber(flagship.effectiveConfidence or flagship.confidence) or 50;
            local movement=math.max(-3,math.min(3,(confidence-50)*0.06));
            UI.CreateLabel(area).SetText(string.format("Company confidence: %.0f/100",confidence));
            UI.CreateLabel(area).SetText(string.format("Stock move from confidence: %+.1f points",movement)).SetColor(movement<0 and "#FF9696" or "#8FD694");
        end
        local ideologyRecruiterModifier=GetClientIdeologyRecruiterModifierPercent(nation);
        UI.CreateLabel(area).SetText("Recruiter Ideology: "..tostring(nation.ideology or "None").." | "..(ideologyRecruiterModifier>0 and "+" or "")..tostring(ideologyRecruiterModifier).."% troop production").SetColor(ideologyRecruiterModifier>=0 and "#79D279" or "#FF7B7B");
        UI.CreateLabel(area).SetText(unrestCommercePenalty==0 and "Unrest effects: none" or ("Unrest effects: −"..unrestCommercePenalty.."% Commerce, −"..unrestRecruiterPenalty.."% recruiter output")).SetColor(unrest>=60 and "#FF7B7B" or (unrest>=20 and "#FFB366" or "#8FD694"));

        if nation.aiManagerEnabled == true then
            UI.CreateLabel(area).SetText(
                "AI Manager ACTIVE | Reserved Budget: "..tostring(nation.aiManagerTurnBudget or nation.aiManagerBudget or 0)..
                " | Spent: "..tostring(nation.aiManagerSpentThisTurn or 0)..
                " | Remaining: "..tostring(nation.aiManagerBudgetRemaining or 0)
            ).SetColor("#FFD166");
        end

        local diplomacy = economy.diplomacy or {};
        local allianceNames = {};
        for _,alliance in pairs(diplomacy.alliances or {}) do
            if alliance and alliance.active == true and (alliance.player1 == ourID or alliance.player2 == ourID) then
                local other = alliance.player1 == ourID and alliance.player2 or alliance.player1;
                local suffix = alliance.sharedIntelligence == true and " [Sharing]" or "";
                table.insert(allianceNames,GetPlayerName(game,other)..suffix);
            end
        end
        table.sort(allianceNames);
        local factionID=(diplomacy.playerFaction or {})[ourID];
        local faction=factionID and (diplomacy.factions or {})[factionID] or nil;
        if #allianceNames>0 or faction~=nil then
            local allianceText=#allianceNames>0 and table.concat(allianceNames,", ") or "None";
            local factionText=faction and tostring(faction.name or ("Faction "..tostring(factionID))) or "None";
            UI.CreateLabel(area).SetText("Allies: "..allianceText.." | Faction: "..factionText).SetColor("#62B6FF");
        else
            UI.CreateLabel(area).SetText("Allies: None | Faction: None").SetColor("#9E9E9E");
        end

        local warNames={};
        for _,relationship in pairs(diplomacy.relationships or {}) do
            if relationship and relationship.status=="war" and (relationship.player1==ourID or relationship.player2==ourID) then
                local other=relationship.player1==ourID and relationship.player2 or relationship.player1;
                table.insert(warNames,GetPlayerName(game,other));
            end
        end
        table.sort(warNames);
        if #warNames>0 then
            UI.CreateLabel(area).SetText("WAR STATUS: At war with "..table.concat(warNames,", ").." | War Economy Priority").SetColor("#FF7B7B");
        else
            UI.CreateLabel(area).SetText("WAR STATUS: At Peace").SetColor("#8FD694");
        end

        local shortageParts={};
        for _,rn in ipairs(RESOURCE_UI_TYPES or {}) do
            local amount=tonumber((nation.resourceShortages or {})[rn]) or 0;
            if amount>0 then table.insert(shortageParts,rn.." -"..tostring(amount)); end
        end
        if #shortageParts>0 then
            UI.CreateLabel(area).SetText("RESOURCE ALERT: "..table.concat(shortageParts," | ")).SetColor("#FF6B6B");
        else
            UI.CreateLabel(area).SetText("Resources: No uncovered shortages").SetColor("#8FD694");
        end

        local ownMilitary=(Mod.PlayerGameData or {}).ownMilitary or {};
        local function countMap(tbl) local n=0; for _,v in pairs(tbl or {}) do if (tonumber(v) or 0)>0 then n=n+1; end end return n; end
        local airWingCount=0; for _,v in pairs(ownMilitary.airWings or {}) do airWingCount=airWingCount+(tonumber(v) or 0); end
        local sfCount=0; for _,v in pairs(ownMilitary.specialForces or {}) do sfCount=sfCount+(tonumber(v) or 0); end
        UI.CreateLabel(area).SetText(
            "Military | Airbases: "..tostring(countMap(ownMilitary.airbases))..
            " | Air Wings: "..tostring(airWingCount).." | Special Forces: "..tostring(sfCount)
        ).SetColor("#A5D6A7");

        local market=economy.market or {};
        local flagship=nil;
        for _,company in pairs(market.companies or {}) do if company.ownerPlayerID==ourID then flagship=company; break; end end
        if flagship~=nil then
            local cp=tonumber(flagship.currentPrice or flagship.startingPrice) or 0;
            local pp=tonumber(flagship.previousPrice) or cp;
            local pct=pp>0 and ((cp-pp)/pp*100) or 0;
            local sign=pct>=0 and "+" or "";
            UI.CreateLabel(area).SetText(
                "Flagship: "..tostring(flagship.name or nation.flagshipCompanyName or "Company")..
                " | "..string.format("%.2f",cp).." Commerce/share | "..sign..string.format("%.1f",pct).."% last turn"..
                " | Bought: "..tostring(flagship.buyVolumeThisTurn or 0).." | Sold: "..tostring(flagship.sellVolumeThisTurn or 0)
            ).SetColor(pct>=0 and "#81C784" or "#EF9A9A");
        end

        local quick=UI.CreateHorizontalLayoutGroup(area);
        UI.CreateButton(quick).SetText("MILITARY").SetOnClick(function() ShowMilitaryMenu(parent,game); end);
        UI.CreateButton(quick).SetText("RESOURCES").SetOnClick(function() ShowResourcesMenu(parent,game); end);
        UI.CreateButton(quick).SetText("DIPLOMACY").SetOnClick(function() ShowDiplomacyMenu(parent,game); end);
        UI.CreateButton(quick).SetText("MARKETS").SetOnClick(function() ShowMarketsMenu(parent,game); end);

        local systemWarnings = data.systemWarnings or {};
        if #systemWarnings > 0 then
            UI.CreateLabel(area).SetText("MOD SYSTEM RECOVERY REPORTS").SetColor("#FFB366");
            UI.CreateLabel(area).SetText(
                "The game continued after safely skipping the affected optional system."
            ).SetColor("#BBBBBB");
            for index = 1, math.min(3, #systemWarnings) do
                local warning = systemWarnings[index] or {};
                local message = tostring(warning.message or "Unknown error");
                if string.len(message) > 240 then
                    message = string.sub(message, 1, 240) .. "...";
                end
                UI.CreateLabel(area).SetText(
                    "T" .. tostring(warning.turn or "?") ..
                    " | " .. tostring(warning.system or "Optional System") ..
                    " | SAFELY SKIPPED"
                ).SetColor("#FFB366");
                UI.CreateLabel(area).SetText(message).SetColor("#AAAAAA");
            end
        end
        UI.CreateLabel(area).SetText("----------------------------------------");
    end

    -- =====================================================
    -- TRADE ECONOMY
    -- =====================================================

    UI.CreateLabel(area)
        .SetText(
            "TRADE & INVESTMENT ECONOMY"
        ).SetColor("#64B5F6");


    UI.CreateLabel(area)
        .SetText(
            "----------------------------------------"
        );


    UI.CreateLabel(area)
        .SetText(
            "YOUR TRADE ECONOMY"
        ).SetColor("#81C784");


    UI.CreateLabel(area)
        .SetText(
            "Active Agreements: " ..
            tostring(
                activeCount
            ) ..
            " / " ..
            tostring(
                ClientMaxAgreements()
            )
        );


    UI.CreateLabel(area)
        .SetText(
            "Incoming Proposals: " ..
            tostring(
                incomingCount
            )
        );


    UI.CreateLabel(area)
        .SetText(
            "Outgoing Proposals: " ..
            tostring(
                outgoingCount
            )
        );


    UI.CreateLabel(area)
        .SetText(
            "Current Trade Bonus: +" ..
            tostring(
                totalBonus
            ) ..
            " Commerce/turn"
        );


    UI.CreateLabel(area)
        .SetText(
            "Trade Benefit Rate: " ..
            tostring(
                ClientTradeBonusPercent()
            ) ..
            "% of partner Commerce income"
        );


    UI.CreateLabel(area).SetText("Trade income is automatic at turn advancement. Agreements do not charge a recurring fee.").SetColor("#BBBBBB");

    UI.CreateButton(area)
        .SetText("OPEN TRADE AGREEMENTS")
        .SetPreferredHeight(42)
        .SetOnClick(function()
            ShowTradeAgreementsMenu(parent, game);
        end);

    UI.CreateLabel(area)
        .SetText(
            "----------------------------------------"
        );


    -- =====================================================
    -- INVESTMENTS
    -- =====================================================

    UI.CreateLabel(area)
        .SetText(
            "GLOBAL INVESTMENT MARKET"
        ).SetColor("#BA68C8");


    UI.CreateLabel(area)
        .SetText(
            "Open Projects: " ..
            tostring(
                openProjects
            )
        );


    UI.CreateLabel(area)
        .SetText(
            "Active Projects: " ..
            tostring(
                activeProjects
            )
        );


    UI.CreateLabel(area)
        .SetText(
            "Archived Projects: " ..
            tostring(
                #(
                    data.completedInvestmentProjects
                    or {}
                )
            )
        );

    UI.CreateButton(area)
        .SetText("OPEN GLOBAL INVESTMENT MARKET")
        .SetPreferredHeight(42)
        .SetOnClick(function()
            ShowInvestments(parent, game);
        end);


    UI.CreateLabel(area)
        .SetText(
            "----------------------------------------"
        );


    -- =====================================================
    -- HOST RULES
    -- =====================================================

    UI.CreateLabel(area)
        .SetText(
            "HOST RULES"
        ).SetColor("#B0BEC5");


    UI.CreateLabel(area)
        .SetText(
            "Maximum Agreements: " ..
            tostring(
                ClientMaxAgreements()
            )
        );


    UI.CreateLabel(area)
        .SetText(
            "Trade Bonus: " ..
            tostring(
                ClientTradeBonusPercent()
            ) ..
            "%"
        );


    UI.CreateLabel(area)
        .SetText(
            "Trade Cooldown: " ..
            tostring(
                ClientTradeCooldownTurns()
            ) ..
            " turn(s)"
        );

end
function ShowFindPartners(parent, game)
    local area=CreateContentArea(parent); local data=Mod.PublicGameData or {};
    UI.CreateLabel(area).SetText("FIND TRADE PARTNERS").SetColor("#64B5F6");
    if IsViewerMode(game) then ShowViewerModeNotice(area,"Find Partners is unavailable in viewer/reviewer mode."); return; end
    local ourID=GetLocalPlayerID(game); local ourAgreementCount=CountOurActiveAgreements(data,game);
    if ourAgreementCount>=ClientMaxAgreements() then UI.CreateLabel(area).SetText("You already have the maximum number of active Trade Agreements.").SetColor("#FFB366"); return; end
    UI.CreateLabel(area).SetText("Search by nation name. Every result shows exact Commerce income and your projected trade bonus.").SetColor("#BBBBBB");
    local search=CreateWideTextInput(area,300).SetPlaceholderText("Search nation...");
    local filters=nil; local host=UI.CreateVerticalLayoutGroup(area);
    local refresh=nil;
    for index,fd in ipairs({{"ALL","ALL"},{"PLAYER","PLAYERS"},{"AI","AI"},{"AVAILABLE","AVAILABLE"},{"EXISTING","EXISTING"}}) do
        if (index-1)%2==0 then filters=UI.CreateHorizontalLayoutGroup(area); end
        local key,label=fd[1],fd[2];
        UI.CreateButton(filters).SetText((TradePartnerFilter==key and "▶ " or "")..label).SetFlexibleWidth(1).SetPreferredHeight(38).SetOnClick(function() TradePartnerFilter=key; refresh(); end);
    end
    local function relationState(targetID)
        local hasAgreement=false; for _,a in pairs(data.activeAgreements or {}) do if (a.player1==ourID and a.player2==targetID) or (a.player1==targetID and a.player2==ourID) then hasAgreement=true; break; end end
        local pending=false; for _,p in pairs(data.pendingProposals or {}) do if (p.fromPlayerID==ourID and p.toPlayerID==targetID) or (p.fromPlayerID==targetID and p.toPlayerID==ourID) then pending=true; break; end end
        local count=0; for _,a in pairs(data.activeAgreements or {}) do if a.player1==targetID or a.player2==targetID then count=count+1; end end
        local cd=GetCooldownTurnsRemaining(data,ourID,targetID);
        return hasAgreement,pending,count,cd;
    end
    refresh=function()
        if host and not UI.IsDestroyed(host) then UI.Destroy(host); end; host=UI.CreateVerticalLayoutGroup(area);
        local q=string.lower(search.GetText() or ""); local list={};
        for pid,p in pairs(game.Game.Players or {}) do if pid~=ourID and p.Surrendered~=true then
            local name=GetPlayerName(game,pid); local ag,pend,count,cd=relationState(pid); local available=(not ag and not pend and cd<=0 and count<ClientMaxAgreements());
            local f=TradePartnerFilter; local match=(f=="ALL") or (f=="AI" and p.IsAI==true) or (f=="PLAYER" and p.IsAI~=true) or (f=="AVAILABLE" and available) or (f=="EXISTING" and (ag or pend));
            if match and (q=="" or string.find(string.lower(name),q,1,true)) then table.insert(list,{id=pid,name=name,p=p,ag=ag,pend=pend,count=count,cd=cd,available=available}); end
        end end
        table.sort(list,function(a,b) return a.name<b.name; end); if #list==0 then UI.CreateLabel(host).SetText("No nations match this search/filter.").SetColor("#888888"); return; end
        for _,x in ipairs(list) do local income=GetPlayerIncome(game,x.id) or 0; local bonus=CalculateTradeBonus(income); local g=UI.CreateVerticalLayoutGroup(host);
            local status=x.ag and "ACTIVE" or (x.pend and "PENDING" or (x.cd>0 and ("COOLDOWN "..tostring(x.cd)) or (x.count>=ClientMaxAgreements() and "AT LIMIT" or "AVAILABLE")));
            UI.CreateLabel(g).SetText(x.name.." | "..(x.p.IsAI and "AI" or "PLAYER")).SetColor(GetPlayerUIColor(game,x.id,"#FFFFFF"));
            UI.CreateLabel(g).SetText("Income: "..tostring(income).." | Your bonus: +"..tostring(bonus).."/turn").SetColor(x.available and "#8FD694" or "#DDDDDD");
            UI.CreateLabel(g).SetText("Status: "..status).SetColor(x.available and "#79D279" or "#FFB366");
            if x.available then local tid=x.id; UI.CreateButton(g).SetText("PROPOSE TRADE").SetPreferredHeight(38).SetOnClick(function() SafeSendGameCustomMessage(game,"Sending trade proposal...",{type="proposeTrade",targetPlayerID=tid},function(r) if r and r.message then UI.Alert(r.message); end; ShowFindPartners(parent,game); end); end); end
            UI.CreateLabel(g).SetText("----------------------------------------").SetColor("#555555");
        end
    end
    search.SetOnValueChanged(function() refresh(); end); refresh();
end

function ShowMyAgreements(
    parent,
    game
)

    local area =
        CreateContentArea(
            parent
        );


    local data =
        Mod.PublicGameData or {};


    local ourID =
        GetLocalPlayerID(game);


    UI.CreateLabel(area)
        .SetText(
            "MY TRADE AGREEMENTS"
        );

    if IsViewerMode(game) then
        ShowViewerModeNotice(area, "My Agreements is unavailable in viewer/reviewer mode because no active player is associated with this view.");
        return;
    end


    UI.CreateLabel(area)
        .SetText(
            "----------------------------------------"
        );


    UI.CreateLabel(area)
        .SetText(
            "INCOMING PROPOSALS"
        );


    local incomingFound =
        false;


    for _, proposal
        in pairs(
            data.pendingProposals
            or {}
        ) do


        if proposal.toPlayerID
            == ourID then


            incomingFound =
                true;


            local fromID =
                proposal.fromPlayerID;


            local fromName =
                GetPlayerName(
                    game,
                    fromID
                );


            local expectedBonus =
                CalculateTradeBonus(
                    GetPlayerIncome(
                        game,
                        fromID
                    )
                );


            local group =
                UI.CreateVerticalLayoutGroup(
                    area
                );


            UI.CreateLabel(group)
                .SetText(
                    fromName
                );


            UI.CreateLabel(group)
                .SetText(
                    "Estimated Benefit: +" ..
                    tostring(
                        expectedBonus
                    ) ..
                    " Commerce/turn"
                );


            local buttons =
                UI.CreateHorizontalLayoutGroup(
                    group
                );


            UI.CreateButton(buttons)
                .SetText(
                    "ACCEPT"
                )
                .SetOnClick(function()


                    SafeSendGameCustomMessage(game, 
                        "Accepting trade proposal...",

                        {

                            type =
                                "acceptTrade",

                            fromPlayerID =
                                fromID

                        },

                        function(result)


                            UI.Alert(
                                result
                                and result.message
                                or
                                "Trade request processed."
                            );


                            if result ~= nil
                                and result.success then


                                ShowMyAgreements(
                                    parent,
                                    game
                                );

                            end

                        end
                    );

                end);


            UI.CreateButton(buttons)
                .SetText(
                    "REJECT"
                )
                .SetOnClick(function()


                    SafeSendGameCustomMessage(game, 
                        "Rejecting trade proposal...",

                        {

                            type =
                                "rejectTrade",

                            fromPlayerID =
                                fromID

                        },

                        function(result)


                            UI.Alert(
                                result
                                and result.message
                                or
                                "Trade request processed."
                            );


                            ShowMyAgreements(
                                parent,
                                game
                            );

                        end
                    );

                end);


            UI.CreateLabel(group)
                .SetText(
                    "----------------------------------------"
                );

        end

    end


    if not incomingFound then


        UI.CreateLabel(area)
            .SetText(
                "No incoming trade proposals."
            );

    end


    UI.CreateLabel(area)
        .SetText(
            "----------------------------------------"
        );


    UI.CreateLabel(area)
        .SetText(
            "OUTGOING PROPOSALS"
        );


    local outgoingFound =
        false;


    for _, proposal
        in pairs(
            data.pendingProposals
            or {}
        ) do


        if proposal.fromPlayerID
            == ourID then


            outgoingFound =
                true;


            local targetName =
                GetPlayerName(
                    game,
                    proposal.toPlayerID
                );


            UI.CreateLabel(area)
                .SetText(
                    "Waiting for response from " ..
                    targetName
                );

            local createdTurn=tonumber(proposal.createdTurn) or tonumber(data.tradeTurn) or 0;
            local expiresTurn=createdTurn+4;
            local turnsLeft=math.max(0,expiresTurn-(tonumber(data.tradeTurn) or createdTurn));
            UI.CreateLabel(area)
                .SetText(
                    "Expires automatically in "..tostring(turnsLeft).." turn(s)"
                ).SetColor("#FFB366");

        end

    end


    if not outgoingFound then


        UI.CreateLabel(area)
            .SetText(
                "No outgoing trade proposals."
            );

    end


    UI.CreateLabel(area)
        .SetText(
            "----------------------------------------"
        );


    UI.CreateLabel(area)
        .SetText(
            "ACTIVE AGREEMENTS"
        );


    local activeFound =
        false;


    for _, agreement
        in pairs(
            data.activeAgreements
            or {}
        ) do


        local otherID =
            nil;


        if agreement.player1
            == ourID then


            otherID =
                agreement.player2;


        elseif agreement.player2
            == ourID then


            otherID =
                agreement.player1;

        end


        if otherID ~= nil then


            activeFound =
                true;


            local selectedOtherID =
                otherID;


            local otherName =
                GetPlayerName(
                    game,
                    selectedOtherID
                );


            local partnerIncome =
                GetPlayerIncome(
                    game,
                    selectedOtherID
                );


            local bonus =
                CalculateTradeBonus(
                    partnerIncome
                );


            local group =
                UI.CreateVerticalLayoutGroup(
                    area
                );


            UI.CreateLabel(group)
                .SetText(
                    otherName
                );


            UI.CreateLabel(group)
                .SetText(
                    "Partner Commerce: " ..
                    tostring(
                        partnerIncome
                    )
                );


            UI.CreateLabel(group)
                .SetText(
                    "Current Benefit: +" ..
                    tostring(
                        bonus
                    ) ..
                    " Commerce/turn"
                );


            UI.CreateLabel(group)
                .SetText(
                    "Agreement Started: Turn " ..
                    tostring(
                        agreement.startedTurn
                        or 0
                    )
                );


            UI.CreateButton(group)
                .SetText(
                    "CANCEL AGREEMENT"
                )
                .SetOnClick(function()


                    SafeSendGameCustomMessage(game, 
                        "Canceling trade agreement...",

                        {

                            type =
                                "cancelTrade",

                            otherPlayerID =
                                selectedOtherID

                        },

                        function(result)


                            UI.Alert(
                                result
                                and result.message
                                or
                                "Trade request processed."
                            );


                            if result ~= nil
                                and result.success then


                                ShowMyAgreements(
                                    parent,
                                    game
                                );

                            end

                        end
                    );

                end);


            UI.CreateLabel(group)
                .SetText(
                    "----------------------------------------"
                );

        end

    end


    if not activeFound then


        UI.CreateLabel(area)
            .SetText(
                "You do not currently have any active Trade Agreements."
            );

    end

end

function ShowStockMarket(
    parent,
    game
)

    local area =
        CreateContentArea(
            parent
        );

    local data =
        Mod.PublicGameData
        or {};

    local economy =
        data.globalEconomy
        or {};

    local market =
        economy.market
        or {};

    local companies =
        market.companies
        or {};

    local ourNation =
        (
            economy.nations
            or {}
        )[
            GetLocalPlayerID(game)
        ]
        or {};

    UI.CreateLabel(area)
        .SetText(
            "GLOBAL STOCK MARKET"
        );

    local navigation =
        UI.CreateHorizontalLayoutGroup(
            area
        );

    UI.CreateButton(navigation)
        .SetText(
            "MY PORTFOLIO"
        )
        .SetFlexibleWidth(1)
        .SetOnClick(function()

            ShowStockPortfolio(
                parent,
                game
            );

        end);

    UI.CreateButton(navigation)
        .SetText(
            "MARKET OVERVIEW"
        )
        .SetFlexibleWidth(1)
        .SetOnClick(function()

            ShowMarketOverview(
                parent,
                game
            );

        end);

    UI.CreateLabel(area)
        .SetText(
            "Quick Search"
        );

    local searchInput =
        CreateWideTextInput(
            area
        )
            .SetPlaceholderText(
                "Search company, strategy, or owner..."
            );

    local resultsHost =
        UI.CreateVerticalLayoutGroup(
            area
        );

    local resultsGroup =
        nil;

    local function RenderCompanies()

        if resultsGroup ~= nil
            and not UI.IsDestroyed(
                resultsGroup
            )
        then

            UI.Destroy(
                resultsGroup
            );

        end

        resultsGroup =
            UI.CreateVerticalLayoutGroup(
                resultsHost
            );

        local searchText =
            string.lower(
                searchInput.GetText()
                or ""
            );

        local matches =
            {};

        for companyID, company
            in pairs(companies)
        do

            if company.active == true
                and company.delisted ~= true
            then

                local ownerName =
                    "";

                if company.ownerPlayerID ~= nil then
                    ownerName =
                        GetPlayerName(
                            game,
                            company.ownerPlayerID
                        );
                end

                local searchable =
                    string.lower(
                        tostring(
                            company.name
                            or ""
                        ) ..
                        " " ..
                        tostring(
                            company.strategy
                            or ""
                        ) ..
                        " " ..
                        tostring(ownerName)
                    );

                if searchText == ""
                    or string.find(
                        searchable,
                        searchText,
                        1,
                        true
                    ) ~= nil
                then

                    table.insert(
                        matches,
                        {
                            id = companyID,
                            company = company,
                            ownerName = ownerName
                        }
                    );

                end

            end

        end

        table.sort(
            matches,
            function(a, b)

                return string.lower(
                    tostring(
                        a.company.name
                        or ""
                    )
                ) < string.lower(
                    tostring(
                        b.company.name
                        or ""
                    )
                );

            end
        );

        if #matches == 0 then

            UI.CreateLabel(
                resultsGroup
            )
                .SetText(
                    "No listed companies match your search."
                );

            return;
        end

        for _, entry
            in ipairs(matches)
        do

            local companyID =
                entry.id;

            local company =
                entry.company;

            local group =
                UI.CreateVerticalLayoutGroup(
                    resultsGroup
                );

            local currentPrice =
                company.currentPrice
                or company.startingPrice
                or 0;

            local previousPrice =
                company.previousPrice
                or currentPrice;

            local changePercent =
                0;

            if previousPrice > 0 then

                changePercent =
                    (
                        (
                            currentPrice
                            - previousPrice
                        )
                        / previousPrice
                    )
                    * 100;

            end

            local ownedShares =
                (
                    ourNation.stockHoldings
                    or {}
                )[
                    companyID
                ]
                or 0;

            local companyLabel =
                UI.CreateLabel(group)
                    .SetText(
                        tostring(
                            company.name
                            or "Unknown Company"
                        )
                    );

            companyLabel.SetColor(
                "#D4AF37"
            );

            local summaryRow =
                UI.CreateHorizontalLayoutGroup(
                    group
                );

            UI.CreateLabel(summaryRow)
                .SetText(
                    "Price: " ..
                    tostring(currentPrice) ..
                    " | Available: " ..
                    tostring(
                        company.sharesAvailable
                        or 0
                    )
                )
                .SetFlexibleWidth(1);

            local changeLabel =
                UI.CreateLabel(summaryRow)
                    .SetText(
                        string.format(
                            "%+.1f%%",
                            changePercent
                        )
                    );

            if changePercent > 0 then
                changeLabel.SetColor("#32CD32");
            elseif changePercent < 0 then
                changeLabel.SetColor("#FF4C4C");
            end

            local detailsRow =
                UI.CreateHorizontalLayoutGroup(
                    group
                );

            UI.CreateLabel(detailsRow)
                .SetText(
                    "Strategy: " ..
                    tostring(
                        company.strategy
                        or "Unknown"
                    )
                )
                .SetFlexibleWidth(1);

            UI.CreateLabel(detailsRow)
                .SetText(
                    "Your Shares: " ..
                    tostring(ownedShares)
                )
                .SetFlexibleWidth(1);

            if entry.ownerName ~= "" then

                UI.CreateLabel(group)
                    .SetText(
                        "Owner: " ..
                        tostring(
                            entry.ownerName
                        ) ..
                        " | Market Cap: " ..
                        tostring(
                            company.marketCap
                            or 0
                        )
                    );

            end

            UI.CreateButton(group)
                .SetText(
                    "VIEW / TRADE COMPANY"
                )
                .SetOnClick(function()

                    ShowCompanyDetails(
                        parent,
                        game,
                        companyID
                    );

                end);

            UI.CreateLabel(group)
                .SetText(
                    "----------------------------------------"
                );

        end

    end

    searchInput.SetOnValueChanged(function()

        RenderCompanies();

    end);

    RenderCompanies();

end

function ShowCompanyDetails(
    parent,
    game,
    companyID
)

    local area =
        CreateContentArea(
            parent
        );

    local viewerMode = IsViewerMode(game);
    if viewerMode then
        ShowViewerModeNotice(area, "Viewer/reviewer mode: company information is visible, but personal buy/sell and owner controls require an active player.");
    end

    local data =
        Mod.PublicGameData
        or {};

    local economy =
        data.globalEconomy
        or {};

    local market =
        economy.market
        or {};

    local company =
        (
            market.companies
            or {}
        )[
            companyID
        ];

    if company == nil then

        UI.CreateLabel(area)
            .SetText(
                "Company not found."
            );

        return;
    end

UI.CreateButton(area)
    .SetText(
        "BACK TO MARKET"
    )
    .SetOnClick(function()

        ShowStockMarket(
            parent,
            game
        );

    end);

    local currentPrice =
        company.currentPrice
        or company.startingPrice
        or 0;

    local previousPrice =
        company.previousPrice
        or currentPrice;

    local changePercent =
        0;

    if previousPrice > 0 then

        changePercent =
            (
                (
                    currentPrice
                    - previousPrice
                )
                / previousPrice
            )
            * 100;

    end

    local companyLabel =
        UI.CreateLabel(area)
            .SetText(
                tostring(
                    company.name
                    or
                    "Unknown Company"
                )
            );

    companyLabel.SetColor(
        "#D4AF37"
    );

    UI.CreateLabel(area)
        .SetText(
            "----------------------------------------"
        );

    local statsRow1 =
        UI.CreateHorizontalLayoutGroup(
            area
        );

    UI.CreateLabel(statsRow1)
        .SetText(
            "Price: " ..
            tostring(currentPrice) ..
            " gold"
        )
        .SetFlexibleWidth(1);

    local changeLabel =
        UI.CreateLabel(statsRow1)
            .SetText(
                "Change: " ..
                string.format(
                    "%.1f%%",
                    changePercent
                )
            )
            .SetFlexibleWidth(1);

    if changePercent > 0 then

        changeLabel.SetColor(
            "#32CD32"
        );

    elseif changePercent < 0 then

        changeLabel.SetColor(
            "#FF4C4C"
        );

    end

    local statsRow2 =
        UI.CreateHorizontalLayoutGroup(
            area
        );

    UI.CreateLabel(statsRow2)
        .SetText(
            "Market Cap: " ..
            tostring(
                company.marketCap
                or 0
            )
        )
        .SetFlexibleWidth(1);

    UI.CreateLabel(statsRow2)
        .SetText(
            "Total Shares: " ..
            tostring(
                company.totalShares
                or 0
            )
        )
        .SetFlexibleWidth(1);

    local statsRow3 =
        UI.CreateHorizontalLayoutGroup(
            area
        );

    UI.CreateLabel(statsRow3)
        .SetText(
            "Available: " ..
            tostring(
                company.sharesAvailable
                or 0
            )
        )
        .SetFlexibleWidth(1);

    UI.CreateLabel(statsRow3)
        .SetText(
            "Strategy: " ..
            tostring(
                company.strategy
                or "Unknown"
            )
        )
        .SetFlexibleWidth(1);

    local displayedPrice=math.max(1,tonumber(currentPrice) or 1);
    local displayedDividend=math.max(0,tonumber(company.dividendPerShare) or 0);
    local localPlayerID=GetLocalPlayerID(game);
    local nation=(economy.nations or {})[localPlayerID] or {};
    local held=math.max(0,tonumber((nation.stockHoldings or {})[companyID]) or 0);
    local sample=held>0 and held or 10;
    UI.CreateLabel(area).SetText(string.format("Last dividend: %.2f Commerce/share (%.2f%% yield)",displayedDividend,100*displayedDividend/displayedPrice)).SetColor("#79D279");
    if displayedDividend>0 then
        UI.CreateLabel(area).SetText(string.format("If repeated: %d shares earn about %.2f Commerce over 5 turns.",sample,sample*displayedDividend*5)).SetColor("#BBBBBB");
    else
        UI.CreateLabel(area).SetText("No dividend recorded yet. Check after the next market update.").SetColor("#BBBBBB");
    end
    local confidence=tonumber(company.effectiveConfidence or company.confidence) or 50;
    local cardPenalty=tonumber(company.sanctionCardConfidencePenalty) or 0;
    local unPenalty=tonumber(company.unSanctionConfidencePenalty) or 0;
    UI.CreateLabel(area).SetText(string.format("Company confidence: %.0f/100",confidence)).SetColor("#BBBBBB");
    if cardPenalty>0 or unPenalty>0 then
        local reasons={};
        if cardPenalty>0 then reasons[#reasons+1]="Sanction Card −"..cardPenalty; end
        if unPenalty>0 then reasons[#reasons+1]="UN sanctions −"..unPenalty; end
        UI.CreateLabel(area).SetText(table.concat(reasons," | ").." confidence points").SetColor("#FF9696");
    end
    UI.CreateButton(area).SetText("HOW STOCKS WORK").SetOnClick(function() ShowHowItWorks(parent); end);

-- FLAGSHIP ACQUISITIONS
local ownerNation = (economy.nations or {})[company.ownerPlayerID] or {};
local currentTurn = economy.currentEconomyTurn or data.tradeTurn or 1;
local acquisitionPremium = tonumber(GetClientSetting("AcquisitionPremiumPercent",150)) or 150;
local estimatedAcquisitionPrice = math.max(1, math.floor(((tonumber(company.marketCap) or ((tonumber(company.currentPrice) or 1)*(tonumber(company.totalShares) or 100))) * acquisitionPremium / 100) + 0.5));
market.acquisitionOffers = market.acquisitionOffers or {};
local companyOffers = market.acquisitionOffers[companyID] or {};
local targetMarketCap = math.max(0,tonumber(company.marketCap) or ((tonumber(company.currentPrice) or 1)*(tonumber(company.totalShares) or 100)));
local totalSharesForAcquisition = math.max(1,tonumber(company.totalShares) or 100);
local activeCompanyCount=0; local activeMarketCapTotal=0; local targetMarketRank=1;
for _,peer in pairs(market.companies or {}) do
    if peer and peer.active==true and peer.delisted~=true and peer.status=="trading" then
        local peerCap=math.max(0,tonumber(peer.marketCap) or ((tonumber(peer.currentPrice) or 1)*(tonumber(peer.totalShares) or 100)));
        activeCompanyCount=activeCompanyCount+1;
        activeMarketCapTotal=activeMarketCapTotal+peerCap;
        if peerCap>targetMarketCap then targetMarketRank=targetMarketRank+1; end
    end
end
local averageActiveMarketCap=activeCompanyCount>0 and math.floor(activeMarketCapTotal/activeCompanyCount+0.5) or targetMarketCap;
local acquisitionEarningsRate=math.max(0,math.min(10,tonumber(GetClientSetting("AcquisitionDividendYieldPercent",5)) or 5));
local localTargetShares=math.max(0,tonumber((((economy.nations or {})[localPlayerID] or {}).stockHoldings or {})[companyID]) or 0);

UI.CreateLabel(area).SetText("VALUE COMPARISON").SetColor("#FFD166");
UI.CreateLabel(area).SetText("Market position: #"..tostring(targetMarketRank).." of "..tostring(activeCompanyCount).." | Active-company average: "..tostring(averageActiveMarketCap)).SetColor("#9CCBFF");
UI.CreateLabel(area).SetText("Estimated acquisition offer: "..tostring(estimatedAcquisitionPrice).." Commerce").SetColor("#FFB366");
local companyAcquisitionPool=tonumber(company.acquisitionDividendPool) or 0;
if companyAcquisitionPool>0 then UI.CreateLabel(area).SetText(string.format("Acquired businesses add %.2f Commerce/turn to the dividend pool.",companyAcquisitionPool)).SetColor("#79D279"); end

local function ShowAcquisitionImpact(buyerID,offerPrice,offerAssetValue)
    local finalPrice=math.max(1,math.floor(tonumber(offerPrice) or estimatedAcquisitionPrice));
    local payoutPerShare=finalPrice/totalSharesForAcquisition;
    UI.CreateLabel(area).SetText("TARGET INVESTORS").SetColor("#79D279");
    UI.CreateLabel(area).SetText("Estimated cash payout: "..string.format("%.2f",payoutPerShare).." Commerce per target share.").SetColor("#BBBBBB");
    if localTargetShares>0 then
        UI.CreateLabel(area).SetText("Your "..tostring(localTargetShares).." target shares: "..tostring(math.floor(payoutPerShare*localTargetShares)).." Commerce cash-out.").SetColor("#79D279");
    end
    if company.ownerPlayerID==localPlayerID then
        local paidToOtherShareholders=0;
        for holderID,holderNation in pairs(economy.nations or {}) do
            if holderID~=localPlayerID then
                local holderShares=math.max(0,tonumber(((holderNation.stockHoldings or {})[companyID])) or 0);
                paidToOtherShareholders=paidToOtherShareholders+math.floor(payoutPerShare*holderShares);
            end
        end
        local projectedSellerTotal=math.max(0,finalPrice-paidToOtherShareholders);
        UI.CreateLabel(area).SetText("SELLER SETTLEMENT").SetColor("#FFD166");
        UI.CreateLabel(area).SetText("Other shareholders: "..tostring(paidToOtherShareholders).." Commerce | Your projected total proceeds: "..tostring(projectedSellerTotal).." Commerce.").SetColor("#FFD166");
        UI.CreateLabel(area).SetText("Your total includes your own share cash-out plus the remaining company-sale value.").SetColor("#BBBBBB");
    end

    local buyerNation=(economy.nations or {})[buyerID] or {};
    local buyerCompanyID=buyerNation.flagshipCompanyID;
    local buyerCompany=buyerCompanyID and (market.companies or {})[buyerCompanyID] or nil;
    UI.CreateLabel(area).SetText("BUYER FLAGSHIP IMPACT").SetColor("#67D5FF");
    if buyerCompany and buyerCompany.active==true and buyerCompany.delisted~=true then
        local oldPrice=math.max(1,tonumber(buyerCompany.currentPrice or buyerCompany.startingPrice) or 1);
        local assetValue=math.max(0,tonumber(offerAssetValue) or targetMarketCap);
        local buyerShares=math.max(1,tonumber(buyerCompany.totalShares) or 100);
        local newPrice=math.max(1,math.floor(oldPrice+assetValue/buyerShares+0.5));
        local addedPool=assetValue*acquisitionEarningsRate/100;
        local extraPerShare=addedPool/buyerShares;
        local yourShares=math.max(0,tonumber((buyerNation.stockHoldings or {})[buyerCompanyID]) or 0);
        local gainPerShare=newPrice-oldPrice;
        local oldConfidence=math.max(0,math.min(100,tonumber(buyerCompany.confidence) or 50));
        local newConfidence=math.min(100,oldConfidence+8);
        UI.CreateLabel(area).SetText(tostring(buyerCompany.name or "Buyer flagship")..": "..tostring(oldPrice).." → "..tostring(newPrice).." per share ("..string.format("%.0f",assetValue).." acquired value / "..tostring(buyerShares).." shares).").SetColor("#67D5FF");
        UI.CreateLabel(area).SetText("Each existing buyer-flagship share gains about "..tostring(gainPerShare).." in displayed value; confidence "..tostring(oldConfidence).." → "..tostring(newConfidence)..". This is market value, not an immediate cash dividend.").SetColor("#BBBBBB");
        UI.CreateLabel(area).SetText("PURCHASE COST: "..tostring(finalPrice).." gold").SetColor("#FFB366");
        if buyerID==localPlayerID then
            local cash=tonumber(GetPlayerGold(game,buyerID)) or 0;
            UI.CreateLabel(area).SetText(cash>=finalPrice and ("Gold after purchase: "..tostring(cash-finalPrice)) or ("You need "..tostring(finalPrice-cash).." more gold.")).SetColor(cash>=finalPrice and "#79D279" or "#FF7B7B");
        end
        UI.CreateLabel(area).SetText("Added dividend pool: +"..string.format("%.2f",addedPool).." gold/turn").SetColor("#79D279");
        UI.CreateLabel(area).SetText("Business earnings rule: "..string.format("%.1f",acquisitionEarningsRate).."% of "..tostring(assetValue).." acquired value per turn. Generated business earnings; seller national income is unchanged.").SetColor("#BBBBBB");
        local oldDividend=math.max(0,tonumber(buyerCompany.dividendPerShare) or 0);
        UI.CreateLabel(area).SetText("BUYER INVESTORS: dividend/share "..string.format("%.2f",oldDividend).." → ~"..string.format("%.2f",oldDividend+extraPerShare).." gold/turn").SetColor("#79D279");
        UI.CreateLabel(area).SetText("10 shares: +"..string.format("%.2f",extraPerShare*10).." dividends/turn; +"..tostring(gainPerShare*10).." market value.").SetColor("#79D279");
        UI.CreateLabel(area).SetText("Buyer owns "..tostring(yourShares).." shares: +"..string.format("%.2f",yourShares*extraPerShare).." dividends/turn; +"..tostring(yourShares*gainPerShare).." market value.").SetColor("#79D279");
        if yourShares*extraPerShare>0 then UI.CreateLabel(area).SetText("Buyer dividend-only payback: ~"..tostring(math.ceil(finalPrice/(yourShares*extraPerShare))).." payments at unchanged holdings/rate.").SetColor("#FFD166"); end
        UI.CreateLabel(area).SetText("Extra dividends start at the next dividend processing. No separate +income payment. Unheld shares receive no payout. Fractions carry forward; base dividends and stock prices can change.").SetColor("#BBBBBB");

    else
        UI.CreateLabel(area).SetText(GetPlayerName(game,buyerID).." has no active flagship to receive the stock-price and confidence boost.").SetColor("#888888");
    end
end

UI.CreateLabel(area).SetText("----------------------------------------");
UI.CreateLabel(area).SetText("FLAGSHIP ACQUISITION").SetColor("#FFB366");

if company.ownerPlayerID == localPlayerID then
    local acceptOn = company.allowAcquisitionOffers == true;
    UI.CreateLabel(area).SetText("Acquisition Offers: "..(acceptOn and "ON" or "OFF")).SetColor(acceptOn and "#79D279" or "#FF7B7B");
    UI.CreateButton(area).SetText(acceptOn and "TURN ACQUISITION OFFERS OFF" or "TURN ACQUISITION OFFERS ON").SetInteractable(not viewerMode).SetOnClick(function()
        SafeSendGameCustomMessage(game,"Updating acquisition preference...",{type="toggleAcquisitionOffers",companyID=companyID},function(result)
            if result and result.message then UI.Alert(result.message); end
            ShowCompanyDetails(parent,game,companyID);
        end);
    end);
    local offerCount=0;
    for buyerID,offer in pairs(companyOffers) do
        if offer and offer.status=="pending" then
            offerCount=offerCount+1;
            UI.CreateLabel(area).SetText(GetPlayerName(game,buyerID).." | Offer: "..tostring(offer.price or 0).." Commerce").SetColor(GetPlayerUIColor(game,buyerID,"#FFFFFF"));
            local row=UI.CreateHorizontalLayoutGroup(area);
            UI.CreateButton(row).SetText("ACCEPT").SetFlexibleWidth(1).SetPreferredHeight(38).SetOnClick(function()
                SafeSendGameCustomMessage(game,"Accepting acquisition...",{type="acceptAcquisitionOffer",companyID=companyID,buyerID=buyerID},function(result)
                    if result and result.message then UI.Alert(result.message); end
                    ShowMarketsMenu(parent,game);
                end);
            end);
            UI.CreateButton(row).SetText("REJECT").SetFlexibleWidth(1).SetPreferredHeight(38).SetOnClick(function()
                SafeSendGameCustomMessage(game,"Rejecting acquisition...",{type="rejectAcquisitionOffer",companyID=companyID,buyerID=buyerID},function(result)
                    if result and result.message then UI.Alert(result.message); end
                    ShowCompanyDetails(parent,game,companyID);
                end);
            end);
            ShowAcquisitionImpact(buyerID,offer.price,offer.assetValue);
        end
    end
    if offerCount==0 then UI.CreateLabel(area).SetText("No pending acquisition offers.").SetColor("#888888"); end
elseif company.allowAcquisitionOffers == true then
    UI.CreateLabel(area).SetText("Estimated acquisition offer: "..tostring(estimatedAcquisitionPrice).." Commerce").SetColor("#FFD166");
    ShowAcquisitionImpact(localPlayerID,estimatedAcquisitionPrice);
    UI.CreateButton(area).SetText("MAKE ACQUISITION OFFER").SetInteractable(not viewerMode).SetOnClick(function()
        SafeSendGameCustomMessage(game,"Sending acquisition offer...",{type="makeAcquisitionOffer",companyID=companyID},function(result)
            if result and result.message then UI.Alert(result.message); end
            ShowCompanyDetails(parent,game,companyID);
        end);
    end);
else
    UI.CreateLabel(area).SetText("This flagship is not accepting acquisition offers.").SetColor("#888888");
end

-- ============================================
-- TRADE SHARES
-- ============================================

local yourNation =
    (
        economy.nations
        or {}
    )[
        GetLocalPlayerID(game)
    ]
    or {};

local yourShares =
    (
        yourNation.stockHoldings
        or {}
    )[
        companyID
    ]
    or 0;

local availableGold =
    GetPlayerGold(
        game,
        GetLocalPlayerID(game)
    );

UI.CreateLabel(area)
    .SetText(
        "----------------------------------------"
    );

UI.CreateLabel(area)
    .SetText(
        "TRADE SHARES"
    );

UI.CreateLabel(area)
    .SetText(
        "Available Gold: " ..
        tostring(availableGold) ..
        " | Your Shares: " ..
        tostring(yourShares)
    );

local selectedBuyShares =
    1;

local buyPreview =
    UI.CreateLabel(area);

local function UpdateBuyPreview()

    local availableShares =
        company.sharesAvailable
        or 0;

    if availableShares <= 0 then

        selectedBuyShares =
            0;

        buyPreview.SetText(
            "No public shares are currently available."
        );

        return;

    end

    selectedBuyShares =
        math.max(
            1,
            math.min(
                selectedBuyShares,
                availableShares
            )
        );

    buyPreview.SetText(
        "Buy " ..
        tostring(selectedBuyShares) ..
        " share(s) | Cost: " ..
        tostring(
            selectedBuyShares
            * currentPrice
        ) ..
        " gold"
    );

end

local buyButtons =
    UI.CreateHorizontalLayoutGroup(
        area
    );

UI.CreateButton(buyButtons)
    .SetText("-1")
    .SetFlexibleWidth(1)
    .SetOnClick(function()

        selectedBuyShares =
            math.max(
                1,
                selectedBuyShares - 1
            );

        UpdateBuyPreview();

    end);

UI.CreateButton(buyButtons)
    .SetText("+1")
    .SetFlexibleWidth(1)
    .SetOnClick(function()

        selectedBuyShares =
            selectedBuyShares + 1;

        UpdateBuyPreview();

    end);

UI.CreateButton(buyButtons)
    .SetText("+5")
    .SetFlexibleWidth(1)
    .SetOnClick(function()

        selectedBuyShares =
            selectedBuyShares + 5;

        UpdateBuyPreview();

    end);

local buyButton =
    UI.CreateButton(area)
        .SetText(
            "BUY SHARES"
        )
        .SetInteractable(
            (company.sharesAvailable or 0) > 0 and not viewerMode
        )
        .SetOnClick(function()

            if selectedBuyShares <= 0 then
                return;
            end

            SafeSendGameCustomMessage(game, 
                "Buying shares...",
                {
                    type = "buyStock",
                    companyID = companyID,
                    shares = selectedBuyShares
                },
                function(result)

                    if result ~= nil
                        and result.success == true
                    then

                        ShowCompanyDetails(
                            parent,
                            game,
                            companyID
                        );

                    elseif result ~= nil
                        and result.message ~= nil
                    then

                        UI.Alert(
                            tostring(
                                result.message
                            )
                        );

                    end

                end
            );

        end);

UpdateBuyPreview();

local protectedFounderShares =
    0;

if company.founderPlayerID == GetLocalPlayerID(game) then

    protectedFounderShares =
        company.founderShares
        or 0;

end

local sellableShares =
    math.max(
        0,
        yourShares
        - protectedFounderShares
    );

local selectedSellShares =
    sellableShares > 0
    and 1
    or 0;

local sellPreview =
    UI.CreateLabel(area);

local function UpdateSellPreview()

    if sellableShares <= 0 then

        selectedSellShares =
            0;

        sellPreview.SetText(
            "No sellable shares available."
        );

        return;

    end

    selectedSellShares =
        math.max(
            1,
            math.min(
                selectedSellShares,
                sellableShares
            )
        );

    sellPreview.SetText(
        "Sell " ..
        tostring(selectedSellShares) ..
        " share(s) | Value: " ..
        tostring(
            selectedSellShares
            * currentPrice
        ) ..
        " gold"
    );

end

local sellButtons =
    UI.CreateHorizontalLayoutGroup(
        area
    );

UI.CreateButton(sellButtons)
    .SetText("-1")
    .SetFlexibleWidth(1)
    .SetOnClick(function()

        selectedSellShares =
            math.max(
                1,
                selectedSellShares - 1
            );

        UpdateSellPreview();

    end);

UI.CreateButton(sellButtons)
    .SetText("+1")
    .SetFlexibleWidth(1)
    .SetOnClick(function()

        selectedSellShares =
            selectedSellShares + 1;

        UpdateSellPreview();

    end);

UI.CreateButton(sellButtons)
    .SetText("+5")
    .SetFlexibleWidth(1)
    .SetOnClick(function()

        selectedSellShares =
            selectedSellShares + 5;

        UpdateSellPreview();

    end);

UI.CreateButton(area)
    .SetText(
        "SELL SHARES"
    )
    .SetInteractable(
        sellableShares > 0 and not viewerMode
    )
    .SetOnClick(function()

        if selectedSellShares <= 0 then
            return;
        end

        SafeSendGameCustomMessage(game, 
            "Selling shares...",
            {
                type = "sellStock",
                companyID = companyID,
                shares = selectedSellShares
            },
            function(result)

                if result ~= nil
                    and result.success == true
                then

                    ShowCompanyDetails(
                        parent,
                        game,
                        companyID
                    );

                elseif result ~= nil
                    and result.message ~= nil
                then

                    UI.Alert(
                        tostring(
                            result.message
                        )
                    );

                end

            end
        );

    end);

UpdateSellPreview();

UI.CreateLabel(area)
    .SetText(
        "----------------------------------------"
    );

local ownerName =
    "Unknown";

if company.ownerPlayerID ~= nil
    and game.Game ~= nil
    and game.Game.Players ~= nil
    and game.Game.Players[
        company.ownerPlayerID
    ] ~= nil then

    ownerName =
        game.Game.Players[
            company.ownerPlayerID
        ].DisplayName(
            nil,
            false
        );

end

local ownerLabel =
    UI.CreateLabel(area)
        .SetText(
            "Owner Nation: " ..
            tostring(ownerName)
        );

ownerLabel.SetColor(
    "#D4AF37"
);

UI.CreateLabel(area)
    .SetText(
        "SHAREHOLDERS"
    );

local foundShareholder =
    false;

for playerID, nation
    in pairs(
        economy.nations
        or {}
    ) do

    local heldShares =
        (
            nation.stockHoldings
            or {}
        )[
            companyID
        ]
        or 0;

    if heldShares > 0 then

        foundShareholder =
            true;

        local playerName =
            "Unknown";

        if game.Game ~= nil
            and game.Game.Players ~= nil
            and game.Game.Players[
                playerID
            ] ~= nil then

            playerName =
                game.Game.Players[
                    playerID
                ].DisplayName(
                    nil,
                    false
                );

        end

        local ownershipPercent =
            0;

        if (
            company.totalShares
            or 0
        ) > 0 then

            ownershipPercent =
                (
                    heldShares
                    / company.totalShares
                )
                * 100;

        end

        UI.CreateLabel(area)
            .SetText(
                tostring(playerName) ..
                " | " ..
                tostring(heldShares) ..
                " shares | " ..
                string.format(
                    "%.1f%%",
                    ownershipPercent
                )
            );

    end
end

if not foundShareholder then

    UI.CreateLabel(area)
        .SetText(
            "No shareholders recorded."
        );

end

-- ============================================
-- FLAGSHIP OWNER CONTROLS
-- ============================================

if company.ownerPlayerID == GetLocalPlayerID(game)
    or company.founderPlayerID == GetLocalPlayerID(game)
then

    UI.CreateLabel(area)
        .SetText(
            "----------------------------------------"
        );

    UI.CreateLabel(area)
        .SetText(
            "FLAGSHIP OWNER CONTROLS"
        );

    UI.CreateLabel(area)
        .SetText(
            "Shares Available: "
            .. tostring(
                company.sharesAvailable
                or 0
            )
        );

    local currentTurn =
        economy.currentEconomyTurn
        or data.tradeTurn
        or 1;

    local lastIssueTurn =
    company.lastShareIssueTurn;

local cooldownRemaining =
    0;

if lastIssueTurn ~= nil then

    cooldownRemaining =
        math.max(
            0,
            5
            - (
                currentTurn
                - lastIssueTurn
            )
        );

end

    if cooldownRemaining > 0 then

        UI.CreateLabel(area)
            .SetText(
                "Share Issuance Cooldown: "
                .. tostring(
                    cooldownRemaining
                )
                .. " turn(s) remaining"
            );

    else

        UI.CreateLabel(area)
            .SetText(
                "Issue New Public Shares"
            );

        local function IssueShares(
            amount
        )

            SafeSendGameCustomMessage(game, 
                "Issuing new shares...",
                {
                    type =
                        "issueShares",

                    companyID =
                        companyID,

                    shares =
                        amount
                },
                function(result)

                    if result ~= nil
                        and result.success == true
                    then

                        ShowStockMarket(
                            parent,
                            game
                        );

                    end

                end
            );

        end

        local issueButtons =
            UI.CreateHorizontalLayoutGroup(
                area
            );

        UI.CreateButton(issueButtons)
            .SetText(
                "+10"
            )
            .SetFlexibleWidth(1)
            .SetOnClick(function()

                IssueShares(
                    10
                );

            end);

        UI.CreateButton(issueButtons)
            .SetText(
                "+25"
            )
            .SetFlexibleWidth(1)
            .SetOnClick(function()

                IssueShares(
                    25
                );

            end);

        UI.CreateButton(issueButtons)
            .SetText(
                "+50"
            )
            .SetFlexibleWidth(1)
            .SetOnClick(function()

                IssueShares(
                    50
                );

            end);

        UI.CreateLabel(area)
            .SetText(
                "Issuing shares dilutes existing ownership percentages."
            );

    end

end

UI.CreateLabel(area)
    .SetText(
        "----------------------------------------"
    );

UI.CreateLabel(area)
    .SetText(
        "YOUR POSITION"
    );

local yourCostBasis =
    (
        yourNation.stockCostBasis
        or {}
    )[
        companyID
    ]
    or 0;

local yourPositionValue =
    yourShares
    * currentPrice;
local averageCost =
    0;

if yourShares > 0 then

    averageCost =
        yourCostBasis
        / yourShares;

end
local unrealizedProfit =
    yourPositionValue
    - yourCostBasis;

UI.CreateLabel(area)
    .SetText(
        "Shares Owned: " ..
        tostring(yourShares)
    );

UI.CreateLabel(area)
    .SetText(
        "Position Value: " ..
        tostring(yourPositionValue) ..
        " gold"
    );

UI.CreateLabel(area)
    .SetText(
        "Cost Basis: " ..
        tostring(yourCostBasis) ..
        " gold"
    );
UI.CreateLabel(area)
    .SetText(
        "Average Cost: " ..
        string.format(
            "%.2f",
            averageCost
        ) ..
        " gold/share"
    );

local profitLabel =
    UI.CreateLabel(area)
        .SetText(
            "Unrealized P/L: " ..
            tostring(unrealizedProfit) ..
            " gold"
        );

if unrealizedProfit > 0 then

    profitLabel.SetColor(
        "#32CD32"
    );

elseif unrealizedProfit < 0 then

    profitLabel.SetColor(
        "#FF4C4C"
    );

end

UI.CreateLabel(area)
    .SetText(
        "----------------------------------------"
    );

UI.CreateLabel(area)
    .SetText(
        "PRICE HISTORY"
    );

local history =
    company.priceHistory
    or {};

if #history == 0 then

    UI.CreateLabel(area)
        .SetText(
            "No price history available yet."
        );

else

    local startIndex =
        math.max(
            1,
            #history - 9
        );

    local previousHistoryPrice =
        nil;

    for index = startIndex, #history do

        local entry =
            history[index];

        local historyPrice =
            entry.price
            or 0;

        local historyLabel =
            UI.CreateLabel(area)
                .SetText(
                    "Turn " ..
                    tostring(
                        entry.turn
                        or "?"
                    ) ..
                    " | " ..
                    tostring(
                        historyPrice
                    ) ..
                    " gold"
                );

        if previousHistoryPrice ~= nil then

            if historyPrice > previousHistoryPrice then

                historyLabel.SetColor(
                    "#32CD32"
                );

            elseif historyPrice < previousHistoryPrice then

                historyLabel.SetColor(
                    "#FF4C4C"
                );

            end

        else

            historyLabel.SetColor(
                "#D4AF37"
            );

        end

        previousHistoryPrice =
            historyPrice;

    end

end
local sparkline =
    "";

if #history > 0 then

    local startIndex =
        math.max(
            1,
            #history - 9
        );

    for index = startIndex, #history do

        local entry =
            history[index];

        local historyPrice =
            entry.price
            or 0;

        local previousPrice =
            historyPrice;

        if index > startIndex then

            previousPrice =
                history[
                    index - 1
                ].price
                or historyPrice;

        end

        if historyPrice > previousPrice then

            sparkline =
                sparkline ..
                "▲ ";

        elseif historyPrice < previousPrice then

            sparkline =
                sparkline ..
                "▼ ";

        else

            sparkline =
                sparkline ..
                "● ";

        end

    end

end

local trendGroup =
    UI.CreateHorizontalLayoutGroup(
        area
    );

UI.CreateLabel(trendGroup)
    .SetText(
        "Trend: "
    );

local startIndex =
    math.max(
        1,
        #history - 9
    );

for index = startIndex, #history do

    local entry =
        history[index];

    local historyPrice =
        entry.price
        or 0;

    local symbol =
        "●";

    local symbolColor =
        "#D4AF37";

    if index > startIndex then

        local previousPrice =
            history[
                index - 1
            ].price
            or historyPrice;

        if historyPrice > previousPrice then

            symbol =
                "▲";

            symbolColor =
                "#32CD32";

        elseif historyPrice < previousPrice then

            symbol =
                "▼";

            symbolColor =
                "#FF4C4C";

        end

    end

    local symbolLabel =
        UI.CreateLabel(
            trendGroup
        )
            .SetText(
                symbol
            );

    symbolLabel.SetColor(
        symbolColor
    );

end

end

function ShowStockPortfolio(
    parent,
    game
)

    local area =
        CreateContentArea(
            parent
        );

    local data =
        Mod.PublicGameData
        or {};

    if data.globalEconomy == nil then

    UI.CreateLabel(area)
        .SetText(
            "Portfolio data is still initializing. Please check again after the economy updates."
        );

    return;

end

    local economy =
        data.globalEconomy
        or {};

    if IsViewerMode(game) then
        UI.CreateLabel(area).SetText("STOCK PORTFOLIO");
        ShowViewerModeNotice(area, "Portfolio unavailable in viewer/reviewer mode because no active player is associated with this view.");
        UI.CreateButton(area).SetText("BACK TO MARKET").SetOnClick(function()
            ShowStockMarket(parent, game);
        end);
        return;
    end
    
    if economy.nations == nil
    or economy.market == nil
then

    UI.CreateLabel(area)
        .SetText(
            "Portfolio data is still initializing."
        );

    return;

end

    local nation =
        (
            economy.nations
            or {}
        )[
            GetLocalPlayerID(game)
        ]
        or {};

    local market =
        economy.market
        or {};

    local totalValue =
        0;

    local totalCostBasis =
        0;

    UI.CreateLabel(area)
        .SetText(
            "STOCK PORTFOLIO"
        );

    UI.CreateButton(area)
    .SetText(
        "BACK TO MARKET"
    )
    .SetOnClick(function()

        ShowStockMarket(
            parent,
            game
        );

    end);

    UI.CreateButton(area).SetText("Browse player portfolios").SetOnClick(function() ShowDiplomacyMenu(parent,game); end);

    for companyID, shares
        in pairs(
            nation.stockHoldings
            or {}
        ) do

        if shares > 0 then

            local company =
                (
                    market.companies
                    or {}
                )[
                    companyID
                ];

            if company ~= nil then

                local price =
                    company.currentPrice
                    or company.startingPrice
                    or 0;

                local positionValue =
                    shares
                    * price;

                local costBasis =
                    (
                        nation.stockCostBasis
                        or {}
                    )[
                        companyID
                    ]
                    or 0;

                local profit =
                    positionValue
                    - costBasis;

                totalValue =
                    totalValue
                    + positionValue;

                totalCostBasis =
                    totalCostBasis
                    + costBasis;

                local companyLabel =
                    UI.CreateLabel(area)
                        .SetText(
                            tostring(
                                company.name
                                or
                                "Unknown Company"
                            )
                        );

                companyLabel.SetColor(
                    "#D4AF37"
                );

                UI.CreateLabel(area)
                    .SetText(
                        "Shares: " ..
                        tostring(shares) ..
                        " | Value: " ..
                        tostring(positionValue) ..
                        " commerce"
                    );

                local profitLabel =
                    UI.CreateLabel(area)
                        .SetText(
                            "Unrealized P/L: " ..
                            tostring(profit) ..
                            " commerce"
                        );

                if profit > 0 then

                    profitLabel.SetColor(
                        "#32CD32"
                    );

                elseif profit < 0 then

                    profitLabel.SetColor(
                        "#FF4C4C"
                    );

                end

                UI.CreateLabel(area)
                    .SetText(
                        "----------------------------------------"
                    );

            end
        end
    end

-- =========================================
-- GLOBAL MARKET ETF POSITION
-- =========================================

local etf =
    market.etf
    or {};

local etfShares =
    nation.etfShares
    or 0;

local etfPrice =
    etf.currentPrice
    or etf.startingPrice
    or 100;

local etfValue =
    etfShares
    * etfPrice;

local etfCostBasis =
    nation.etfCostBasis
    or 0;

local etfProfit =
    etfValue
    - etfCostBasis;


if etfShares > 0 then

    UI.CreateLabel(area)
        .SetText(
            "GLOBAL MARKET ETF"
        )
        .SetColor(
            "#D4AF37"
        );

    UI.CreateLabel(area)
        .SetText(
            "Shares: " ..
            tostring(
                etfShares
            ) ..
            " | Value: " ..
            string.format(
                "%.2f",
                etfValue
            ) ..
            " gold"
        );

    local etfProfitLabel =
        UI.CreateLabel(area)
            .SetText(
                "Unrealized P/L: " ..
                string.format(
                    "%.2f",
                    etfProfit
                ) ..
                " gold"
            );

    if etfProfit > 0 then

        etfProfitLabel.SetColor(
            "#32CD32"
        );

    elseif etfProfit < 0 then

        etfProfitLabel.SetColor(
            "#FF4C4C"
        );

    end

    UI.CreateLabel(area)
        .SetText(
            "ETF Dividends Received: " ..
            tostring(
                nation.etfDividendsReceived
                or 0
            ) ..
            " gold"
        );

    UI.CreateLabel(area)
        .SetText(
            "Realized ETF Profit: " ..
            string.format(
                "%.2f",
                nation.realizedETFProfit
                or 0
            ) ..
            " gold"
        );

    UI.CreateLabel(area)
        .SetText(
            "----------------------------------------"
        );

end


-- Include ETF in overall portfolio totals

totalValue =
    totalValue
    + etfValue;

totalCostBasis =
    totalCostBasis
    + etfCostBasis;

    local totalProfit =
        totalValue
        - totalCostBasis;

    UI.CreateLabel(area)
        .SetText(
            "TOTAL PORTFOLIO VALUE: " ..
            tostring(totalValue) ..
            " gold"
        );

    UI.CreateLabel(area)
        .SetText(
            "TOTAL COST BASIS: " ..
            tostring(totalCostBasis) ..
            " gold"
        );

    local totalProfitLabel =
        UI.CreateLabel(area)
            .SetText(
                "TOTAL UNREALIZED P/L: " ..
                tostring(totalProfit) ..
                " gold"
            );

    if totalProfit > 0 then

        totalProfitLabel.SetColor(
            "#32CD32"
        );

    elseif totalProfit < 0 then

        totalProfitLabel.SetColor(
            "#FF4C4C"
        );

    end

    UI.CreateLabel(area)
        .SetText(
            "Realized Profit: " ..
            tostring(
                nation.realizedStockProfit
                or 0
            ) ..
            " gold"
        );

    UI.CreateLabel(area)
        .SetText(
            "Dividends Received: " ..
            tostring(
                nation.dividendsReceived
                or 0
            ) ..
            " gold"
        );

end


local function ShowTopETFHoldingList(area,market)
    UI.CreateLabel(area).SetText("TOP 5 ETF HOLDINGS").SetColor("#D4AF37");
    local etf=market.etf or {};
    local shown=0;
    for _,id in ipairs(etf.memberCompanyIDs or {}) do
        local company=(market.companies or {})[id];
        if company and company.active~=false and not company.delisted and company.status=="trading" then
            shown=shown+1;
            UI.CreateLabel(area).SetText(string.format("%d. %s | %.2f Commerce/share",shown,tostring(company.name or ("Company "..id)),tonumber(company.currentPrice or company.startingPrice) or 0));
            if shown>=5 then break; end
        end
    end
    if shown==0 then UI.CreateLabel(area).SetText("The Global Market ETF has no active holdings yet.").SetColor("#888888"); end
end

function ShowMarketOverview(
    parent,
    game
)

    local area =
        CreateContentArea(
            parent
        );

    local data =
        Mod.PublicGameData
        or {};

    local economy =
        data.globalEconomy
        or {};

    local market =
        economy.market
        or {};

    local companies =
        market.companies
        or {};

    UI.CreateLabel(area)
        .SetText(
            "MARKET OVERVIEW"
        );

    UI.CreateButton(area)
        .SetText(
            "BACK TO MARKET"
        )
        .SetOnClick(function()

            ShowStockMarket(
                parent,
                game
            );

        end);

    UI.CreateLabel(area)
        .SetText(
            "----------------------------------------"
        );

    local ourNation=GetOurNationState(game);
    if ourNation~=nil and ourNation.setupComplete==true then
        local live=GetPolicyPreviewData(game,ourNation.taxPolicy,ourNation.ideology,ourNation.economicStrategy,ourNation.companyStrategy);
        local function sg(v,suf) return (v>0 and "+" or "")..tostring(v)..(suf or ""); end
        UI.CreateLabel(area).SetText("YOUR LIVE POLICY IMPACT").SetColor("#FFFFFF");
        UI.CreateLabel(area).SetText("Commerce: "..tostring(live.currentCommerce).." -> "..tostring(live.projectedCommerce).." /turn | "..sg(live.commerce,"%")).SetColor(live.commerce>=0 and "#79D279" or "#FF7B7B");
        UI.CreateLabel(area).SetText("Stock price: "..string.format("%.2f",live.currentPrice).." | example +5.00% move: "..string.format("%.2f",live.baseMarketPrice).." -> "..string.format("%.2f",live.modifiedMarketPrice).." | Market "..sg(live.market,"%")).SetColor(live.market>=0 and "#67D5FF" or "#FF7B7B");
        UI.CreateLabel(area).SetText("Investment example: 100 at 25% base return | payout "..string.format("%.2f",100+live.baseInvestmentReturn).." -> "..string.format("%.2f",100+live.modifiedInvestmentReturn).." | "..sg(live.investment,"%")).SetColor(live.investment>=0 and "#D98CFF" or "#FF7B7B");
        UI.CreateLabel(area).SetText("Recruiter Level "..tostring(live.recruiterLevel).." example: "..tostring(live.recruiterBaseOutput).." -> "..tostring(live.recruiterOutput).." armies/turn | Ideology "..sg(live.recruiterModifier,"%")).SetColor(live.recruiterModifier>=0 and "#FFB366" or "#FF7B7B");
        UI.CreateLabel(area).SetText("Stock movement still changes with live income, trading demand, confidence, and random volatility.").SetColor("#AAAAAA");
        UI.CreateLabel(area).SetText("----------------------------------------");
    end

    local topGainer =
        nil;

    local topLoser =
        nil;

    local largestCompany =
        nil;

    local mostTradedCompany =
    nil;

local mostTradedVolume =
    -1;

    local topGainPercent =
        nil;

    local topLossPercent =
        nil;

    for _, company
        in pairs(companies) do

        if company.active == true
            and company.delisted ~= true then

            local currentPrice =
                company.currentPrice
                or company.startingPrice
                or 0;

            local previousPrice =
                company.previousPrice
                or currentPrice;

            local changePercent =
                0;

            if previousPrice > 0 then

                changePercent =
                    (
                        (
                            currentPrice
                            - previousPrice
                        )
                        / previousPrice
                    )
                    * 100;

            end

            if topGainPercent == nil
                or changePercent > topGainPercent then

                topGainPercent =
                    changePercent;

                topGainer =
                    company;

            end

            if topLossPercent == nil
                or changePercent < topLossPercent then

                topLossPercent =
                    changePercent;

                topLoser =
                    company;

            end

            if largestCompany == nil
                or (
                    company.marketCap
                    or 0
                ) > (
                    largestCompany.marketCap
                    or 0
                ) then

                largestCompany =
                    company;

end
            local tradeVolume =
    company.lastTurnVolume
    or 0;

if mostTradedCompany == nil
    or tradeVolume > mostTradedVolume then

    mostTradedVolume =
        tradeVolume;

    mostTradedCompany =
        company;

end
            end
        end

    UI.CreateLabel(area)
        .SetText(
            "MARKET LEADERS"
        );

    if topGainer ~= nil then

        local gainerLabel =
            UI.CreateLabel(area)
                .SetText(
                    "Top Gainer: " ..
                    tostring(
                        topGainer.name
                    ) ..
                    " | +" ..
                    string.format(
                        "%.1f%%",
                        topGainPercent
                    )
                );

        gainerLabel.SetColor(
            "#32CD32"
        );

    end

    if topLoser ~= nil then

        local loserLabel =
            UI.CreateLabel(area)
                .SetText(
                    "Top Loser: " ..
                    tostring(
                        topLoser.name
                    ) ..
                    " | " ..
                    string.format(
                        "%.1f%%",
                        topLossPercent
                    )
                );

        loserLabel.SetColor(
            "#FF4C4C"
        );

    end

    if largestCompany ~= nil then

        local largestLabel =
            UI.CreateLabel(area)
                .SetText(
                    "Largest Market Cap: " ..
                    tostring(
                        largestCompany.name
                    ) ..
                    " | " ..
                    tostring(
                        largestCompany.marketCap
                        or 0
                    ) ..
                    " commerce"
                );

        largestLabel.SetColor(
            "#D4AF37"
        );

    end

if mostTradedCompany ~= nil
    and mostTradedVolume >= 0 then

    local mostTradedLabel =
        UI.CreateLabel(area)
            .SetText(
                "Most Traded: " ..
                tostring(
                    mostTradedCompany.name
                ) ..
                " | " ..
                tostring(
                    mostTradedVolume
                ) ..
                " shares"
            );

    mostTradedLabel.SetColor(
        "#D4AF37"
    );

end
UI.CreateLabel(area).SetText("----------------------------------------");
UI.CreateLabel(area).SetText("STOCK RANKINGS").SetColor("#FFFFFF");

local rankedMoves = {};
for _, company in pairs(companies) do
    if company.active == true and company.delisted ~= true then
        local cp = company.currentPrice or company.startingPrice or 1;
        local pp = company.previousPrice or cp;
        local pct = pp > 0 and ((cp - pp) / pp * 100) or 0;
        table.insert(rankedMoves, {company=company, pct=pct});
    end
end
table.sort(rankedMoves, function(a,b) return a.pct > b.pct; end);

UI.CreateLabel(area).SetText("TOP 5 GROWTH STOCKS").SetColor("#32CD32");
for i=1,math.min(5,#rankedMoves) do
    local entry = rankedMoves[i];
    local company = entry.company;
    local ownerNation = (economy.nations or {})[company.ownerPlayerID] or {};
    UI.CreateLabel(area).SetText(
        tostring(i) .. ". " .. tostring(company.name or "Company") ..
        " | " .. string.format("%+.1f%%", entry.pct) ..
        " | Price " .. string.format("%.2f",tonumber(company.currentPrice or company.startingPrice) or 0) ..
        " | Confidence " .. tostring(math.floor((company.effectiveConfidence or company.confidence or 50)+0.5)) .. "%" ..
        " | Unrest " .. tostring(math.floor((ownerNation.resourceUnrest or 0)+0.5))
    );
end

local rankedDividends={};
for _,company in pairs(companies) do
    if company.active==true and company.delisted~=true then
        local price=math.max(0.01,tonumber(company.currentPrice or company.startingPrice) or 0.01);
        local dividend=math.max(0,tonumber(company.dividendPerShare) or 0);
        table.insert(rankedDividends,{company=company,dividend=dividend,yield=(dividend/price)*100});
    end
end
table.sort(rankedDividends,function(a,b)
    if a.dividend==b.dividend then return a.yield>b.yield; end
    return a.dividend>b.dividend;
end);
UI.CreateLabel(area).SetText("TOP 5 DIVIDEND STOCKS").SetColor("#79D279");
if #rankedDividends==0 then UI.CreateLabel(area).SetText("No active dividend stocks yet.").SetColor("#888888"); end
for i=1,math.min(5,#rankedDividends) do
    local entry=rankedDividends[i]; local company=entry.company;
    UI.CreateLabel(area).SetText(
        tostring(i)..". "..tostring(company.name or "Company")..
        " | "..string.format("%.2f",entry.dividend).." Commerce/share"..
        " | Yield "..string.format("%.2f%%",entry.yield)..
        " | Total paid "..tostring(company.totalDividendsPaid or 0)
    ).SetColor(entry.dividend>0 and "#79D279" or "#BBBBBB");
end

UI.CreateLabel(area).SetText("TOP 5 DOWNTREND STOCKS").SetColor("#FF4C4C");
for offset=0,math.min(4,#rankedMoves-1) do
    local entry = rankedMoves[#rankedMoves-offset];
    local company = entry.company;
    local ownerNation = (economy.nations or {})[company.ownerPlayerID] or {};
    UI.CreateLabel(area).SetText(
        tostring(offset+1) .. ". " .. tostring(company.name or "Company") ..
        " | " .. string.format("%+.1f%%", entry.pct) ..
        " | Confidence " .. tostring(math.floor((company.effectiveConfidence or company.confidence or 50)+0.5)) .. "%" ..
        " | Unrest " .. tostring(math.floor((ownerNation.resourceUnrest or 0)+0.5))
    );
end

-- =========================================
-- GLOBAL MARKET ETF OVERVIEW
-- =========================================

local etf =
    market.etf
    or {};

local etfPrice =
    etf.currentPrice
    or etf.startingPrice
    or 100;

local etfPreviousPrice =
    etf.previousPrice
    or etfPrice;

local etfChangePercent =
    0;

if etfPreviousPrice > 0 then

    etfChangePercent =
        (
            etfPrice
            - etfPreviousPrice
        )
        / etfPreviousPrice
        * 100;

end


UI.CreateLabel(area)
    .SetText(
        "----------------------------------------"
    );

local etfTitle =
    UI.CreateLabel(area)
        .SetText(
            "GLOBAL MARKET ETF"
        );

etfTitle.SetColor(
    "#D4AF37"
);


UI.CreateLabel(area)
    .SetText(
        "Price: " ..
        string.format(
            "%.2f",
            etfPrice
        ) ..
        " Commerce"
    );


local etfChangeLabel =
    UI.CreateLabel(area)
        .SetText(
            "Turn Change: " ..
            string.format(
                "%.2f%%",
                etfChangePercent
            )
        );

if etfChangePercent > 0 then

    etfChangeLabel.SetColor(
        "#32CD32"
    );

elseif etfChangePercent < 0 then

    etfChangeLabel.SetColor(
        "#FF4C4C"
    );

end


UI.CreateLabel(area)
    .SetText(
        "ETF Members: " ..
        tostring(
            #(
                etf.memberCompanyIDs
                or {}
            )
        )
    );

ShowTopETFHoldingList(area,market);

end

function ShowMarketNewsLegacy(
    parent,
    game
)

    local area =
        CreateContentArea(
            parent
        );

    local data =
        Mod.PublicGameData
        or {};

    local economy =
        data.globalEconomy
        or {};

    local market =
        economy.market
        or {};

    local news =
        market.news
        or {};

    UI.CreateLabel(area)
        .SetText(
            "MARKET NEWS"
        );

    UI.CreateButton(area)
        .SetText(
            "BACK TO MARKET"
        )
        .SetOnClick(function()

            ShowStockMarket(
                parent,
                game
            );

        end);

    UI.CreateLabel(area)
        .SetText(
            "----------------------------------------"
        );

    if #news == 0 then

        UI.CreateLabel(area)
            .SetText(
                "No major market news yet."
            );

        return;
    end

    local startIndex =
        math.max(
            1,
            #news - 14
        );

    for index = #news, startIndex, -1 do

        local entry =
            news[index];

        local headline =
            UI.CreateLabel(area)
                .SetText(
                    "Turn " ..
                    tostring(
                        entry.turn
                        or "?"
                    ) ..
                    " | " ..
                    tostring(
                        entry.message
                        or
                        "Market update."
                    )
                );

        if entry.type == "war_bond" then

            headline.SetColor(
                "#D4AF37"
            );

        elseif entry.type == "stock_split" then

            headline.SetColor(
                "#D4AF37"
            );

        elseif entry.type == "dividend" then

            headline.SetColor(
                "#32CD32"
            );

        elseif entry.type == "etf_rebalance" then

    headline.SetColor(
        "#D4AF37"
    );

elseif entry.type == "etf_dividend" or entry.type == "etf_bonus" then

    headline.SetColor(
        "#32CD32"
    );

        elseif entry.type == "major_move" then

            local message =
                string.lower(
                    tostring(
                        entry.message
                        or ""
                    )
                );

            if string.find(
                message,
                "fell"
            ) then

                headline.SetColor(
                    "#FF4C4C"
                );

            else

                headline.SetColor(
                    "#32CD32"
                );

            end

        end

    end

end

function ShowMarketNews(parent,game)
    local area=CreateContentArea(parent);
    local data=Mod.PublicGameData or {};
    local economy=data.globalEconomy or {};
    local market=economy.market or {};

    UI.CreateLabel(area).SetText("MARKET & GLOBAL ECONOMY NEWS").SetColor("#67D5FF");
    UI.CreateLabel(area).SetText("Acquisitions, stock events, dividends, trade, investments, and global economic activity in one feed.").SetColor("#BBBBBB");
    UI.CreateButton(area).SetText("BACK TO MARKET").SetOnClick(function() ShowMarketsMenu(parent,game); end);

    local filters={{"ALL","ALL"},{"BIG EVENTS","BIG"},{"STOCKS","STOCKS"},{"DIVIDENDS","DIVIDENDS"},{"GLOBAL ECONOMY","GLOBAL"}};
    local filterRow=nil;
    for index,item in ipairs(filters) do
        if (index-1)%2==0 then filterRow=UI.CreateHorizontalLayoutGroup(area); end
        local label,value=item[1],item[2];
        UI.CreateButton(filterRow).SetText((MarketNewsFilter==value and "▶ " or "")..label).SetFlexibleWidth(1).SetPreferredHeight(38).SetOnClick(function()
            MarketNewsFilter=value; ShowMarketNews(parent,game);
        end);
    end
    UI.CreateLabel(area).SetText("----------------------------------------");

    local combined={}; local seen={}; local sequence=0;
    local labels={acquisition="ACQUISITION",stock_split="STOCK SPLIT",etf_rebalance="ETF REBALANCE",war_bond="WAR BOND",major_move="PRICE MOVE",dividend="DIVIDEND",etf_dividend="ETF DIVIDEND",etf_bonus="ETF BONUS"};
    local function addEntry(turn,eventType,message,category,color,priority)
        local key=tostring(turn).."|"..tostring(message);
        if seen[key] then return; end
        seen[key]=true; sequence=sequence+1;
        table.insert(combined,{turn=tonumber(turn) or 0,eventType=tostring(eventType or "update"),message=tostring(message or "Economic update."),category=category or "GLOBAL",color=color or "#BBBBBB",priority=priority or 1,sequence=sequence});
    end
    for _,entry in ipairs(market.news or {}) do
        local typ=tostring(entry.type or "market_update");
        local category="STOCKS"; local color="#62B6FF"; local priority=2;
        if typ=="acquisition" then category="BIG"; color="#FFB347"; priority=5;
        elseif typ=="stock_split" or typ=="etf_rebalance" or typ=="war_bond" then category="BIG"; color="#D4AF37"; priority=4;
        elseif typ=="dividend" or typ=="etf_dividend" or typ=="etf_bonus" then category="DIVIDENDS"; color="#79D279"; priority=3;
        elseif typ=="major_move" then category="STOCKS"; priority=3; color=string.find(string.lower(tostring(entry.message or "")),"fell",1,true) and "#FF7B7B" or "#32CD32"; end
        addEntry(entry.turn,typ,entry.message,category,color,priority);
    end
    for _,entry in ipairs(data.tradeHistory or {}) do
        local typ=tostring(entry.type or "economic_update");
        local category=GetEventCategory(typ);
        local label=(category=="investments" or category=="success" or category=="failed") and "INVESTMENT" or (category=="ai" and "AI ECONOMY" or "TRADE");
        local color=(category=="success" and "#79D279") or (category=="failed" and "#FF7B7B") or (category=="investments" and "#D995FF") or "#81C784";
        addEntry(entry.turn,label,entry.message,"GLOBAL",color,2);
    end
    for _,entry in ipairs(economy.worldEvents or {}) do
        addEntry(entry.turn,entry.type or "WORLD EVENT",entry.headline or entry.message,"GLOBAL","#9CCBFF",2);
    end
    table.sort(combined,function(a,b)
        if a.turn==b.turn then if a.priority==b.priority then return a.sequence>b.sequence; end; return a.priority>b.priority; end
        return a.turn>b.turn;
    end);

    local shown=0;
    for _,entry in ipairs(combined) do
        local passes=MarketNewsFilter=="ALL" or entry.category==MarketNewsFilter;
        if passes and shown<25 then
            local typeLabel=labels[entry.eventType] or string.upper(string.gsub(entry.eventType,"_"," "));
            UI.CreateLabel(area).SetText("TURN "..tostring(entry.turn).." | "..typeLabel).SetColor(entry.color);
            UI.CreateLabel(area).SetText(entry.message).SetColor("#DDDDDD");
            UI.CreateLabel(area).SetText("----------------------------------------").SetColor("#444444");
            shown=shown+1;
        end
    end
    if shown==0 then UI.CreateLabel(area).SetText("No news matches this category yet.").SetColor("#888888"); end
end

function ShowMarketETF(
    parent,
    game
)

    local area =
        CreateContentArea(
            parent
        );

    local viewerMode = IsViewerMode(game);
    if viewerMode then
        ShowViewerModeNotice(area, "Viewer/reviewer mode: ETF information is visible, but personal ETF and War Bond transactions require an active player.");
    end

    local data =
        Mod.PublicGameData
        or {};

    local economy =
        data.globalEconomy
        or {};

    local market =
        economy.market
        or {};

    local etf =
        market.etf
        or {};

    local nation =
        (
            economy.nations
            and economy.nations[
                GetLocalPlayerID(game)
            ]
        )
        or {};


    -- =========================================
    -- HEADER
    -- =========================================

    UI.CreateLabel(area)
        .SetText(
            etf.name
            or "GLOBAL MARKET ETF"
        )
        .SetColor(
            "#D4AF37"
        );

    UI.CreateButton(area)
        .SetText(
            "BACK TO MARKETS"
        )
        .SetOnClick(function()

            ShowMarketsMenu(
                parent,
                game
            );

        end);

    UI.CreateLabel(area)
        .SetText(
            "----------------------------------------"
        );


    -- =========================================
    -- ETF PRICE
    -- =========================================

    local currentPrice =
        etf.currentPrice
        or 100;

    local previousPrice =
        etf.previousPrice
        or currentPrice;

    local changePercent =
        0;

    if previousPrice > 0 then

        changePercent =
            (
                currentPrice
                - previousPrice
            )
            / previousPrice
            * 100;

    end

    UI.CreateLabel(area)
        .SetText(
            "ETF Price: " ..
            string.format(
                "%.2f",
                currentPrice
            ) ..
            " Commerce"
        );

    local changeLabel =
        UI.CreateLabel(area)
            .SetText(
                "Turn Change: " ..
                string.format(
                    "%.2f%%",
                    changePercent
                )
            );

    if changePercent > 0 then

        changeLabel.SetColor(
            "#32CD32"
        );

    elseif changePercent < 0 then

        changeLabel.SetColor(
            "#FF4C4C"
        );

    end

    UI.CreateLabel(area)
        .SetText(
            "Shares Available: " ..
            tostring(
                etf.sharesAvailable
                or 0
            )
        );

    UI.CreateLabel(area)
    .SetText(
        "Dividend / Share: " ..
        string.format(
            "%.2f",
            etf.dividendPerShare
            or 0
        ) ..
        " Commerce"
    );

UI.CreateLabel(area)
    .SetText(
        "Total ETF Dividends Paid: " ..
        tostring(
            etf.totalDividendsPaid
            or 0
        ) ..
        " Commerce"
    );

    local currentTurn = economy.currentEconomyTurn or data.tradeTurn or 0;
    local lastRebalance = etf.lastRebalanceTurn or 0;
    local turnsUntil = math.max(0, 5 - (currentTurn - lastRebalance));
    UI.CreateLabel(area).SetText(
        "ETF Rebalance: every 5 turns | Next in " .. tostring(turnsUntil) .. " turn(s)"
    );
    UI.CreateLabel(area).SetText(
        "Your ETF 5-Turn Bonus This Cycle: +" .. tostring(nation.etfBonusThisTurn or 0) ..
        " Commerce | Lifetime ETF Rebalance Bonuses: " .. tostring(nation.etfRebalanceBonusesReceived or 0)
    );

    -- =========================================
    -- ETF MEMBERS
    -- =========================================

    UI.CreateLabel(area)
        .SetText(
            ""
        );

    ShowTopETFHoldingList(area,market);


    -- War Bonds removed from United Frontier. Markets now focus on flagship stocks, ETF and investments.

    -- =========================================
    -- PLAYER ETF POSITION
    -- =========================================

    UI.CreateLabel(area)
        .SetText(
            ""
        );

    UI.CreateLabel(area)
        .SetText(
            "YOUR ETF POSITION"
        );

    local ownedShares =
        nation.etfShares
        or 0;

    local costBasis =
        nation.etfCostBasis
        or 0;

    local positionValue =
        ownedShares
        * currentPrice;

    local unrealizedProfit =
        positionValue
        - costBasis;

    UI.CreateLabel(area)
        .SetText(
            "Shares Owned: " ..
            tostring(
                ownedShares
            )
        );

    UI.CreateLabel(area)
        .SetText(
            "Position Value: " ..
            string.format(
                "%.2f",
                positionValue
            ) ..
            " Commerce"
        );

    UI.CreateLabel(area)
        .SetText(
            "Cost Basis: " ..
            string.format(
                "%.2f",
                costBasis
            ) ..
            " Commerce"
        );

    UI.CreateLabel(area)
    .SetText(
        "ETF Dividends Received: " ..
        tostring(
            nation.etfDividendsReceived
            or 0
        ) ..
        " Commerce"
    );

UI.CreateLabel(area)
    .SetText(
        "Realized ETF Profit: " ..
        string.format(
            "%.2f",
            nation.realizedETFProfit
            or 0
        ) ..
        " Commerce"
    );

    local profitLabel =
        UI.CreateLabel(area)
            .SetText(
                "Unrealized P/L: " ..
                string.format(
                    "%.2f",
                    unrealizedProfit
                ) ..
                " Commerce"
            );

    if unrealizedProfit > 0 then

        profitLabel.SetColor(
            "#32CD32"
        );

    elseif unrealizedProfit < 0 then

        profitLabel.SetColor(
            "#FF4C4C"
        );

    end
-- =========================================
-- BUY ETF
-- =========================================

local buyShares =
    1;

local buyPreview =
    UI.CreateLabel(area);

local function UpdateBuyPreview()

    if buyShares < 1 then
        buyShares = 1;
    end

    local availableShares =
        etf.sharesAvailable
        or 0;

    if availableShares > 0
        and buyShares > availableShares then

        buyShares =
            availableShares;
    end

    local totalCost =
        buyShares
        * currentPrice;

    buyPreview.SetText(
        "Buy " ..
        tostring(buyShares) ..
        " share(s) | Cost: " ..
        string.format(
            "%.2f",
            totalCost
        ) ..
        " Commerce"
    );

end


UI.CreateButton(area)
    .SetText("-1")
    .SetOnClick(function()

        buyShares =
            math.max(
                1,
                buyShares - 1
            );

        UpdateBuyPreview();

    end);


UI.CreateButton(area)
    .SetText("+1")
    .SetOnClick(function()

        buyShares =
            buyShares + 1;

        UpdateBuyPreview();

    end);


UI.CreateButton(area)
    .SetText("+5")
    .SetOnClick(function()

        buyShares =
            buyShares + 5;

        UpdateBuyPreview();

    end);


UI.CreateButton(area)
    .SetText("BUY ETF")
    .SetInteractable(not viewerMode)
    .SetOnClick(function()

        if buyShares <= 0 then
            return;
        end

        SafeSendGameCustomMessage(game, 
            "Buy ETF",
            {
                type =
                    "buyETF",

                shares =
                    buyShares
            },
            function()

                ShowMarketETF(
                    parent,
                    game
                );

            end
        );

    end);


UpdateBuyPreview();


-- =========================================
-- SELL ETF
-- =========================================

local sellShares =
    1;

local sellPreview =
    UI.CreateLabel(area);

local function UpdateSellPreview()

    if ownedShares <= 0 then

        sellShares =
            0;

    elseif sellShares > ownedShares then

        sellShares =
            ownedShares;

    elseif sellShares < 1 then

        sellShares =
            1;

    end

    local totalValue =
        sellShares
        * currentPrice;

    sellPreview.SetText(
        "Sell " ..
        tostring(sellShares) ..
        " share(s) | Value: " ..
        string.format(
            "%.2f",
            totalValue
        ) ..
        " Commerce"
    );

end


UI.CreateButton(area)
    .SetText("-1")
    .SetOnClick(function()

        sellShares =
            sellShares - 1;

        UpdateSellPreview();

    end);


UI.CreateButton(area)
    .SetText("+1")
    .SetOnClick(function()

        sellShares =
            sellShares + 1;

        UpdateSellPreview();

    end);


UI.CreateButton(area)
    .SetText("+5")
    .SetOnClick(function()

        sellShares =
            sellShares + 5;

        UpdateSellPreview();

    end);


UI.CreateButton(area)
    .SetText("SELL ETF")
    .SetInteractable(not viewerMode)
    .SetOnClick(function()

        if sellShares <= 0 then
            return;
        end

        SafeSendGameCustomMessage(game, 
            "Sell ETF",
            {
                type =
                    "sellETF",

                shares =
                    sellShares
            },
            function()

                ShowMarketETF(
                    parent,
                    game
                );

            end
        );

    end);


UpdateSellPreview();

end

function ShowInvestments(
    parent,
    game
)

    local area =
        CreateContentArea(
            parent
        );


    UI.CreateLabel(area)
        .SetText(
            "INVESTMENTS"
        );


    UI.CreateLabel(area)
        .SetText(
            "Create multinational development projects, invest in other nations, and track project outcomes."
        );

    UI.CreateLabel(area).SetText("Investment funding is deducted immediately and reserved. Cancel before turn advancement for a full refund.").SetColor("#FFB366");


    UI.CreateLabel(area)
        .SetText(
            "----------------------------------------"
        );


    local nav =
        UI.CreateHorizontalLayoutGroup(
            area
        );


    UI.CreateButton(nav)
        .SetText(
            "Project Catalog"
        )
        .SetOnClick(function()


            ShowInvestmentCatalog(
                parent,
                game
            );

        end);


    UI.CreateButton(nav)
        .SetText(
            "Open Projects"
        )
        .SetOnClick(function()


            ShowOpenInvestmentProjects(
                parent,
                game
            );

        end);


    UI.CreateButton(nav)
        .SetText(
            "My Projects"
        )
        .SetOnClick(function()


            ShowMyInvestmentProjects(
                parent,
                game
            );

        end);


    UI.CreateButton(nav)
        .SetText(
            "My Investments"
        )
        .SetOnClick(function()


            ShowMyInvestments(
                parent,
                game
            );

        end);


    UI.CreateButton(nav)
        .SetText(
            "Archive"
        )
        .SetOnClick(function()


            ShowInvestmentArchive(
                parent,
                game
            );

        end);


    UI.CreateLabel(area)
        .SetText(
            "----------------------------------------"
        );


    local data =
        Mod.PublicGameData or {};


    local openCount = 0;
    local activeCount = 0;


    for _, project
        in pairs(
            data.investmentProjects
            or {}
        ) do


        if project.status
            == "funding" then


            openCount =
                openCount + 1;


        elseif project.status
            == "active" then


            activeCount =
                activeCount + 1;

        end

    end


    UI.CreateLabel(area)
        .SetText(
            "Open Funding Projects: " ..
            tostring(
                openCount
            )
        );


    UI.CreateLabel(area)
        .SetText(
            "Projects in Development: " ..
            tostring(
                activeCount
            )
        );


    UI.CreateLabel(area)
        .SetText(
            "Archived Projects: " ..
            tostring(
                #(
                    data.completedInvestmentProjects
                    or {}
                )
            )
        );

end


function FindInvestmentType(
    typeID
)

    for _, projectType
        in ipairs(
            InvestmentProjectTypes
        ) do


        if projectType.id
            == typeID then


            return projectType;

        end

    end


    return nil;

end


function ShowInvestmentCatalog(
    parent,
    game
)

    local area =
        CreateContentArea(
            parent
        );


    UI.CreateLabel(area)
        .SetText(
            "INVESTMENT PROJECT CATALOG"
        );


    UI.CreateLabel(area)
        .SetText(
            "Select a project category to review its funding size, duration, risk, and possible outcome."
        );


    UI.CreateLabel(area)
        .SetText(
            "----------------------------------------"
        );


    for _, projectType
        in ipairs(
            InvestmentProjectTypes
        ) do


        local typeID =
            projectType.id;


        local group =
            UI.CreateVerticalLayoutGroup(
                area
            );


        UI.CreateLabel(group)
            .SetText(
                projectType.name
            );


        UI.CreateLabel(group)
            .SetText(
                "Maximum Funding Goal: " ..
                tostring(
                    projectType.maxGoal
                ) ..
                " gold"
            );


        UI.CreateLabel(group)
            .SetText(
                "Development Duration: " ..
                tostring(
                    projectType.duration
                ) ..
                " turns"
            );


        UI.CreateLabel(group)
            .SetText(
                "Success Chance: " ..
                tostring(
                    projectType.successChance
                ) ..
                "%"
            );


        UI.CreateLabel(group)
            .SetText(
                "Success Return: +" ..
                tostring(
                    projectType.successReturn
                ) ..
                "%"
            );


        UI.CreateLabel(group)
            .SetText(
                "Failure Recovery: " ..
                tostring(
                    projectType.failureRecovery
                ) ..
                "%"
            );


        UI.CreateLabel(group)
            .SetText(
                "Risk: " ..
                tostring(
                    projectType.risk
                )
            );


        UI.CreateButton(group)
            .SetText(
                "CREATE " ..
                string.upper(
                    projectType.name
                )
            )
            .SetOnClick(function()


                ShowCreateInvestmentProject(
                    parent,
                    game,
                    typeID
                );

            end);


        UI.CreateLabel(group)
            .SetText(
                "----------------------------------------"
            );

    end

end


function ShowCreateInvestmentProject(
    parent,
    game,
    projectTypeID
)

    local area =
        CreateContentArea(
            parent
        );

    if IsViewerMode(game) then
        ShowViewerModeNotice(area, "Creating an investment project requires an active player and is unavailable in viewer/reviewer mode.");
        return;
    end


    local projectType =
        FindInvestmentType(
            projectTypeID
        );


    if projectType == nil then


        UI.CreateLabel(area)
            .SetText(
                "Investment project type could not be found."
            );


        return;

    end


    local fundingGoal =
        math.min(
            500,
            projectType.maxGoal
        );


    if fundingGoal < 200 then

        fundingGoal =
            200;

    end


    local creatorContribution =
        math.ceil(
            fundingGoal
            * 0.20
        );


    local investorLimit =
        4;
local availableGold =
    GetPlayerGold(
        game,
        GetLocalPlayerID(game)
    );

local goldLabel =
    UI.CreateLabel(area);

    UI.CreateLabel(area)
        .SetText(
            "CREATE " ..
            string.upper(
                projectType.name
            )
        );


    UI.CreateLabel(area)
        .SetText(
            "Risk: " ..
            tostring(
                projectType.risk
            ) ..
            " | Success: " ..
            tostring(
                projectType.successChance
            ) ..
            "% | Return: +" ..
            tostring(
                projectType.successReturn
            ) ..
            "%"
        );


    UI.CreateLabel(area)
        .SetText(
            "----------------------------------------"
        );


    local preview =
        UI.CreateLabel(area);


    local function UpdatePreview()


        local minimumContribution =
            math.ceil(
                fundingGoal
                * 0.20
            );


        if creatorContribution
            < minimumContribution then


            creatorContribution =
                minimumContribution;

        end


        if creatorContribution
            > fundingGoal then


            creatorContribution =
                fundingGoal;

        end
local remainingGold =
    availableGold
    - creatorContribution;

if remainingGold < 0 then
    remainingGold = 0;
end

goldLabel.SetText(
    "Available Gold: " ..
    tostring(availableGold) ..
    "\nCommitted Gold: " ..
    tostring(creatorContribution) ..
    "\nRemaining Gold: " ..
    tostring(remainingGold)
);

        if fundingGoal < 200 then

            fundingGoal =
                200;

        end


        if fundingGoal
            > projectType.maxGoal then


            fundingGoal =
                projectType.maxGoal;

        end


        preview.SetText(
            "Funding Goal: " ..
            tostring(
                fundingGoal
            ) ..
            " gold\n" ..

            "Your Contribution: " ..
            tostring(
                creatorContribution
            ) ..
            " gold\n" ..

            "Minimum Required: " ..
            tostring(
                math.ceil(
                    fundingGoal
                    * 0.20
                )
            ) ..
            " gold\n" ..

            "Outside Investor Limit: " ..
            tostring(
                investorLimit
            )
        );

    end


    UpdatePreview();


    UI.CreateLabel(area)
        .SetText(
            "FUNDING GOAL"
        );


    local fundingButtons =
        UI.CreateHorizontalLayoutGroup(
            area
        );


    UI.CreateButton(fundingButtons)
        .SetText(
            "-100"
        )
        .SetOnClick(function()


            fundingGoal =
                math.max(
                    200,
                    fundingGoal - 100
                );


            UpdatePreview();

        end);


    UI.CreateButton(fundingButtons)
        .SetText(
            "+100"
        )
        .SetOnClick(function()


            fundingGoal =
                math.min(
                    projectType.maxGoal,
                    fundingGoal + 100
                );


            UpdatePreview();

        end);


    UI.CreateButton(fundingButtons)
        .SetText(
            "MAX"
        )
        .SetOnClick(function()


            fundingGoal =
                projectType.maxGoal;


            UpdatePreview();

        end);


    UI.CreateLabel(area)
        .SetText(
            "YOUR CONTRIBUTION"
        );


    local contributionButtons =
        UI.CreateHorizontalLayoutGroup(
            area
        );


    UI.CreateButton(contributionButtons)
        .SetText(
            "-100"
        )
        .SetOnClick(function()


            creatorContribution =
                creatorContribution
                - 100;


            UpdatePreview();

        end);


    UI.CreateButton(contributionButtons)
        .SetText(
            "+100"
        )
        .SetOnClick(function()


            creatorContribution =
                creatorContribution
                + 100;


            UpdatePreview();

        end);


    UI.CreateButton(contributionButtons)
        .SetText(
            "MIN"
        )
        .SetOnClick(function()


            creatorContribution =
                math.ceil(
                    fundingGoal
                    * 0.20
                );


            UpdatePreview();

        end);


    UI.CreateButton(contributionButtons)
        .SetText(
            "FULL"
        )
        .SetOnClick(function()


            creatorContribution =
                fundingGoal;


            UpdatePreview();

        end);


    UI.CreateLabel(area)
        .SetText(
            "OUTSIDE INVESTOR LIMIT"
        );


    local investorButtons =
        UI.CreateHorizontalLayoutGroup(
            area
        );


    UI.CreateButton(investorButtons)
        .SetText(
            "-"
        )
        .SetOnClick(function()


            investorLimit =
                math.max(
                    2,
                    investorLimit - 1
                );


            UpdatePreview();

        end);


    UI.CreateButton(investorButtons)
        .SetText(
            "+"
        )
        .SetOnClick(function()


            investorLimit =
                math.min(
                    6,
                    investorLimit + 1
                );


            UpdatePreview();

        end);


    UI.CreateButton(area)
        .SetText(
            "PUBLISH PROJECT"
        )
        .SetOnClick(function()

            local currentGold =
    GetPlayerGold(
        game,
        GetLocalPlayerID(game)
    );

if creatorContribution > currentGold then

    UI.Alert(
        "You do not have enough gold for this contribution.\n\n" ..
        "Available Gold: " ..
        tostring(currentGold) ..
        "\nRequired Gold: " ..
        tostring(creatorContribution)
    );

    return;
end

            SafeSendGameCustomMessage(game, 
                "Publishing project...",

                {

                    type =
                        "publishInvestmentProject",

                    projectTypeID =
                        projectType.id,

                    fundingGoal =
                        fundingGoal,

                    creatorContribution =
                        creatorContribution,

                    investorLimit =
                        investorLimit

                },

                function(result)


                    UI.Alert(
                        result
                        and result.message
                        or
                        "Project request processed."
                    );


                    if result ~= nil
                        and result.success then


                        ShowMyInvestmentProjects(
                            parent,
                            game
                        );

                    end

                end
            );

        end);


    UI.CreateButton(area)
        .SetText(
            "Back"
        )
        .SetOnClick(function()


            ShowInvestmentCatalog(
                parent,
                game
            );

        end);

end
function ShowOpenInvestmentProjects(
    parent,
    game
)

    local area =
        CreateContentArea(
            parent
        );

    if IsViewerMode(game) then
        ShowViewerModeNotice(area, "Investment participation requires an active player and is unavailable in viewer/reviewer mode.");
        return;
    end


    local data =
        Mod.PublicGameData or {};


    UI.CreateLabel(area)
        .SetText(
            "OPEN INVESTMENT PROJECTS"
        );


    local found =
        false;


    for _, project
        in pairs(
            data.investmentProjects
            or {}
        ) do


        if project.status
            == "funding" then


            found =
                true;


            local selectedID =
                project.id;


            local creatorName =
                GetPlayerName(
                    game,
                    project.creatorID
                );


            local remaining =
                project.fundingGoal
                - project.currentFunding;


            local group =
                UI.CreateVerticalLayoutGroup(
                    area
                );


            UI.CreateLabel(group)
                .SetText(
                    project.projectName
                );


            UI.CreateLabel(group)
                .SetText(
                    "Creator: " ..
                    creatorName
                );


            if project.createdByAI then


                UI.CreateLabel(group)
                    .SetText(
                        "Creator Type: AI Nation"
                    );
            end


            UI.CreateLabel(group)
                .SetText(
                    "Risk: " ..
                    tostring(
                        project.risk
                    ) ..
                    " | Success: " ..
                    tostring(
                        project.successChance
                    ) ..
                    "%"
                );


            UI.CreateLabel(group)
                .SetText(
                    "Funding: " ..
                    tostring(
                        project.currentFunding
                    ) ..
                    " / " ..
                    tostring(
                        project.fundingGoal
                    )
                );


            UI.CreateLabel(group)
                .SetText(
                    "Remaining: " ..
                    tostring(
                        remaining
                    ) ..
                    " gold"
                );


            UI.CreateLabel(group)
                .SetText(
                    "Outside Investors: " ..
                    tostring(
                        CountOutsideProjectInvestors(
                            project
                        )
                    ) ..
                    " / " ..
                    tostring(
                        project.investorLimit
                    )
                );


            if project.creatorID
                ~= GetLocalPlayerID(game) then


                local alreadyInvested =
                    GetOurProjectInvestment(
                        project,
                        game
                    );


                local cap =
                    math.floor(
                        project.fundingGoal
                        * 0.25
                    );


                local remainingCap =
                    math.max(
                        0,
                        cap
                        - alreadyInvested
                    );


                UI.CreateLabel(group)
                    .SetText(
                        "You Invested: " ..
                        tostring(
                            alreadyInvested
                        )
                    );


                UI.CreateLabel(group)
                    .SetText(
                        "Your Remaining Cap: " ..
                        tostring(
                            remainingCap
                        )
                    );


                local maximum =
                    math.min(
                        remaining,
                        remainingCap
                    );


                if maximum > 0 then


                    local amount =
                        math.min(
                            50,
                            maximum
                        );


                    local amountLabel =
                        UI.CreateLabel(group);
                    
                    local availableGold =
    GetPlayerGold(
        game,
        GetLocalPlayerID(game)
    );

local goldLabel =
    UI.CreateLabel(group);

                    local function UpdateAmount()


local remainingGold =
    availableGold
    - amount;

if remainingGold < 0 then
    remainingGold = 0;
end

amountLabel.SetText(
    "Investment Amount: " ..
    tostring(amount)
);

goldLabel.SetText(
    "Available Gold: " ..
    tostring(availableGold) ..
    "\nCommitted Gold: " ..
    tostring(amount) ..
    "\nRemaining Gold: " ..
    tostring(remainingGold)
);

end
                    UpdateAmount();


                    local buttons =
                        UI.CreateHorizontalLayoutGroup(
                            group
                        );


                    UI.CreateButton(buttons)
                        .SetText("-50")
                        .SetOnClick(function()


                            amount =
                                math.max(
                                    1,
                                    amount - 50
                                );


                            UpdateAmount();

                        end);


                    UI.CreateButton(buttons)
                        .SetText("+50")
                        .SetOnClick(function()


                            amount =
                                math.min(
                                    maximum,
                                    amount + 50
                                );


                            UpdateAmount();

                        end);


                    UI.CreateButton(buttons)
                        .SetText("MAX")
                        .SetOnClick(function()


                            amount =
                                maximum;


                            UpdateAmount();

                        end);


                    UI.CreateButton(group)
                        .SetText(
                            "INVEST GOLD"
                        )
                        .SetOnClick(function()

local currentGold =
    GetPlayerGold(
        game,
        GetLocalPlayerID(game)
    );

if amount > currentGold then

    UI.Alert(
        "You do not have enough gold for this investment.\n\n" ..
        "Available Gold: " ..
        tostring(currentGold) ..
        "\nRequired Gold: " ..
        tostring(amount)
    );

    return;
end

                            SafeSendGameCustomMessage(game, 
                                "Investing...",

                                {
                                    type =
                                        "investInProject",

                                    projectID =
                                        selectedID,

                                    amount =
                                        amount
                                },

                                function(result)


                                    UI.Alert(
                                        result
                                        and result.message
                                        or
                                        "Investment processed."
                                    );


                                    ShowOpenInvestmentProjects(
                                        parent,
                                        game
                                    );

                                end
                            );

                        end);
                end


            else


                UI.CreateLabel(group)
                    .SetText(
                        "This is your project."
                    );
            end


            UI.CreateLabel(group)
                .SetText(
                    "----------------------------------------"
                );
        end
    end


    if not found then


        UI.CreateLabel(area)
            .SetText(
                "There are no projects currently accepting funding."
            );
    end
end


-- =========================================================
-- MY INVESTMENTS
-- =========================================================

function ShowMyInvestments(
    parent,
    game
)

    local area =
        CreateContentArea(
            parent
        );

    if IsViewerMode(game) then
        ShowViewerModeNotice(area, "My Investments is unavailable in viewer/reviewer mode because no active player is associated with this view.");
        return;
    end


    local data =
        Mod.PublicGameData or {};


    UI.CreateLabel(area)
        .SetText(
            "MY INVESTMENTS"
        );

        local pendingActions =
    data.pendingInvestmentActions
    or {};

local pendingFound =
    false;

for _, action
    in pairs(pendingActions) do

    if action.type == "invest"
        and action.playerID == GetLocalPlayerID(game) then

        pendingFound =
            true;

        local pendingProject =
            nil;

        for _, project
            in pairs(
                data.investmentProjects
                or {}
            ) do

            if project.id
                == action.projectID then

                pendingProject =
                    project;

                break;
            end
        end

        local projectName =
            "Unknown Project";

        if pendingProject ~= nil then

            projectName =
                pendingProject.projectName
                or projectName;

        end

        local selectedProjectID =
            action.projectID;

        UI.CreateLabel(area)
            .SetText(
                "PENDING: " ..
                tostring(projectName) ..
                " | " ..
                tostring(
                    action.amount
                    or 0
                ) ..
                " gold"
            );

        UI.CreateButton(area)
            .SetText(
                "CANCEL PENDING INVESTMENT"
            )
            .SetOnClick(function()

                SafeSendGameCustomMessage(game, 
                    "Cancelling investment...",

                    {
                        type =
                            "cancelPendingInvestment",

                        projectID =
                            selectedProjectID
                    },

                    function(result)

                        UI.Alert(
                            result
                            and result.message
                            or
                            "Cancellation processed."
                        );

                        ShowMyInvestments(
                            parent,
                            game
                        );

                    end
                );

            end);

    end
end

if pendingFound then

    UI.CreateLabel(area)
        .SetText(
            "----------------------------------------"
        );

end

    local found =
        false;


    for _, project
        in pairs(
            data.investmentProjects
            or {}
        ) do


        if project.creatorID
            ~= GetLocalPlayerID(game) then


            local amount =
                GetOurProjectInvestment(
                    project,
                    game
                );


            if amount > 0 then


                found =
                    true;


                UI.CreateLabel(area)
                    .SetText(
                        project.projectName ..
                        " | Invested: " ..
                        tostring(
                            amount
                        ) ..
                        " | Status: " ..
                        tostring(
                            project.status
                        )
                    );


                if project.status
                    == "active"

                    and project.completionTurn
                    ~= nil then


                    local remaining =
                        project.completionTurn
                        - (
                            data.tradeTurn
                            or 0
                        );


                    UI.CreateLabel(area)
                        .SetText(
                            "Completion in " ..
                            tostring(
                                math.max(
                                    0,
                                    remaining
                                )
                            ) ..
                            " turn(s)"
                        );
                end
            end
        end
    end


    if not found then


        UI.CreateLabel(area)
            .SetText(
                "You currently have no active outside investments."
            );
    end


    UI.CreateLabel(area)
        .SetText(
            "Completed investments can be reviewed in the Archive."
        );
end


-- =========================================================
-- MY PROJECTS
-- =========================================================

function ShowMyInvestmentProjects(
    parent,
    game
)

    local area =
        CreateContentArea(
            parent
        );

    if IsViewerMode(game) then
        ShowViewerModeNotice(area, "My Investment Projects is unavailable in viewer/reviewer mode because no active player is associated with this view.");
        return;
    end


    local data =
        Mod.PublicGameData or {};


    UI.CreateLabel(area)
        .SetText(
            "MY PROJECTS"
        );


    local found =
        false;


    for _, project
        in pairs(
            data.investmentProjects
            or {}
        ) do


        if project.creatorID
            == GetLocalPlayerID(game) then


            found =
                true;


            local group =
                UI.CreateVerticalLayoutGroup(
                    area
                );


            UI.CreateLabel(group)
                .SetText(
                    project.projectName
                );


            UI.CreateLabel(group)
                .SetText(
                    "Status: " ..
                    tostring(
                        project.status
                    )
                );


            UI.CreateLabel(group)
                .SetText(
                    "Funding: " ..
                    tostring(
                        project.currentFunding
                    ) ..
                    " / " ..
                    tostring(
                        project.fundingGoal
                    )
                );


            UI.CreateLabel(group)
                .SetText(
                    "Your Contribution: " ..
                    tostring(
                        project.creatorContribution
                    )
                );


            UI.CreateLabel(group)
                .SetText(
                    "Outside Investors: " ..
                    tostring(
                        CountOutsideProjectInvestors(
                            project
                        )
                    ) ..
                    " / " ..
                    tostring(
                        project.investorLimit
                    )
                );


            if project.status
                == "funding"

                and project.fundingDeadline
                ~= nil then


                UI.CreateLabel(group)
                    .SetText(
                        "Funding Window: " ..
                        tostring(
                            math.max(
                                0,
                                project.fundingDeadline
                                - (
                                    data.tradeTurn
                                    or 0
                                )
                            )
                        ) ..
                        " turn(s)"
                    );
            end


            if project.status
                == "active"

                and project.completionTurn
                ~= nil then


                UI.CreateLabel(group)
                    .SetText(
                        "Completion: " ..
                        tostring(
                            math.max(
                                0,
                                project.completionTurn
                                - (
                                    data.tradeTurn
                                    or 0
                                )
                            )
                        ) ..
                        " turn(s)"
                    );
            end


            UI.CreateLabel(group)
                .SetText(
                    "----------------------------------------"
                );
        end
    end


    if not found then


        UI.CreateLabel(area)
            .SetText(
                "You do not currently have an active project."
            );
    end


    UI.CreateLabel(area)
        .SetText(
            "Finished projects remain permanently available in the Archive."
        );
end


-- =========================================================
-- INVESTMENT ARCHIVE
-- =========================================================
function ShowInvestmentArchive(
    parent,
    game
)

    local area =
        CreateContentArea(
            parent
        );


    local data =
        Mod.PublicGameData or {};


    local archive =
        data.completedInvestmentProjects
        or {};


    UI.CreateLabel(area)
        .SetText(
            "COMPLETED PROJECT ARCHIVE"
        );


    UI.CreateLabel(area)
        .SetText(
            "Finished, failed, and expired projects remain recorded here."
        );


    UI.CreateLabel(area)
        .SetText(
            "----------------------------------------"
        );


    if #archive == 0 then


        UI.CreateLabel(area)
            .SetText(
                "No projects have been archived yet."
            );


        return;
    end


    for i =
        #archive,
        1,
        -1 do


        local project =
            archive[i];


        local selectedProject =
            project;


        local creator =
            GetPlayerName(
                game,
                project.creatorID
            );


        local resultText =
            tostring(
                project.result
                or project.status
                or "Unknown"
            );


        UI.CreateLabel(area)
            .SetText(
                tostring(
                    project.projectName
                ) ..
                " | " ..
                creator ..
                " | Result: " ..
                string.upper(
                    resultText
                )
            );


        UI.CreateButton(area)
            .SetText(
                "View Project #" ..
                tostring(
                    project.id
                )
            )
            .SetOnClick(function()

                ShowArchivedProjectDetails(
                    parent,
                    game,
                    selectedProject
                );

            end);


        UI.CreateLabel(area)
            .SetText(
                "----------------------------------------"
            );
    end
end


function ShowArchivedProjectDetails(
    parent,
    game,
    project
)

    local area =
        CreateContentArea(
            parent
        );


    UI.CreateLabel(area)
        .SetText(
            "PROJECT ARCHIVE DETAILS"
        );


    UI.CreateLabel(area)
        .SetText(
            tostring(
                project.projectName
            )
        );


    UI.CreateLabel(area)
        .SetText(
            "Creator: " ..
            GetPlayerName(
                game,
                project.creatorID
            )
        );


    if project.createdByAI then


        UI.CreateLabel(area)
            .SetText(
                "Created By: AI Nation"
            );
    else


        UI.CreateLabel(area)
            .SetText(
                "Created By: Human Nation"
            );
    end


    UI.CreateLabel(area)
        .SetText(
            "Result: " ..
            string.upper(
                tostring(
                    project.result
                    or project.status
                    or "Unknown"
                )
            )
        );


    UI.CreateLabel(area)
        .SetText(
            "Funding Goal: " ..
            tostring(
                project.fundingGoal
                or 0
            )
        );


    UI.CreateLabel(area)
        .SetText(
            "Final Funding: " ..
            tostring(
                project.currentFunding
                or 0
            )
        );


    UI.CreateLabel(area)
        .SetText(
            "Risk: " ..
            tostring(
                project.risk
                or "Unknown"
            )
        );


    UI.CreateLabel(area)
        .SetText(
            "Success Chance: " ..
            tostring(
                project.successChance
                or 0
            ) ..
            "%"
        );


    UI.CreateLabel(area)
        .SetText(
            "Success Return: +" ..
            tostring(
                project.successReturn
                or 0
            ) ..
            "%"
        );


    UI.CreateLabel(area)
        .SetText(
            "Failure Recovery: " ..
            tostring(
                project.failureRecovery
                or 0
            ) ..
            "%"
        );


    UI.CreateLabel(area)
        .SetText(
            "Created Turn: " ..
            tostring(
                project.createdTurn
                or "?"
            )
        );


    if project.startedTurn
        ~= nil then


        UI.CreateLabel(area)
            .SetText(
                "Development Started: Turn " ..
                tostring(
                    project.startedTurn
                )
            );
    end


    UI.CreateLabel(area)
        .SetText(
            "Ended Turn: " ..
            tostring(
                project.endedTurn
                or "?"
            )
        );


    if project.resolutionRoll
        ~= nil then


        UI.CreateLabel(area)
            .SetText(
                "Resolution Roll: " ..
                tostring(
                    project.resolutionRoll
                ) ..
                " / 100"
            );
    end


    UI.CreateLabel(area)
        .SetText(
            "----------------------------------------"
        );


    UI.CreateLabel(area)
        .SetText(
            "INVESTORS"
        );


    for _, investment
        in pairs(
            project.investments
            or {}
        ) do


        local name =
            GetPlayerName(
                game,
                investment.playerID
            );


        local role =
            "Investor";


        if investment.isCreator then
            role = "Creator";
        end


        UI.CreateLabel(area)
            .SetText(
                name ..
                " (" ..
                role ..
                ") | Invested: " ..
                tostring(
                    investment.amount
                    or 0
                ) ..
                " | Payout: " ..
                tostring(
                    investment.payout
                    or 0
                )
            );
    end


    UI.CreateButton(area)
        .SetText(
            "Back to Archive"
        )
        .SetOnClick(function()

            ShowInvestmentArchive(
                parent,
                game
            );

        end);
end


function ShowInvestmentHistory(
    parent,
    game
)

    local area =
        CreateContentArea(
            parent
        );


    local data =
        Mod.PublicGameData or {};


    local history =
        data.investmentHistory
        or {};


    UI.CreateLabel(area)
        .SetText(
            "GLOBAL INVESTMENT HISTORY"
        );


    if #history == 0 then


        UI.CreateLabel(area)
            .SetText(
                "No investment events recorded yet."
            );


        return;
    end


    local shown = 0;


    for i =
        #history,
        1,
        -1 do


        if shown
            >= MAX_VISIBLE_HISTORY then

            break;
        end


        local event =
            history[i];


        UI.CreateLabel(area)
            .SetText(
                "Turn " ..
                tostring(
                    event.turn
                    or "?"
                ) ..
                " - " ..
                tostring(
                    event.message
                    or "Investment event"
                )
            );


        shown =
            shown + 1;
    end
end
function ShowAIManagerMenu(
    parent,
    game
)

    local area =
        CreateContentArea(
            parent
        );

    UI.CreateButton(area)
        .SetText(
            "BACK TO OVERVIEW"
        )
        .SetOnClick(function()

            ShowOverview(
                parent,
                game
            );

        end);

    UI.CreateLabel(area)
        .SetText(
            "AI MANAGER"
        );

    UI.CreateLabel(area)
        .SetText(
            "Optional national automation. The AI Manager reserves a turn budget and can use it for Markets, Investments, strategic Resources, Recruiters, and military infrastructure. It does not change diplomacy, ideology, or tax policy. If disabled, manual control returns on the following turn."
        );

    UI.CreateLabel(area)
        .SetText(
            "----------------------------------------"
        );

    if GetClientSetting(
        "PlayerAIManagerEnabled",
        true
    ) ~= true then

        UI.CreateLabel(area)
            .SetText(
                "The host has disabled the AI Manager."
            );

        return;
    end

    local nation =
        GetOurNationState(
            game
        );

    if nation == nil
        or nation.setupComplete ~= true then

        UI.CreateLabel(area)
            .SetText(
                "Complete National Setup before using the AI Manager."
            );

        return;
    end

    local economy =
        (
            Mod.PublicGameData
            or {}
        ).globalEconomy
        or {};

    local enabled =
        nation.aiManagerEnabled == true;

    local cancelTurn =
        nation.aiManagerCancelTurn;

    local statusText =
        enabled
        and "ACTIVE"
        or "OFF";

    if enabled
        and cancelTurn ~= nil then

        statusText =
            "CANCEL PENDING - stops on Turn " ..
            tostring(
                cancelTurn
            );

    end

    UI.CreateLabel(area)
        .SetText(
            "Status: " ..
            statusText
        );

    UI.CreateLabel(area)
        .SetText(
            "Current Budget: " ..
            tostring(
                nation.aiManagerBudget
                or 100
            ) ..
            " Commerce per turn"
        );

    if enabled then

        UI.CreateLabel(area)
            .SetText(
                "Budget Remaining This Turn: " ..
                tostring(
                    nation.aiManagerBudgetRemaining
                    or 0
                )
            );

        UI.CreateLabel(area).SetText(
            "AI Manager This Turn | Starting Commerce: " .. tostring(nation.aiManagerCommerceBefore or 0) ..
            " | Budget: " .. tostring(nation.aiManagerTurnBudget or 0) ..
            " | Spent: -" .. tostring(nation.aiManagerSpentThisTurn or 0) ..
            " | Projected Commerce After Manager: " .. tostring(nation.aiManagerCommerceAfter or 0)
        );
        UI.CreateLabel(area).SetText(
            "Spending Breakdown | Markets: " .. tostring(nation.aiManagerMarketSpentThisTurn or 0) ..
            " | Investments/Projects: " .. tostring(nation.aiManagerInvestmentSpentThisTurn or 0) ..
            " | Resources/Military: " .. tostring(nation.aiManagerMilitarySpentThisTurn or 0)
        );

    end

    UI.CreateLabel(area)
        .SetText(
            "Set the maximum amount of Commerce the manager may reserve and spend in one turn. It can now use authorized budget for Markets, Investments, Resources, Recruiters, and strategic infrastructure. Minimum: 25."
        );

    local budgetInput =
        CreateWideTextInput(
            area
        );

    budgetInput.SetText(
        tostring(
            nation.aiManagerBudget
            or 100
        )
    );

    local quickBudgetRow =
        UI.CreateHorizontalLayoutGroup(
            area
        );

    local function SetBudgetText(value)
        budgetInput.SetText(
            tostring(value)
        );
    end

    UI.CreateButton(quickBudgetRow)
        .SetText("100")
        .SetOnClick(function() SetBudgetText(100); end);

    UI.CreateButton(quickBudgetRow)
        .SetText("250")
        .SetOnClick(function() SetBudgetText(250); end);

    UI.CreateButton(quickBudgetRow)
        .SetText("500")
        .SetOnClick(function() SetBudgetText(500); end);

    UI.CreateButton(quickBudgetRow)
        .SetText("1000")
        .SetOnClick(function() SetBudgetText(1000); end);

    local actionRow =
        UI.CreateHorizontalLayoutGroup(
            area
        );

    local function SendManagerUpdate(
        shouldEnable
    )

        local budget =
            tonumber(
                budgetInput.GetText()
            );

        if budget == nil then

            UI.Alert(
                "Enter a valid budget amount."
            );

            return;
        end

        budget =
            math.max(
                25,
                math.floor(
                    budget
                )
            );

        SafeSendGameCustomMessage(game, 
            "Updating AI Manager...",
            {
                type =
                    "updateAIManager",

                enabled =
                    shouldEnable,

                budget =
                    budget
            },
            function(result)

                if result ~= nil
                    and result.message ~= nil then

                    UI.Alert(
                        result.message
                    );

                end

                ShowAIManagerMenu(
                    parent,
                    game
                );

            end
        );

    end

    UI.CreateButton(actionRow)
        .SetText(
            enabled
            and "UPDATE BUDGET"
            or "ENABLE MANAGER"
        )
        .SetOnClick(function()
            SendManagerUpdate(true);
        end);

    if enabled
        and cancelTurn == nil then

        UI.CreateButton(actionRow)
            .SetText(
                "CANCEL MANAGER"
            )
            .SetOnClick(function()
                SendManagerUpdate(false);
            end);

    end

    UI.CreateLabel(area)
        .SetText(
            "Cancellation rule: once requested, cancellation becomes effective on the next economy turn."
        );

end


function ShowGlobalEconomy(
    parent,
    game,
    filter
)

    local area =
        CreateContentArea(
            parent
        );


    local data =
        Mod.PublicGameData or {};


    local history =
        data.tradeHistory
        or {};


    UI.CreateLabel(area)
        .SetText(
            "GLOBAL ECONOMY & INVESTMENTS"
        ).SetColor("#64B5F6");

    UI.CreateLabel(area)
        .SetText(
            "Trade agreements, investment funding, project results, and AI economic activity in one feed."
        ).SetColor("#B0BEC5");


    UI.CreateLabel(area)
        .SetText(
            "----------------------------------------"
        );


    UI.CreateLabel(area).SetText("TRADE ACTIVITY").SetColor("#81C784");
    local tradeTabs = UI.CreateHorizontalLayoutGroup(area);

    local function EconomyFilterButton(row, label, value)
        UI.CreateButton(row).SetText(label).SetOnClick(function()
            ShowGlobalEconomy(parent, game, value);
        end);
    end

    EconomyFilterButton(tradeTabs, "ALL", "all");
    EconomyFilterButton(tradeTabs, "SIGNED", "signed");
    EconomyFilterButton(tradeTabs, "PROPOSALS", "proposals");
    EconomyFilterButton(tradeTabs, "REJECTED", "rejected");
    EconomyFilterButton(tradeTabs, "CANCELED", "canceled");

    UI.CreateLabel(area).SetText("INVESTMENT ACTIVITY").SetColor("#BA68C8");
    local investmentTabs = UI.CreateHorizontalLayoutGroup(area);
    EconomyFilterButton(investmentTabs, "ALL INVESTMENTS", "investments");
    EconomyFilterButton(investmentTabs, "SUCCESSFUL", "success");
    EconomyFilterButton(investmentTabs, "FAILED", "failed");
    EconomyFilterButton(investmentTabs, "AI ACTIVITY", "ai");

    UI.CreateLabel(area)
        .SetText(
            "----------------------------------------"
        );


    local shown =
        0;


    local found =
        false;


    for i =
        #history,
        1,
        -1 do


        if shown
            >= MAX_VISIBLE_HISTORY then

            break;
        end


        local event =
            history[i];


        if EventPassesFilter(
            event.type,
            filter or "all"
        ) then


            found =
                true;


            UI.CreateLabel(area)
                .SetText(
                    "Turn " ..
                    tostring(
                        event.turn
                        or "?"
                    ) ..
                    " - " ..
                    tostring(
                        event.message
                        or "Economic event"
                    )
                );


            shown =
                shown + 1;
        end
    end


    if not found then


        UI.CreateLabel(area)
            .SetText(
                "No events match this category yet."
            );
    end


    UI.CreateLabel(area)
        .SetText(
            "----------------------------------------"
        );


    UI.CreateButton(area)
        .SetText(
            "Investment History"
        )
        .SetOnClick(function()

            ShowInvestmentHistory(
                parent,
                game
            );

        end);
end





-- =========================================================
-- NATIONAL SETUP / ECONOMIC REFORM
-- =========================================================

function GetOurNationState(game)

    local data =
        Mod.PublicGameData or {};


    local economy =
        data.globalEconomy or {};


    local nations =
        economy.nations or {};


    local ourID = GetLocalPlayerID(game);
    if ourID == nil then
        return nil;
    end

    return nations[ourID];
end


function IsNationalSetupComplete(game)

    local nation =
        GetOurNationState(
            game
        );


    return nation ~= nil
        and nation.setupComplete == true;
end
function ShowNationalSetup(
    parent,
    game
)

    local area =
        CreateContentArea(
            parent
        );


    local nation =
        GetOurNationState(
            game
        );


    local isReform =
        nation ~= nil
        and nation.setupComplete == true;


    local economy =
        (
            Mod.PublicGameData
            or {}
        ).globalEconomy
        or {};


    local currentTurn =
        economy.currentEconomyTurn
        or 1;


    -- =====================================================
    -- ACTIVE REFORM
    -- =====================================================

    if isReform
        and nation.reformActive == true then


        local reformEndTurn =
            nation.reformEndTurn
            or currentTurn;


        local turnsRemaining =
            reformEndTurn
            - currentTurn;


        if turnsRemaining < 0 then

            turnsRemaining =
                0;

        end


        UI.CreateLabel(area)
            .SetText(
                "ECONOMIC REFORM IN PROGRESS"
            )
            .SetColor("#FFD166");


        UI.CreateLabel(area)
            .SetText(
                "Your new national policies are already active."
            );


        UI.CreateLabel(area)
            .SetText(
                "----------------------------------------"
            );


        UI.CreateLabel(area)
            .SetText(
                "Ideology: " ..
                tostring(
                    nation.ideology
                    or "Unknown"
                )
            );


        UI.CreateLabel(area)
            .SetText(
                "Economic Strategy: " ..
                tostring(
                    nation.economicStrategy
                    or "Unknown"
                )
            );


        UI.CreateLabel(area)
            .SetText(
                "Tax Policy: " ..
                tostring(
                    nation.taxPolicy
                    or "Standard"
                )
            );


        UI.CreateLabel(area)
            .SetText(
                "Flagship Company: " ..
                tostring(
                    nation.flagshipCompanyName
                    or "Unknown"
                )
            );


        UI.CreateLabel(area)
            .SetText(
                "Company Strategy: " ..
                tostring(
                    nation.companyStrategy
                    or "Unknown"
                )
            );


        UI.CreateLabel(area)
            .SetText(
                "----------------------------------------"
            );


        UI.CreateLabel(area)
            .SetText(
                "Temporary Economic Confidence Penalty: -" ..
                tostring(
                    nation.reformPenaltyPercent
                    or 15
                ) ..
                "%"
            );


        UI.CreateLabel(area)
            .SetText(
                "Effective Economic Confidence: " ..
                tostring(
                    nation.effectiveEconomicConfidence
                    or 85
                ) ..
                "%"
            );


        UI.CreateLabel(area)
            .SetText(
                "Turns Remaining: " ..
                tostring(
                    turnsRemaining
                )
            );


        UI.CreateLabel(area)
            .SetText(
                "When reform ends, the temporary confidence penalty disappears automatically. Your new ideology and strategies remain."
            );


        UI.CreateButton(area)
            .SetText(
                "BACK TO OVERVIEW"
            )
            .SetOnClick(function()


                ShowOverview(
                    parent,
                    game
                );

            end);


        return;

    end


    local selectedIdeology = isReform and nation.ideology or nil;
    local selectedEconomicStrategy = isReform and nation.economicStrategy or nil;
    local selectedTaxPolicy = isReform and (nation.taxPolicy or "Standard") or "Standard";
    local selectedCompanyStrategy = isReform and nation.companyStrategy or nil;
    local companyName, nameInput = "", nil;
    local companyNameInput = {GetText=function() return companyName; end};
    local page, body, submit = 1, nil, nil;
    local steps = {"Ideology", "Economic strategy", "Taxes", "Flagship company", "Company strategy", "Review"};
    local first = isReform and {1,2,3,5,6} or {1,2,3,4,5,6};
    local choose = {
        [1]={{"Free Market","Stronger markets; fewer recruits"},{"Capitalist","Stronger investing; fewer recruits"},{"Social Democratic","Small boosts; recruiting stays the same"},{"State Capitalist","Higher income, investment and recruiting"},{"Socialist","More income and recruits; weaker markets"},{"Communist","Most recruits; weakest markets"},{"Fascist","More recruits; weaker markets"},{"Nationalist","More recruits; slightly weaker markets"}},
        [2]={{"Growth","Higher income, market and investment modifiers"},{"Balanced","No change to economic modifiers"},{"Conservative","More confidence; lower income and investment"}},
        [3]={{"Low","Less income; higher market and investment modifiers"},{"Standard","No tax modifiers"},{"High","More income; lower market and investment modifiers"}},
        [5]={{"Growth","Higher starting price; 2% dividend pool"},{"Balanced","Standard starting price; 4% dividend pool"},{"Dividend","Lower starting price; 5–7% dividend pool"}}
    };
    local function value(step)
        if step==1 then return selectedIdeology; elseif step==2 then return selectedEconomicStrategy;
        elseif step==3 then return selectedTaxPolicy; elseif step==5 then return selectedCompanyStrategy; end
    end
    local function draw()
        if body and not UI.IsDestroyed(body) then UI.Destroy(body); end
        body=UI.CreateVerticalLayoutGroup(area);
        local step=first[page]; local preview;
        local function label(text,color)
            return UI.CreateLabel(body).SetText(text).SetColor(color or "#E4EAF0");
        end
        label(isReform and "Economic reform" or "Build your nation","#67D5FF");
        label(step==6 and "Review your choices" or ("Step "..page.." of "..(#first-1).."  •  "..steps[step]),"#67D5FF");
        local function refresh()
            local x=GetPolicyPreviewData(game,selectedTaxPolicy,selectedIdeology,selectedEconomicStrategy,selectedCompanyStrategy);
            local function signed(n,ending) return (n>0 and "+" or "")..tostring(n)..(ending or ""); end
            local function tone(a,b) return b>a and "#8FD694" or b<a and "#FF9696" or "#E4EAF0"; end
            preview[1].SetText("Commerce / turn: "..x.currentCommerce.." → "..x.projectedCommerce.."  ("..signed(x.commerce,"%")..")").SetColor(tone(x.currentCommerce,x.projectedCommerce));
            preview[2].SetText("Lv. "..x.recruiterLevel.." recruiter example: "..x.recruiterBaseOutput.." → "..x.recruiterOutput.." armies / turn").SetColor(tone(x.recruiterBaseOutput,x.recruiterOutput));
            preview[3].SetText((isReform and "Live share price: " or "Share price reference: ")..string.format("%.2f",x.currentPrice).."  •  Market "..signed(x.market,"%"));
            preview[4].SetText(string.format("Example after a +5%% move: %.2f → %.2f",x.baseMarketPrice,x.modifiedMarketPrice)).SetColor(tone(x.baseMarketPrice,x.modifiedMarketPrice));
            preview[5].SetText(string.format("Example payout on 100: %.2f → %.2f",100+x.baseInvestmentReturn,100+x.modifiedInvestmentReturn)).SetColor(tone(x.baseInvestmentReturn,x.modifiedInvestmentReturn));
            preview[6].SetText("Company confidence: "..signed(x.confidence," points")).SetColor(tone(0,x.confidence));
        end
        nameInput=nil;
        if choose[step] then
            local controls,choiceRow,selectedHelp={};
            for index,entry in ipairs(choose[step]) do
                if index%2==1 then choiceRow=UI.CreateHorizontalLayoutGroup(body); end
                local option, description=entry[1],entry[2];
                local button=UI.CreateButton(choiceRow).SetPreferredHeight(44).SetFlexibleWidth(1);
                controls[#controls+1]={button,option,description};
                button.SetOnClick(function()
                    if step==1 then selectedIdeology=option; elseif step==2 then selectedEconomicStrategy=option;
                    elseif step==3 then selectedTaxPolicy=option; else selectedCompanyStrategy=option; end
                    for _,c in ipairs(controls) do c[1].SetText((value(step)==c[2] and "✓ " or "")..c[2]); end
                    selectedHelp.SetText(description);
                    refresh();
                end);
                button.SetText((value(step)==option and "✓ " or "")..option);
            end
            selectedHelp=label("Tap a choice to see what changes.","#B6C3CF");
            for _,c in ipairs(controls) do if value(step)==c[2] then selectedHelp.SetText(c[3]); end end
        elseif step==4 then
            label("Choose a unique name, 2–40 characters.","#B6C3CF");
            nameInput=CreateWideTextInput(body).SetPlaceholderText("Company name");
            if companyName~="" then nameInput.SetText(companyName); end
        else
            label("Ideology: "..tostring(selectedIdeology));
            label("Economy: "..tostring(selectedEconomicStrategy));
            label("Taxes: "..tostring(selectedTaxPolicy));
            label("Flagship: "..tostring(isReform and nation.flagshipCompanyName or companyName));
            label("Company strategy: "..tostring(selectedCompanyStrategy));
            if not isReform then
                label("If formal diplomacy is enabled, declare war before attacking. Confirming accepts this rule.","#FFD166");
            else
                label("Major reform: −15% economic confidence for 3 turns. Tax-only changes do not trigger this penalty.","#FFD166");
            end
        end
        if step~=4 then
            label("Projected impact","#67D5FF");
            preview={label(""),label(""),label(""),label(""),label(""),label("")};
            refresh();
        end
        local row=UI.CreateHorizontalLayoutGroup(body);
        if page>1 then UI.CreateButton(row).SetText("Back").SetPreferredHeight(44).SetOnClick(function()
            if nameInput then companyName=nameInput.GetText() or ""; end
            page=page-1; draw();
        end); end
        UI.CreateButton(row).SetText(step==6 and (isReform and "Confirm reform" or "Confirm setup") or "Continue").SetPreferredHeight(44).SetFlexibleWidth(1).SetOnClick(function()
            if step==6 then submit(); return; end
            if choose[step] and not value(step) then UI.Alert("Choose an option first."); return; end
            if nameInput then
                companyName=nameInput.GetText() or "";
                if #companyName<2 or #companyName>40 then UI.Alert("Use a company name with 2–40 characters."); return; end
            end
            page=page+1; draw();
        end);
        UI.CreateButton(body).SetText("How It Works").SetOnClick(function()
            game.CreateDialog(function(root,setMaxSize,setScrollable,dialogGame,closeDialog)
                setMaxSize(620,650); setScrollable(true);
                local wrap=UI.CreateVerticalLayoutGroup(root);
                ShowHowItWorks(wrap,true);
                UI.CreateButton(wrap).SetText("Close").SetOnClick(function() closeDialog(); end);
            end);
        end);
    end
    submit = function()

            if selectedIdeology
                == nil then


                UI.Alert(
                    "Please choose an ideology."
                );


                return;

            end


            if selectedEconomicStrategy
                == nil then


                UI.Alert(
                    "Please choose an economic strategy."
                );


                return;

            end


            if selectedTaxPolicy
                == nil then


                UI.Alert(
                    "Please choose a tax policy."
                );


                return;

            end


            if selectedCompanyStrategy
                == nil then


                UI.Alert(
                    "Please choose a company strategy."
                );


                return;

            end


            -- =================================================
            -- EXISTING NATION -> REFORM
            -- =================================================

            if isReform then


                if selectedIdeology
                        == nation.ideology

                    and selectedEconomicStrategy
                        == nation.economicStrategy

                    and selectedTaxPolicy
                        == nation.taxPolicy

                    and selectedCompanyStrategy
                        == nation.companyStrategy
                then


                    UI.Alert(
                        "No national policies were changed."
                    );


                    return;

                end


                SafeSendGameCustomMessage(game, 
                    "Submitting economic reform...",

                    {

                        type =
                            "reformNationalSetup",

                        ideology =
                            selectedIdeology,

                        economicStrategy =
                            selectedEconomicStrategy,

                        taxPolicy =
                            selectedTaxPolicy,

                        companyStrategy =
                            selectedCompanyStrategy

                    },

                    function(result)


                        UI.Alert(
                            result
                            and result.message
                            or
                            "Economic reform request processed."
                        );


                        if result ~= nil
                            and result.success then


                            ShowOverview(
                                parent,
                                game
                            );

                        end

                    end
                );


                return;

            end


            -- =================================================
            -- FIRST NATIONAL SETUP
            -- =================================================

            local companyName =
                companyNameInput.GetText();


            if companyName == nil
                or string.len(
                    companyName
                ) < 2 then


                UI.Alert(
                    "Please enter a flagship company name with at least 2 characters."
                );


                return;

            end


            SafeSendGameCustomMessage(game, 
                "Saving National Setup...",

                {

                    type =
                        "saveNationalSetup",

                    ideology =
                        selectedIdeology,

                    economicStrategy =
                        selectedEconomicStrategy,

                    taxPolicy =
                        selectedTaxPolicy,

                    companyName =
                        companyName,

                    companyStrategy =
                        selectedCompanyStrategy,

                    warRulesAcknowledged =
                        true

                },

                function(result)


                    UI.Alert(
                        result
                        and result.message
                        or
                        "National Setup request processed."
                    );


                    if result ~= nil
                        and result.success then


                        ShowOverview(
                            parent,
                            game
                        );

                    end

                end
            );

        end;


    if isReform then


        UI.CreateButton(area)
            .SetText(
                "CANCEL / BACK TO OVERVIEW"
            )
            .SetOnClick(function()


                ShowOverview(
                    parent,
                    game
                );

            end);

    end
    draw();

end
-- =========================================================
-- UNITED FRONTIER V4 UI OVERRIDES
-- Concise player-facing screens for infrastructure, intelligence,
-- conventional military, factions, and AI Manager.
-- =========================================================


local function UFV4ClampInt(v,lo,hi)
    return math.max(lo,math.min(hi,math.floor(tonumber(v) or lo)));
end

local function UFV4AssetHP(state,kind,tid,level)
    local maxHP=math.max(10,math.max(1,math.floor(tonumber(level) or 1))*10);
    local c=(state.assetCondition or {})[tostring(kind)..":"..tostring(tid)] or {};
    local missing=tonumber(c.damageHP);
    if missing==nil then missing=math.floor(maxHP*math.max(0,math.min(100,tonumber(c.damage) or 0))/100+0.5); end
    return math.max(0,maxHP-math.max(0,missing)),maxHP,c;
end

local function UFV4StructureName(kind)
    local n={Airbase="Airport"};
    return n[kind] or tostring(kind);
end

local function UFV4MaxLevel(kind)
    local m={
        Airbase=GetClientSetting("AirbaseMaxLevel",4),

    };
    return math.max(1,math.floor(tonumber(m[kind]) or 1));
end

local function UFV4BaseCost(kind)
    local c={
        Airbase=GetClientSetting("AirbaseBaseCost",350),

    };
    return math.max(0,math.floor(tonumber(c[kind]) or 0));
end

local function UFV4ResourceCostText(kind)
    if kind=="Airbase" then return " + "..tostring(GetClientSetting("AirbaseOilPerLevel",1)).." Oil + "..tostring(GetClientSetting("AirbaseIronPerLevel",1)).." Iron"; end


    return "";
end

local function UFV4PlayerButtons(area,game,title,onPick)
    UI.CreateLabel(area).SetText(title).SetColor("#9CCBFF");
    local economy=((Mod.PublicGameData or {}).globalEconomy or {}); local ourID=GetLocalPlayerID(game); local shown=0;
    local ids={}; for pid,n in pairs(economy.nations or {}) do if pid~=ourID and n and n.eliminated~=true then table.insert(ids,pid); end end
    table.sort(ids,function(a,b) return tostring(GetPlayerName(game,a))<tostring(GetPlayerName(game,b)); end);
    local row=nil;
    for i,pid in ipairs(ids) do
        if (i-1)%3==0 then row=UI.CreateHorizontalLayoutGroup(area); end
        local captured=pid;
        UI.CreateButton(row)
            .SetText(GetPlayerName(game,pid))
            .SetTextColor(GetPlayerUIColor(game,pid,"#FFFFFF"))
            .SetFlexibleWidth(1)
            .SetPreferredHeight(38)
            .SetOnClick(function() onPick(captured); end);
        shown=shown+1;
    end
    if shown==0 then UI.CreateLabel(area).SetText("No eligible nations.").SetColor("#888888"); end
end













function ShowFactionMenu(parent,game)
    local area=CreateContentArea(parent); local economy=((Mod.PublicGameData or {}).globalEconomy or {}); local dip=economy.diplomacy or {}; local factions=dip.factions or {}; local ourID=GetLocalPlayerID(game); local ourFID=(dip.playerFaction or {})[ourID]; local our=ourFID and factions[ourFID] or nil;
    UI.CreateLabel(area).SetText("FACTIONS").SetColor("#D4AF37"); UI.CreateLabel(area).SetText("Public directory, membership, exercises, resource and airport information, chat, and Faction wars.").SetColor("#BBBBBB");
    local alerts=((dip.factionAlerts or {})[ourID]) or {}; for i=#alerts,1,-1 do local a=alerts[i]; if a and a.seen~=true then UI.CreateLabel(area).SetText("⚠ "..tostring(a.kind or "FACTION NOTICE").." | "..tostring(a.text or "New Faction event")).SetColor("#FFB366"); local aid=tostring(a.id or ""); UI.CreateButton(area).SetText("ACKNOWLEDGE").SetOnClick(function() SafeSendGameCustomMessage(game,"Acknowledging...",{type="ackFactionAlert",alertID=aid},function(r) ShowFactionMenu(parent,game); end); end); break; end end
    UI.CreateLabel(area).SetText("FACTION DIRECTORY").SetColor("#9CCBFF"); local ids={}; for id,_ in pairs(factions) do table.insert(ids,id); end; table.sort(ids,function(a,b) return tonumber(a or 0)<tonumber(b or 0); end);
    if #ids==0 then UI.CreateLabel(area).SetText("No Factions have been created yet.").SetColor("#888888"); end
    for _,fid in ipairs(ids) do local f=factions[fid]; local count=0; local memberIDs={}; for pid,v in pairs(f.members or {}) do if v then count=count+1; table.insert(memberIDs,pid); end end; table.sort(memberIDs,function(a,b) return tostring(GetPlayerName(game,a))<tostring(GetPlayerName(game,b)); end); local leader=GetPlayerName(game,f.leaderPlayerID); local n=((economy.nations or {})[f.leaderPlayerID]) or {}; local ideology=tostring(n.ideology or "Mixed / Unknown");
        UI.CreateLabel(area).SetText(tostring(f.name or ("Faction "..tostring(fid)))).SetColor(fid==ourFID and "#79D279" or "#DDEEFF");
        UI.CreateLabel(area).SetText("Leader: "..leader.." | Members: "..tostring(count)).SetColor(GetPlayerUIColor(game,f.leaderPlayerID,"#FFFFFF"));
        UI.CreateLabel(area).SetText("Alignment: "..ideology).SetColor("#D4AF37");
        local memberRow=nil;
        for index,pid in ipairs(memberIDs) do
            if (index-1)%3==0 then memberRow=UI.CreateHorizontalLayoutGroup(area); end
            UI.CreateLabel(memberRow).SetText(GetPlayerName(game,pid)).SetColor(GetPlayerUIColor(game,pid,"#FFFFFF")).SetFlexibleWidth(1);
        end
        if our==nil then local cfid=fid; UI.CreateButton(area).SetText("REQUEST TO JOIN").SetOnClick(function() SafeSendGameCustomMessage(game,"Sending join request...",{type="requestJoinFaction",factionID=cfid},function(r) if r and r.message then UI.Alert(r.message); end; ShowFactionMenu(parent,game); end); end); end
    end
    if our==nil then
        UI.CreateLabel(area).SetText("CREATE A FACTION").SetColor("#D4AF37"); local inp=CreateWideTextInput(area).SetPlaceholderText("Faction name"); UI.CreateButton(area).SetText("CREATE").SetOnClick(function() SafeSendGameCustomMessage(game,"Creating Faction...",{type="createFaction",factionName=inp.GetText()},function(r) if r and r.message then UI.Alert(r.message); end; ShowFactionMenu(parent,game); end); end);
    else
        UI.CreateLabel(area).SetText("YOUR FACTION — "..tostring(our.name or ourFID)).SetColor("#79D279"); UI.CreateLabel(area).SetText("Leader: "..GetPlayerName(game,our.leaderPlayerID));
        UI.CreateLabel(area).SetText("MEMBERS").SetColor("#9CCBFF");
        for pid,v in pairs(our.members or {}) do if v then
            local cp=pid; local rr=UI.CreateHorizontalLayoutGroup(area); local txt=GetPlayerName(game,pid)..(pid==our.leaderPlayerID and " | LEADER" or ""); UI.CreateLabel(rr).SetText(txt).SetColor(GetPlayerUIColor(game,pid,"#FFFFFF")).SetFlexibleWidth(1);
            if our.leaderPlayerID==ourID and pid~=ourID then
                UI.CreateButton(rr).SetText("PROMOTE").SetOnClick(function() SafeSendGameCustomMessage(game,"Transferring leadership...",{type="promoteFactionLeader",targetPlayerID=cp},function(r) if r and r.message then UI.Alert(r.message); end; ShowFactionMenu(parent,game); end); end);
                UI.CreateButton(rr).SetText("REMOVE").SetOnClick(function() SafeSendGameCustomMessage(game,"Removing member...",{type="removeFactionMember",targetPlayerID=cp},function(r) if r and r.message then UI.Alert(r.message); end; ShowFactionMenu(parent,game); end); end);
            end
        end end
        if our.leaderPlayerID==ourID then
            UI.CreateLabel(area).SetText("INVITE NATION").SetColor("#9CCBFF");
            UFV4PlayerButtons(area,game,"SELECT NATION TO INVITE",function(pid)
                SafeSendGameCustomMessage(game,"Sending Faction invitation...",{type="inviteToFaction",targetPlayerID=pid},function(r) if r and r.message then UI.Alert(r.message); end; ShowFactionMenu(parent,game); end);
            end);
            UI.CreateLabel(area).SetText("JOIN REQUESTS").SetColor("#FFD166"); local jr=0; for pid,v in pairs(our.joinRequests or {}) do if v then jr=jr+1; local cp=pid; local rr=UI.CreateHorizontalLayoutGroup(area); UI.CreateLabel(rr).SetText(GetPlayerName(game,pid)).SetFlexibleWidth(1); UI.CreateButton(rr).SetText("ACCEPT").SetOnClick(function() SafeSendGameCustomMessage(game,"Accepting member...",{type="respondFactionJoinRequest",targetPlayerID=cp,accept=true},function(r) if r and r.message then UI.Alert(r.message); end; ShowFactionMenu(parent,game); end); end); UI.CreateButton(rr).SetText("DECLINE").SetOnClick(function() SafeSendGameCustomMessage(game,"Declining request...",{type="respondFactionJoinRequest",targetPlayerID=cp,accept=false},function(r) ShowFactionMenu(parent,game); end); end); end end; if jr==0 then UI.CreateLabel(area).SetText("No pending join requests.").SetColor("#888888"); end
            UI.CreateLabel(area).SetText("FACTION WAR").SetColor("#FF7B7B"); for _,tfid in ipairs(ids) do if tfid~=ourFID then local cf=tfid; local tf=factions[tfid]; UI.CreateButton(area).SetText("DECLARE WAR — "..tostring(tf.name or tfid)).SetOnClick(function() SafeSendGameCustomMessage(game,"Declaring Faction war...",{type="declareFactionWar",targetFactionID=cf,reason="Faction Conflict"},function(r) if r and r.message then UI.Alert(r.message); end; ShowFactionMenu(parent,game); end); end); end end
        end
        UI.CreateLabel(area).SetText("MILITARY EXERCISE").SetColor("#D4AF37"); local ex=our.militaryExercise or {}; local turn=tonumber(economy.currentEconomyTurn or economy.tradeTurn) or 0;
        if ex.active==true and turn<=tonumber(ex.endTurn or 0) then
            UI.CreateLabel(area).SetText("ACTIVE through Turn "..tostring(ex.endTurn).." | boosts your Recruiter output only if you contribute.").SetColor("#79D279"); local nation=(economy.nations or {})[ourID] or {}; local base=math.max(1,math.floor(tonumber(GetClientSetting("ArmyRecruiterArmiesPerTurn",4)) or 4)); local levels=math.max(0,math.floor(tonumber(nation.armyRecruiterLevels) or tonumber(nation.armyRecruiterCount) or 0)); local readiness=math.max(0,math.min(100,tonumber(nation.resourceMilitaryReadiness) or 100)); local unrest=tonumber(nation.resourceUnrest) or 0; local penalty=(unrest>=80 and 35) or (unrest>=60 and 20) or (unrest>=40 and 10) or (unrest>=20 and 5) or 0; local ideologyBonus=GetClientIdeologyRecruiterModifierPercent(nation); local normal=math.max(0,math.floor(base*levels*readiness/100*math.max(0,100+ideologyBonus-penalty)/100+0.5));
            if (ex.contributions or {})[ourID]==nil then for i=1,4 do local cost=math.max(0,math.floor(tonumber(GetClientSetting("FactionExerciseTier"..tostring(i).."Cost",({50,100,200,300})[i])) or 0)); local bonus=math.max(0,math.floor(tonumber(GetClientSetting("FactionExerciseTier"..tostring(i).."Bonus",({10,20,40,60})[i])) or 0)); local boosted=math.max(0,math.floor(base*levels*readiness/100*math.max(0,100+ideologyBonus-penalty+bonus)/100+0.5)); local cc=cost; UI.CreateButton(area).SetText(tostring(cost).." Commerce | "..tostring(normal).." → "..tostring(boosted).." troops/turn (+"..tostring(boosted-normal)..")").SetOnClick(function() SafeSendGameCustomMessage(game,"Joining exercise...",{type="contributeFactionExercise",amount=cc},function(r) if r and r.message then UI.Alert(r.message); end; ShowFactionMenu(parent,game); end); end); end else local c=(ex.contributions or {})[ourID]; UI.CreateLabel(area).SetText("Your contribution: "..tostring(c.commerce or 0).." Commerce | Recruiter bonus +"..tostring(c.bonusPercent or 0).."%").SetColor("#9CCBFF"); end
        else if our.leaderPlayerID==ourID then UI.CreateButton(area).SetText("START MILITARY EXERCISE").SetOnClick(function() SafeSendGameCustomMessage(game,"Starting exercise...",{type="startFactionExercise"},function(r) if r and r.message then UI.Alert(r.message); end; ShowFactionMenu(parent,game); end); end); end end
        UI.CreateLabel(area).SetText("FACTION CHAT").SetColor("#9CCBFF"); local chat=our.chat or {}; for i=math.max(1,#chat-5),#chat do local m=chat[i]; if m then UI.CreateLabel(area).SetText("T"..tostring(m.turn or "?").." "..GetPlayerName(game,m.playerID)..": "..tostring(m.text or "")).SetColor("#BBBBBB"); end end; local ci=CreateWideTextInput(area).SetPlaceholderText("Message faction..."); UI.CreateButton(area).SetText("SEND").SetOnClick(function() SafeSendGameCustomMessage(game,"Sending message...",{type="sendFactionChat",message=ci.GetText()},function(r) if r and r.message then UI.Alert(r.message); end; ShowFactionMenu(parent,game); end); end);
        if our.leaderPlayerID~=ourID then UI.CreateButton(area).SetText("LEAVE FACTION").SetOnClick(function() SafeSendGameCustomMessage(game,"Leaving Faction...",{type="leaveFaction"},function(r) if r and r.message then UI.Alert(r.message); end; ShowFactionMenu(parent,game); end); end); else UI.CreateButton(area).SetText("DISBAND FACTION").SetOnClick(function() SafeSendGameCustomMessage(game,"Disbanding Faction...",{type="disbandFaction"},function(r) if r and r.message then UI.Alert(r.message); end; ShowFactionMenu(parent,game); end); end); end
    end
    UI.CreateButton(area).SetText("BACK TO DIPLOMACY").SetOnClick(function() ShowDiplomacyMenu(parent,game); end);
end

function ShowAIManagerMenu(parent,game)
    local area=CreateContentArea(parent); local nation=GetOurNationState(game);
    UI.CreateLabel(area).SetText("AI MANAGER").SetColor("#62B6FF"); UI.CreateButton(area).SetText("BACK TO OVERVIEW").SetOnClick(function() ShowOverview(parent,game); end);
    if GetClientSetting("PlayerAIManagerEnabled",true)~=true then UI.CreateLabel(area).SetText("Disabled by host.").SetColor("#FF7B7B"); return; end
    if nation==nil or nation.setupComplete~=true then UI.CreateLabel(area).SetText("Complete National Setup first.").SetColor("#FFD166"); return; end
    UI.CreateLabel(area).SetText("Status: "..(nation.aiManagerEnabled==true and "ACTIVE" or "OFF")).SetColor(nation.aiManagerEnabled==true and "#79D279" or "#BBBBBB");
    UI.CreateLabel(area).SetText("Recurring budget: "..tostring(nation.aiManagerBudget or 100).." per turn").SetColor("#BBBBBB");
    UI.CreateLabel(area).SetText("One-time spending limit next turn: "..tostring(nation.aiManagerOneTimeBudget or 0)).SetColor("#BBBBBB");
    UI.CreateLabel(area).SetText("Payment reserved: "..tostring(nation.aiManagerOneTimeEscrow or 0).." Commerce").SetColor("#D7A6FF");
    UI.CreateLabel(area).SetText("LAST TURN SPENDING").SetColor("#9CCBFF");
    UI.CreateLabel(area).SetText("Total: "..tostring(nation.aiManagerSpentThisTurn or 0).." | Markets: "..tostring(nation.aiManagerMarketSpentThisTurn or 0)).SetColor("#BBBBBB");
    UI.CreateLabel(area).SetText("Economy: "..tostring(nation.aiManagerInvestmentSpentThisTurn or 0).." | Resources/Military: "..tostring(nation.aiManagerMilitarySpentThisTurn or 0)).SetColor("#BBBBBB");
    local function AddBudgetPresets(input,values)
        local presetRow=nil;
        for index,v in ipairs(values) do
            if (index-1)%2==0 then presetRow=UI.CreateHorizontalLayoutGroup(area); end
            local cv=v;
            UI.CreateButton(presetRow).SetText(tostring(v)).SetFlexibleWidth(1).SetPreferredHeight(38).SetOnClick(function() input.SetText(tostring(cv)); end);
        end
    end
    UI.CreateLabel(area).SetText("RECURRING BUDGET").SetColor("#FFD166"); local bi=CreateWideTextInput(area,300).SetText(tostring(nation.aiManagerBudget or 100)); AddBudgetPresets(bi,{100,250,500,1000,2500});
    UI.CreateButton(area).SetText("UPDATE / ACTIVATE").SetOnClick(function() local b=tonumber(bi.GetText()); if not b then UI.Alert("Enter a valid budget."); return; end; SafeSendGameCustomMessage(game,"Updating AI Manager...",{type="updateAIManager",enabled=true,budget=math.max(25,math.floor(b))},function(r) if r and r.message then UI.Alert(r.message); end; ShowAIManagerMenu(parent,game); end); end);
    UI.CreateLabel(area).SetText("ONE-TIME EXTRA BUDGET").SetColor("#D7A6FF"); local oi=CreateWideTextInput(area,300).SetText(tostring(nation.aiManagerOneTimeBudget or 1000)); AddBudgetPresets(oi,{500,1000,2500,5000});
    UI.CreateButton(area).SetText("PAY & RESERVE FOR NEXT TURN").SetOnClick(function() local b=tonumber(oi.GetText()); if not b then UI.Alert("Enter a valid amount."); return; end; SafeSendGameCustomMessage(game,"Reserving one-time payment...",{type="fundAIManagerOnce",amount=math.floor(b)},function(r) if r and r.message then UI.Alert(r.message); end; ShowAIManagerMenu(parent,game); end); end);
    UI.CreateLabel(area).SetText("Payment is deducted now. Unspent funding returns after next-turn processing. Only one payment can be pending.").SetColor("#D7A6FF");
    if nation.aiManagerEnabled==true then UI.CreateButton(area).SetText("PAUSE MANAGER NEXT TURN").SetOnClick(function() SafeSendGameCustomMessage(game,"Pausing AI Manager...",{type="updateAIManager",enabled=false,budget=nation.aiManagerBudget or 100},function(r) if r and r.message then UI.Alert(r.message); end; ShowAIManagerMenu(parent,game); end); end); end
    UI.CreateLabel(area).SetText("The manager prioritizes urgent needs, economy, resources, military, then market opportunities. Full rules are in How It Works.").SetColor("#888888");
end


local function UFIndustryRequirements(area)
    UI.CreateLabel(area).SetText("POWER GRIDS & CHIP MANUFACTURING").SetColor("#62B6FF");
    UI.CreateLabel(area).SetText("Host settings: Power Grids and Chip Manufacturing, Strategic Resources, and Military Systems must all be on.").SetColor("#BBBBBB");
    UI.CreateLabel(area).SetText("1. Power Grid: 150 Commerce + 1 Copper from your stockpile. Build on a territory you own.").SetColor("#BBBBBB");
    UI.CreateLabel(area).SetText("2. Chip Manufacturing: 250 Commerce + 1 Iron from your stockpile. Build on any territory you own. You need a Power Grid anywhere in your nation. If you lose your last grid, chip production pauses.").SetColor("#BBBBBB");
    UI.CreateLabel(area).SetText("3. Each powered factory turns 1 Rare Earths from your stockpile into 1 chip per turn. Your nation can store up to 10 chips.").SetColor("#BBBBBB");
    UI.CreateLabel(area).SetText("4. An Air Wing uses 1 chip if available for a 25% Commerce discount. Without chips, it costs the regular price.").SetColor("#BBBBBB");
    UI.CreateLabel(area).SetText("Find your chip balance and build buttons under Resources or Military → Power Grids & Chips. Neither building has upgrade levels.").SetColor("#BBBBBB");
end

function ShowIndustryMenu(parent,game,back)
    local area=CreateContentArea(parent);
    UI.CreateButton(area).SetText("BACK").SetOnClick(function() back(parent,game); end);
    local reason=UFIndustryUnavailableReason();
    if reason then
        UI.CreateLabel(area).SetText(reason).SetColor("#FFD166");
    elseif IsViewerMode(game) then
        ShowViewerModeNotice(area,"Spectators can read requirements but cannot build.");
    else
        local nation=GetOurNationState(game) or {};
        local stock=nation.resourceStockpile or {};
        UI.CreateLabel(area).SetText("Chips in stock: "..tostring(nation.industryChips or 0).." / 10").SetColor("#82CFFF");
        UI.CreateLabel(area).SetText("Materials in stock: Copper "..tostring(stock.Copper or 0).." | Iron "..tostring(stock.Iron or 0).." | Rare Earths "..tostring(stock["Rare Earths"] or 0)).SetColor("#BBBBBB");
        local industry=((Mod.PublicGameData or {}).globalEconomy or {}).industry or {};
        local standing=(game.LatestStanding or {}).Territories or {};
        local owned, sites, hasGrid={}, {}, false;
        for key in pairs(industry.grids or {}) do sites[key]=true; end
        for key in pairs(industry.fabs or {}) do sites[key]=true; end
        for key in pairs(sites) do
            local tid=tonumber(key); local terr=standing[tid];
            if terr and terr.OwnerPlayerID==GetLocalPlayerID(game) then
                local td=((game.Map or {}).Territories or {})[tid];
                local grid=(industry.grids or {})[key]; local fab=(industry.fabs or {})[key];
                hasGrid=hasGrid or grid==true;
                local name=grid and (fab and "Power Grid + Chip Manufacturing" or "Power Grid") or "Chip Manufacturing";
                owned[#owned+1]=(td and td.Name or key).." — "..name;
            end
        end
        if not hasGrid then UI.CreateLabel(area).SetText("No Power Grid. Factories cannot produce chips until you own one.").SetColor("#BBBBBB"); end
        table.sort(owned);
        for _,line in ipairs(owned) do UI.CreateLabel(area).SetText(line); end
        UI.CreateButton(area).SetText("BUILD POWER GRID").SetPreferredHeight(44).SetOnClick(function()
            UFShowTerritorySelector(parent,game,"Building Power Grid...",{type="buildIndustrialSite",kind="Grid"});
        end);
        local factory=UI.CreateButton(area).SetText("BUILD CHIP MANUFACTURING").SetPreferredHeight(44).SetInteractable(hasGrid);
        factory.SetOnClick(function()
            UFShowTerritorySelector(parent,game,"Building Chip Manufacturing...",{type="buildIndustrialSite",kind="Fab"});
        end);
    end
    UFIndustryRequirements(area);
end

function ShowHowItWorks(parent,standalone,resourceBack)
    local area=standalone==true and UI.CreateVerticalLayoutGroup(parent) or CreateContentArea(parent);
    if resourceBack then UI.CreateButton(area).SetText("Back to Resources").SetOnClick(function() resourceBack(); end); end
    local function Section(title,text,color)
        UI.CreateLabel(area).SetText(title).SetColor(color or "#FFD166");
        UI.CreateLabel(area).SetText(text).SetColor("#BBBBBB");
    end
    Section("RESOURCES & TRADING","Each facility produces units equal to its level: Lv.1 produces 1 per turn, Lv.2 produces 2, and Lv.3 produces 3. Every upgrade adds +1 production per turn and takes effect when the next turn advances. Stockpile shows Production, Available after trades, Need, Net and stored units. Stockpiles cover deficits before shortage penalties apply. Map Sites lists resource locations; Develop lets you build or upgrade facilities.","#67D5FF");
    Section("MILITARY RESOURCE UPKEEP","Each Recruiter level uses 1 Oil, 1 Food and 1 Iron per turn. Each live Tank uses 1 Oil and 1 Iron per turn. Each live Drone uses 1 Oil per turn. Each live Air Wing uses 1 Oil per turn. Tank and Drone purchase resources are still paid when ordered. Shortages reduce readiness; units are not deleted.","#FFB366");
    Section("TRADE PROPOSAL EXPIRATION","Unanswered Trade Agreement proposals expire automatically after four turns. Active agreements do not expire under this rule.","#81C784");
    Section("PUBLIC RESOURCE MARKET","Choose a resource, then Buy or Sell. The lowest asking price and highest buying price appear first. Each offer trades one time, in full. Posting reserves the seller's units or buyer's Commerce. Cancel under My Offers to reclaim it; unfilled offers expire after five turns. Up to five open offers per nation, 1–10 units per offer and 1–500 Commerce per unit. UN embargoes block new listings and trades.","#FFD166");
    Section("PRIVATE SUPPLY CONTRACTS","Private Deals handles recurring deliveries between nations. Up to 20 pending offers and 64 active contracts per nation. Only one active contract per resource and seller/buyer pair.","#FFD166");
    Section("RESOURCE USES & SHORTAGES","Airports and tanks use Oil and Iron; drones use Oil. Each Recruiter level needs 1 Oil, Food and Iron per turn. Gas and Coal support the economy. If Industry is enabled, Copper builds grids, Iron builds chip factories, and Rare Earths make chips. Uncovered units: Oil -15 readiness; Food -10 readiness and +3 unrest; Iron -12 readiness; Gas -5 readiness and -"..tostring(GetClientSetting("ResourceShortagePenaltyPercent",3)).."% Commerce; Coal/Copper -2% Commerce; Rare Earths -3 readiness and -1% Commerce; Lithium -2 readiness and -1% Commerce. National caps apply.","#FFD166");
    if resourceBack then return; end
    UI.CreateLabel(area).SetText("HOW UNITED FRONTIER WORKS").SetColor("#67D5FF");
    UI.CreateLabel(area).SetText("Deep strategy, simple controls: every action shows its cost, effect, and result.").SetColor("#FFFFFF");
    Section("COMMERCE TIMING & CITY ORDERS", "United Frontier purchases and prepaid investments deduct Commerce immediately. Pending investments, Resource Facilities and Recruiters may be cancelled before turn advancement for a refund. War.app processes its own city-building orders separately and may cancel all city construction when the remaining Commerce cannot cover it.", "#FFB366");
    Section("TRADE AGREEMENT INCOME", "Trade agreement bonuses are automatic and have no recurring fee. Overview shows base income, exact trade bonus, and expected combined income. Trade income is applied when the turn advances.", "#81C784");
    Section("MARKETS — START HERE", "Buy shares & funds opens Stocks and Global ETF. My portfolio shows your holdings and links to Diplomacy, where a player’s Portfolio tab shows their shares and market value. Rankings & news includes stock leaders, estimated military and Commerce bands, and one combined news feed. Trade & investing tools holds agreements, projects, and AI Manager.", "#67D5FF");
    Section("GROWTH, BALANCED & DIVIDEND STOCKS", "New listings start at 125% of the income-based price for Growth, 100% for Balanced, and 65% for Dividend. For a 60 Commerce base, that is 75, 60, and 39. The base dividend pools are 2%, 4%, and 5% of owner income respectively; Dividend rises to 6% at 5% income growth or 7% at 15% growth. With 500 owner income, 100 total shares, and 10 shares held, that accrues 1, 2, or 2.5 Commerce per payout at standard rates. Host settings scale base payouts. Acquired businesses can add to the pool. Fractions carry forward, and already-listed share prices are set by the market.", "#79D279");
    Section("COMPANY CONFIDENCE", "Taxes, ideology, economic strategy, unrest and reforms affect confidence. Acquisitions can improve base confidence. An active Sanction Card costs 10 confidence points, and active UN sanctions cost another 10. Multiple cards do not stack with each other. Confidence affects price movement, so a penalty does not guarantee a price drop. The penalty clears when the sanction expires.", "#FFB366");
    Section("OLYMPICS", "On Turn 1, the host chooses sports, dates, base prizes and whether betting is allowed from the Olympics tab. Add any affordable amount to your team. The host sets a minimum and optional maximum for each sport. Each team starts with equal draw weight and training improves odds with diminishing returns. Events with three or more eligible teams split prizes 50% / 30% / 20%; two-team events split 60% / 40% with no bronze. The best medal earns two turns of Commerce and Recruiter boosts after results. The host can set the first and last betting turns, after training and before results. Tap Refresh Betting Odds to fetch current estimated returns. Winning bettors split the separate pool by stake; more bets on a team can lower its payout multiplier without changing its chance of winning; you cannot bet on an event you entered. If an event has fewer eligible teams than its minimum, both pools are refunded. If nobody backs gold, all bets are refunded.", "#FFD166");
    Section("TOP 5 ETF HOLDINGS", "Shows up to five companies from the Global Market ETF's actual basket. The game has one ETF, and its holdings refresh every five turns.", "#D4AF37");
    Section("STOCK SALES & OWNERSHIP", "The first sale of newly issued shares pays the founder once: Growth 100%, Balanced 85%, Dividend 70%. Resales do not pay the founder again. Ongoing dividends are based on shares held. Compare last yield with price risk, and use whole shares when budgeting.", "#67D5FF");
    Section("EXAMPLE: SHARE PURCHASE", "Illustrative prices: 5 shares at 20 Commerce cost 100 before any applicable fees. If the price later reaches 24, the holding is worth 120. If it falls to 16, it is worth 80. You realize the gain or loss by selling; dividends depend on the company and game settings.", "#79D279");
    Section("MARKET RANKINGS — WHAT THE NUMBERS MEAN", "Top 5 Growth ranks the largest percentage price increases from the previous turn. Example: 20 → 24 is +20%. Top 5 Dividend ranks dividend Commerce paid per share and shows yield. Example: a 2 Commerce dividend at a 40 Commerce stock price is a 5% displayed yield. A high yield can still carry price risk.", "#79D279");
    Section("EXAMPLE: FLAGSHIP ACQUISITION", "Illustrative host settings: target market cap 3,000 × 150% premium = 4,500 Commerce purchase price. With 100 total shares, the cash-out value is 45 per share. An investor holding 20 shares receives 900 Commerce automatically. All other shareholders are paid first; the seller receives the remaining sale value plus the cash-out on shares the seller held. With a 100-share buyer priced at 44 and a target worth 3,800, buyer stock becomes 82 after rounding. At the default acquired-business earnings rate of 5%, its dividend pool rises by 190/turn: +1.90/share. Owning 20 shares adds 38/turn, not 190 national income. A 5,700 purchase takes 150 payments to recover from those 20 shares alone. Unheld shares receive no payout; fractional dividends carry forward. Earnings are generated by the game, not taken from the seller. Prices/base dividends may change. The host sets the rate for new acquisitions.", "#FFB347");
    Section("EXAMPLE: RESOURCE SHORTAGE", "Production 4 minus need 7 leaves a deficit of 3. A stockpile of 5 covers this turn and leaves 2. Next turn, the same deficit would leave 1 uncovered. Increase production or arrange a resource contract before the reserve runs out.", "#FFD166");
    Section("EXAMPLE: PLAYER ACTIONS", "Click a player name in Diplomacy. Their mobile overview shows relationship, Commerce/turn, policy, agreements, flagship, discovered strategic assets, and known airport infrastructure. Resource locations and airport locations are available without an Agency. At peace, you may propose a pact or alliance; at war, you may offer peace.", "#C792EA");
    Section("1. GETTING STARTED","Complete National Setup. Your ideology, economic strategy, taxes, and company strategy show hard numerical effects before you confirm. If setup is left incomplete through the host deadline, missing choices are assigned automatically. An unfinished target is never immune from war.","#FFD166");
    Section("2. ECONOMY, CONFIDENCE & UNREST","Commerce funds national actions. Company Confidence adds or subtracts 0.06 percentage points from flagship movement per point away from 50, capped at ±3 points. Example: 60 confidence adds 0.6 points. Unrest reduces Commerce and Recruiter production in visible tiers: 20–39 = -3% Commerce / -5% Recruiters; 40–59 = -7% / -10%; 60–79 = -12% / -20%; 80–100 = -20% / -35%.","#79D279");
    Section("3. RESOURCES","Resource locations are public in Resources. Filter My Resources, Neighbors, Ally / Faction, or All Nations, then select a resource type. Each location shows its owner and level and has a SHOW button. Oil and Iron build Airports; each Recruiter level needs 1 Oil, 1 Food and 1 Iron per turn. Tanks cost 1 Oil + 1 Iron when ordered and use 1 Oil + 1 Iron per turn. Drones cost 1 Oil when ordered and use 1 Oil per turn. Air Wings use 1 Oil per turn. Uranium is removed.","#67D5FF");
    Section("4. MILITARY INFRASTRUCTURE","Recruiters appear in MY ASSETS and RECRUITMENT with direct upgrades. Recruiter upgrade cost is base cost × next level (default L2: 500, L3: 750 gold); production level changes are scheduled for turn advancement. Recruiters use production levels, not strategic-building HP. Recruiter upgrades replace their existing map icon; they do not stack another Recruiter icon. Lv.1 = 10 max HP, Lv.2 = 20, Lv.3 = 30, Lv.4 = 40. Existing damage carries into an upgrade, so upgrading is not a free repair. Airports are the only airfield infrastructure. ","#8FBF6F");
    UFIndustryRequirements(area);
    Section("5. AIR OPERATIONS & AIRLIFT","When Airports are enabled, War.app Airlift Cards require an Airport at BOTH origin and destination. See Military for the current airport cost and deployment rules. They need no Power Grid. If Airports are disabled, normal War.app Airlift rules apply. AI follows the same routing rule.","#62B6FF");
    Section("6. COMBAT UNITS","Air Wings: 200 Commerce by default and 1 Oil maintenance per turn; deploy at an Airbase, capacity 2 per level. Special Forces: 180 Commerce, strength 5 by default. Tanks: 300 Commerce + 1 Oil + 1 Iron to purchase, then 1 Oil + 1 Iron maintenance per turn, strength 8. Drones: 150 Commerce + 1 Oil to purchase, then 1 Oil maintenance per turn, strength 2; deploy at an Airport. Host settings change costs, strength and national limits. Units appear on turn advance, move and fight through normal game orders, follow normal fog, and cannot be gifted or transferred to teammates.","#FFD166");
    Section("8. DIPLOMACY & FACTIONS","Diplomacy handles nation-to-nation wars, peace, NAPs, alliances, and trade. Factions have a public directory, leader/member management, join requests, chat, Military Exercises, and Faction wars. A Faction leader may declare war on another Faction; all members are notified and member wars propagate automatically.","#D4AF37");
    Section("AI VOLUNTARY WAR REQUIREMENTS","AI needs 70%+ military readiness and no Oil/Food/Iron shortage. With recruitment enabled: 1 Recruiter for nations of up to 3 territories, otherwise 2 (limited by the host station cap). Air Wings require an Airport for AI logistics readiness. Targets must share a land border and cannot have an active alliance, NAP, peace cooldown, or pending war. Same-faction targets are excluded. Host AI war chance 0 disables voluntary AI war rolls. Passing requirements makes war possible, not certain. Defensive wars and faction/coalition joins use separate rules.","#FFB366");
    Section("9. FACTION MILITARY EXERCISES","The Faction leader starts the exercise. Each member chooses a host-configured Commerce tier. The button shows hard troop numbers such as 10 → 14 troops/turn. The bonus applies only during the exercise; then a cooldown begins.","#D4AF37");
    Section("10. UNITED NATIONS","Security Council resolutions include sanctions, embargoes, aid, condemnation, and ceasefires. Active sanctions levy 10% of the target’s Commerce income each turn and add 5 unrest points when unrest is enabled. Other effects, including recovery, can change net unrest. Aid uses an adjustable Commerce amount within host limits. Resolution effects and durations are shown before submission.","#90CAF9");
    Section("12. AI MANAGER","Human players may authorize a recurring spending limit plus a one-time payment. The one-time payment is deducted immediately and reserved for next turn. Only one payment may be pending. During turn processing the manager spends from the funded balance; unspent funding is returned to available gold. Pausing the manager or disabling it returns pending funding during the next turn. Example: 1,000 gold, pay 500 now = 500 available plus 500 reserved. If the manager spends 300 in total next turn, 700 gold remains before other income or spending. Recurring budgets are spending limits, not immediate payments. The manager prioritizes urgent shortages, economy, resources/military, then market opportunities. AI nations use the same infrastructure/resource/airlift rules . At war, AI strategic spending comes first: Recruiters, resources, airports, Air Wings, Tanks and Drones. AI pauses new stock purchases, investment projects and city construction, while retaining stock selling and existing income. War spending keeps a limited reserve; disabled host systems are respected.","#62B6FF");
end


function ShowMilitaryMenu(parent,game)
    local area=CreateContentArea(parent); local state=UFPrivateMilitaryState();
    UI.CreateLabel(area).SetText("MILITARY").SetColor("#8FD694");
    UI.CreateLabel(area).SetText("Mod purchases deduct Commerce immediately. Keep enough available for War.app city orders.").SetColor("#FFB366");
    UFIndustryShortcut(area,parent,game,ShowMilitaryMenu);
    UI.CreateLabel(area).SetText("Airports, Air Wings, Special Forces, Tank Battalions and Drones.").SetColor("#BBBBBB");
    UI.CreateButton(area).SetText("RECRUITMENT").SetPreferredHeight(40).SetOnClick(function() ShowArmyRecruitersMenu(parent,game); end);
    UI.CreateLabel(area).SetText("YOUR AIRPORTS").SetColor("#62B6FF");
    local shown=UFShowOwnedRecruiterAssets(area,parent,game,ShowMilitaryMenu);
    local function airports(kind,field)
        for tid,lvl in pairs(state[field] or {}) do
            local territoryID=tonumber(tid) or tid; local level=tonumber(lvl) or 0;
            if level>0 then
                shown=shown+1; local td=game.Map and game.Map.Territories and game.Map.Territories[territoryID];
                local hp,maxHP=UFV4AssetHP(state,kind,territoryID,level);
                UI.CreateLabel(area).SetText((td and td.Name or tostring(territoryID)).." — "..UFV4StructureName(kind)).SetColor("#82CFFF");
                UI.CreateLabel(area).SetText("Level "..tostring(level).." | Health "..tostring(hp).."/"..tostring(maxHP)).SetColor("#BBBBBB");
                if level<UFV4MaxLevel(kind) then
                    UI.CreateButton(area).SetText("UPGRADE — "..tostring(UFV4BaseCost(kind)*(level+1)).." Commerce"..UFV4ResourceCostText(kind)).SetPreferredHeight(40).SetOnClick(function()
                        SafeSendGameCustomMessage(game,"Upgrading airport...",{type="buildStrategicMilitary",kind=kind,territoryID=territoryID},function(r) if r and r.message then UI.Alert(r.message); end; ShowMilitaryMenu(parent,game); end);
                    end);
                end
                if hp<maxHP then UI.CreateButton(area).SetText("REPAIR AIRPORT").SetPreferredHeight(40).SetOnClick(function() SafeSendGameCustomMessage(game,"Repairing airport...",{type="repairMilitaryAsset",kind=kind,territoryID=territoryID},function(r) if r and r.message then UI.Alert(r.message); end; ShowMilitaryMenu(parent,game); end); end); end
            end
        end
    end
    airports("Airbase","airbases");
    if shown==0 then UI.CreateLabel(area).SetText("No infrastructure built yet.").SetColor("#888888"); end
    UI.CreateLabel(area).SetText("BUILD AIRPORTS").SetColor("#62B6FF");
    for _,item in ipairs({{"Airbase","AirbasesEnabled"}}) do
        local kind=item[1];
        if GetClientSetting(item[2],true)==true and GetClientSetting("MilitaryExpansionEnabled",true)==true then
            UI.CreateLabel(area).SetText(UFV4StructureName(kind).." — "..tostring(UFV4BaseCost(kind)).." Commerce"..UFV4ResourceCostText(kind)).SetColor("#BBBBBB");
            UI.CreateButton(area).SetText("SELECT TERRITORY — "..string.upper(UFV4StructureName(kind))).SetPreferredHeight(44).SetOnClick(function() UFShowTerritorySelector(parent,game,"Building airport...",{type="buildStrategicMilitary",kind=kind}); end);
        end
    end
    UI.CreateLabel(area).SetText("PURCHASE UNITS").SetColor("#FFD166");
    local choices={
        {"Air Wing","AirWingsEnabled","AirWingBaseCost",200,"purchaseAirWing","Combat strength "..tostring(GetClientSetting("AirWingCombatStrength",25)).." | deploy at Airbase","airWings"},
        {"Special Forces","SpecialForcesEnabled","SpecialForcesBaseCost",180,"purchaseSpecialForces","Combat strength "..tostring(GetClientSetting("SpecialForcesCombatStrength",5)),"specialForces"},
        {"Tank Battalion","TanksEnabled","TankBaseCost",300,"purchaseTank","+ 1 Oil + 1 Iron purchase | 1 Oil + 1 Iron/turn | Combat strength "..tostring(GetClientSetting("TankCombatStrength",8)),"tanks","pendingTanks"},
        {"Drone","DronesEnabled","DroneBaseCost",150,"purchaseDrone","+ 1 Oil purchase | 1 Oil/turn | Combat strength "..tostring(GetClientSetting("DroneCombatStrength",2)).." | deploy at Airport","drones","pendingDrones"}
    };
    for _,item in ipairs(choices) do
        if GetClientSetting(item[2],true)==true and GetClientSetting("MilitaryExpansionEnabled",true)==true then
            local name,action=item[1],item[5]; local count=0; local pending=0;
            for _,n in pairs(state[item[7]] or {}) do count=count+(tonumber(n) or 0); end
            for _,n in pairs(item[8] and state[item[8]] or {}) do pending=pending+(tonumber(n) or 0); end
            local price=GetClientSetting(item[3],item[4]); local useChip=false;
            if action=="purchaseAirWing" then price,useChip=UFClientChipPrice(game,math.max(25,price)); end
            UI.CreateLabel(area).SetText(name.." — "..tostring(price).." Commerce"..(useChip and " + 1 chip" or "")).SetColor("#FFD166");
            UI.CreateLabel(area).SetText(item[6]).SetColor("#BBBBBB");
            if action=="purchaseAirWing" and UFClientIndustryEnabled() then
                UI.CreateLabel(area).SetText("Chips are optional. One chip saves 25% Commerce.").SetColor("#82CFFF");
            end
            UI.CreateLabel(area).SetText("Deployed: "..tostring(count).." | Pending: "..tostring(pending)).SetColor("#82CFFF");
            UI.CreateButton(area).SetText("PURCHASE "..string.upper(name)).SetPreferredHeight(44).SetOnClick(function() UFShowTerritorySelector(parent,game,"Purchasing "..name.."...",{type=action}); end);
        end
    end
    UI.CreateLabel(area).SetText("Units appear when the turn advances. Move and attack using normal game orders. Combat strength sets attack, defense and health; Air Wings use the separate values shown above.").SetColor("#BBBBBB");
end

# United Frontier — v16 Economy Audit Update

Economy timing update: investments are prepaid on confirmation, pending investments and scheduled Resource/Recruiter construction can be cancelled for refunds, and the Overview now displays exact trade income and prepaid orders. See ECONOMY_AUDIT_UPDATE.txt.

Approval candidate: see APPROVAL_REVIEW.txt for completed checks and the remaining
single-player/multiplayer tests. Common text fields are wider, duplicate resource
catalog storage is removed, and resource offer/contract growth is bounded.

This build includes public resource locations and filters, Airports, Air Wings, Special Forces, Tank Battalions, Drones, Recruiters, markets, diplomacy, factions and the United Nations.

Forward Airstrips, Power Grids, missiles, agencies, cyber operations, counterintelligence and Uranium are removed. Resource locations and owners are available directly in Resources. Map icons follow normal game fog.

Airport artwork and existing airport upgrade rules are unchanged. Recruiter upgrades replace the existing tier icon. The final map update preserves Airport, resource and Recruiter structures on the same territory.

Read INSTALL_V16.txt for upload instructions and V16_PATCH_NOTES.txt for current behavior and resource uses. Upload all eight Lua files and both image folders. Compatibility images are retained only so old maps can load until obsolete structures are cleaned.

New Air Wing, Tank Battalion and Drone unit artwork is included from v15. Helicopter artwork is a prepared asset only; Helicopters are not playable in this source.

Lua parsing, resource filters, Uranium retirement/refunds, removal enforcement, host settings, icon synchronization, acquisition settlement, diplomacy, Gift Card restrictions and crash-guard regression checks passed. Live game testing remains.

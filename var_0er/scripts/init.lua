DEBUG = true
ENABLE_DEBUG_LOG = DEBUG

-- ============================================================
-- Bulk-load performance
-- ============================================================
-- Location access rules are opaque "^$lm2_logic|..." Lua calls, so PopTracker
-- cannot dependency-track them and re-evaluates EVERY location rule on EVERY
-- item change -- and each rule runs a full CanReach flood-fill. On (re)connect
-- to a finished AP slot, hundreds of items and locations replay at once, so the
-- naive path is O(items x locations x flood-fill) and blocks the main thread
-- long enough for the AP socket to time out and disconnect. (Worse here: the ER
-- variant also loads the entrance + escape items and a dynamic entrance graph.)
--
-- AllowDeferredLogicUpdate lets PopTracker coalesce those into far fewer logic
-- passes (evaluated fewer times than items update), which is exactly "only do
-- the reachability work once per batch instead of once per item". The nil-guard
-- keeps older PopTracker builds (< 0.28.1, which lack the property) working
-- unchanged.
--
-- Note this line is now redundant on current builds: every variant carries the
-- 'ap' flag and manifest.json declares target_poptracker_version 0.31.0, so
-- PopTracker turns it on by itself. Keep it for older builds -- but it is also
-- the switch to flip first if reachability is ever suspected of not refreshing:
-- PopTracker's own release notes say to disable deferred logic update if it
-- breaks a pack, and `"allow_deferred_logic_update": false` in settings.json
-- overrides both this line and the default.
if Tracker.AllowDeferredLogicUpdate ~= nil then
    Tracker.AllowDeferredLogicUpdate = true
end

-- ============================================================
-- Entrance-variant asset prefix
-- ============================================================
-- The ER assets (entrance/escape items, locations, layouts and scripts) live
-- in var_0er/. PopTracker resolves a bare path as "<active variant>/<path>"
-- then "<path>", so bare paths only find them while var_0er is the ACTIVE
-- variant. var_3offline reuses this same file for the identical ER tracker on
-- a UAT connection, and reaches those assets by setting ER_ASSET_PREFIX to
-- "var_0er/" before loading this script -- which resolves at pack root from
-- any variant. Shared root assets stay bare; so does layouts/settings.json,
-- which each variant deliberately overrides with its own settings grid.
local ER = ER_ASSET_PREFIX or ""

-- ============================================================
-- Items
-- ============================================================
Tracker:AddItems("items/equipment.json")
Tracker:AddItems("items/sigils.json")
Tracker:AddItems("items/weapons.json")
Tracker:AddItems("items/software.json")
Tracker:AddItems("items/software_combos.json")
Tracker:AddItems("items/mantras.json")
Tracker:AddItems("items/collectibles.json")
Tracker:AddItems("items/ammo.json")
Tracker:AddItems("items/bosses.json")
Tracker:AddItems("items/logic.json")
Tracker:AddItems("items/settings.json")
Tracker:AddItems(ER .. "items/entrances.json")
Tracker:AddItems(ER .. "items/escape.json")
Tracker:AddItems(ER .. "items/npc_doors.json")
Tracker:AddItems("items/shop_marks.json")
Tracker:AddItems("items/cursed.json")

-- ============================================================
-- Locations
-- ============================================================
Tracker:AddLocations("locations/la-mulana.json")
Tracker:AddLocations("locations/roots_of_yggdrasil.json")
Tracker:AddLocations("locations/annwfn.json")
Tracker:AddLocations("locations/immortal_battlefield.json")
Tracker:AddLocations("locations/icefire_treetop.json")
Tracker:AddLocations("locations/divine_fortress.json")
Tracker:AddLocations("locations/shrine_of_the_frost_giants.json")
Tracker:AddLocations("locations/gate_of_the_dead.json")
Tracker:AddLocations("locations/takamagahara_shrine.json")
Tracker:AddLocations("locations/heavens_labyrinth.json")
Tracker:AddLocations("locations/valhalla.json")
Tracker:AddLocations("locations/dark_star_lords_mausoleum.json")
Tracker:AddLocations("locations/ancient_chaos.json")
Tracker:AddLocations("locations/hall_of_malice.json")
Tracker:AddLocations("locations/eternal_prison_doom.json")
Tracker:AddLocations("locations/eternal_prison_gloom.json")
Tracker:AddLocations("locations/spiral_hell.json")
Tracker:AddLocations("locations/tower_of_oannes.json")
Tracker:AddLocations("locations/starting_shop.json")
Tracker:AddLocations(ER .. "locations/entrances.json")
Tracker:AddLocations(ER .. "locations/npc_doors.json")
Tracker:AddLocations("locations/potlegend.json")
Tracker:AddLocations("locations/enemyglossary.json")
Tracker:AddLocations("locations/glossarylegend.json")


-- ============================================================
-- Maps
-- ============================================================
Tracker:AddMaps("maps/maps.json")
Tracker:AddMaps(ER .. "maps/npc_rooms.json")

-- ============================================================
-- Layouts
-- ============================================================
Tracker:AddLayouts("layouts/tracker.json")
Tracker:AddLayouts("layouts/items.json")
Tracker:AddLayouts("layouts/maps.json")
Tracker:AddLayouts("layouts/broadcast.json")
Tracker:AddLayouts("layouts/settings.json")
Tracker:AddLayouts(ER .. "layouts/entrances.json")
Tracker:AddLayouts(ER .. "layouts/escape.json")
Tracker:AddLayouts(ER .. "layouts/npc_doors.json")
Tracker:AddLayouts("layouts/shops.json")


-- ============================================================
-- Logic
-- ============================================================
-- NPC door shuffle tables first: logic.lua and entrance_mapping.lua read them at load.
ScriptHost:LoadScript(ER .. "scripts/npc_doors_data.lua")
ScriptHost:LoadScript(ER .. "scripts/logic.lua")
ScriptHost:LoadScript(ER .. "scripts/entrance_mapping.lua")
ScriptHost:LoadScript(ER .. "scripts/escape_route.lua")

-- ============================================================
-- AP Autotracking
-- ============================================================
ScriptHost:LoadScript("scripts/autotracking.lua")

-- NPC door shuffle: each NPC-room check is also hosted on its door triangle
-- (var_0er/locations/npc_doors.json), so AP clears both sections.
if LOCATION_MAPPING and NPC_EXTRA_PATHS then
    for id, paths in pairs(NPC_EXTRA_PATHS) do
        local list = LOCATION_MAPPING[id]
        if list then
            for _, p in ipairs(paths) do list[#list + 1] = p end
        end
    end
end

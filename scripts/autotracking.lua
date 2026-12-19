-- La-Mulana 2 AP PopTracker - Autotracking
-- scripts/autotracking.lua

ScriptHost:LoadScript("scripts/item_mapping.lua")
ScriptHost:LoadScript("scripts/location_mapping.lua")

-- Per-code reception counts. Reset by onClear, incremented by onItem.
-- Lets onItem assign instead of accumulate, so an imported state followed
-- by AP re-sync does not double-count progressives or consumables.
local prog = {}

-- AP replays its full location history on (re)connect; dedupe per session
-- so AvailableChestCount only decrements once per location id.
local seen_locations = {}

-- JSON-default AvailableChestCount per section, captured at script load
-- (before state restore touches counts). onClear restores from this so
-- AP's replay starts from a clean slate.
local default_chest_counts = {}
do
    local seen = {}
    for _, paths in pairs(LOCATION_MAPPING) do
        for _, code in ipairs(paths) do
            if not seen[code] and code:sub(1, 1) == "@" then
                seen[code] = true
                local o = Tracker:FindObjectForCode(code)
                if o then default_chest_counts[code] = o.AvailableChestCount end
            end
        end
    end
end

-- Glossary ROM item IDs form a contiguous range (BASE_ITEM_ID + 2000..2243,
-- all of which are glossary ROMs and nothing else). The glossary_hunt goal is
-- state.has_group("Glossary", required) on the apworld side, i.e. it counts
-- the ROMs the player *receives*, not the glossary locations they check --
-- with glossanity on, the ROM behind a glossary location is shuffled like any
-- other item. Counting checks instead would drift in both directions.
local GLOSSARY_ITEM_ID_MIN = 422000
local GLOSSARY_ITEM_ID_MAX = 422243

function onItem(index, item_id, item_name, player)
    if item_id >= GLOSSARY_ITEM_ID_MIN and item_id <= GLOSSARY_ITEM_ID_MAX then
        local g = Tracker:FindObjectForCode("glossary_count")
        if g then g.AcquiredCount = g.AcquiredCount + 1 end
        return
    end

    local item = ITEM_MAPPING[item_id]
    if not item or not item[1] then
        -- Not mapped (filler, weights, etc.) - ignore silently
        return
    end

    local code = item[1]
    local item_type = item[2]
    prog[code] = (prog[code] or 0) + 1
    local n = prog[code]

    if item_type == "toggle" then
        local o = Tracker:FindObjectForCode(code)
        if o then
            -- If this is an ammo item (code ends in _ammo), do NOT
            -- activate the weapon toggle. Ownership is only granted
            -- by the base weapon items (e.g., "bomb").
            if o.Type == "progressive_toggle" and code:sub(-5) == "_ammo" then
                -- Ignore ownership update for ammo filler
            else
                o.Active = true
            end
        end

    elseif item_type == "consumable" then
        local o = Tracker:FindObjectForCode(code)
        if o then o.AcquiredCount = n end

    elseif item_type == "progressive" then
        local o = Tracker:FindObjectForCode(code)
        if o then o.CurrentStage = n end

    elseif item_type == "progressive_beherit" then
        local o = Tracker:FindObjectForCode(code)
        if o then o.AcquiredCount = n end

    elseif item_type == "boss" then
        local o = Tracker:FindObjectForCode(code)
        if o then o.Active = true end

    elseif item_type == "guardian" then
        -- Guardian killed: set to dead stage
        -- bosses.json stages: [0]=FafnirA (ankh), [1]=Fafnir (dead)
        local o = Tracker:FindObjectForCode(code)
        if o then
            o.CurrentStage = 1  -- stage 1 = dead (Fafnir.png)
            o.Active = true
        end

    elseif item_type == "ankh" then
        -- Pickup count from AP. Killing a guardian no longer auto-deducts
        -- (see watcher below); the user adjusts manually.
        local o = Tracker:FindObjectForCode(code)
        if o then o.AcquiredCount = n end
        -- Show ankh on guardian icon if guardian-specific ankhs is ON
        -- bosses.json stages: [0]=FafnirA (ankh), [1]=Fafnir (dead)
        local guardian_code = item[3]
        if guardian_code then
            local setting = Tracker:FindObjectForCode("setting_guardian_ankhs")
            -- has() goes through ProviderCountForCode, which is the canonical
            -- "is this stage-coded provider currently active". Reading
            -- .Active/.CurrentStage off FindObjectForCode(stage_code) doesn't
            -- reliably reflect the parent progressive's state, so a manual
            -- "dead" mark could get reverted to the ankh stage on AP replay.
            if setting and setting.Active and not has(guardian_code) then
                local boss = Tracker:FindObjectForCode(guardian_code)
                if boss then
                    boss.CurrentStage = 0  -- stage 0 = has ankh (FafnirA.png)
                    boss.Active = true     -- colored
                end
            end
        end
    end
end

-- Reverse lookup: section path → shop mark code (populated after SHOP_MARK_TO_SECTIONS)
local SECTION_TO_SHOP_MARK = {}
-- Scouted item stage per shop location ID (populated by AddScoutHandler)
local LOCATION_ID_TO_SHOP_STAGE = {}

-- shop_marks.json stage indices. Stage 0 = sm_item (generic fallback).
local ITEM_TO_SHOP_STAGE = {
    [420190] = 1, -- Weights
    [420182] = 2, -- Shuriken Ammo
    [420183] = 3, -- Rolling Shuriken Ammo
    [420184] = 4, -- Earth Spear Ammo
    [420185] = 5, -- Flare Ammo
    [420186] = 6, -- Bomb Ammo
    [420187] = 7, -- Chakram Ammo
    [420188] = 8, -- Caltrops Ammo
    [420189] = 9, -- Pistol Ammo
}

-- Shop mark stage → subweapon item code. When a shop slot's icon
-- becomes an ammo type, flip the matching weapon's progressive stage
-- to 1 (the "has-ammo" icon). Active state (held/not-held) is
-- managed separately by onItem.
local SHOP_STAGE_TO_WEAPON_CODE = {
    [2] = "shuriken",
    [3] = "rolling_shuriken",
    [4] = "earth_spear",
    [5] = "flare_gun",
    [6] = "bomb",
    [7] = "chakram",
    [8] = "caltrops",
    [9] = "pistol",
}

local function SetSubweaponAmmoStage(stage, sm_code)
    local weapon_code = SHOP_STAGE_TO_WEAPON_CODE[stage]
    if not weapon_code then return end
    
    local weapon = Tracker:FindObjectForCode(weapon_code)
    if weapon then
        -- Cache current ownership. Scouting a shop should change the 
        -- icon (stage), but not grant the item (active).
        local was_active = weapon.Active
        weapon.CurrentStage = 1
        weapon.Active = was_active
    end
    -- Pistol Ammo in a starter shop is free, so logic no longer needs
    -- Money Fairy for CanUse(Pistol). Auto-mark it as found.
    if weapon_code == "pistol" and sm_code and sm_code:sub(1, 13) == "sm_startshop_" then
        local mf = Tracker:FindObjectForCode("boss_money_fairy")
        if mf and not mf.Active then mf.Active = true end
    end
end

function onLocation(location_id, location_name)
    if seen_locations[location_id] then return end
    seen_locations[location_id] = true

    local location_array = LOCATION_MAPPING[location_id]
    if not location_array or not location_array[1] then
        print(string.format("LM2: Unknown location ID %s (%s)", tostring(location_id), tostring(location_name)))
        return
    end
    for _, location in pairs(location_array) do
        local location_obj = Tracker:FindObjectForCode(location)
        if location_obj then
            if location:sub(1, 1) == "@" then
                location_obj.AvailableChestCount = location_obj.AvailableChestCount - 1
                -- If this is a shop slot, activate the shop memo icon
                local sm_code = SECTION_TO_SHOP_MARK[location]
                if sm_code then
                    local mark = Tracker:FindObjectForCode(sm_code)
                    if mark then
                        local stage = LOCATION_ID_TO_SHOP_STAGE[location_id]
                        if stage then
                            mark.CurrentStage = stage
                            SetSubweaponAmmoStage(stage, sm_code)
                        end
                        mark.Active = true
                    end
                end
            else
                location_obj.Active = true
            end
        else
            print(string.format("LM2: Could not find object for code %s", location))
        end
    end
end

function onClear(slot_data)
    prog = {}
    seen_locations = {}
    -- Restore JSON-default chest counts so AP's location replay decrements
    -- from a clean baseline rather than on top of already-decremented sections.
    for code, count in pairs(default_chest_counts) do
        local o = Tracker:FindObjectForCode(code)
        if o then o.AvailableChestCount = count end
    end
    -- Reset guardian tracking state
    for _, g in ipairs(GUARDIANS) do
        _guardian_was_dead[g] = false
    end
    -- Zero the glossary counter so the item replay rebuilds it from scratch
    -- rather than adding on top of a restored count.
    local gloss = Tracker:FindObjectForCode("glossary_count")
    if gloss then gloss.AcquiredCount = 0 end
end

-- PopTracker only injects the Archipelago global for variants carrying the
-- 'ap' manifest flag. var_3offline carries only 'uat', so every registration
-- in this file has to be conditional: without the guard the first one throws,
-- the script aborts, and everything below it -- the item watches, Go Mode, the
-- mantra and software labels, and ApplyMapLayouts, which is what defines the
-- map pane's content layout -- silently never runs.
AP_AVAILABLE = Archipelago ~= nil
if not AP_AVAILABLE then
    print("LM2: no Archipelago backend (UAT variant); AP handlers not registered")
end

if AP_AVAILABLE then
    Archipelago:AddItemHandler("*", onItem)
    Archipelago:AddLocationHandler("*", onLocation)
    Archipelago:AddClearHandler("", onClear)
end

-- ============================================================
-- Progressive Guardian State & Ankh Logic
-- Handles Ankh Jewel deduction and Stage skipping based on settings
--
-- bosses.json stages (progressive with allow_disabled):
--   Disabled (Active=false): grayed FafnirA
--   CurrentStage 0 (Active=true): colored FafnirA = has ankh
--   CurrentStage 1 (Active=true): colored Fafnir  = boss dead
-- ============================================================

GUARDIANS = {
    "fafnir", "kujata", "jormungand", "surtr", "vritra",
    "aten_ra", "anu", "echidna", "hel"
}

-- Track whether each guardian was previously dead (provides boss_X code)
_guardian_was_dead = {}
local _guardian_processing = false

for _, g in ipairs(GUARDIANS) do
    _guardian_was_dead[g] = false

    ScriptHost:AddWatchForCode("guardian_state_"..g, "guardian_"..g, function(code)
        if _guardian_processing then return end
        _guardian_processing = true

        local obj = Tracker:FindObjectForCode(code)
        if not obj then
            _guardian_processing = false
            return
        end

        local setting = Tracker:FindObjectForCode("setting_guardian_ankhs")
        local ankh_mode = setting and setting.Active

        -- When Guardian Ankhs is OFF, skip the ankh stage (CurrentStage 0)
        -- Jump directly between disabled and dead (CurrentStage 1)
        if not ankh_mode and obj.Active and obj.CurrentStage == 0 then
            if _guardian_was_dead[g] then
                -- Coming from dead (right-click backward): skip to disabled
                obj.Active = false
                obj.CurrentStage = 0
            else
                -- Coming from disabled (left-click forward): skip to dead
                obj.CurrentStage = 1
            end
        end

        -- Update remembered dead state (used by the navigation skip above).
        -- Ankh jewel count is no longer auto-deducted on guardian death; manual
        -- tracker adjustments collided with the auto-deduct/refund logic.
        _guardian_was_dead[g] = has("boss_" .. g)

        _guardian_processing = false
    end)
end

-- ============================================================
-- Guardian Kill Datastorage
-- Boss locations in the AP world are event-only (loc.address = None),
-- so the C# mod's LocationCheck never reaches the server's checked-
-- locations broadcast. Instead the mod mirrors each kill to a
-- slot-scoped datastorage key:
--   lamulana2_kill_<LocationID>_<team>_<slot> = 1
-- We subscribe to those keys and flip the corresponding guardian_<g>
-- progressive item to stage 1 (dead). The hosted_sync_* watch below
-- propagates the kill to its location section and the Go Mode watch.
-- ============================================================

-- LocationID enum name (as written by the C# mod) → guardian progressive code
-- Also read by scripts/uat.lua, which learns the same kills from a
-- `guardian_kills` variable instead of a datastorage key.
GUARDIAN_KILL_DS_NAMES = {
    {ds_name = "Fafnir",     code = "guardian_fafnir"},
    {ds_name = "Vritra",     code = "guardian_vritra"},
    {ds_name = "Kujata",     code = "guardian_kujata"},
    {ds_name = "AtenRa",     code = "guardian_aten_ra"},
    {ds_name = "Jormungand", code = "guardian_jormungand"},
    {ds_name = "Anu",        code = "guardian_anu"},
    {ds_name = "Surtr",      code = "guardian_surtr"},
    {ds_name = "Echidna",    code = "guardian_echidna"},
    {ds_name = "Hel",        code = "guardian_hel"},
}

-- Mini-boss kills and fairy unlocks ride the same lamulana2_kill_* keys (and
-- the same UAT `guardian_kills` variable). The C# EventFlagTracker derives
-- them from save flags. Each one is a plain toggle in bosses.json /
-- logic.json, so MarkEventDone just turns it on; the hosted_sync_* watch
-- below then clears its map section.
EVENT_KILL_DS_NAMES = {
    {ds_name = "Ratatoskr1",     code = "boss_ratatoskr_1"},
    {ds_name = "Nidhogg",        code = "boss_nidhogg"},
    {ds_name = "Kaliya",         code = "boss_kaliya"},
    {ds_name = "Ixtab",          code = "boss_ixtab"},
    {ds_name = "Heimdall",       code = "boss_heimdall"},
    {ds_name = "Cetus",          code = "boss_cetus"},
    {ds_name = "Ratatoskr2",     code = "boss_ratatoskr_2"},
    {ds_name = "Svipdagr",       code = "boss_svipdagr"},
    {ds_name = "Ratatoskr3",     code = "boss_ratatoskr_3"},
    {ds_name = "Vedfolnir",      code = "boss_vedfolnir"},
    {ds_name = "Vidofnir",       code = "boss_vidofnir"},
    {ds_name = "HuginandMunin",  code = "boss_hugin_and_munin"},
    {ds_name = "Balor",          code = "boss_balor"},
    {ds_name = "BadhbhCath",     code = "boss_badhbh_cath"},
    {ds_name = "Fenrir",         code = "boss_fenrir"},
    {ds_name = "Tezcatlipoca",   code = "boss_tezcatlipoca"},
    {ds_name = "Unicorn",        code = "boss_unicorn"},
    {ds_name = "Belial",         code = "boss_belial"},
    {ds_name = "RaijinandFujin", code = "boss_raijin_and_fujin"},
    {ds_name = "Daji",           code = "boss_daji"},
    {ds_name = "Griffin",        code = "boss_griffin"},
    {ds_name = "GlasyaLabolas",  code = "boss_glasya_labolas"},
    {ds_name = "Scylla",         code = "boss_scylla"},
    {ds_name = "Arachne",        code = "boss_arachne"},
    {ds_name = "VucubCaquix",    code = "boss_vucub_caquix"},
    {ds_name = "Jalandhara",     code = "boss_jalandhara"},
    {ds_name = "Ammit",          code = "boss_ammit"},
    {ds_name = "AngraMainyu",    code = "boss_angra_mainyu"},
    {ds_name = "Sekhmet",        code = "boss_sekhmet"},
    {ds_name = "Anzu",           code = "boss_anzu"},
    {ds_name = "Kisikillillake", code = "boss_ki_sikil_lil_la_ke"},
    {ds_name = "Ratatoskr4",     code = "boss_ratatoskr_4"},
    {ds_name = "Hraesvelgr",     code = "boss_hraesvelgr"},
    {ds_name = "WeaponFairy",    code = "boss_weapon_fairy"},
    {ds_name = "MoneyFairy",     code = "boss_money_fairy"},
    {ds_name = "KeyFairy",       code = "boss_key_fairy"},
}

function MarkEventDone(code)
    local obj = Tracker:FindObjectForCode(code)
    if obj and not obj.Active then obj.Active = true end
end

-- One entry point for any kill name, guardian or not. Used by both backends.
local _kill_name_handlers = nil
function ApplyKillName(ds_name)
    if not _kill_name_handlers then
        _kill_name_handlers = {}
        for _, g in ipairs(GUARDIAN_KILL_DS_NAMES) do
            local code = g.code
            _kill_name_handlers[g.ds_name] = function() MarkGuardianDead(code) end
        end
        for _, e in ipairs(EVENT_KILL_DS_NAMES) do
            local code = e.code
            _kill_name_handlers[e.ds_name] = function() MarkEventDone(code) end
        end
    end
    local h = _kill_name_handlers[tostring(ds_name)]
    if h then h() end
end

local _guardian_kill_key_to_code = {}

local function buildGuardianKillKey(ds_name)
    if not AP_AVAILABLE then return nil end
    local team = Archipelago.TeamNumber
    local player = Archipelago.PlayerNumber
    if team == nil or player == nil then return nil end
    return string.format("lamulana2_kill_%s_%d_%d", ds_name, team, player)
end

-- Flip one guardian's progressive item to the "dead" stage. Backend-agnostic:
-- AP reaches it through the datastorage callback below, UAT through the
-- `guardian_kills` variable.
function MarkGuardianDead(code)
    local obj = Tracker:FindObjectForCode(code)
    if not obj then return end

    -- bosses.json declares two stages per guardian: [0]=ankh-held (FafnirA),
    -- [1]=dead (Fafnir). With `allow_disabled: true`, PopTracker shifts the
    -- effective CurrentStage range — JSON stages[1] is reachable at
    -- CurrentStage=2 (verified empirically: stage=1 leaves has(boss_<g>)
    -- false; stage=2 sets it true).
    --
    -- Also: setting properties to their current value is a no-op; saved-state
    -- restore can leave the providers map stale even at the right stage. Bounce
    -- through Active=false → stage=0 → Active=true → stage=2 to force the
    -- watch chain to re-derive provided codes.
    if obj.Active then obj.Active = false end
    obj.CurrentStage = 0
    obj.Active = true
    obj.CurrentStage = 2
end

-- Maps a datastorage key to its LocationID name (guardian or event).
local function onGuardianKillUpdate(key, value, old_value)
    local ds_name = _guardian_kill_key_to_code[key]
    if not ds_name or tonumber(value) ~= 1 then return end
    ApplyKillName(ds_name)
end

if AP_AVAILABLE then
Archipelago:AddRetrievedHandler("lm2_guardian_kill_retrieved", onGuardianKillUpdate)
Archipelago:AddSetReplyHandler("lm2_guardian_kill_setreply", onGuardianKillUpdate)

Archipelago:AddClearHandler("lm2_guardian_kill_subscribe", function()
    _guardian_kill_key_to_code = {}
    local keys = {}
    for _, list in ipairs({GUARDIAN_KILL_DS_NAMES, EVENT_KILL_DS_NAMES}) do
        for _, g in ipairs(list) do
            local k = buildGuardianKillKey(g.ds_name)
            if k then
                _guardian_kill_key_to_code[k] = g.ds_name
                table.insert(keys, k)
            end
        end
    end
    if #keys > 0 then
        Archipelago:SetNotify(keys)
        Archipelago:Get(keys)
    end
end)
end

-- ============================================================
-- Entrance autotracking (var_0er / var_3offline only)
-- The mod records each shuffled exit the player goes through in one
-- slot-scoped datastorage object, grown with the `update` operation:
--   lamulana2_entrances_<team>_<slot> = { "<fromExitID>": <toExitID>, ... }
-- ApplyVisitedEntrances (entrance_mapping.lua) turns it into pairings; it
-- only exists in the ER variants, so this is inert on the others. UAT gets
-- the same object as the `entrances_visited` variable (uat.lua).
-- ============================================================

local _entrances_key = nil
-- NPC door shuffle edges: lamulana2_npc_doors_<team>_<slot> =
-- { "<source token>": "<target token>", ... }, the same tokens as
-- slot_data.npc_door_map (door ID, ExitID name or "room:<RoomID>"). One
-- directed edge per first use; coupling is decided by the tracker.
local _npc_doors_key = nil

local function onEntrancesUpdate(key, value, old_value)
    if key == _entrances_key then
        if ApplyVisitedEntrances then ApplyVisitedEntrances(value) end
    elseif key == _npc_doors_key then
        if ApplyVisitedNpcDoors then ApplyVisitedNpcDoors(value) end
    end
end

if AP_AVAILABLE then
Archipelago:AddRetrievedHandler("lm2_entrances_retrieved", onEntrancesUpdate)
Archipelago:AddSetReplyHandler("lm2_entrances_setreply", onEntrancesUpdate)

Archipelago:AddClearHandler("lm2_entrances_subscribe", function()
    if ResetVisitedEntrances then ResetVisitedEntrances() end
    _entrances_key = nil
    _npc_doors_key = nil
    if not ApplyVisitedEntrances then return end
    local team = Archipelago.TeamNumber
    local player = Archipelago.PlayerNumber
    if team == nil or player == nil then return end
    _entrances_key = string.format("lamulana2_entrances_%d_%d", team, player)
    _npc_doors_key = string.format("lamulana2_npc_doors_%d_%d", team, player)
    Archipelago:SetNotify({_entrances_key, _npc_doors_key})
    Archipelago:Get({_entrances_key, _npc_doors_key})
end)
end

-- ============================================================
-- Map tab auto-switch
-- The mod reports the Unity scene the player is standing in:
--   AP:  datastorage lamulana2_current_field_<team>_<slot> = "<scene>"
--   UAT: variable current_field (uat.lua)
-- Each known scene switches to its "Individual Maps" sub-tab. Boss
-- arenas, title and endings are never sent; anything not in the table
-- (including "" and fieldBlood, which straddles several areas) leaves
-- the tab alone. Gated by setting_autoswitch_map; turning it back on
-- jumps to the last reported field.
-- ============================================================

local FIELD_TO_MAP_TAB = {
    field00 = "Roots of Yggdrasil",
    field01 = "La-Mulana",
    field02 = "Annwfn",
    field03 = "Immortal Battlefield",
    field04 = "Icefire Treetop",
    field05 = "Divine Fortress",
    field06 = "Shrine of the Frost Giants",
    ["field06-2"] = "Shrine of the Frost Giants", -- SceaneNo 16, Tezcatlipoca side
    field07 = "Gate of the Dead",
    field08 = "Takamagahara Shrine",
    field09 = "Heavens Labyrinth",
    field10 = "Valhalla",
    field11 = "Dark Star Lords Mausoleum",
    field12 = "Ancient Chaos",
    field13 = "Hall of Malice",
    field14 = "Eternal Prison - Gloom",
    field15 = "Eternal Prison - Doom",
    -- Sub-fields whose checks live on the La-Mulana map.
    fieldL00 = "La-Mulana",  -- Gate of Guidance
    fieldL02 = "La-Mulana",  -- Mausoleum of Giants
    fieldL04 = "La-Mulana",  -- Spring in the Sky
    fieldL05 = "La-Mulana",  -- Inferno Cavern
    fieldL08 = "La-Mulana",  -- Endless Corridor
    fieldL11 = "La-Mulana",  -- Gate of Illusion
    -- Cavern / Altar / Cliff checks live on the Immortal Battlefield map.
    fieldP00 = "Immortal Battlefield",
    fieldP01 = "Immortal Battlefield",
    fieldP02 = "Immortal Battlefield",
    fieldSpace = "Dark Star Lords Mausoleum", -- Nibiru
    fieldLast = "Spiral Hell",
    -- DLC. The Tower of Oannes tab only exists with the DLC layout;
    -- ActivateTab on a missing title is a no-op.
    fieldEx1 = "Tower of Oannes",
    fieldEx2 = "Tower of Oannes",  -- Bailey
    fieldEden = "Tower of Oannes", -- Four Trials Reward Chest is on that map
}

local _current_field = nil

local function _autoswitch_on()
    local o = Tracker:FindObjectForCode("setting_autoswitch_map")
    return o ~= nil and o.Active == true
end

local function _switch_to_field(field)
    local tab = FIELD_TO_MAP_TAB[field]
    if not tab or not Tracker.UiHint then return end
    Tracker:UiHint("ActivateTab", "Individual Maps")
    Tracker:UiHint("ActivateTab", tab)
end

function ApplyCurrentField(value)
    if type(value) ~= "string" then return end
    _current_field = value
    if _autoswitch_on() then _switch_to_field(value) end
end

function ResetCurrentField()
    _current_field = nil
end

ScriptHost:AddWatchForCode("autoswitch_map_watch", "setting_autoswitch_map", function()
    if _current_field and _autoswitch_on() then _switch_to_field(_current_field) end
end)

local _current_field_key = nil

local function onCurrentFieldUpdate(key, value, old_value)
    if key == _current_field_key then ApplyCurrentField(value) end
end

if AP_AVAILABLE then
Archipelago:AddRetrievedHandler("lm2_current_field_retrieved", onCurrentFieldUpdate)
Archipelago:AddSetReplyHandler("lm2_current_field_setreply", onCurrentFieldUpdate)

Archipelago:AddClearHandler("lm2_current_field_subscribe", function()
    ResetCurrentField()
    _current_field_key = nil
    local team = Archipelago.TeamNumber
    local player = Archipelago.PlayerNumber
    if team == nil or player == nil then return end
    _current_field_key = string.format("lamulana2_current_field_%d_%d", team, player)
    Archipelago:SetNotify({_current_field_key})
    Archipelago:Get({_current_field_key})
end)
end

-- ============================================================
-- Natural Dissonance Count (random_dissonance OFF only)
-- When the seed leaves dissonance vanilla, the player's Beherit
-- absorbs dissonances naturally and the in-game flag[2,3] is
-- the cumulative count. The C# mod mirrors that value to a
-- slot-scoped datastorage key so the Beherit consumable
-- counter on the tracker stays in sync.
--
-- Key format: lamulana2_dissonance_<team>_<slot> = N
-- ============================================================

local _dissonance_random_mode = true  -- default-deny: only apply on random_dissonance==false seeds

local function buildDissonanceKey()
    if not AP_AVAILABLE then return nil end
    local team = Archipelago.TeamNumber
    local player = Archipelago.PlayerNumber
    if team == nil or player == nil then return nil end
    return string.format("lamulana2_dissonance_%d_%d", team, player)
end

-- random_dissonance ON means AP Progressive Beherit items drive the count
-- through onItem, and the external count must be ignored on both backends.
function SetDissonanceMode(random_dissonance)
    _dissonance_random_mode = (tonumber(random_dissonance) or 0) ~= 0
end

function SetDissonanceCount(n)
    if _dissonance_random_mode then return end
    n = tonumber(n)
    if not n or n < 0 then return end
    local obj = Tracker:FindObjectForCode("beherit")
    if obj then obj.AcquiredCount = n end
end

local function onDissonanceCountUpdate(key, value, old_value)
    SetDissonanceCount(value)
end

if AP_AVAILABLE then
Archipelago:AddRetrievedHandler("lm2_dissonance_retrieved", onDissonanceCountUpdate)
Archipelago:AddSetReplyHandler("lm2_dissonance_setreply", onDissonanceCountUpdate)

Archipelago:AddClearHandler("lm2_dissonance_subscribe", function(slot_data)
    -- random_dissonance ON: AP Progressive Beherit items drive the count
    -- through onItem already. Skip the datastorage path entirely.
    SetDissonanceMode(slot_data and slot_data.random_dissonance)
    if _dissonance_random_mode then return end

    local key = buildDissonanceKey()
    if key then
        Archipelago:SetNotify({key})
        Archipelago:Get({key})
    end
end)
end

-- ============================================================
-- AP Hint Highlights
-- Mirrors the server's hint list (_read_hints_<team>_<slot>) onto
-- the map sections as PopTracker highlights. Only hints for
-- locations in this world count (finding_player == us); found
-- hints clear. Both Retrieved and SetReply carry the full list,
-- so every update rebuilds the highlights from scratch.
-- ============================================================

-- AP HintStatus -> PopTracker Highlight. Status is absent on older
-- servers, which only send the found flag.
local HINT_STATUS_HIGHLIGHT = Highlight and {
    [0]  = Highlight.Unspecified,
    [10] = Highlight.NoPriority,
    [20] = Highlight.Avoid,
    [30] = Highlight.Priority,
    [40] = Highlight.None,
}

-- Grouped pot sections host several location ids; when more than
-- one is hinted the section shows the most important status.
local HINT_STATUS_RANK = { [30] = 4, [0] = 3, [10] = 2, [20] = 1 }

local _hinted_sections = {}

local function buildHintsKey()
    if not AP_AVAILABLE then return nil end
    local team = Archipelago.TeamNumber
    local player = Archipelago.PlayerNumber
    if team == nil or player == nil then return nil end
    return string.format("_read_hints_%d_%d", team, player)
end

local function clearHintHighlights()
    for code in pairs(_hinted_sections) do
        local obj = Tracker:FindObjectForCode(code)
        if obj then obj.Highlight = Highlight.None end
    end
    _hinted_sections = {}
end

local function onHintsUpdate(key, value, old_value)
    if not HINT_STATUS_HIGHLIGHT or key ~= buildHintsKey() then return end
    clearHintHighlights()
    if type(value) ~= "table" then return end

    local best = {}  -- section code -> hint status
    for _, hint in ipairs(value) do
        if hint.finding_player == Archipelago.PlayerNumber then
            local status = hint.status
            if status == nil then status = hint.found and 40 or 0 end
            if not hint.found and HINT_STATUS_RANK[status] then
                for _, code in ipairs(LOCATION_MAPPING[hint.location] or {}) do
                    if code:sub(1, 1) == "@" then
                        local cur = best[code]
                        if cur == nil or HINT_STATUS_RANK[status] > HINT_STATUS_RANK[cur] then
                            best[code] = status
                        end
                    end
                end
            end
        end
    end

    for code, status in pairs(best) do
        local obj = Tracker:FindObjectForCode(code)
        if obj then
            obj.Highlight = HINT_STATUS_HIGHLIGHT[status]
            _hinted_sections[code] = true
        end
    end
end

if AP_AVAILABLE and HINT_STATUS_HIGHLIGHT then
Archipelago:AddRetrievedHandler("lm2_hints_retrieved", onHintsUpdate)
Archipelago:AddSetReplyHandler("lm2_hints_setreply", onHintsUpdate)

Archipelago:AddClearHandler("lm2_hints_subscribe", function()
    clearHintHighlights()
    local key = buildHintsKey()
    if key then
        Archipelago:SetNotify({key})
        Archipelago:Get({key})
    end
end)
end

-- ============================================================
-- Boss Item → Hosted Section Sync
-- PopTracker's hosted_item only fires section→item; this watch
-- closes the loop the other way: when a boss code becomes
-- provided (toggle Active, or guardian progressive at the dead
-- stage), auto-clear the corresponding map section. When the
-- code goes unprovided again, restore the JSON-default count.
-- Section paths are extracted from each location JSON's
-- hosted_item entries.
-- ============================================================

local BOSS_HOSTED_SECTIONS = {
    ["boss_ammit"]                = "@Dark Star Lords Mausoleum/Ammit/Miniboss",
    ["boss_angra_mainyu"]         = "@Dark Star Lords Mausoleum/Angra Mainyu/Miniboss",
    ["boss_annwfn_right_shortcut"]= "@Annwfn/Annwfn Right Shortcut/Puzzle",
    ["boss_anu"]                  = "@Ancient Chaos/Anu/Guardian",
    ["boss_anzu"]                 = "@Ancient Chaos/Anzu/Miniboss",
    ["boss_arachne"]              = "@Heavens Labyrinth/Arachne/Miniboss",
    ["boss_aten_ra"]              = "@Dark Star Lords Mausoleum/Aten Ra/Guardian",
    ["boss_badhbh_cath"]          = "@Shrine of the Frost Giants/Badhbh Cath/Miniboss",
    ["boss_balor"]                = "@Shrine of the Frost Giants/Balor/Miniboss",
    ["boss_belial"]               = "@Takamagahara Shrine/Belial/Miniboss",
    ["boss_bergelmir"]            = "@Shrine of the Frost Giants/Bergelmir/Puzzle",
    ["boss_cetus"]                = "@Immortal Battlefield/Cetus/Miniboss",
    ["boss_daji"]                 = "@Takamagahara Shrine/Daji/Miniboss",
    ["boss_echidna"]              = "@Hall of Malice/Echidna/Guardian",
    ["boss_fafnir"]               = "@Roots of Yggdrasil/Fafnir/Guardian",
    ["boss_fenrir"]               = "@Shrine of the Frost Giants/Fenrir/Miniboss",
    ["boss_garm_statue_puzzle"]   = "@Eternal Prison - Gloom/Garm Statue Puzzle/Puzzle",
    ["boss_glasya_labolas"]       = "@Heavens Labyrinth/Glasya Labolas/Miniboss",
    ["boss_griffin"]              = "@Heavens Labyrinth/Griffin/Miniboss",
    ["boss_heimdall"]             = "@Annwfn/Heimdall/Miniboss",
    ["boss_hel"]                  = "@Eternal Prison - Doom/Hel/Guardian",
    ["boss_hom_ladder"]           = "@Hall of Malice/HoM Ladder/Puzzle",
    ["boss_hom_left_path"]        = "@Hall of Malice/HoM Left Path/Miniboss",
    ["boss_hom_middle_path"]      = "@Hall of Malice/HoM Middle Path/Miniboss",
    ["boss_hom_right_path"]       = "@Hall of Malice/HoM Right Path/Miniboss",
    ["boss_hraesvelgr"]           = "@Eternal Prison - Doom/Hraesvelgr/Miniboss",
    ["boss_hugin_and_munin"]      = "@Divine Fortress/Hugin and Munin/Miniboss",
    ["boss_ib_left_shortcut"]     = "@Immortal Battlefield/IB Left Shortcut/Puzzle",
    ["boss_ixtab"]                = "@Annwfn/Ixtab/Miniboss",
    ["boss_jalandhara"]           = "@Valhalla/Jalandhara/Miniboss",
    ["boss_jormungand"]           = "@Immortal Battlefield/Jormungand/Guardian",
    ["boss_kaliya"]               = "@Annwfn/Kaliya/Miniboss",
    ["boss_key_fairy"]            = "@Eternal Prison - Gloom/Key Fairy/Fairy",
    ["boss_ki_sikil_lil_la_ke"]   = "@Ancient Chaos/Ki sikil lil la ke/Miniboss",
    ["boss_kujata"]               = "@Annwfn/Kujata/Guardian",
    ["boss_money_fairy"]          = "@Dark Star Lords Mausoleum/Money Fairy/Fairy",
    ["boss_nidhogg"]              = "@Roots of Yggdrasil/Nidhogg/Miniboss",
    ["boss_ninth_child"]          = "@Spiral Hell/Ninth Child/FinalBoss",
    ["boss_raijin_and_fujin"]     = "@Takamagahara Shrine/Raijin and Fujin/Miniboss",
    ["boss_ratatoskr_1"]          = "@Roots of Yggdrasil/Ratatoskr 1/Miniboss",
    ["boss_ratatoskr_2"]          = "@Immortal Battlefield/Ratatoskr 2/Miniboss",
    ["boss_ratatoskr_3"]          = "@Icefire Treetop/Ratatoskr 3/Miniboss",
    ["boss_ratatoskr_4"]          = "@Eternal Prison - Gloom/Ratatoskr 4/Miniboss",
    ["boss_sakit_puzzle"]         = "@Eternal Prison - Gloom/Sakit Puzzle/Puzzle",
    ["boss_scylla"]               = "@Heavens Labyrinth/Scylla/Miniboss",
    ["boss_sekhmet"]              = "@Dark Star Lords Mausoleum/Sekhmet/Miniboss",
    ["boss_surtr"]                = "@Icefire Treetop/Surtr/Guardian",
    ["boss_svipdagr"]             = "@Immortal Battlefield/Svipdagr/Miniboss",
    ["boss_tezcatlipoca"]         = "@BloodTez/Tezcatlipoca/Miniboss",
    ["boss_unicorn"]              = "@Gate of the Dead/Unicorn/Miniboss",
    ["boss_vedfolnir"]            = "@Icefire Treetop/Vedfolnir/Miniboss",
    ["boss_vidofnir"]             = "@Icefire Treetop/Vidofnir/Miniboss",
    ["boss_vritra"]               = "@Valhalla/Vritra/Guardian",
    ["boss_vucub_caquix"]         = "@Valhalla/Vucub Caquix/Miniboss",
    ["boss_weapon_fairy"]         = "@Shrine of the Frost Giants/Weapon Fairy/Fairy",
    ["boss_white_pedestals"]      = "@Gate of the Dead/White Pedestals/Puzzle",
}

-- Extra sections hosting the same boss code. The NPC door shuffle room
-- triangles (var_0er/locations/npc_doors.json) carry their own copy of each
-- fairy section; these paths only exist in var_0er (nil lookups elsewhere).
local BOSS_EXTRA_HOSTED_SECTIONS = {
    ["boss_weapon_fairy"] = {"@Fairy General Room/Weapon Fairy"},
    ["boss_money_fairy"]  = {"@Fairy Lieut. Room/Money Fairy"},
    ["boss_key_fairy"]    = {"@Fairy Corporal Room/Key Fairy"},
}

local function HostedSectionPaths(boss_code)
    local paths = {}
    local main = BOSS_HOSTED_SECTIONS[boss_code]
    if main then paths[#paths + 1] = main end
    for _, p in ipairs(BOSS_EXTRA_HOSTED_SECTIONS[boss_code] or {}) do
        paths[#paths + 1] = p
    end
    return paths
end

local _hosted_section_defaults = {}
for boss_code, _ in pairs(BOSS_HOSTED_SECTIONS) do
    for _, section_path in ipairs(HostedSectionPaths(boss_code)) do
        local s = Tracker:FindObjectForCode(section_path)
        if s then _hosted_section_defaults[section_path] = s.AvailableChestCount end
    end
end

local function SyncHostedSection(boss_code)
    local provided = has(boss_code)
    for _, section_path in ipairs(HostedSectionPaths(boss_code)) do
        local s = Tracker:FindObjectForCode(section_path)
        if s then
            if provided then
                s.AvailableChestCount = 0
            else
                s.AvailableChestCount = _hosted_section_defaults[section_path] or 1
            end
        end
    end
end

local _hosted_sync_idx = 0
for boss_code, _ in pairs(BOSS_HOSTED_SECTIONS) do
    _hosted_sync_idx = _hosted_sync_idx + 1
    ScriptHost:AddWatchForCode("hosted_sync_" .. _hosted_sync_idx, boss_code, function()
        SyncHostedSection(boss_code)
    end)
end

-- ============================================================
-- Go Mode: light the standalone `go_mode` item once the seed's
-- victory condition is logically reachable.
--
-- Which condition that is depends on the Goal option, so each
-- branch mirrors the access rule of the location that ends the
-- seed. boss_ninth_child is NOT that indicator: it is the final
-- boss's own kill toggle, tracked like every other boss.
-- ============================================================

-- Goal stage indices match the apworld Goal option values (see the
-- setting_goal write in the slot_data handler below).
local GOAL_BEAT_GAME    = 0
local GOAL_BEAT_DLC     = 1
local GOAL_GLOSSARY     = 2

local function GoalStage()
    local o = Tracker:FindObjectForCode("setting_goal")
    if o then return o.CurrentStage end
    return GOAL_BEAT_GAME
end

-- beat_the_game: mirrors the @Spiral Hell/Ninth Child/FinalBoss access rule.
-- The guardian gate (random_dissonance ? RequiredGuardians() : Anu) is
-- deliberately absent: reaching SpiralHell already implies it (the Spiral Boat
-- soul gate costs RequiredGuardians; vanilla CanSealCorridor needs Anu), so
-- repeating it here would just risk the two drifting.
local function CanBeatNinthChild()
    return CanReach("SpiralHell")
        and CanChant("Heaven") and CanChant("Earth") and CanChant("Sun")
        and CanChant("Moon") and CanChant("Fire") and CanChant("Sea")
        and CanChant("Wind") and CanChant("Mother") and CanChant("Child")
        and CanChant("Night")
        and Dissonance(6)
        and has("grapple_claw") and has("feather") and has("flame_torc")
        and ((OrbCount(8) and (has("whip3") or has("axe")))
             or (MinimalLogic() and MeleeAttack()))
end

-- beat_the_dlc: the DLC's final boss, which is also the whole of the
-- @Tower of Oannes/DLC Boss Reward Chest/Chest rule. Fish-Gear mk-2 turboR has
-- no boss item of its own, so IsDead resolves it through EVENT_LOGIC and the
-- Tower of Oannes miniboss chain leading up to it.
local function CanBeatDLC()
    return IsDead("Fish-Gear mk-2 turboR")
end

-- glossary_hunt: no boss to reach, the goal is the counter itself. Returns
-- collected/required alongside the verdict so the icon can show the progress.
-- setting_glossary_hunt_count is 0 on any seed that isn't a glossary hunt,
-- which would otherwise make "collected >= required" trivially true.
local function GlossaryHuntProgress()
    local need = Tracker:FindObjectForCode("setting_glossary_hunt_count")
    local have = Tracker:FindObjectForCode("glossary_count")
    if not need or not have or need.AcquiredCount <= 0 then return false, 0, 0 end
    return have.AcquiredCount >= need.AcquiredCount, have.AcquiredCount, need.AcquiredCount
end

function UpdateGoMode()
    local obj = Tracker:FindObjectForCode("go_mode")
    if not obj then return end

    local goal = GoalStage()
    local can_go
    -- Only the glossary hunt has a number worth showing: the other two goals
    -- are a plain yes/no, so their overlay is cleared rather than left behind
    -- from a previous connect.
    local overlay = ""
    if goal == GOAL_BEAT_DLC then
        can_go = CanBeatDLC()
    elseif goal == GOAL_GLOSSARY then
        local done, have, need = GlossaryHuntProgress()
        can_go = done
        if need > 0 then overlay = string.format("%d/%d", have, need) end
    else
        can_go = CanBeatNinthChild()
    end

    obj.Active = can_go and true or false
    obj:SetOverlayAlign("right")
    obj:SetOverlayFontSize(11)
    obj:SetOverlay(overlay)
end

-- The nine vanilla soul gates. Their cost_ items feed CanReach() through
-- SoulGateCost(), so a cost the player fills in (or that arrives with the
-- seed) can open the route to Spiral Hell on its own.
local SOUL_GATE_CODES = {
    "er_roots_of_yggdrasil_bottom_soul_gate__d_6", "er_divine_fortress_soul_gate__c_5",
    "er_annwfn_soul_gate__a_4", "er_shrine_of_the_frost_giants_main_soul_gate__e_4",
    "er_immortal_battlefield_top_right_gate__h_2", "er_gate_of_the_dead_soul_gate__c_4",
    "er_immortal_battlefield_bottom_left_gate__b_7", "er_takamagahara_shrine_top_main_soul_gate__d_1",
    "er_icefire_treetop_under_ratatoskr_soul_gate__g_3", "er_heavens_labyrinth_soul_gate__e_5",
    "er_icefire_treetop_vidofnir_soul_gate__d_6", "er_eternal_prison_gloom_soul_gate__d_2",
    "er_shrine_of_the_frost_giants_balor_soul_gate__e_1", "er_valhalla_soul_gate__e_2",
    "er_takamagahara_shrine_belial_soul_gate__b_1", "er_ancient_chaos_soul_gate__c_1",
    "er_immortal_battlefield_spiral_boat_soul_gate_d_4", "er_hall_of_malice_soul_gate__d_3",
}

-- Codes whose changes can affect go mode reachability
local GO_MODE_WATCH_CODES = {
    -- Which goal we are even measuring
    "setting_goal", "setting_logic",
    -- Direct Ninth Child requirements
    "grapple_claw", "feather", "flame_torc", "sacred_orb",
    "whip3", "axe", "whip1", "knife", "rapier", "katana",
    -- Mantras + chanting
    "djed", "mantra_app",
    "mantra_heaven", "mantra_earth", "mantra_sun", "mantra_moon",
    "mantra_fire", "mantra_sea", "mantra_wind",
    "mantra_mother", "mantra_child", "mantra_night",
    -- Corridor / dissonance
    "beherit", "dissonance",
    -- Spiral Hell access path (IBBoat via HoM in vanilla; flood-fill
    -- handles var_er entrance pairings via CanReach.)
    "secret_treasure", "death_sigil", "earth_spear_ammo", "holy_grail",
    "boss_hom_ladder", "boss_hom_middle_path",
    "cog_of_antiquity", "life_sigil",
    -- Backside reachability. With setting_require_fdc on, FDC gates every
    -- non-internal exit into a backside area; with setting_require_totem on,
    -- Hand Scanner + Totem Pole gate the Tower of Oannes checkpoint rooms
    -- (see FDCGate in logic.lua).
    "origin_sigil", "birth_sigil",
    "setting_require_fdc", "setting_require_totem", "fdc", "scanner", "totem_pole",
    -- Guardian kills (soul gates + GuardianKills). Watch the boss_*
    -- provider codes so we react both to AP-delivered guardian items
    -- and to manual guardian_* progressive toggles.
    "boss_fafnir", "boss_vritra", "boss_kujata",
    "boss_aten_ra", "boss_jormungand", "boss_anu",
    "boss_surtr", "boss_echidna", "boss_hel",
    -- Key movement items
    "glove", "claydoll_suit", "ice_cloak", "anchor",
    -- Tower of Oannes miniboss chain (beat_the_dlc goal)
    "rebirth_sigil", "gale_fibula", "lamp_of_time", "ring",
    "vajra", "gauntlet", "spaulder", "boss_money_fairy",
    "flare_gun", "flare_gun_ammo", "pistol", "pistol_ammo",
    "bomb", "bomb_ammo",
    "setting_oannesanity", "setting_dlc_logic", "setting_costumesanity",
    -- Glossary hunt goal
    "glossary_count", "setting_glossary_hunt_count",
    -- Settings
    "setting_life_for_hom", "setting_start",
    "setting_random_dissonance", "setting_req_guardians",
    -- Entrance pairings only move a plain Lua table, so ER_PAIRINGS edits are
    -- published as a bump of this counter (entrance_mapping.NotifyPairingsChanged).
    -- That is also what fires after a save is restored, which is the only
    -- chance this indicator gets to catch up with a reloaded session.
    "er_logic_nonce",
}

for _, gate_code in ipairs(SOUL_GATE_CODES) do
    table.insert(GO_MODE_WATCH_CODES, "cost_" .. gate_code)
end

for i, watch_code in ipairs(GO_MODE_WATCH_CODES) do
    ScriptHost:AddWatchForCode("go_mode_watch_" .. i, watch_code, function()
        UpdateGoMode()
    end)
end

-- ============================================================
-- Beherit Image: swap icon at count thresholds
-- ============================================================

ScriptHost:AddWatchForCode("beherit_image", "beherit", function()
    local obj = Tracker:FindObjectForCode("beherit")
    if not obj then return end
    local c = obj.AcquiredCount
    if c >= 7 then
        obj.Icon = ImageReference:FromPackRelativePath("images/UseItems/Beherit3.png")
    elseif c >= 2 then
        obj.Icon = ImageReference:FromPackRelativePath("images/UseItems/Beherit2.png")
    else
        obj.Icon = ImageReference:FromPackRelativePath("images/UseItems/Beherit1.png")
    end
end)

-- ============================================================
-- Guardian Souls display (SG0-SG9 stages)
-- With shuffle_guardian_souls on, the stage is the souls received (AP items or
-- manual clicks). With it off, souls aren't items, so the stage just mirrors
-- the guardian kill count and a manual click snaps back to it.
-- ============================================================

local _souls_syncing = false
local function SyncGuardianSouls()
    if _souls_syncing or has("setting_shuffle_guardian_souls") then return end
    local obj = Tracker:FindObjectForCode("guardian_souls")
    if not obj then return end
    local kills = 0
    for _, g in ipairs(GUARDIANS) do
        if has("boss_" .. g) then kills = kills + 1 end
    end
    if obj.CurrentStage ~= kills then
        _souls_syncing = true
        obj.CurrentStage = kills
        _souls_syncing = false
    end
end

ScriptHost:AddWatchForCode("guardian_souls_sync", "guardian_souls", SyncGuardianSouls)
ScriptHost:AddWatchForCode("guardian_souls_setting", "setting_shuffle_guardian_souls", SyncGuardianSouls)
for _, g in ipairs(GUARDIANS) do
    ScriptHost:AddWatchForCode("guardian_souls_kill_" .. g, "guardian_" .. g, SyncGuardianSouls)
end

-- ============================================================
-- Shop Mark → Subweapon Sync  (DISABLED — too expensive on reconnect)
-- When a shop is marked with ammo, flip the subweapon's
-- progressive_toggle to the ammo stage (stage 1).
-- ============================================================

-- local SHOP_MARK_PREFIXES = {
--     {"nebur",3}, {"modro",3}, {"sidro",3}, {"hiner",4},
--     {"korobock",3}, {"shuhoka",3}, {"pym",3}, {"btk",3},
--     {"mino",3}, {"bargainduck",3}, {"venum",3}, {"peibalusa",3},
--     {"hiro",3}, {"hydlit",3}, {"aytum",3}, {"kero",3},
--     {"ashgeen",3}, {"fairylan",3}, {"megarock",3}, {"startshop",3}
-- }
--
-- local SHOP_MARK_CODES = {}
-- for _, info in ipairs(SHOP_MARK_PREFIXES) do
--     for slot = 1, info[2] do
--         table.insert(SHOP_MARK_CODES, "sm_" .. info[1] .. "_" .. slot)
--     end
-- end
--
-- -- shop_marks.json stage index → subweapon code
-- -- Stage 0: question_mark, 1: Weight, 2-9: ammo, 10: Item
-- local SHOP_STAGE_TO_WEAPON = {
--     [2] = "shuriken", [3] = "rolling_shuriken", [4] = "earth_spear",
--     [5] = "flare_gun", [6] = "bomb", [7] = "chakram",
--     [8] = "caltrops", [9] = "pistol"
-- }
--
-- local _shop_sync_processing = false
--
-- function UpdateSubweaponsFromShops()
--     if _shop_sync_processing then return end
--     _shop_sync_processing = true
--
--     -- Collect which ammo types are marked in any active (confirmed) shop mark
--     local ammo_marked = {}
--     for _, sm_code in ipairs(SHOP_MARK_CODES) do
--         local obj = Tracker:FindObjectForCode(sm_code)
--         if obj and obj.Active then
--             local weapon = SHOP_STAGE_TO_WEAPON[obj.CurrentStage]
--             if weapon then ammo_marked[weapon] = true end
--         end
--     end
--     -- Set subweapon progressive_toggle to ammo stage only when
--     -- the weapon is already found (Active) AND a shop has the ammo marked
--     for _, weapon_code in pairs(SHOP_STAGE_TO_WEAPON) do
--         local obj = Tracker:FindObjectForCode(weapon_code)
--         if obj and obj.Active and ammo_marked[weapon_code] then
--             if obj.CurrentStage ~= 1 then
--                 obj.CurrentStage = 1
--             end
--         end
--     end
--
--     _shop_sync_processing = false
-- end

-- ============================================================
-- Shop Mark → Section Check Sync
-- When a shop location is checked via AP, set hosted item to
-- sm_item icon.  (Subweapon sync watches removed for perf.)
-- ============================================================

local SHOP_MARK_TO_SECTIONS = {
    ["sm_nebur_1"] = {"@La-Mulana/Nebur/Shop Slot 1"},
    ["sm_nebur_2"] = {"@La-Mulana/Nebur/Shop Slot 2"},
    ["sm_nebur_3"] = {"@La-Mulana/Nebur/Shop Slot 3"},
    ["sm_modro_1"] = {"@La-Mulana/Modro/Shop Slot 1"},
    ["sm_modro_2"] = {"@La-Mulana/Modro/Shop Slot 2"},
    ["sm_modro_3"] = {"@La-Mulana/Modro/Shop Slot 3"},
    ["sm_sidro_1"] = {"@La-Mulana/Sidro/Shop Slot 1"},
    ["sm_sidro_2"] = {"@La-Mulana/Sidro/Shop Slot 2"},
    ["sm_sidro_3"] = {"@La-Mulana/Sidro/Shop Slot 3"},
    ["sm_hiner_1"] = {"@La-Mulana/Hiner/Shop Slot 1"},
    ["sm_hiner_2"] = {"@La-Mulana/Hiner/Shop Slot 2"},
    ["sm_hiner_3"] = {"@La-Mulana/Hiner/Shop Slot 3"},
    ["sm_hiner_4"] = {"@La-Mulana/Hiner/Shop Slot 4"},
    ["sm_korobock_1"] = {"@Roots of Yggdrasil/Korobock/Shop Slot 1"},
    ["sm_korobock_2"] = {"@Roots of Yggdrasil/Korobock/Shop Slot 2"},
    ["sm_korobock_3"] = {"@Roots of Yggdrasil/Korobock/Shop Slot 3"},
    ["sm_shuhoka_1"] = {"@Divine Fortress/Shuhoka/Shop Slot 1"},
    ["sm_shuhoka_2"] = {"@Divine Fortress/Shuhoka/Shop Slot 2"},
    ["sm_shuhoka_3"] = {"@Divine Fortress/Shuhoka/Shop Slot 3"},
    ["sm_pym_1"] = {"@Annwfn/Pym/Shop Slot 1"},
    ["sm_pym_2"] = {"@Annwfn/Pym/Shop Slot 2"},
    ["sm_pym_3"] = {"@Annwfn/Pym/Shop Slot 3"},
    ["sm_btk_1"] = {"@Icefire Treetop/BTK/Shop Slot 1"},
    ["sm_btk_2"] = {"@Icefire Treetop/BTK/Shop Slot 2"},
    ["sm_btk_3"] = {"@Icefire Treetop/BTK/Shop Slot 3"},
    ["sm_mino_1"] = {"@Icefire Treetop/Mino the Bomb Guy/Shop Slot 1"},
    ["sm_mino_2"] = {"@Icefire Treetop/Mino the Bomb Guy/Shop Slot 2"},
    ["sm_mino_3"] = {"@Icefire Treetop/Mino the Bomb Guy/Shop Slot 3"},
    ["sm_bargainduck_1"] = {"@Valhalla/Bargain Duck/Shop Slot 1"},
    ["sm_bargainduck_2"] = {"@Valhalla/Bargain Duck/Shop Slot 2"},
    ["sm_bargainduck_3"] = {"@Valhalla/Bargain Duck/Shop Slot 3"},
    ["sm_venum_1"] = {"@Ancient Chaos/Venum/Shop Slot 1"},
    ["sm_venum_2"] = {"@Ancient Chaos/Venum/Shop Slot 2"},
    ["sm_venum_3"] = {"@Ancient Chaos/Venum/Shop Slot 3"},
    ["sm_peibalusa_1"] = {"@Immortal Battlefield/Peibalusa/Shop Slot 1"},
    ["sm_peibalusa_2"] = {"@Immortal Battlefield/Peibalusa/Shop Slot 2"},
    ["sm_peibalusa_3"] = {"@Immortal Battlefield/Peibalusa/Shop Slot 3"},
    ["sm_hiro_1"] = {"@Immortal Battlefield/Hiro Roderick/Shop Slot 1"},
    ["sm_hiro_2"] = {"@Immortal Battlefield/Hiro Roderick/Shop Slot 2"},
    ["sm_hiro_3"] = {"@Immortal Battlefield/Hiro Roderick/Shop Slot 3"},
    ["sm_hydlit_1"] = {"@Shrine of the Frost Giants/Hydlit/Shop Slot 1"},
    ["sm_hydlit_2"] = {"@Shrine of the Frost Giants/Hydlit/Shop Slot 2"},
    ["sm_hydlit_3"] = {"@Shrine of the Frost Giants/Hydlit/Shop Slot 3"},
    ["sm_aytum_1"] = {"@Gate of the Dead/Aytum/Shop Slot 1"},
    ["sm_aytum_2"] = {"@Gate of the Dead/Aytum/Shop Slot 2"},
    ["sm_aytum_3"] = {"@Gate of the Dead/Aytum/Shop Slot 3"},
    ["sm_kero_1"] = {"@Dark Star Lords Mausoleum/Kero/Shop Slot 1"},
    ["sm_kero_2"] = {"@Dark Star Lords Mausoleum/Kero/Shop Slot 2"},
    ["sm_kero_3"] = {"@Dark Star Lords Mausoleum/Kero/Shop Slot 3"},
    ["sm_ashgeen_1"] = {"@Takamagahara Shrine/Ash Geen/Shop Slot 1"},
    ["sm_ashgeen_2"] = {"@Takamagahara Shrine/Ash Geen/Shop Slot 2"},
    ["sm_ashgeen_3"] = {"@Takamagahara Shrine/Ash Geen/Shop Slot 3"},
    ["sm_fairylan_1"] = {"@Hall of Malice/Fairylan/Shop Slot 1"},
    ["sm_fairylan_2"] = {"@Hall of Malice/Fairylan/Shop Slot 2"},
    ["sm_fairylan_3"] = {"@Hall of Malice/Fairylan/Shop Slot 3"},
    ["sm_megarock_1"] = {"@Heavens Labyrinth/Megarock/Shop Slot 1"},
    ["sm_megarock_2"] = {"@Heavens Labyrinth/Megarock/Shop Slot 2"},
    ["sm_megarock_3"] = {"@Heavens Labyrinth/Megarock/Shop Slot 3"},
    ["sm_startshop_1"] = {
        "@Starting Shop RoY/Shop Slot 1", "@Starting Shop Ann/Shop Slot 1",
        "@Starting Shop IB/Shop Slot 1", "@Starting Shop IT/Shop Slot 1",
        "@Starting Shop DF/Shop Slot 1", "@Starting Shop SFG/Shop Slot 1",
        "@Starting Shop TS/Shop Slot 1", "@Starting Shop Val/Shop Slot 1",
        "@Starting Shop DSLM/Shop Slot 1", "@Starting Shop AC/Shop Slot 1",
        "@Starting Shop HoM/Shop Slot 1",
        "@Starting Shop GotD/Shop Slot 1", "@Starting Shop HL/Shop Slot 1",
        "@Starting Shop EPG/Shop Slot 1", "@Starting Shop EPD/Shop Slot 1"
    },
    ["sm_startshop_2"] = {
        "@Starting Shop RoY/Shop Slot 2", "@Starting Shop Ann/Shop Slot 2",
        "@Starting Shop IB/Shop Slot 2", "@Starting Shop IT/Shop Slot 2",
        "@Starting Shop DF/Shop Slot 2", "@Starting Shop SFG/Shop Slot 2",
        "@Starting Shop TS/Shop Slot 2", "@Starting Shop Val/Shop Slot 2",
        "@Starting Shop DSLM/Shop Slot 2", "@Starting Shop AC/Shop Slot 2",
        "@Starting Shop HoM/Shop Slot 2",
        "@Starting Shop GotD/Shop Slot 2", "@Starting Shop HL/Shop Slot 2",
        "@Starting Shop EPG/Shop Slot 2", "@Starting Shop EPD/Shop Slot 2"
    },
    ["sm_startshop_3"] = {
        "@Starting Shop RoY/Shop Slot 3", "@Starting Shop Ann/Shop Slot 3",
        "@Starting Shop IB/Shop Slot 3", "@Starting Shop IT/Shop Slot 3",
        "@Starting Shop DF/Shop Slot 3", "@Starting Shop SFG/Shop Slot 3",
        "@Starting Shop TS/Shop Slot 3", "@Starting Shop Val/Shop Slot 3",
        "@Starting Shop DSLM/Shop Slot 3", "@Starting Shop AC/Shop Slot 3",
        "@Starting Shop HoM/Shop Slot 3",
        "@Starting Shop GotD/Shop Slot 3", "@Starting Shop HL/Shop Slot 3",
        "@Starting Shop EPG/Shop Slot 3", "@Starting Shop EPD/Shop Slot 3"
    },
}

-- Populate reverse mapping for onLocation autotracking
for sm_code, section_paths in pairs(SHOP_MARK_TO_SECTIONS) do
    for _, path in ipairs(section_paths) do
        SECTION_TO_SHOP_MARK[path] = sm_code
    end
end

-- ============================================================
-- Shop Scouting: ask AP what item sits in each shop slot so we
-- can render the correct icon (Weights / ammo type) when the
-- location is checked.
-- ============================================================

local SHOP_LOCATION_IDS = {}
local LOCATION_ID_TO_SHOP_MARK = {}
for loc_id, sections in pairs(LOCATION_MAPPING) do
    local sm_code = sections[1] and SECTION_TO_SHOP_MARK[sections[1]]
    if sm_code then
        table.insert(SHOP_LOCATION_IDS, loc_id)
        LOCATION_ID_TO_SHOP_MARK[loc_id] = sm_code
    end
end

-- Starting Shop slots only exist when the seed starts outside Vanilla (VoD).
-- Scouting them against a VoD seed makes the AP server throw KeyError and
-- closes the connection, so they must be filtered out in that case.
local STARTING_SHOP_LOCATION_IDS = {
    [430250] = true,
    [430251] = true,
    [430252] = true,
}

-- Point one shop slot's icon at the item it holds. AP learns this from a
-- scout reply; UAT gets it straight out of the seed, which knows every shop
-- placement up front and so needs no scouting at all.
function ApplyShopItem(location_id, item_id)
    local stage = ITEM_TO_SHOP_STAGE[item_id]
    if not stage then return end
    LOCATION_ID_TO_SHOP_STAGE[location_id] = stage
    -- Retroactively update if the location was checked before the scout reply
    local sm_code = LOCATION_ID_TO_SHOP_MARK[location_id]
    if sm_code then
        local mark = Tracker:FindObjectForCode(sm_code)
        if mark and mark.Active then
            mark.CurrentStage = stage
            SetSubweaponAmmoStage(stage, sm_code)
        end
    end
end

-- Undo everything a revealed shop implied: the slot icons themselves, and the
-- subweapon ammo stages that seeing ammo on a shelf inferred. Both backends
-- call this before the item/location replay, so anything genuinely owned is
-- re-applied immediately afterwards -- without it a rebuild (AP reconnecting
-- to a different slot, or UAT seeing a new save file) keeps the previous run's
-- shop state.
function ResetShopItems()
    LOCATION_ID_TO_SHOP_STAGE = {}

    for sm_code in pairs(SHOP_MARK_TO_SECTIONS) do
        local mark = Tracker:FindObjectForCode(sm_code)
        if mark then
            mark.Active = false
            mark.CurrentStage = 0
        end
    end

    -- Stage 0 is the no-ammo icon. Ownership is onItem's to decide, so it is
    -- cached across the stage write exactly as SetSubweaponAmmoStage does.
    for _, weapon_code in pairs(SHOP_STAGE_TO_WEAPON_CODE) do
        local weapon = Tracker:FindObjectForCode(weapon_code)
        if weapon then
            local was_active = weapon.Active
            weapon.CurrentStage = 0
            weapon.Active = was_active
        end
    end
end

function onScout(location_id, location_name, item_id, item_name, item_player)
    ApplyShopItem(location_id, item_id)
end

if AP_AVAILABLE then
Archipelago:AddScoutHandler("lm2_shop_scout", onScout)

-- Trigger scouts on (re)connect. Runs alongside the main onClear handler.
Archipelago:AddClearHandler("lm2_shop_scout_clear", function(slot_data)
    ResetShopItems()
    local starting_area = slot_data and tonumber(slot_data.starting_area)
    local ids = SHOP_LOCATION_IDS
    -- VoD start has no Starting Shop — scouting those IDs crashes the server.
    if starting_area == 1 then
        ids = {}
        for _, loc_id in ipairs(SHOP_LOCATION_IDS) do
            if not STARTING_SHOP_LOCATION_IDS[loc_id] then
                table.insert(ids, loc_id)
            end
        end
    end
    Archipelago:LocationScouts(ids, 0)
end)
end

-- ============================================================
-- Slot Data → Tracker Settings
-- When the AP session (re)connects, apply options from the
-- seed's slot_data to the corresponding PopTracker setting items.
-- ============================================================

-- AP AreaID (slot_data.starting_area) → setting_start stage index
local STARTING_AREA_TO_STAGE = {
    [1]  = 0,   -- VoD
    [11] = 1,   -- RoY
    [18] = 2,   -- AnnwfnMain
    [27] = 3,   -- IBMain
    [44] = 4,   -- ITLeft
    [50] = 5,   -- DFMain
    [53] = 6,   -- SotFGGrail
    [59] = 7,   -- GotD
    [63] = 8,   -- TSLeft
    [68] = 9,   -- HL
    [72] = 10,  -- ValhallaMain
    [75] = 11,  -- DSLMMain
    [81] = 12,  -- ACTablet
    [84] = 13,  -- HoMTop
    [91] = 14,  -- EPG
    [90] = 15,  -- EPDHel (EPD grail, f15RHoly)
}

local function set_stage(code, stage)
    if stage == nil then return end
    local obj = Tracker:FindObjectForCode(code)
    if obj then obj.CurrentStage = stage end
end

local function set_count(code, n)
    if n == nil then return end
    local obj = Tracker:FindObjectForCode(code)
    if obj then obj.AcquiredCount = n end
end

local function set_toggle(code, value)
    if value == nil then return end
    local obj = Tracker:FindObjectForCode(code)
    if obj then obj.Active = (tonumber(value) or 0) ~= 0 end
end

-- slot_data.options values arrive as either booleans or 0/1 depending on the
-- option class, so normalise before combining several of them.
local function _opt_on(value)
    if type(value) == "boolean" then return value end
    return (tonumber(value) or 0) ~= 0
end

-- Cached slot_data for the "Reveal Spoiler" button (var_er only).
-- onClear runs every (re)connect, so this stays current with the server.
_cached_slot_data = nil

function ApplySlotData(slot_data)
    _cached_slot_data = slot_data
    if not slot_data then return end

    local area = tonumber(slot_data.starting_area)
    if area then set_stage("setting_start", STARTING_AREA_TO_STAGE[area]) end

    set_toggle("setting_guardian_ankhs", slot_data.guardian_specific_ankhs)
    set_toggle("setting_shuffle_guardian_souls",
        slot_data.shuffle_guardian_souls or (slot_data.options or {}).shuffle_guardian_souls or 0)
    set_toggle("setting_remove_it_statue", slot_data.remove_it_statue)
    set_toggle("setting_autoscan",         slot_data.auto_scan_tablets)
    set_toggle("setting_random_dissonance", slot_data.random_dissonance)
    set_toggle("setting_random_research",   slot_data.random_research)


    local _opts = slot_data.options or {}
    set_toggle("setting_costumesanity",           _opts.costumesanity)
    -- Partitioned potsanity: per-pool toggles gate each pot pool's visibility.
    set_toggle("setting_potsanity_low_value",        _opts.potsanity_low_value)
    set_toggle("setting_potsanity_high_value",       _opts.potsanity_high_value)
    set_toggle("setting_potsanity_shuriken",         _opts.potsanity_shuriken)
    set_toggle("setting_potsanity_rolling_shuriken", _opts.potsanity_rolling_shuriken)
    set_toggle("setting_potsanity_earth_spear",      _opts.potsanity_earth_spear)
    set_toggle("setting_potsanity_flare",            _opts.potsanity_flare)
    set_toggle("setting_potsanity_caltrops",         _opts.potsanity_caltrops)
    set_toggle("setting_potsanity_chakram",          _opts.potsanity_chakram)
    set_toggle("setting_potsanity_bomb",             _opts.potsanity_bomb)

    -- Partitioned glossanity: per-category toggles gate glossary visibility.
    set_toggle("setting_glossanity_freestanding", _opts.glossanity_freestanding)
    set_toggle("setting_glossanity_scannable",    _opts.glossanity_scannable)
    set_toggle("setting_glossanity_npc",          _opts.glossanity_npc)
    set_toggle("setting_glossanity_enemy",        _opts.glossanity_enemy)

    set_toggle("setting_oannesanity",            _opts.oannesanity)
    set_toggle("setting_gate_entrances",         _opts.gate_entrances)
    -- Decoupled ("insanity") ER: entrance_pairs become one-way [exit, arrival]
    -- links and Warp to Start enters logic. Top-level key, absent on older
    -- seeds -> coupled. (options.full_random_entrances is now a 0/1/2 Choice,
    -- but this flag is the switch; nothing here reads full_random_entrances.)
    set_toggle("setting_decoupled_entrances", slot_data.decoupled_entrances or 0)
    -- NPC door shuffle (ER variants only; the toggle does not exist elsewhere).
    -- A bool, so normalised: set_toggle's tonumber() would read true as 0.
    set_toggle("setting_npc_entrances",
        (_opt_on(slot_data.npc_entrances) or _opt_on(_opts.npc_entrances)) and 1 or 0)

    -- Starting subweapon ammo. The apworld hands the player ammo for their
    -- starting subweapon from turn one, but it injects that straight into the
    -- logic adapter (worlds/lamulana2/logic/player_state.py) rather than pushing
    -- a real AP item -- only the weapon is precollected -- so it never arrives as
    -- a received item and CanUse() would read false until the player scouted a
    -- shop. Mark the ammo stage up front so the tracker agrees with generation
    -- immediately. For a Pistol start the spawn shop stocks its ammo free, so the
    -- Money Fairy -- otherwise required to grind for the normal, very high price
    -- -- is not needed either; mark it, the same treatment SetSubweaponAmmoStage
    -- already applies to starter-shop pistol ammo.
    -- Keys are ItemID values as sent in slot_data.starting_weapon.
    local STARTING_SUBWEAPON_CODE = {
        [68] = "shuriken",  [69] = "rolling_shuriken", [70] = "earth_spear",
        [71] = "flare_gun", [72] = "bomb",             [73] = "chakram",
        [74] = "caltrops",  [75] = "pistol",
    }
    local sw_code = STARTING_SUBWEAPON_CODE[tonumber(slot_data.starting_weapon) or -1]
    if sw_code then
        local weapon = Tracker:FindObjectForCode(sw_code)
        if weapon then
            weapon.CurrentStage = 1   -- weapon + ammo
            weapon.Active = true      -- unlike a shop scout, this one is owned
        end
        if sw_code == "pistol" then
            local mf = Tracker:FindObjectForCode("boss_money_fairy")
            if mf and not mf.Active then mf.Active = true end
        end
    end

    -- Soul gates (non-ER variants). The toggle shows/hides the gate markers, so
    -- a connected player never has to set it by hand; an offline one flips it on
    -- and clicks the costs in from the map. random_dissonance is deliberately
    -- not included -- it only rewrites the [9] boat gate, which SpiralBoatGate()
    -- already models, and it's on by default, so it would put all 18 markers on
    -- the map for nearly every seed.
    set_toggle("setting_random_soul_gates",
        (_opt_on(_opts.random_soul_gate_value) or _opt_on(_opts.include_nine_soul_gates)) and 1 or 0)
    -- Costs themselves always come straight from the seed; an empty/absent list
    -- just resets every gate to vanilla. ER owns its cost_ items through the
    -- opt-in "Reveal Spoiler" button and doesn't define ApplySoulGateCosts, so
    -- this is a no-op there.
    if ApplySoulGateCosts then
        ApplySoulGateCosts(slot_data.soul_gate_pairs)
    end

    set_count ("setting_req_guardians",    tonumber(slot_data.required_guardians))
    set_count ("setting_req_skulls",       tonumber(slot_data.required_skulls))

    -- Goal stage indices match the apworld Goal option values directly:
    -- 0 = beat_the_game, 1 = beat_the_dlc, 2 = glossary_hunt.
    set_stage ("setting_goal",             tonumber(slot_data.goal))
    -- Already clamped to the number of Glossary entries the seed actually
    -- shuffled, and 0 on any goal other than glossary_hunt.
    set_count ("setting_glossary_hunt_count", tonumber(slot_data.glossary_hunt_count))

    -- Forwarded only if the seed carries these keys (not in fill_slot_data today):
    set_stage ("setting_logic",         tonumber(slot_data.logic_difficulty))
    set_toggle("setting_hard_mode",     slot_data.game_difficulty)
    set_toggle("setting_costume_clip",  slot_data.costume_clip)
    set_toggle("setting_require_fdc",   _opts.require_fdc)
    -- Seeds from before the option was split carried the Totem Pole gate on
    -- require_fdc.
    local _require_totem = _opts.require_totem
    if _require_totem == nil then _require_totem = _opts.require_fdc end
    set_toggle("setting_require_totem", _require_totem)
    set_toggle("setting_dlc_logic",     slot_data.dlc_item_logic)
    set_toggle("setting_life_for_hom", slot_data.life_sigil_to_awaken_hom)

    -- var_er only: pre-fill + lock the entrances whose ER category is vanilla
    -- (their slot_data.options.* toggle is OFF) so the player only tracks the
    -- categories that are actually shuffled. No-op on the non-ER variants.
    if RebuildVanillaEntrances then RebuildVanillaEntrances() end

    -- Settings land in bulk here, and several of them (goal, required
    -- guardians, soul gate costs) decide Go Mode without any of the watched
    -- item codes moving. Recompute once the seed is fully applied.
    UpdateGoMode()
end

if AP_AVAILABLE then Archipelago:AddClearHandler("lm2_slot_data", ApplySlotData) end

-- Shop mark watches disabled for performance.
-- The onLocation handler (above) still sets shop marks to sm_item stage
-- when AP reports a shop location as checked, so the hosted-item icon
-- updates correctly without any watches.

-- for sm_code, section_paths in pairs(SHOP_MARK_TO_SECTIONS) do
--     ScriptHost:AddWatchForCode("shop_watch_" .. sm_code, sm_code, function()
--         local mark = Tracker:FindObjectForCode(sm_code)
--         if not mark then return end
--         if mark.Active and mark.CurrentStage > 0 then
--             for _, path in ipairs(section_paths) do
--                 local section = Tracker:FindObjectForCode(path)
--                 if section and section.AvailableChestCount > 0 then
--                     section.AvailableChestCount = 0
--                 end
--             end
--         end
--         UpdateSubweaponsFromShops()
--     end)
-- end
--
-- for _, weapon_code in pairs(SHOP_STAGE_TO_WEAPON) do
--     ScriptHost:AddWatchForCode("weapon_sync_" .. weapon_code, weapon_code, UpdateSubweaponsFromShops)
-- end

-- ============================================================
-- Mantra Label Auto-Enable
-- Labels in the Mantra Reference tab light up when the player
-- has all required mantras for that chant location.
-- Requirements are read from the mantra grid in maps.json.
-- ============================================================

local MANTRA_LABEL_REQUIREMENTS = {
    ["mloc_heavens_labyrinth"]      = {"mantra_heaven"},
    ["mloc_val_mimir_head"]         = {"mantra_heaven"},
    ["mloc_sfg_bergelmir"]          = {"mantra_heaven", "mantra_earth", "mantra_moon"},
    ["mloc_ts_dragons_neck"]        = {"mantra_heaven", "mantra_earth", "mantra_sea", "mantra_fire", "mantra_wind"},
    ["mloc_dslm_pyramid"]           = {"mantra_heaven", "mantra_sun", "mantra_moon", "mantra_sea", "mantra_fire"},
    ["mloc_dslm_footprint_aten_ra"] = {"mantra_heaven", "mantra_earth", "mantra_sun"},
    ["mloc_dslm_footprint_ammit"]   = {"mantra_heaven", "mantra_earth", "mantra_sun", "mantra_fire"},
    ["mloc_ann_item_mimir_head"]    = {"mantra_earth"},
    ["mloc_epg_garm_mimir_head"]    = {"mantra_earth", "mantra_sun", "mantra_fire"},
    ["mloc_ib_buried_fortress"]     = {"mantra_earth", "mantra_sea", "mantra_fire", "mantra_wind"},
    ["mloc_ib_moon_mantra_mural"]   = {"mantra_sun"},
    ["mloc_gotd_pepper_switch"]     = {"mantra_sun"},
    ["mloc_ledos_dissonance"]       = {"mantra_sun"},
    ["mloc_vidofnir"]               = {"mantra_sun", "mantra_moon"},
    ["mloc_eternal_prison_seal"]    = {"mantra_sun", "mantra_moon", "mantra_sea"},
    ["mloc_ratatoskr_seal"]         = {"mantra_moon"},
    ["mloc_sakit_prison"]           = {"mantra_moon"},
    ["mloc_sacred_wine"]            = {"mantra_moon", "mantra_mother", "mantra_child"},
    ["mloc_soma_1"]                 = {"mantra_sun", "mantra_wind", "mantra_mother", "mantra_night"},
    ["mloc_soma_2"]                 = {"mantra_earth", "mantra_sun", "mantra_mother", "mantra_child", "mantra_night"},
    ["mloc_valhalla_throne"]        = {"mantra_earth", "mantra_fire"},
    ["mloc_inferno_cavern_mural"]   = {"mantra_wind", "mantra_mother"},
    ["mloc_spiral_hell_entrance"]   = {"mantra_mother", "mantra_child"},
    ["mloc_9th_child_start"]        = {"mantra_heaven", "mantra_earth", "mantra_sun", "mantra_moon", "mantra_sea", "mantra_fire", "mantra_wind", "mantra_mother", "mantra_child", "mantra_night"},
    ["mloc_9th_child_phase_3"]      = {"mantra_sun", "mantra_moon"},
    ["mloc_heimdall"]               = {"mantra_night"},
}

function updateMantrasLabels()
    for label_code, requirements in pairs(MANTRA_LABEL_REQUIREMENTS) do
        local label = Tracker:FindObjectForCode(label_code)
        if label then
            local all_obtained = true
            for _, mantra_code in ipairs(requirements) do
                if not has(mantra_code) then
                    all_obtained = false
                    break
                end
            end
            label.Active = all_obtained
        end
    end
end

local MANTRA_WATCH_CODES = {
    "mantra_heaven", "mantra_earth", "mantra_sun", "mantra_moon", "mantra_sea",
    "mantra_fire", "mantra_wind", "mantra_mother", "mantra_child", "mantra_night",
}
for i, mantra_code in ipairs(MANTRA_WATCH_CODES) do
    ScriptHost:AddWatchForCode("mantra_label_watch_" .. i, mantra_code, updateMantrasLabels)
end

-- Clear every item onItem can set. onClear deliberately does not do this: on
-- AP the replay that follows a clear only ever adds, so wiping would be
-- pointless churn. A UAT rebuild is different -- it can be a REWIND to another
-- save file, where the new run holds strictly fewer items and anything left
-- from the previous one would stay lit forever. Called only from the UAT
-- rebuild, so AP behaviour is unchanged.
function ResetTrackedItems()
    for _, entry in pairs(ITEM_MAPPING) do
        local code = entry[1]
        local o = code and Tracker:FindObjectForCode(code)
        if o then
            o.Active = false
            o.CurrentStage = 0
            o.AcquiredCount = 0
        end
    end
end

function ResetMantraLabels()
    for label_code in pairs(MANTRA_LABEL_REQUIREMENTS) do
        local label = Tracker:FindObjectForCode(label_code)
        if label then label.Active = false end
    end
end

if AP_AVAILABLE then Archipelago:AddClearHandler("mantra_labels_clear", ResetMantraLabels) end

-- ============================================================
-- Software Combo Auto-Enable
-- Labels in the Software Reference tab light up when the player
-- has all required software for the combo.
-- Requirements are read from the software grid in maps.json.
-- ============================================================

local SOFTWARE_COMBOS = {
    ["sloc_full_map"] = {"map_reader", "map_street"},
    ["sloc_hidden_rooms"] = {"map_reader", "map_street", "la_mulana_2"},
    ["sloc_full_bgm"] = {"enga_musica", "beo_eglana"},
    ["sloc_dev_rooms"] = {"miracle_witch", "fdc"},
    ["sloc_weapon_fairy"] = {"miracle_witch", "bounce_shot"},
    ["sloc_treasure_fairy"] = {"miracle_witch", "space_capstar"},
    ["sloc_key_fairy"] = {"miracle_witch", "mekuri_master"},
    ["sloc_hot_spring"] = {"miracle_witch", "death_village"},
    ["sloc_iframes"] = {"death_village", "lonely_house"},
    ["sloc_halve_env"] = {"mekuri_master", "la_mulana_2"},
    ["sloc_auto_revive"] = {"rose_camellia", "lonely_house"},
    ["sloc_melee_nonwhip"] = {"rose_camellia", "mekuri_master"},
    ["sloc_melee_whip"] = {"la_mulana", "lonely_house"},
    ["sloc_more_drops"] = {"la_mulana", "la_mulana_2"},
    ["sloc_aoe_reflect"] = {"la_mulana", "la_mulana_2", "rose_camellia"}
}

function updateSoftwareCombos()
    for combo_code, reqs in pairs(SOFTWARE_COMBOS) do
        local is_active = true
        
        -- Check if all required software for this combo is active
        for _, req_code in ipairs(reqs) do
            local req_item = Tracker:FindObjectForCode(req_code)
            if not req_item or not req_item.Active then
                is_active = false
                break
            end
        end

        -- Update the specific software reference label's active state
        local combo_item = Tracker:FindObjectForCode(combo_code)
        if combo_item then
            combo_item.Active = is_active
        end
    end
end

-- Create watches for all the base software items to trigger the update
local watched_software = {}
for _, reqs in pairs(SOFTWARE_COMBOS) do
    for _, req_code in ipairs(reqs) do
        if not watched_software[req_code] then
            ScriptHost:AddWatchForCode("software_combo_watch_" .. req_code, req_code, updateSoftwareCombos)
            watched_software[req_code] = true
        end
    end
end

-- ============================================================
-- Reveal Entrances button
-- The setting_reveal_entrances toggle stays lit while active: turning it
-- on applies the slot_data entrance/soul-gate pairings, turning it off
-- removes them. ApplySpoiler/ClearSpoiler only exist in the var_er
-- variant; on the base pack the click is a no-op.
-- ============================================================

-- ============================================================
-- Maps layout composition (Enemy Glossary tab + Oannes/DLC maps)
-- PopTracker layouts have no per-tab visibility rules, so tabs and map
-- images are shown/hidden by swapping layout definitions at runtime
-- (dynamic layout replacement, supported since PopTracker fixed it).
--
-- Two independent display toggles both rewrite the maps layout, so they are
-- kept orthogonal by owning DISJOINT layout keys (no combinatorial file
-- explosion):
--   * setting_glossanity_enemy owns tabbed_maps_horizontal -- whether the
--     Enemy Glossary tab exists. maps.json defines it WITH the tab;
--     maps_glossary_off.json WITHOUT.
--   * setting_oannesanity owns the leaf content keys full_map_content,
--     enemy_glossary_content and individual_maps_layout -- swapping the
--     Full Map / La-Mulana / Enemy Glossary images to their (+DLC) variants
--     and adding the Tower of Oannes tab. maps_content_base.json holds the
--     base versions; maps_content_dlc.json the DLC versions.
--
-- Both watches call ApplyMapLayouts, which reloads the content (leaf) file
-- FIRST and the top file LAST, so the tabbed layout re-renders against the
-- current leaf definitions. Reacts to both AP slot_data and manual toggling.
-- ============================================================

local _maps_state = nil
local function ApplyMapLayouts()
    local g = Tracker:FindObjectForCode("setting_glossanity_enemy")
    local o = Tracker:FindObjectForCode("setting_oannesanity")
    local glossary = g and g.Active or false
    local dlc = o and o.Active or false
    -- NPC door shuffle (ER variants only): adds the NPC Rooms portrait map tab.
    local n = Tracker:FindObjectForCode("setting_npc_entrances")
    local npc = n and n.Active or false
    local state = tostring(glossary) .. "/" .. tostring(dlc) .. "/" .. tostring(npc)
    if state == _maps_state then return end
    _maps_state = state

    -- Item grid follows the DLC toggle too: the DLC-only Rebirth Sigil is
    -- only obtainable with Oannesanity, so items_dlc.json adds it to the
    -- sigil row while items.json (base) omits it. Re-adding the file that
    -- defines shared_item_grid_horizontal re-renders its reference in
    -- tracker.json, same as the maps content swap below.
    if dlc then
        Tracker:AddLayouts("layouts/items_dlc.json")
    else
        Tracker:AddLayouts("layouts/items.json")
    end

    -- Leaf content first (defines full_map_content / enemy_glossary_content /
    -- individual_maps_layout), then the top layout so it re-renders.
    if dlc then
        Tracker:AddLayouts("layouts/maps_content_dlc.json")
    else
        Tracker:AddLayouts("layouts/maps_content_base.json")
    end
    if glossary then
        Tracker:AddLayouts("layouts/maps.json")
    else
        Tracker:AddLayouts("layouts/maps_glossary_off.json")
    end
    -- Same tab bar plus "NPC Rooms" (generated from the two files above by
    -- gen_npc_doors.py); only redefines tabbed_maps_horizontal, so it goes last.
    if npc then
        local er = ER_ASSET_PREFIX or ""
        if glossary then
            Tracker:AddLayouts(er .. "layouts/maps_tabs_npc.json")
        else
            Tracker:AddLayouts(er .. "layouts/maps_tabs_npc_glossary_off.json")
        end
    end
end

-- Set the correct initial state at load, then keep it in sync on change.
ApplyMapLayouts()
ScriptHost:AddWatchForCode("enemy_glossary_tab_watch", "setting_glossanity_enemy", function()
    ApplyMapLayouts()
end)
ScriptHost:AddWatchForCode("oannesanity_maps_watch", "setting_oannesanity", function()
    ApplyMapLayouts()
end)
ScriptHost:AddWatchForCode("npc_rooms_maps_watch", "setting_npc_entrances", function()
    ApplyMapLayouts()
end)

local _spoiler_processing = false
ScriptHost:AddWatchForCode("reveal_spoiler_watch", "setting_reveal_entrances", function(code)
    if _spoiler_processing then return end
    local obj = Tracker:FindObjectForCode(code)
    if not obj then return end

    _spoiler_processing = true
    if obj.Active then
        if ApplySpoiler and _cached_slot_data then
            ApplySpoiler(_cached_slot_data.entrance_pairs, _cached_slot_data.soul_gate_pairs,
                         _cached_slot_data.decoupled_entrances or 0)
        end
    else
        if ClearSpoiler then ClearSpoiler() end
    end
    _spoiler_processing = false
end)

print("LM2 AP Autotracking loaded!")
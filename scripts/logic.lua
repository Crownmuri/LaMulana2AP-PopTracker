-- La-Mulana 2 AP PopTracker - Logic
-- scripts/logic.lua

print("LM2 Logic: script loading...")

-- ============================================================
-- Accessibility constants
-- ============================================================
ACCESS_RED = AccessibilityLevel.None
ACCESS_BLUE = AccessibilityLevel.Inspect
ACCESS_YELLOW = AccessibilityLevel.SequenceBreak
ACCESS_GREEN = AccessibilityLevel.Normal

-- ============================================================
-- Core helpers
-- ============================================================

function has(code)
    return Tracker:ProviderCountForCode(code) > 0
end

function count(code)
    local obj = Tracker:FindObjectForCode(code)
    if obj then
        if obj.Type == "consumable" then return obj.AcquiredCount
        elseif obj.Type == "progressive" then return obj.CurrentStage
        elseif obj.Type == "toggle" then return obj.Active and 1 or 0
        end
    end
    return 0
end

-- ============================================================
-- Has(item_name) - maps logic item names to tracker codes
-- ============================================================

HAS_OVERRIDES = {
    ["Leather Whip"]="whip1", ["Chain Whip"]="whip2", ["Flail Whip"]="whip3",
    ["Silver Shield"]="shield2", ["Angel Shield"]="shield3",
    ["Hand Scanner"]="scanner", ["Future Development Company"]="fdc",
    ["Fairy Guild Pass"]="fairy_guild_pass", ["Freya's Pendant"]="freyas_pendant",
    ["Frey's Ship"]="freys_ship", ["Maat's Feather"]="maats_feather",
    ["Ganesha's Talisman"]="ganeshas_talisman", ["Progressive Beherit"]="beherit",
    ["Ruins Encyclopedia"]="encyclopedia", ["TextTrax 2"]="texttrax_2",
    ["Space Capstar II"]="space_capstar", ["Mobile Super x3+"]="mobile_super",
    ["Rose and Camellia"]="rose_camellia", ["Lonely House Moving"]="lonely_house",
    ["Mekuri Master"]="mekuri_master", ["Bounce Shot"]="bounce_shot",
    ["Miracle Witch"]="miracle_witch", ["La-Mulana"]="la_mulana",
    ["La-Mulana 2"]="la_mulana_2", ["Book of the Dead"]="book_of_dead",
    ["Secret Treasure of Life"]="secret_treasure", ["Beo Eg-Lana"]="beo_eglana",
    ["Enga Musica"]="enga_musica",
    ["Cog of Antiquity"]="cog_of_antiquity", ["Egg of Creation"]="egg_of_creation",
    ["Giant's Flute"]="giants_flute", ["Light Scythe"]="light_scythe",
    ["Mulana Talisman"]="mulana_talisman", ["Grapple Claw"]="grapple_claw",
    ["Pyramid Crystal"]="pyramid_crystal", ["Race Scanner"]="race_scanner",
    ["Death Village"]="death_village", ["Destiny Tablet"]="destiny_tablet",
    ["Dinosaur Figure"]="dinosaur_figure", ["Ice Cloak"]="ice_cloak",
    ["Nemean Fur"]="nemean_fur", ["Pochette Key"]="pochette_key",
    ["Power Band"]="power_band", ["Bronze Mirror"]="bronze_mirror",
    ["Skull Reader"]="skull_reader", ["Snow Shoes"]="snow_shoes",
    ["Totem Pole"]="totem_pole", ["Lamp of Time"]="lamp_of_time",
    ["Gale Fibula"]="gale_fibula", ["Flame Torc"]="flame_torc",
    ["Djed Pillar"]="djed", ["Claydoll Suit"]="claydoll_suit",
    ["Ancient Battery"]="battery", ["Shell Horn"]="shell_horn",
    ["Holy Grail"]="holy_grail", ["Origin Sigil"]="origin_sigil",
    ["Birth Sigil"]="birth_sigil", ["Life Sigil"]="life_sigil",
    ["Death Sigil"]="death_sigil", ["HoM Ladder"]="boss_hom_ladder",
    ["Key Fairy"]="boss_key_fairy", ["Weapon Fairy"]="boss_weapon_fairy",
    ["Money Fairy"]="boss_money_fairy",
    ["IB Left Shortcut"]="boss_ib_left_shortcut",
    ["Annwfn Right Shortcut"]="boss_annwfn_right_shortcut",
}

-- Map of guardian-specific ankh names to their tracker codes
ANKH_GUARDIAN_MAP = {
    ["Ankh Jewel (Fafnir)"] = "ankh_fafnir",
    ["Ankh Jewel (Vritra)"] = "ankh_vritra",
    ["Ankh Jewel (Kujata)"] = "ankh_kujata",
    ["Ankh Jewel (Aten-Ra)"] = "ankh_aten_ra",
    ["Ankh Jewel (Jormungand)"] = "ankh_jormungand",
    ["Ankh Jewel (Anu)"] = "ankh_anu",
    ["Ankh Jewel (Surtr)"] = "ankh_surtr",
    ["Ankh Jewel (Echidna)"] = "ankh_echidna",
    ["Ankh Jewel (Hel)"] = "ankh_hel",
}

local SUBWEAPONS = {
    ["shuriken"]=true, ["rolling_shuriken"]=true, ["earth_spear"]=true,
    ["flare_gun"]=true, ["bomb"]=true, ["chakram"]=true, ["caltrops"]=true, ["pistol"]=true
}

function Has(item_name)
    local ankh_code = ANKH_GUARDIAN_MAP[item_name]
    if ankh_code then
        local setting = Tracker:FindObjectForCode("setting_guardian_ankhs")
        if setting and setting.Active then
            return has(ankh_code)
        else
            return count("ankh_jewel") >= 1
        end
    end

    -- Fish Suit mirrors the apworld's Has("Fish Suit") rule exactly
    -- (logic/logic_tree.py):
    --   dlc_item_logic off               -> out of logic entirely
    --   on + oannesanity + costumesanity -> a real randomized item, must be held
    --   on, otherwise                    -> assumed owned from the start
    if item_name == "Fish Suit" then
        if not has("setting_dlc_logic") then return false end
        if has("setting_oannesanity") and has("setting_costumesanity") then
            return has("fish_suit")
        end
        return true
    end

    local code = HAS_OVERRIDES[item_name] or item_name:lower():gsub("%s+", "_")

    -- For subweapons, check if the progressive_toggle is Active
    -- (covers both weapon stage and ammo stage without being
    -- fooled by shop marks that also provide ammo codes)
    if SUBWEAPONS[code] then
        local obj = Tracker:FindObjectForCode(code)
        if obj then return obj.Active end
    end

    return has(code)
end

-- ============================================================
-- Logic functions
-- ============================================================

function CanWarp() return has("holy_grail") end
function CanChant(m) return has("djed") and has("mantra_app") and has("mantra_" .. string.lower(m)) end
function CanUse(weapon)
    local code = HAS_OVERRIDES[weapon] or weapon:lower():gsub("%s+", "_")

    if SUBWEAPONS[code] then
        -- Must have the weapon AND ammo to use it
        local obj = Tracker:FindObjectForCode(code)
        if not obj or not obj.Active then return false end
        local ammo_code = code .. "_ammo"
        if code == "pistol" then
            return has(ammo_code) and has("boss_money_fairy")
        end
        return has(ammo_code)
    end

    return has(code)
end

function OrbCount(n) return count("sacred_orb") >= n end
function SkullCount(n) return count("crystal_skull") >= n end
-- WorldLevel(n): the game's world level (G_Difficulty) is at least n.
-- Mirrors WORLD_LEVEL_* in the AP world's logic/logic_data.py.
-- G_Difficulty starts at 0 on Normal and 3 on Hard, and rises by 1 when the
-- storyChecker tally reaches 60 / 120 / 190. The game only applies a step
-- once the player enters a field with a hardWatcher (RoY, IB, DF, SotFG,
-- GotD, AC), so one of those areas must also be reachable.
local WORLD_LEVEL_STORY_ITEMS = {
    "djed", "mjolnir", "battery", "lamp_of_time", "pochette_key",
    "pyramid_crystal", "vessel", "egg_of_creation", "giants_flute",
    "cog_of_antiquity", "mulana_talisman", "glove", "dinosaur_figure",
    "gale_fibula", "flame_torc", "power_band", "ganeshas_talisman",
    "maats_feather", "feather", "freys_ship", "harp", "destiny_tablet",
    "secret_treasure", "origin_sigil", "birth_sigil", "life_sigil",
    "death_sigil", "claydoll_suit",
}
local WORLD_LEVEL_THRESHOLDS = {60, 120, 190}
local WORLD_LEVEL_WATCHER_AREAS = {
    "RoY", "RoYTopLeft", "RoYTopRight", "RoYTopMiddle", "RoYMiddle", "RoYBottom", "RoYBottomLeft",
    "IBBifrost", "IBTop", "IBTopLeft", "IBCetusLadder", "IBMain", "IBRight", "IBBottom", "IBLeft",
    "IBLeftSG", "IBBattery", "IBDinosaur", "IBMoon", "IBLadder", "IBBoat",
    "DFEntrance", "DFRight", "DFMain", "DFTop",
    "SotFGMain", "SotFGGrail", "SotFGTop", "SotFGBalor", "SotFGLeft",
    "GotD", "GotDWedjet",
    "ACBottom", "ACWind", "ACTablet", "ACMain",
}
function WorldLevelTally()
    local tally = 4 * (count("ankh_jewel") + count("crystal_skull"))
    for _, code in ipairs(WORLD_LEVEL_STORY_ITEMS) do
        if has(code) then tally = tally + 4 end
    end
    if has("holy_grail") then tally = tally + 2 end
    if has("grapple_claw") then tally = tally + 2 end
    return tally
end
function WorldLevel(n)
    local base = has("setting_hard_mode") and 3 or 0
    local steps = n - base
    if steps <= 0 then return true end
    local required = WORLD_LEVEL_THRESHOLDS[steps]
    if not required or WorldLevelTally() < required then return false end
    for _, area in ipairs(WORLD_LEVEL_WATCHER_AREAS) do
        if CanReach(area) then return true end
    end
    return false
end
local GUARDIAN_CODES = {
    "boss_fafnir", "boss_vritra", "boss_kujata", "boss_aten_ra",
    "boss_jormungand", "boss_anu", "boss_surtr", "boss_echidna", "boss_hel"
}
-- shuffle_guardian_souls: GuardianKills(N) counts the Guardian Souls held
-- instead of kills (apworld player_state.guardian_count_names). That covers
-- every soul gate, the Spiral Boat gate and the Spiral Hell door. IsDead() and
-- GuardianKillCount() (the shared-ankh model) still mean actual kills.
function GuardianKills(n)
    if has("setting_shuffle_guardian_souls") then
        return count("guardian_souls") >= n
    end
    local total = 0
    for _, code in ipairs(GUARDIAN_CODES) do
        if has(code) then
            total = total + 1
            if total >= n then return true end
        end
    end
    return false
end

-- Number of guardians currently marked defeated (manual boss_* toggles).
function GuardianKillCount()
    local total = 0
    for _, code in ipairs(GUARDIAN_CODES) do
        if has(code) then total = total + 1 end
    end
    return total
end

-- Vanilla soul gate costs, used as a fallback when the ER cost_<code> items
-- aren't loaded (i.e., in var_map / var_items, which don't load items/entrances.json).
local VANILLA_SOUL_GATE_COSTS = {
    ["er_immortal_battlefield_spiral_boat_soul_gate_d_4"] = 9,
    ["er_hall_of_malice_soul_gate__d_3"] = 9,
    ["er_heavens_labyrinth_soul_gate__e_5"] = 3,
    ["er_icefire_treetop_under_ratatoskr_soul_gate__g_3"] = 3,
    ["er_takamagahara_shrine_top_main_soul_gate__d_1"] = 3,
    ["er_immortal_battlefield_bottom_left_gate__b_7"] = 3,
    ["er_divine_fortress_soul_gate__c_5"] = 1,
    ["er_roots_of_yggdrasil_bottom_soul_gate__d_6"] = 1,
    ["er_ancient_chaos_soul_gate__c_1"] = 5,
    ["er_takamagahara_shrine_belial_soul_gate__b_1"] = 5,
    ["er_immortal_battlefield_top_right_gate__h_2"] = 2,
    ["er_gate_of_the_dead_soul_gate__c_4"] = 2,
    ["er_shrine_of_the_frost_giants_main_soul_gate__e_4"] = 2,
    ["er_annwfn_soul_gate__a_4"] = 2,
    ["er_shrine_of_the_frost_giants_balor_soul_gate__e_1"] = 5,
    ["er_valhalla_soul_gate__e_2"] = 5,
    ["er_icefire_treetop_vidofnir_soul_gate__d_6"] = 5,
    ["er_eternal_prison_gloom_soul_gate__d_2"] = 5,
}

-- The two endpoints of the [9] HoM <-> IB Boat pair. With random_dissonance
-- their cost is Required Guardian Kills, so with no cost item to read they
-- fall back to SpiralBoatGate() rather than a flat GuardianKills(9).
local SOUL_GATE_NINE = {
    ["er_immortal_battlefield_spiral_boat_soul_gate_d_4"] = true,
    ["er_hall_of_malice_soul_gate__d_3"] = true,
}

-- The vanilla soul gate pairings, which the non-ER graph always keeps: only
-- the cost moves. Cycling one endpoint syncs the other (see the cost watches
-- further down), so a pair can never disagree with itself.
local SOUL_GATE_PARTNER = {}
for _, pair in ipairs({
    {"er_roots_of_yggdrasil_bottom_soul_gate__d_6", "er_divine_fortress_soul_gate__c_5"},
    {"er_annwfn_soul_gate__a_4", "er_shrine_of_the_frost_giants_main_soul_gate__e_4"},
    {"er_immortal_battlefield_top_right_gate__h_2", "er_gate_of_the_dead_soul_gate__c_4"},
    {"er_immortal_battlefield_bottom_left_gate__b_7", "er_takamagahara_shrine_top_main_soul_gate__d_1"},
    {"er_icefire_treetop_under_ratatoskr_soul_gate__g_3", "er_heavens_labyrinth_soul_gate__e_5"},
    {"er_icefire_treetop_vidofnir_soul_gate__d_6", "er_eternal_prison_gloom_soul_gate__d_2"},
    {"er_shrine_of_the_frost_giants_balor_soul_gate__e_1", "er_valhalla_soul_gate__e_2"},
    {"er_takamagahara_shrine_belial_soul_gate__b_1", "er_ancient_chaos_soul_gate__c_1"},
    {"er_immortal_battlefield_spiral_boat_soul_gate_d_4", "er_hall_of_malice_soul_gate__d_3"},
}) do
    SOUL_GATE_PARTNER[pair[1]] = pair[2]
    SOUL_GATE_PARTNER[pair[2]] = pair[1]
end

-- Soul gate costs: cost_<gate_code>.CurrentStage IS the cost (stages 0-9, the
-- range the apworld's Soul Gate Value Pool can roll). The cost items have no
-- "off" stage: every gate always shows a concrete cost, starting at its
-- vanilla value, so an offline player is correct from the first frame and only
-- has to touch the gates a seed actually moved.
local SOUL_GATE_MAX_COST = 9
local SOUL_COST_TO_STAGE = {}
for cost = 0, SOUL_GATE_MAX_COST do
    SOUL_COST_TO_STAGE[cost] = cost
end

-- Soul gate cost check. Reads the cost from the cost_<gate_code> progressive
-- item, which is filled in from slot_data.soul_gate_pairs on connect and can
-- otherwise be cycled from the gate's map marker. The fallbacks only matter if
-- the item is missing entirely (a variant that doesn't load items/soul_gates.json).
function SoulGateCost(gate_code)
    local cost_obj = Tracker:FindObjectForCode("cost_" .. gate_code)
    if cost_obj and cost_obj.CurrentStage <= SOUL_GATE_MAX_COST then
        return GuardianKills(cost_obj.CurrentStage)
    end
    if SOUL_GATE_NINE[gate_code] then return SpiralBoatGate() end
    local vanilla = VANILLA_SOUL_GATE_COSTS[gate_code]
    if vanilla then return GuardianKills(vanilla) end
    return false
end

-- Read required guardian/skull counts from settings
function RequiredGuardians()
    local obj = Tracker:FindObjectForCode("setting_req_guardians")
    if obj then return obj.AcquiredCount end
    return 5
end
function RequiredSkulls()
    local obj = Tracker:FindObjectForCode("setting_req_skulls")
    if obj then return obj.AcquiredCount end
    return 6
end

-- Spiral Boat soul gate (HoM -> IBBoat) guardian requirement for the
-- non-ER graph. Whenever random_dissonance is ON the AP world sets this N9
-- gate to exactly required_guardians (entrances.py _spiral_boat_amount): it is
-- the only way into the final area, and the corridor seal no longer counts
-- guardians. With random_dissonance OFF it stays at vanilla 9. This is only the
-- fallback for an untracked gate -- once slot_data has filled in the cost_
-- items, SoulGateCost reads the real value from there.
function SpiralBoatGate()
    if not has("setting_random_dissonance") then
        return GuardianKills(9)
    end
    return GuardianKills(RequiredGuardians())
end


-- ============================================================
-- Soul gate costs from slot_data (non-ER variants)
-- ============================================================
-- The AP world emits slot_data.soul_gate_pairs as {gate1_exit_id,
-- gate2_exit_id, soul_amount} whenever random_soul_gate_value,
-- include_nine_soul_gates or random_dissonance is on, and it always lists all
-- nine vanilla pairs (entrances.py _randomize_soul_gate_values_speculative
-- tops up the untouched ones). Both endpoints of a pair share the cost, so
-- each triple fills in two cost_ items.
--
-- Only soul gate ExitIDs are listed; the full table lives in the ER variant's
-- entrance_mapping.lua, which owns the pairing side of this data.
local SOUL_GATE_EXIT_ID_TO_CODE = {
    [43] = "er_roots_of_yggdrasil_bottom_soul_gate__d_6",
    [44] = "er_annwfn_soul_gate__a_4",
    [45] = "er_immortal_battlefield_top_right_gate__h_2",
    [46] = "er_immortal_battlefield_bottom_left_gate__b_7",
    [47] = "er_immortal_battlefield_spiral_boat_soul_gate_d_4",
    [48] = "er_icefire_treetop_under_ratatoskr_soul_gate__g_3",
    [49] = "er_icefire_treetop_vidofnir_soul_gate__d_6",
    [50] = "er_divine_fortress_soul_gate__c_5",
    [51] = "er_shrine_of_the_frost_giants_main_soul_gate__e_4",
    [52] = "er_shrine_of_the_frost_giants_balor_soul_gate__e_1",
    [53] = "er_gate_of_the_dead_soul_gate__c_4",
    [54] = "er_takamagahara_shrine_top_main_soul_gate__d_1",
    [55] = "er_takamagahara_shrine_belial_soul_gate__b_1",
    [56] = "er_heavens_labyrinth_soul_gate__e_5",
    [57] = "er_valhalla_soul_gate__e_2",
    [58] = "er_ancient_chaos_soul_gate__c_1",
    [59] = "er_hall_of_malice_soul_gate__d_3",
    [60] = "er_eternal_prison_gloom_soul_gate__d_2",
}

local function _set_gate_cost(exit_id, amount)
    local code = SOUL_GATE_EXIT_ID_TO_CODE[tonumber(exit_id) or -1]
    local stage = SOUL_COST_TO_STAGE[tonumber(amount) or -1]
    if not code or not stage then return end
    local obj = Tracker:FindObjectForCode("cost_" .. code)
    if obj then obj.CurrentStage = stage end
end

-- Defined only here, so the ER variant's logic.lua (which owns cost_ items via
-- its opt-in "Reveal Spoiler" button) leaves this nil and autotracking skips it.
function ApplySoulGateCosts(soul_gate_pairs)
    -- Reset to vanilla first: a seed with no soul gate randomization sends an
    -- empty list, and connecting to it must not leave a previous slot's costs
    -- (or the player's manual guesses) behind.
    for _, code in pairs(SOUL_GATE_EXIT_ID_TO_CODE) do
        local obj = Tracker:FindObjectForCode("cost_" .. code)
        local stage = SOUL_COST_TO_STAGE[VANILLA_SOUL_GATE_COSTS[code] or -1]
        if obj and stage then obj.CurrentStage = stage end
    end

    if type(soul_gate_pairs) ~= "table" then return end
    for _, p in ipairs(soul_gate_pairs) do
        if type(p) == "table" and p[1] and p[2] and p[3] then
            _set_gate_cost(p[1], p[3])
            _set_gate_cost(p[2], p[3])
        end
    end
end

-- Keep both endpoints of a pair in step when a cost is cycled from the map --
-- the AP seed always gives a pair one shared cost, so setting IB Top Right to
-- [3] must move Gate of the Dead with it. The inequality check is what stops
-- the two watches from bouncing off each other.
local function _on_soul_gate_cost_changed(code)
    local partner = SOUL_GATE_PARTNER[code:gsub("^cost_", "")]
    if not partner then return end
    local mine = Tracker:FindObjectForCode(code)
    local theirs = Tracker:FindObjectForCode("cost_" .. partner)
    if mine and theirs and theirs.CurrentStage ~= mine.CurrentStage then
        theirs.CurrentStage = mine.CurrentStage
    end
end

-- No-op on variants that don't load items/soul_gates.json.
for gate_code in pairs(SOUL_GATE_PARTNER) do
    local code = "cost_" .. gate_code
    if Tracker:FindObjectForCode(code) then
        ScriptHost:AddWatchForCode("sg_cost_sync_" .. code, code, _on_soul_gate_cost_changed)
    end
end

function MeleeAttack() return has("whip1") or has("knife") or has("rapier") or has("axe") or has("katana") end
-- Subweapons only count when the ammo is there too. Out of logic (pass 2)
-- the bare subweapon is enough, so the location goes yellow rather than red --
-- same shape as the "(CanUse(X) or (OutOfLogic and Has(X)))" rule strings.
local function _subweapon_attack(name)
    if CanUse(name) then return true end
    return OutOfLogic() and Has(name)
end
function HorizontalAttack()
    return MeleeAttack() or _subweapon_attack("Shuriken") or _subweapon_attack("Rolling Shuriken")
        or _subweapon_attack("Earth Spear") or _subweapon_attack("Caltrops") or _subweapon_attack("Chakram")
        or _subweapon_attack("Bomb") or _subweapon_attack("Pistol") or has("claydoll_suit")
end
function CanStopTime()
    if not has("lamp_of_time") then return false end
    return CanReach("RoYBottom") or CanReach("IBMain")
        or CanReach("ITLeft") or CanReach("DSLMMain")
end
function CanSpinCorridor() return count("beherit") >= 1 and Dissonance(1) end
-- Port of AP world player_state._can_seal_corridor. With random_dissonance
-- the seal only needs the six dissonance: Required Guardian Kills moved onto
-- the Spiral Boat soul gate (the only way into IBBoat, and so the Spiral Hell
-- door), so Heimdall opens before the guardians are down. Vanilla dissonance keeps the
-- base game's Anu requirement.
function CanSealCorridor()
    if not (count("beherit") >= 1 and Dissonance(6)) then return false end
    if not (CanReach("ValhallaMain") or CanReach("DSLMTop") or CanReach("SotFGBlood")
        or CanReach("ACBlood") or CanReach("HoMRight") or CanReach("EPDEntrance")) then
        return false
    end
    if has("setting_random_dissonance") then return true end
    return has("boss_anu")
end
function Setting(name)
    -- HardBosses / MinimalBosses: minimal combat requirements, in-logic at the
    -- Minimal tier only (AP world maps MinimalBosses -> logic_difficulty == 2).
    if name == "HardBosses" or name == "MinimalBosses" then
        return LogicLevel() >= 2
    end
    if name == "Not Life for HoM" then
        return not has("setting_life_for_hom")
    end
    -- Entrance-category settings. Several World.json gates read
    -- "False or Setting(Random Gates)" on one side: that side is closed until
    -- the gate is opened from the other end, and only entrance randomization
    -- makes it traversable from the start. This variant models the VANILLA
    -- connection graph (FORWARD_EXITS is the unshuffled layout), so from its
    -- point of view the categories are never randomized. var_0er answers the
    -- same questions per-entrance through ERVanilla()/SoulGateCost() instead
    -- and has no live Setting() call of this kind.
    if name == "Random Gates" or name == "Random Ladders"
        or name == "Random Unique" or name == "Random Soul Gates" then
        return false
    end
    if name == "Non Random Gates" or name == "Non Random Ladders"
        or name == "Non Random Unique" or name == "Non Random Soul Gates" then
        return true
    end

    local m = {
        ["AutoScan"]="setting_autoscan",
        ["CostumeClip"]="setting_costume_clip",
        ["Remove IT Statue"]="setting_remove_it_statue",
    }
    if m[name] then return has(m[name]) end

    -- Unknown name. Silently returning false is how the Valhalla ->
    -- SotFGBlood corridor escape went missing, so say so -- IsDead() already
    -- warns the same way for an unknown boss.
    print("LM2 Logic: unknown Setting: " .. tostring(name))
    return false
end
function Glitch(name)
    if name == "Costume Clip" then
        if not has("setting_costume_clip") then return false end
        -- Without Costumesanity the player always has a costume to clip with.
        if not has("setting_costumesanity") then return true end
        -- With Costumesanity, need at least one wearable costume found
        -- (mirrors COSTUME_CLIP_ITEMS in the AP world's ids.py).
        return has("claydoll_suit") or has("kimono_cowgirl") or has("valkyrie")
            or has("little_demon") or has("eastern_europe") or has("fish_suit")
    end
    return false
end
-- LogicLevel(): the player-selected logic difficulty tier read from the
-- setting_logic progressive item (0 = Normal, 1 = Tricky, 2 = Minimal). Mirrors
-- the AP world's LogicDifficulty option (worlds/lamulana2/options.py), whose
-- _select_logic_for_level swaps in the TrickyLogic/HardLogic strings per tier.
function LogicLevel()
    local o = Tracker:FindObjectForCode("setting_logic")
    if o then return o.CurrentStage end
    return 0
end

-- _GLITCH_ACTIVE marks the second "relax everything" reachability pass that
-- renders still-out-of-logic checks yellow (SequenceBreak). The difficulty
-- predicates below are true either during that pass OR once the player's
-- selected LogicLevel has reached the matching tier, at which point the gated
-- clause counts as in-logic (green) instead of yellow:
--   TrickyLogic - real but unintuitive techniques, e.g. the IBBottom->IBMain
--                 horizontal-attack hop:
--                   {"IBMain", "MeleeAttack or (TrickyLogic and HorizontalAttack)"}
--                 In-logic at Tricky+ (level >= 1).
--   MinimalLogic - minimal combat requirements for (mini-)bosses layered on top
--                 of tricky. In-logic (green) only at Minimal (level >= 2); unlike
--                 the others it is NOT relaxed during the yellow pass, so a
--                 minimal-only clause never renders as a sequence break.
--   OutOfLogic  - never a logic tier; purely "technically possible" caveats,
--                 e.g. owning a subweapon but possibly running out of ammo:
--                   "CanUse(Bomb) or (OutOfLogic and Has(Bomb))"
--                 Only ever relaxed in the yellow seq-break pass.
_GLITCH_ACTIVE = false
function TrickyLogic() return _GLITCH_ACTIVE == true or LogicLevel() >= 1 end
-- MinimalLogic deliberately does NOT key off _GLITCH_ACTIVE: minimal-combat
-- clauses should only ever count as in-logic (green) once the player selects the
-- Minimal tier, never get relaxed into the yellow sequence-break pass.
function MinimalLogic() return LogicLevel() >= 2 end
function OutOfLogic() return _GLITCH_ACTIVE == true end

-- Master view toggle. When off, the out-of-logic (yellow / SequenceBreak)
-- pass is skipped entirely so those locations render red instead. Defaults
-- to shown when the setting item is absent.
function ShowSequenceBreak()
    local o = Tracker:FindObjectForCode("setting_show_sequence_break")
    if o == nil then return true end
    return o.Active
end
-- ERVanilla(code): does that entrance still go where it does in an unshuffled
-- seed? These variants have no entrance tracking (only var_0er loads
-- entrance_mapping.lua), so their region graph IS the vanilla one and the
-- answer is always yes. Exists only so rules in the shared locations/*.json --
-- which var_0er loads too -- can ask the question once and get the right answer
-- in both. Note var_0er's copy defaults the other way, to false, because there
-- an unmapped entrance means "player hasn't found where this goes yet".
function ERVanilla(code)
    if ERIsVanillaPair then return ERIsVanillaPair(code) end
    return true
end
function Dissonance(n) return count("dissonance") >= n or count("beherit") >= (n+1) end
function NibiruSkullCheck() return SkullCount(RequiredSkulls()) end
local function IsCursed(code)
    local obj = Tracker:FindObjectForCode(code)
    if not obj then
        return false
    end

    if obj.Type == "progressive" or obj.Type == "progressive_toggle" then
        return obj.CurrentStage > 0
    end

    return obj.Active == true
end

function Cursed(id)
    return IsCursed("cursed_" .. tostring(id))
end

-- ============================================================
-- Starting Area Support
-- ============================================================

STARTING_AREA_IDS = {
    [0] = "VoD",
    [1] = "RoY",
    [2] = "AnnwfnMain",
    [3] = "IBMain",
    [4] = "ITLeft",
    [5] = "DFMain",
    [6] = "SotFGGrail",
    [7] = "GotD",
    [8] = "TSLeft",
    [9] = "HL",
    [10] = "ValhallaMain",
    [11] = "DSLMMain",
    [12] = "ACTablet",
    [13] = "HoMTop",
    [14] = "EPG",
    [15] = "EPDHel"
}

function GetStartingAreaID()
    local obj = Tracker:FindObjectForCode("setting_start")
    local stage = 0
    if obj then stage = obj.CurrentStage end
    return STARTING_AREA_IDS[stage] or "VoD"
end

function NotVoDStart()
    return GetStartingAreaID() ~= "VoD"
end

function Start(area_name)
    local id = area_name:gsub("%s+", "")
    return id == GetStartingAreaID()
end

-- ============================================================
-- Expression Parser
-- ============================================================

LOGIC_FUNCS = {}

local TOKEN_CACHE = {}

local function tokenize(expr)
    local cached = TOKEN_CACHE[expr]
    if cached then return cached end
    local tokens = {}
    local i = 1
    local len = #expr
    while i <= len do
        local c = expr:sub(i,i)
        if c:match("%s") then
            i = i + 1
        elseif c == "(" then
            table.insert(tokens, {type="LPAREN"})
            i = i + 1
        elseif c == ")" then
            table.insert(tokens, {type="RPAREN"})
            i = i + 1
        elseif c:match("[%a_]") then
            local wstart = i
            while i <= len and expr:sub(i,i):match("[%w_]") do i = i + 1 end
            local word = expr:sub(wstart, i-1)
            if word == "and" then
                table.insert(tokens, {type="AND"})
            elseif word == "or" then
                table.insert(tokens, {type="OR"})
            elseif word == "True" then
                table.insert(tokens, {type="BOOL", value=true})
            elseif word == "False" then
                table.insert(tokens, {type="BOOL", value=false})
            else
                local j = i
                while j <= len and expr:sub(j,j) == " " do j = j + 1 end
                if j <= len and expr:sub(j,j) == "(" then
                    j = j + 1
                    local depth = 1
                    local astart = j
                    while j <= len and depth > 0 do
                        if expr:sub(j,j) == "(" then depth = depth + 1 end
                        if expr:sub(j,j) == ")" then depth = depth - 1 end
                        if depth > 0 then j = j + 1 end
                    end
                    local arg = expr:sub(astart, j-1):match("^%s*(.-)%s*$")
                    i = j + 1
                    table.insert(tokens, {type="CALL", name=word, arg=arg})
                else
                    table.insert(tokens, {type="CALL", name=word, arg=nil})
                end
            end
        else
            i = i + 1
        end
    end
    TOKEN_CACHE[expr] = tokens
    return tokens
end

local parse_expr

local function parse_primary(tokens, pos)
    if pos > #tokens then return false, pos end
    local tok = tokens[pos]
    if tok.type == "BOOL" then
        return tok.value, pos + 1
    elseif tok.type == "CALL" then
        local fn = LOGIC_FUNCS[tok.name]
        if fn then
            if tok.arg ~= nil and tok.arg ~= "" then
                local num = tonumber(tok.arg)
                if num then return fn(num), pos + 1
                else return fn(tok.arg), pos + 1 end
            else
                return fn(), pos + 1
            end
        else
            print("LM2 Logic: unknown function: " .. tostring(tok.name))
            return false, pos + 1
        end
    elseif tok.type == "LPAREN" then
        local val, npos = parse_expr(tokens, pos + 1)
        if npos <= #tokens and tokens[npos].type == "RPAREN" then
            return val, npos + 1
        end
        return val, npos
    end
    return false, pos + 1
end

-- Advance past a primary token without evaluating function calls.
local function skip_primary(tokens, pos)
    if pos > #tokens then return pos end
    local tok = tokens[pos]
    if tok.type == "BOOL" or tok.type == "CALL" then
        return pos + 1
    elseif tok.type == "LPAREN" then
        local depth = 1
        local p = pos + 1
        while p <= #tokens and depth > 0 do
            local t = tokens[p].type
            if t == "LPAREN" then depth = depth + 1
            elseif t == "RPAREN" then depth = depth - 1 end
            p = p + 1
        end
        return p
    end
    return pos + 1
end

-- Advance past an entire AND sequence without evaluating.
local function skip_and(tokens, pos)
    pos = skip_primary(tokens, pos)
    while pos <= #tokens and tokens[pos].type == "AND" do
        pos = skip_primary(tokens, pos + 1)
    end
    return pos
end

local function parse_and(tokens, pos)
    local left, npos = parse_primary(tokens, pos)
    while npos <= #tokens and tokens[npos].type == "AND" do
        if not left then
            -- Short-circuit: left is false, skip remaining AND operands
            npos = skip_primary(tokens, npos + 1)
        else
            left, npos = parse_primary(tokens, npos + 1)
        end
    end
    return left, npos
end

local function parse_or(tokens, pos)
    local left, npos = parse_and(tokens, pos)
    while npos <= #tokens and tokens[npos].type == "OR" do
        if left then
            -- Short-circuit: left is true, skip remaining OR operands
            npos = skip_and(tokens, npos + 1)
        else
            left, npos = parse_and(tokens, npos + 1)
        end
    end
    return left, npos
end

parse_expr = parse_or

local function eval_logic_bool(expr)
    local ok, result = pcall(function()
        local tokens = tokenize(expr)
        if #tokens == 0 then return false end
        local val = parse_expr(tokens, 1)
        return val and true or false
    end)
    if ok then return result end
    return false
end

-- ============================================================
-- Auto-complete: IsDead / PuzzleFinished
-- Only the 9 guardians and the Ninth Child require manual tracking; every
-- other (mini)boss and puzzle resolves through EVENT_LOGIC below.
-- ============================================================

GUARDIAN_SET = {
    ["boss_fafnir"]=true, ["boss_vritra"]=true, ["boss_kujata"]=true,
    ["boss_aten_ra"]=true, ["boss_jormungand"]=true, ["boss_anu"]=true,
    ["boss_surtr"]=true, ["boss_echidna"]=true, ["boss_hel"]=true,
    ["boss_ninth_child"]=true
}

local EVENT_LOGIC = {
    -- =================================================================
    -- Minibosses  (area reachability + fight logic from World.json)
    -- =================================================================

    -- Roots of Yggdrasil
    ["ratatoskr_1"] = "CanReach(RoY) and (MeleeAttack or Has(Claydoll Suit))",
    ["nidhogg"] = "CanReach(RoY) and (((MeleeAttack and ((CanUse(Flare Gun) or (OutOfLogic and Has(Flare Gun))) or (CanUse(Pistol) or (OutOfLogic and Has(Pistol))) or (OrbCount(1) and ((CanUse(Shuriken) or (OutOfLogic and Has(Shuriken))) or ((CanUse(Chakram) or (OutOfLogic and Has(Chakram))) and Has(Ring)))))) or (OrbCount(1) and Has(Claydoll Suit))) or (TrickyLogic and ((MeleeAttack and ((CanUse(Shuriken) or (OutOfLogic and Has(Shuriken))) or (CanUse(Flare Gun) or (OutOfLogic and Has(Flare Gun))) or (CanUse(Pistol) or (OutOfLogic and Has(Pistol))) or ((CanUse(Chakram) or (OutOfLogic and Has(Chakram))) and Has(Ring)))) or Has(Claydoll Suit))))",

    -- Annwfn
    ["kaliya"] = "CanReach(AnnwfnMain) and (CanUse(Rolling Shuriken) or (OutOfLogic and Has(Rolling Shuriken)))",
    ["heimdall"] = "CanReach(AnnwfnMain) and CanSealCorridor and CanChant(Night) and OrbCount(7) and Has(Silver Shield) and (Has(Flail Whip) or Has(Katana) or Has(Axe))",
    ["ixtab"] = "CanReach(AnnwfnRight) and (((Has(Leather Whip) or Has(Rapier) or (CanUse(Rolling Shuriken) or (OutOfLogic and Has(Rolling Shuriken))) or (CanUse(Caltrops) or (OutOfLogic and Has(Caltrops)))) and OrbCount(2)) or ((Has(Chain Whip) or Has(Axe) or Has(Katana) or Has(Claydoll Suit) or (CanUse(Shuriken) or (OutOfLogic and Has(Shuriken))) or (CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (CanUse(Chakram) or (OutOfLogic and Has(Chakram))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb)))) and OrbCount(1)) or (CanUse(Flare Gun) or (OutOfLogic and Has(Flare Gun))) or (CanUse(Pistol) or (OutOfLogic and Has(Pistol))))",

    -- Immortal Battlefield
    ["cetus"] = "CanReach(IBTop) and ((CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb))) or (CanUse(Rolling Shuriken) or (OutOfLogic and Has(Rolling Shuriken))) or (CanUse(Caltrops) or (OutOfLogic and Has(Caltrops))) or Has(Claydoll Suit) or ((CanUse(Flare Gun) or (OutOfLogic and Has(Flare Gun))) and (Has(Anchor) or Has(Fish Suit))) or (((CanUse(Shuriken) or (OutOfLogic and Has(Shuriken))) or (CanUse(Chakram) or (OutOfLogic and Has(Chakram)))) and Has(Scalesphere)) or (Has(Axe) and (Has(Scalesphere) or (OrbCount(1) and (Has(Anchor) or Has(Fish Suit))))) or (Has(Leather Whip) and (Has(Anchor) or Has(Fish Suit)) and (Has(Scalesphere) or OrbCount(2))) or ((Has(Chain Whip) or Has(Katana)) and (Has(Anchor) or Has(Fish Suit)) and (Has(Scalesphere) or OrbCount(1))))",
    ["ratatoskr_2"] = "CanReach(IBMain) and IsDead(Ratatoskr 1)",
    ["svipdagr"] = "CanReach(IBRight) and OrbCount(1)",

    -- Icefire Treetop
    ["vedfolnir"] = "CanReach(ITLeft) and OrbCount(1)",
    ["ratatoskr_3"] = "CanReach(ITRight) and IsDead(Ratatoskr 1) and IsDead(Ratatoskr 2) and CanReach(IT Left) and (((Has(Leather Whip) or (CanUse(Rolling Shuriken) or (OutOfLogic and Has(Rolling Shuriken))) or (CanUse(Caltrops) or (OutOfLogic and Has(Caltrops)))) and OrbCount(3)) or ((Has(Chain Whip) or Has(Knife) or Has(Rapier) or Has(Axe) or Has(Katana) or (CanUse(Shuriken) or (OutOfLogic and Has(Shuriken))) or (CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (CanUse(Flare Gun) or (OutOfLogic and Has(Flare Gun))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb))) or (CanUse(Chakram) or (OutOfLogic and Has(Chakram)))) and OrbCount(2)) or ((CanUse(Pistol) or (OutOfLogic and Has(Pistol))) and OrbCount(1)))",
    ["vidofnir"] = "CanReach(ITVidofnir) and Has(Flame Torc) and Has(Ice Cloak) and Has(Silver Shield) and ((Has(Chain Whip) and OrbCount(6)) or ((Has(Flail Whip) or Has(Axe) or Has(Katana)) and OrbCount(5)))",

    -- Divine Fortress
    ["hugin_and_munin"] = "CanReach(DFRight) and (CanWarp or Has(Origin Sigil))",

    -- Shrine of the Frost Giants
    ["badhbh_cath"] = "CanReach(SotFGMain) and (((Has(Leather Whip) or Has(Knife) or Has(Rapier) or (CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (CanUse(Chakram) or (OutOfLogic and Has(Chakram)))) and OrbCount(1)) or (Has(Chain Whip) or Has(Axe) or Has(Katana) or (CanUse(Pistol) or (OutOfLogic and Has(Pistol))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb))) or (CanUse(Flare Gun) or (OutOfLogic and Has(Flare Gun)))))",
    ["fenrir"] = "CanReach(SotFGMain) and PuzzleFinished(Bergelmir) and Has(Flame Torc) and Has(Silver Shield) and OrbCount(7) and (Has(Flail Whip) or Has(Axe) or Has(Katana))",
    ["balor"] = "CanReach(SotFGBalor) and (((Has(Knife) or Has(Rapier) or Has(Katana)) and Has(Feather) and OrbCount(2)) or ((Has(Chain Whip) or Has(Axe) or (CanUse(Flare Gun) or (OutOfLogic and Has(Flare Gun))) or (CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (CanUse(Chakram) or (OutOfLogic and Has(Chakram))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb))) or (CanUse(Pistol) or (OutOfLogic and Has(Pistol)))) and OrbCount(2)))",
    ["tezcatlipoca"] = "CanReach(SotFGBloodTez) and Has(Glove) and OrbCount(1)",

    -- Gate of the Dead
    ["unicorn"] = "CanReach(GotD) and OrbCount(1) and ((Has(Katana) and Has(Vajra)) or Has(Leather Whip) or Has(Axe) or (CanUse(Rolling Shuriken) or (OutOfLogic and Has(Rolling Shuriken))) or (CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (CanUse(Flare Gun) or (OutOfLogic and Has(Flare Gun))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb))) or (CanUse(Chakram) or (OutOfLogic and Has(Chakram))) or (CanUse(Pistol) or (OutOfLogic and Has(Pistol))))",

    -- Takamagahara Shrine
    ["raijin_and_fujin"] = "CanReach(TSRaijinFujin) and Has(Mjolnir) and OrbCount(1)",
    ["daji"] = "CanReach(TSCorridor) and OrbCount(2) and ((Has(Chain Whip) and (Has(Gauntlet) or Has(Spaulder))) or (Has(Knife) and Has(Spaulder) and Has(Feather)) or (Has(Rapier) and Has(Gauntlet) and Has(Spaulder) and Has(Feather)) or Has(Flail Whip) or Has(Axe) or Has(Katana) or ((CanUse(Pistol) or (OutOfLogic and Has(Pistol))) and Has(Feather)) or ((CanUse(Rolling Shuriken) or (OutOfLogic and Has(Rolling Shuriken))) and Has(Ring) and Has(Feather)) or ((CanUse(Chakram) or (OutOfLogic and Has(Chakram))) and (Has(Ring) or Has(Feather))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb))) or (CanUse(Flare Gun) or (OutOfLogic and Has(Flare Gun))) or (((CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (CanUse(Caltrops) or (OutOfLogic and Has(Caltrops)))) and Has(Ring)))",
    ["belial"] = "CanReach(TSBlood) and Has(Life Sigil) and Has(Cog of Antiquity) and (Has(Claydoll Suit) or (Has(Ice Cloak) and OrbCount(6))) and ((Has(Egg of Creation) and OrbCount(6) and (Has(Claydoll Suit) or (CanUse(Pistol) or (OutOfLogic and Has(Pistol))) or (CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or ((CanUse(Rolling Shuriken) or (OutOfLogic and Has(Rolling Shuriken))) and Has(Ring)) or (Has(Katana) and Has(Feather)))) or (CanStopTime and OrbCount(3) and ((Has(Axe) and (Has(Gauntlet) or Has(Spaulder))) or (Has(Katana) and (Has(Vajra) or Has(Spaulder))) or (Has(Rapier) and Has(Vajra)) or (Has(Knife) and (Has(Vajra) or Has(Spaulder))) or (Has(Chain Whip) and (Has(Vajra) or Has(Gauntlet) or Has(Spaulder))))))",

    -- Heavens Labyrinth
    ["arachne"] = "CanReach(HLSpun) and CanWarp",
    ["scylla"] = "CanReach(HLSpun) and CanWarp",
    ["glasya_labolas"] = "CanReach(HLSpun) and CanWarp and OrbCount(1) and ((Has(Rapier) and (Has(Spaulder) or Has(Gauntlet) or Has(Vajra))) or Has(Chain Whip) or Has(Knife) or Has(Axe) or Has(Katana) or (CanUse(Pistol) or (OutOfLogic and Has(Pistol))) or (CanUse(Chakram) or (OutOfLogic and Has(Chakram))) or (CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb))))",
    ["griffin"] = "CanReach(HLSpun) and (Has(Gale Fibula) or CanStopTime) and (Has(Glove) or Glitch(Costume Clip)) and Has(Life Sigil) and IsDead(Glasya Labolas) and OrbCount(2)",

    -- Valhalla
    ["vucub_caquix"] = "CanReach(ValhallaMain) and Has(Origin Sigil) and (((Has(Leather Whip) or (CanUse(Rolling Shuriken) or (OutOfLogic and Has(Rolling Shuriken)))) and OrbCount(1)) or (Has(Chain Whip) or Has(Rapier) or Has(Axe) or Has(Katana) or Has(Claydoll Suit) or (CanUse(Pistol) or (OutOfLogic and Has(Pistol))) or (CanUse(Shuriken) or (OutOfLogic and Has(Shuriken))) or (CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (CanUse(Caltrops) or (OutOfLogic and Has(Caltrops))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb)))))",
    ["jalandhara"] = "CanReach(ValhallaMain) and Has(Life Sigil) and Has(Feather) and OrbCount(4) and (Has(Chain Whip) or Has(Axe) or Has(Katana) or (CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb))) or (CanUse(Chakram) or (OutOfLogic and Has(Chakram))) or ((CanUse(Pistol) or (OutOfLogic and Has(Pistol))) and Has(Mjolnir)))",

    -- Dark Star Lords Mausoleum
    ["sekhmet"] = "CanReach(DSLMMain) and CanChant(Heaven) and CanChant(Sun) and CanChant(Earth) and OrbCount(3) and (Has(Chain Whip) or Has(Rapier) or Has(Axe) or Has(Katana) or (CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb))) or (CanUse(Chakram) or (OutOfLogic and Has(Chakram))) or (CanUse(Pistol) or (OutOfLogic and Has(Pistol))))",
    ["angra_mainyu"] = "CanReach(DSLMTop) and Has(Mjolnir) and OrbCount(1) and (CanWarp or Has(Feather) or CanReach(DSLMMain))",
    ["ammit"] = "CanReach(DSLMTop) and Has(Feather) and Has(Pyramid Crystal) and Has(Silver Shield) and OrbCount(3) and (Has(Chain Whip) or Has(Knife) or Has(Axe) or Has(Katana) or (CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb))) or (CanUse(Chakram) or (OutOfLogic and Has(Chakram))) or (CanUse(Pistol) or (OutOfLogic and Has(Pistol))))",

    -- Ancient Chaos
    ["ki_sikil_lil_la_ke"] = "CanReach(ACBottom) and OrbCount(2) and (Has(Leather Whip) or Has(Axe) or Has(Katana) or Has(Claydoll Suit) or (CanUse(Shuriken) or (OutOfLogic and Has(Shuriken))) or (CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb))) or (CanUse(Chakram) or (OutOfLogic and Has(Chakram))) or (CanUse(Pistol) or (OutOfLogic and Has(Pistol))))",
    ["anzu"] = "CanReach(ACMain) and CanStopTime and Has(Claydoll Suit) and Has(Silver Shield) and OrbCount(6) and (Has(Chain Whip) or Has(Axe) or Has(Katana) or (CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb))) or (CanUse(Chakram) or (OutOfLogic and Has(Chakram))) or (CanUse(Pistol) or (OutOfLogic and Has(Pistol))))",

    -- Hall of Malice
    ["hom_left_path"] = "CanReach(HoMAwoken) and Has(Silver Shield) and ((Has(Chain Whip) and OrbCount(7)) or ((Has(Axe) or Has(Katana)) and OrbCount(6)) or (Has(Flail Whip) and OrbCount(5)))",
    ["hom_middle_path"] = "CanReach(HoMAwoken) and ((Has(Silver Shield) and Has(Feather)) or Has(Angel Shield)) and ((Has(Chain Whip) and OrbCount(7)) or ((Has(Flail Whip) or Has(Axe) or Has(Katana)) and OrbCount(6)))",
    ["hom_right_path"] = "CanReach(HoMAwoken) and Has(Silver Shield) and ((Has(Chain Whip) and OrbCount(7)) or ((Has(Flail Whip) or Has(Axe) or Has(Katana)) and OrbCount(6)))",

    -- Eternal Prison
    ["hraesvelgr"] = "CanReach(EPDMain) and IsDead(Ratatoskr 1) and IsDead(Ratatoskr 2) and IsDead(Ratatoskr 3) and IsDead(Ratatoskr 4) and IsDead(Nidhogg) and CanChant(Moon) and Has(Feather)",
    ["ratatoskr_4"] = "CanReach(EPG) and Has(Enga Musica) and Has(Feather) and IsDead(Ratatoskr 3) and (((Has(Chain Whip) or Has(Axe)) and OrbCount(7)) or ((Has(Flail Whip) or Has(Katana)) and OrbCount(6)) or ((CanUse(Pistol) or (OutOfLogic and Has(Pistol))) and OrbCount(5)))",

    -- Tower of Oannes
    ["fish-valusa_re-gyo-ded"] = "CanReach(TowerOfOannesLeftA) and CanReach(TowerOfOannesLeftB) and Has(Feather) and (CanUse(Flare Gun) or (OutOfLogic and Has(Flare Gun))) and HorizontalAttack",
    ["fish-slime_zero"] = "CanReach(TowerOfOannesLeftCTop) and IsDead(Fish-Valusa Re-gyo-ded) and (CanUse(Flare Gun) or (OutOfLogic and Has(Flare Gun))) and OrbCount(2)",
    ["evil_fish_crystal"] = "CanReach(TowerOfOannesRightBCrystal) and IsDead(Fish-Slime Zero) and CanReach(BaileyRight) and Has(Ice Cloak) and Has(Anchor) and Has(Feather) and OrbCount(6) and ((CanUse(Flare Gun) or (OutOfLogic and Has(Flare Gun))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb))) or (CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or Has(Leather Whip) or Has(Axe) or ((Has(Knife) or Has(Rapier)) and Has(Spaulder)))",
    ["fish-gear_mk-2_turbor"] = "CanReach(TowerOfOannesRightB) and IsDead(Evil Fish Crystal) and Has(Rebirth Sigil) and CanReach(TowerOfOannesLeftA) and (Has(Gale Fibula) or CanStopTime) and (CanUse(Bomb) or (OutOfLogic and Has(Bomb))) and (CanUse(Pistol) or (OutOfLogic and Has(Pistol))) and Has(Grapple Claw) and Has(Feather) and CanWarp and Has(Flail Whip) and OrbCount(10)",

    -- =================================================================
    -- Puzzles
    -- =================================================================
    ["annwfn_right_shortcut"] = "CanReach(AnnwfnRight) and IsDead(Ixtab)",
    ["bergelmir"] = "CanReach(SotFGLeft) and (Has(Feather) or HorizontalAttack) and CanChant(Earth) and CanChant(Moon) and CanChant(Heaven)",
    ["white_pedestals"] = "CanReach(GotD) and Has(Pepper) and Has(Birth Sigil) and CanChant(Sun) and IsDead(Unicorn)",
    ["hom_ladder"] = "CanReach(HoMTop)",
    ["garm_statue_puzzle"] = "CanReach(EPG) and Has(Enga Musica) and Has(Feather) and CanChant(Fire) and CanChant(Earth) and CanChant(Sun)",
    ["sakit_puzzle"] = "CanReach(EPG) and ((Has(Enga Musica) and IsDead(Vidofnir)) or Glitch(Costume Clip)) and Has(Feather) and Has(Giant's Flute) and Has(Vessel) and Has(Hand Scanner) and CanChant(Moon) and CanChant(Mother) and CanChant(Child) and IsDead(Fenrir)",
}

-- ============================================================
-- Minimal-tier (HardLogic) relaxations, ported from each location's HardLogic
-- string in the AP world's data/World.json (worlds/lamulana2). Each entry is
-- the boss's HardLogic carrying the SAME CanReach(...) prefix as its EVENT_LOGIC
-- base rule, so Minimal logic only relaxes the combat requirement, never the
-- reachability. Folded into EVENT_LOGIC below as
--     "(base) or (MinimalLogic and (hard))"
-- which equals the base rule at Normal/Tricky (MinimalLogic false) and adds the
-- relaxed clause at Minimal. Bosses whose HardLogic == base (Ratatoskr 1/2,
-- Kaliya, Hugin and Munin, Arachne, Scylla) are intentionally omitted. The 9
-- Guardians stay manual toggles, so their HardLogic is not ported.
local EVENT_HARDLOGIC = {
    ["nidhogg"] = "CanReach(RoY) and MeleeAttack",
    ["heimdall"] = "CanReach(AnnwfnMain) and CanSealCorridor and CanChant(Night)",
    ["ixtab"] = "CanReach(AnnwfnRight)",
    ["cetus"] = "CanReach(IBTop)",
    ["svipdagr"] = "CanReach(IBRight)",
    ["vedfolnir"] = "CanReach(ITLeft)",
    ["ratatoskr_3"] = "CanReach(ITRight) and IsDead(Ratatoskr 1) and IsDead(Ratatoskr 2) and CanReach(IT Left)",
    ["vidofnir"] = "CanReach(ITVidofnir) and MeleeAttack and Has(Flame Torc)",
    ["badhbh_cath"] = "CanReach(SotFGMain)",
    ["fenrir"] = "CanReach(SotFGMain) and PuzzleFinished(Bergelmir) and MeleeAttack and Has(Flame Torc)",
    ["balor"] = "CanReach(SotFGBalor)",
    ["tezcatlipoca"] = "CanReach(SotFGBloodTez) and Has(Glove)",
    ["unicorn"] = "CanReach(GotD)",
    ["raijin_and_fujin"] = "CanReach(TSRaijinFujin)",
    ["daji"] = "CanReach(TSCorridor) and ((Has(Chain Whip) and (Has(Gauntlet) or Has(Spaulder))) or (Has(Knife) and Has(Spaulder) and Has(Feather)) or (Has(Rapier) and Has(Gauntlet) and Has(Spaulder) and Has(Feather)) or Has(Flail Whip) or Has(Axe) or Has(Katana) or (CanUse(Pistol) and Has(Feather)) or (CanUse(Rolling Shuriken) and Has(Ring) and Has(Feather)) or (CanUse(Chakram) and (Has(Ring) or Has(Feather))) or CanUse(Bomb) or CanUse(Flare Gun) or ((CanUse(Earth Spear) or CanUse(Caltrops)) and Has(Ring)))",
    ["belial"] = "CanReach(TSBlood) and Has(Life Sigil) and Has(Cog of Antiquity) and (Has(Claydoll Suit) or Has(Ice Cloak)) and Has(Egg of Creation)",
    ["glasya_labolas"] = "CanReach(HLSpun) and CanWarp",
    ["griffin"] = "CanReach(HLSpun) and (Has(Gale Fibula) or CanStopTime) and (Has(Glove) or Glitch(Costume Clip)) and Has(Life Sigil) and IsDead(Glasya Labolas)",
    ["vucub_caquix"] = "CanReach(ValhallaMain) and Has(Origin Sigil)",
    ["jalandhara"] = "CanReach(ValhallaMain) and Has(Life Sigil) and Has(Feather)",
    ["sekhmet"] = "CanReach(DSLMMain) and CanChant(Heaven) and CanChant(Sun) and CanChant(Earth)",
    ["angra_mainyu"] = "CanReach(DSLMTop) and Has(Mjolnir) and (Has(Feather) or CanWarp or CanReach(DSLMMain))",
    ["ammit"] = "CanReach(DSLMTop) and Has(Feather) and Has(Pyramid Crystal) and (MeleeAttack or CanUse(Earth Spear) or CanUse(Bomb) or CanUse(Chakram) or CanUse(Pistol) or ((CanUse(Shuriken) or CanUse(Rolling Shuriken) or CanUse(Caltrops)) and Has(Ring)))",
    ["ki_sikil_lil_la_ke"] = "CanReach(ACBottom) and (Has(Leather Whip) or (Has(Knife) and Has(Feather)) or Has(Rapier) or Has(Axe) or Has(Katana) or Has(Claydoll Suit) or CanUse(Shuriken) or CanUse(Earth Spear) or CanUse(Rolling Shuriken) or CanUse(Caltrops) or CanUse(Bomb) or CanUse(Chakram) or CanUse(Pistol))",
    ["anzu"] = "CanReach(ACMain) and CanStopTime and Has(Claydoll Suit)",
    ["hom_left_path"] = "CanReach(HoMAwoken) and MeleeAttack",
    ["hom_middle_path"] = "CanReach(HoMAwoken) and (Has(Feather) or Has(Angel Shield)) and MeleeAttack",
    ["hom_right_path"] = "CanReach(HoMAwoken) and MeleeAttack",
    ["hraesvelgr"] = "CanReach(EPDMain) and IsDead(Ratatoskr 1) and IsDead(Ratatoskr 2) and IsDead(Ratatoskr 3) and IsDead(Ratatoskr 4) and IsDead(Nidhogg) and CanChant(Moon)",
    ["ratatoskr_4"] = "CanReach(EPG) and Has(Enga Musica) and Has(Feather) and IsDead(Ratatoskr 3)",
    -- DLC
    ["fish-slime_zero"] = "CanReach(TowerOfOannesLeftCTop) and IsDead(Fish-Valusa Re-gyo-ded)",
}

-- ============================================================
-- Reach-free companions to EVENT_LOGIC (see CanKillHere below)
-- ============================================================
-- Every EVENT_LOGIC / EVENT_HARDLOGIC entry is "CanReach(Area) and <fight
-- requirements>". EVENT_REQS holds just the fight requirements. Built BEFORE
-- the MinimalLogic fold below, while the CanReach prefix is still leading.
-- An entry that is nothing but CanReach(Area) has no item requirements at all,
-- so its reach-free form is the tautology True.
local function _strip_reach_prefix(expr)
    local stripped = expr:gsub("^%s*CanReach%([^)]*%)%s+and%s+", "")
    if stripped:match("^%s*CanReach%([^)]*%)%s*$") then return "True" end
    return stripped
end

local EVENT_REQS = {}
for _k, _expr in pairs(EVENT_LOGIC) do
    EVENT_REQS[_k] = _strip_reach_prefix(_expr)
end
for _k, _hard in pairs(EVENT_HARDLOGIC) do
    local _reqs = EVENT_REQS[_k]
    if _reqs then
        EVENT_REQS[_k] = "(" .. _reqs .. ") or (MinimalLogic and ("
            .. _strip_reach_prefix(_hard) .. "))"
    end
end

for _k, _hard in pairs(EVENT_HARDLOGIC) do
    local _base = EVENT_LOGIC[_k]
    if _base then
        EVENT_LOGIC[_k] = "(" .. _base .. ") or (MinimalLogic and (" .. _hard .. "))"
    end
end

function IsDead(boss)
    local boss_key = string.lower(boss):gsub("%s+","_"):gsub("'","")
    local code = "boss_" .. boss_key

    -- If the boss/miniboss location has been marked checked, the hosted boss_* toggle
    -- is set: treat the boss as dead even if the logical kill requirements aren't met
    -- (e.g. player killed it out-of-logic).
    if has(code) then return true end

    -- 1. Check if it's a main Guardian (manual tracking)
    if GUARDIAN_SET[code] then
        return has(code)
    end

    -- 2. If it's a Miniboss, evaluate its specific logic string automatically
    if EVENT_LOGIC[boss_key] then
        return eval_logic_bool(EVENT_LOGIC[boss_key])
    end

    -- 3. Fallback (warn about missing entries, default to true)
    print("LM2 Logic WARNING: no EVENT_LOGIC for boss '" .. boss_key .. "' - defaulting to true")
    return true
end

function PuzzleFinished(p)
    local puzzle_key = string.lower(p):gsub("%s+","_"):gsub("'","")
    
    if EVENT_LOGIC[puzzle_key] then
        return eval_logic_bool(EVENT_LOGIC[puzzle_key])
    end
    
    return true
end

-- CanKill(boss): "can I win this fight with what I hold", with no claim about
-- reaching the arena. Mirrors the apworld's PlayerStateAdapter._can_kill, which
-- evaluates only the boss location's own logic string (a pure item/weapon check
-- in World.json) and never its region reach. Reading EVENT_LOGIC here instead
-- would re-impose the CanReach(...) prefix the tracker prepends to every event
-- rule, which is circular on any edge whose traversal is what makes the arena
-- reachable -- TSNeck->TSMain is gated on Raijin and Fujin, whose rule opens
-- with CanReach(TSMain), so the flood fill's fixpoint settles on "not
-- reachable" and the edge never opens. EVENT_REQS is the same rule with that
-- leading prefix stripped.
function CanKill(boss)
    local boss_key = string.lower(boss):gsub("%s+","_"):gsub("'","")
    local code = "boss_" .. boss_key
    -- Location marked checked => boss is killable (the player already did it).
    if has(code) then return true end
    if GUARDIAN_SET[code] then
        return IsDead(boss) or MeleeAttack() or HorizontalAttack()
    end
    if EVENT_REQS[boss_key] then
        return eval_logic_bool(EVENT_REQS[boss_key])
    end
    return MeleeAttack() or HorizontalAttack()
end

-- CanKillHere(boss): CanKill without the guardian special-case, i.e. always the
-- plain fight requirement. Kept as the explicit form for edges that must not
-- pick up the "a guardian counts as killable once any melee weapon is held"
-- shortcut above.
function CanKillHere(boss)
    local boss_key = string.lower(boss):gsub("%s+","_"):gsub("'","")
    if has("boss_" .. boss_key) then return true end
    if EVENT_REQS[boss_key] then
        return eval_logic_bool(EVENT_REQS[boss_key])
    end
    return CanKill(boss)
end

-- ============================================================
-- Guardian Ankh Check
-- ============================================================

GUARDIAN_ANKH_NAMES = {
    ["Fafnir"] = "Ankh Jewel (Fafnir)",
    ["Vritra"] = "Ankh Jewel (Vritra)",
    ["Kujata"] = "Ankh Jewel (Kujata)",
    ["Aten Ra"] = "Ankh Jewel (Aten-Ra)",
    ["Jormungand"] = "Ankh Jewel (Jormungand)",
    ["Anu"] = "Ankh Jewel (Anu)",
    ["Surtr"] = "Ankh Jewel (Surtr)",
    ["Echidna"] = "Ankh Jewel (Echidna)",
    ["Hel"] = "Ankh Jewel (Hel)",
}

function HasAnkhFor(guardian_name)
    local setting = Tracker:FindObjectForCode("setting_guardian_ankhs")
    if setting and setting.Active then
        -- Guardian-specific ankhs: this guardian needs its own named jewel.
        local ankh_item = GUARDIAN_ANKH_NAMES[guardian_name]
        if ankh_item then return Has(ankh_item) end
        return count("ankh_jewel") >= 1
    end
    -- Shared ankh pool: the tracker never consumes ankhs on use, so a guardian
    -- only has a jewel free if the player holds more ankhs than guardians
    -- already defeated (mirrors the AP world's cumulative AnkhCount model).
    return count("ankh_jewel") > GuardianKillCount()
end

-- ============================================================
-- RequireFDC / RequireTotem gates (AP parity: Randomiser._fix_fdc_logic)
-- ============================================================
-- With "Future Development Company in Logic" on, the AP world appends
-- "and Has(Future Development Company)" to every NON-internal exit whose
-- destination area is flagged IsBackside in World.json. Separately, "Totem
-- Pole in Logic" (with Oannesanity) gates the three Tower of Oannes checkpoint
-- rooms -- backside rooms with no Holy Grail tablet -- behind Hand Scanner +
-- Totem Pole, plus FDC when that option is on as well.
--
-- Neither gate hard-blocks: OutOfLogic() relaxes both, since a player without
-- FDC / Totem Pole can still walk in -- they just risk stranding themselves --
-- so checks behind them render yellow (sequence break) rather than red.

-- Areas flagged IsBackside in World.json. Unused in this variant (no ER edges);
-- present so both copies of FDCGate stay identical.
BACKSIDE_AREAS = {
    ["ACBlood"] = true, ["ACBottom"] = true, ["BaileyRight"] = true,
    ["DSLMMain"] = true, ["DSLMPyramid"] = true, ["DSLMTop"] = true,
    ["EPDEntrance"] = true, ["EPG"] = true, ["HoMLeft"] = true, ["HoMRight"] = true,
    ["HoMTop"] = true, ["TowerOfOannesLeftA"] = true,
    ["TowerOfOannesLeftC"] = true, ["TowerOfOannesLeftCTop"] = true,
    ["TowerOfOannesRightA"] = true, ["TowerOfOannesRightASlide"] = true,
    ["TowerOfOannesRightB"] = true, ["TowerOfOannesRightBCrystal"] = true,
    ["ValhallaMain"] = true, ["ValhallaTopRight"] = true,
}

-- Non-internal exits into a backside area. Generated from World.json.
-- SpringintheSky is not a World.json source for this exit (SpringintheSkyTop
-- is); it is listed because this variant's graph merges the two regions, and
-- it is inert in var_0er where both regions exist separately.
FDC_BACKSIDE_ENTRIES = {
    ["ACBlood"] = { ["DSLMTop"] = true, ["EPDEntrance"] = true, ["HoMRight"] = true, },
    ["BaileyBottom"] = { ["TowerOfOannesLeftA"] = true, ["TowerOfOannesLeftCTop"] = true, ["TowerOfOannesRightASlide"] = true, ["TowerOfOannesRightBCrystal"] = true, },
    ["BaileyLevel1"] = { ["TowerOfOannesLeftA"] = true, },
    ["BaileyLevel2"] = { ["TowerOfOannesLeftC"] = true, },
    ["BaileyLevel3"] = { ["TowerOfOannesLeftC"] = true, },
    ["BaileyRight"] = { ["TowerOfOannesRightA"] = true, },
    ["DFMain"] = { ["ValhallaMain"] = true, },
    ["DSLMTop"] = { ["ACBlood"] = true, ["EPDEntrance"] = true, ["HoMRight"] = true, ["ValhallaMain"] = true, },
    ["EPDEntrance"] = { ["ACBlood"] = true, ["HoMRight"] = true, },
    ["EPDMain"] = { ["EPG"] = true, },
    ["GotDWedjet"] = { ["DSLMMain"] = true, },
    ["HLGate"] = { ["HoMTop"] = true, },
    ["HoMRight"] = { ["ACBlood"] = true, ["EPDEntrance"] = true, },
    ["IBBoat"] = { ["HoMLeft"] = true, },
    ["ITVidofnir"] = { ["EPG"] = true, },
    ["Nibiru"] = { ["DSLMPyramid"] = true, },
    ["SotFGBalor"] = { ["ValhallaTopRight"] = true, },
    ["SotFGBlood"] = { ["ACBlood"] = true, ["DSLMTop"] = true, ["EPDEntrance"] = true, ["HoMRight"] = true, ["ValhallaMain"] = true, },
    ["SpringintheSky"] = { ["TowerOfOannesLeftA"] = true, },
    ["SpringintheSkyTop"] = { ["TowerOfOannesLeftA"] = true, },
    ["TSBlood"] = { ["ACBlood"] = true, },
    ["TSBottom"] = { ["ACBottom"] = true, },
    ["TowerOfOannesRightA"] = { ["BaileyRight"] = true, },
    ["ValhallaMain"] = { ["ACBlood"] = true, ["DSLMTop"] = true, ["EPDEntrance"] = true, ["HoMRight"] = true, },
}

-- Rooms whose every incoming exit needs Hand Scanner + Totem Pole.
OANNES_CHECKPOINT_AREAS = {
    ["TowerOfOannesLeftA"] = true,
    ["TowerOfOannesLeftC"] = true,
    ["TowerOfOannesRightB"] = true,
}

-- May the flood fill traverse this edge under the RequireFDC / RequireTotem
-- options?
-- `vanilla_target` is where the exit pointed before entrance shuffle;
-- `live_target` is where it points now (they differ only for ER-shuffled
-- exits) and defaults to `vanilla_target`. `er_edge` marks the shuffleable
-- entrance edges, which are exactly the non-internal exits. This variant has
-- no entrance shuffle and no per-edge kind, so it always passes the same
-- target twice and leaves `er_edge` unset; the parameters exist to keep this
-- function identical to var_0er's copy.
function FDCGate(from_id, vanilla_target, live_target, er_edge)
    local need_fdc = has("setting_require_fdc")
    local need_totem = has("setting_require_totem") and has("setting_oannesanity")
    if not (need_fdc or need_totem) then return true end
    if OutOfLogic() then return true end
    local dest = live_target or vanilla_target

    if need_totem and OANNES_CHECKPOINT_AREAS[dest]
        and not ((not need_fdc or Has("Future Development Company"))
                 and Has("Hand Scanner") and Has("Totem Pole")) then
        return false
    end

    if not need_fdc then return true end
    local backside
    if er_edge then
        backside = BACKSIDE_AREAS[dest] == true
    else
        local row = FDC_BACKSIDE_ENTRIES[from_id]
        backside = row ~= nil and row[dest] == true
    end
    if backside and not Has("Future Development Company") then
        return false
    end
    return true
end

-- ============================================================
-- Region Graph (forward: area -> exits)
-- ============================================================

FORWARD_EXITS = {
    ["ACBlood"] = {{"TSBlood", "Has(Feather) and SoulGateCost(er_ancient_chaos_soul_gate__c_1)"}, {"ACMain", "Glitch(Costume Clip) and CanWarp"}, {"DSLMTop", "CanSpinCorridor"}, {"HoMRight", "CanWarp or CanSpinCorridor"}, {"EPDEntrance", "CanSpinCorridor and CanChant(Sun) and CanChant(Moon) and CanChant(Sea) and CanWarp"}},
    ["ACBottom"] = {{"ACTablet", "IsDead(Ki sikil lil la ke)"}, {"ACWind", "Has(Grapple Claw)"}, {"TSBottom", "True"}},
    ["ACMain"] = {{"ACTablet", "True"}, {"ACWind", "True"}, {"ACBlood", "(CanUse(Bomb) or (OutOfLogic and Has(Bomb)))"}},
    ["ACTablet"] = {{"ACMain", "True"}},
    ["ACWind"] = {{"ACMain", "Has(Feather)"}, {"ACBottom", "True"}},
    ["AltarLeft"] = {{"IBMain", "False"}, {"AltarRight", "CanWarp"}},
    ["AltarRight"] = {{"IBMain", "True"}},
    ["AnnwfnMain"] = {{"RoYBottomLeft", "True"}, {"AnnwfnSG", "Has(Glove) or Has(Feather)"}, {"AnnwfnRight", "Has(Annwfn Right Shortcut)"}, {"IBBifrost", "True"}},
    ["AnnwfnOneWay"] = {{"AnnwfnMain", "HorizontalAttack and (CanWarp or (Setting(Non Random Ladders) and Setting(Non Random Unique)))"}, {"IBCetusLadder", "False"}},
    ["AnnwfnPoison"] = {{"RoYTopLeft", "False"}, {"AnnwfnRight", "(CanUse(Rolling Shuriken) or (OutOfLogic and Has(Rolling Shuriken))) or Has(Claydoll Suit) or CanStopTime or (OrbCount(3) and Has(Gale Fibula))"}},
    ["AnnwfnRight"] = {{"AnnwfnMain", "IsDead(Ixtab)"}, {"AnnwfnPoison", "True"}, {"Eden", "IsDead(Heimdall) and CanReach(DFTop) and Has(Vessel) and CanChant(Earth) and CanChant(Sun) and CanChant(Wind) and CanChant(Mother) and CanChant(Child) and CanChant(Night)"}},
    ["AnnwfnSG"] = {{"AnnwfnMain", "Has(Glove) or Has(Feather) or CanWarp"}, {"SotFGMain", "SoulGateCost(er_annwfn_soul_gate__a_4) and Has(Origin Sigil)"}},
    ["Cavern"] = {{"IBRight", "True"}, {"Cliff", "True"}},
    ["Cliff"] = {{"Cavern", "False"}},
    ["DFEntrance"] = {{"DFRight", "(CanUse(Shuriken) or (OutOfLogic and Has(Shuriken))) or (CanUse(Chakram) or (OutOfLogic and Has(Chakram))) or Has(Claydoll Suit) or (CanUse(Pistol) or (OutOfLogic and Has(Pistol))) or Glitch(Costume Clip)"}, {"RoYMiddle", "SoulGateCost(er_divine_fortress_soul_gate__c_5)"}},
    ["DFMain"] = {{"DFTop", "Has(Feather) or Has(Grapple Claw)"}, {"DFRight", "(HorizontalAttack and CanWarp) or (Has(Leather Whip) or Has(Rapier) or Has(Katana) or (CanUse(Shuriken) or (OutOfLogic and Has(Shuriken))) or (CanUse(Rolling Shuriken) or (OutOfLogic and Has(Rolling Shuriken))) or (CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (CanUse(Chakram) or (OutOfLogic and Has(Chakram))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb))) or (CanUse(Caltrops) or (OutOfLogic and Has(Caltrops))) or (CanUse(Pistol) or (OutOfLogic and Has(Pistol))) or Has(Claydoll Suit))"}, {"ValhallaMain", "HorizontalAttack"}},
    ["DFRight"] = {{"DFMain", "(CanUse(Shuriken) or (OutOfLogic and Has(Shuriken))) or (CanUse(Chakram) or (OutOfLogic and Has(Chakram))) or Has(Claydoll Suit) or (CanUse(Pistol) or (OutOfLogic and Has(Pistol))) or ((CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) and Has(Ring))"}, {"DFEntrance", "True"}},
    ["DFTop"] = {{"DFMain", "True"}, {"DFRight", "True"}},
    ["DSLMMain"] = {{"DSLMTop", "Has(Feather)"}, {"DSLMPyramid", "Has(Grapple Claw) and Has(Mjolnir)"}, {"GotDWedjet", "False"}},
    ["DSLMPyramid"] = {{"Nibiru", "Has(Pyramid Crystal) and Has(Destiny Tablet) and CanChant(Heaven) and CanChant(Moon) and CanChant(Fire) and CanChant(Sea) and CanChant(Sun)"}},
    ["DSLMTop"] = {{"DSLMMain", "Has(Feather) or CanWarp"}, {"ValhallaMain", "CanWarp or CanSpinCorridor"}, {"SotFGBlood", "CanSpinCorridor"}, {"ACBlood", "CanSpinCorridor"}, {"HoMRight", "CanSpinCorridor"}, {"EPDEntrance", "CanSpinCorridor and CanChant(Sun) and CanChant(Moon) and CanChant(Sea) and CanWarp"}},
    ["EPDEntrance"] = {{"EPDMain", "True"}, {"ACBlood", "CanSpinCorridor"}, {"HoMRight", "CanSpinCorridor"}},
    ["EPDMain"] = {{"EPDEntrance", "IsDead(Hraesvelgr) and Has(Feather)"}, {"EPDTop", "Has(Feather) and Has(Grapple Claw) and Has(Glove)"}, {"EPG", "Has(Grapple Claw) and (Has(Gale Fibula) or CanStopTime or TrickyLogic) and (Has(Claydoll Suit) or (Has(Ice Cloak) and OrbCount(1) and Has(Anchor)))"}, {"DFTop", "True"}, {"VoD", "True"}, {"ITRight", "True"}, {"TSBottom", "True"}},
    ["EPDTop"] = {{"EPDHel", "(IsDead(Vidofnir) and SoulGateCost(er_icefire_treetop_vidofnir_soul_gate__d_6)) and IsDead(Hraesvelgr) and PuzzleFinished(Garm Statue Puzzle) and (CanUse(Bomb) or (OutOfLogic and Has(Bomb))) and Has(Holy Grail) and Has(Grapple Claw) and Has(Gale Fibula) and Has(Claydoll Suit) and Has(Glove) and Has(Anchor) and Has(Feather) and (Has(Hand Scanner) or Setting(AutoScan))"}, {"DFTop", "(OrbCount(3) or Has(Ice Cloak) or Has(Claydoll Suit)) or (Start(EPDHel) and HorizontalAttack)"}, {"VoD", "(OrbCount(3) or Has(Ice Cloak) or Has(Claydoll Suit)) or (Start(EPDHel) and HorizontalAttack)"}, {"ITRight", "(OrbCount(3) or Has(Ice Cloak) or Has(Claydoll Suit)) or (Start(EPDHel) and HorizontalAttack)"}, {"TSBottom", "(OrbCount(3) or Has(Ice Cloak) or Has(Claydoll Suit)) or (Start(EPDHel) and HorizontalAttack)"}},
    ["EPDHel"] = {{"EPDTop", "True"}, {"VoD", "True"}},
    ["EPG"] = {{"EPDMain", "(Has(Claydoll Suit) or (Has(Ice Cloak) and OrbCount(1)) or Has(Grapple Claw)) and Has(Feather)"}, {"EPDTop", "Has(Death Sigil) and (Has(Feather) or ((Has(Hand Scanner) or Setting(AutoScan)) and Has(Future Development Company) and CanWarp))"}, {"ITVidofnir", "SoulGateCost(er_eternal_prison_gloom_soul_gate__d_2)"}, {"DFTop", "True"}, {"VoD", "True"}, {"ITRight", "True"}, {"TSBottom", "True"}},
    ["EndlessCorridor"] = {{"MausoleumofGiantsRubble", "True"}},
    ["GateofGuidance"] = {{"VoD", "True"}, {"MausoleumofGiants", "True"}, {"GateofGuidanceRightLadder", "IsDead(Heimdall)"}},
    ["GateofGuidanceLeft"] = {{"GateofIllusion", "True"}, {"GateofGuidance", "CanReach(Mausoleum of Giants)"}},
    ["GateofIllusion"] = {{"RoYMiddle", "HorizontalAttack"}, {"GateofGuidanceLeft", "True"}},
    ["GotD"] = {{"IBMain", "SoulGateCost(er_gate_of_the_dead_soul_gate__c_4)"}, {"GotDWedjet", "True"}},
    ["GotDWedjet"] = {{"DSLMMain", "PuzzleFinished(White Pedestals) or Start(GotD)"}, {"GotD", "CanWarp or (Has(Pepper) and Has(Birth Sigil) and CanChant(Sun) and CanKillHere(Unicorn))"}},
    ["HL"] = {{"HLSpun", "CanChant(Heaven)"}, {"HLGate", "Start(HL)"}, {"HLStatue", "CanWarp"}, {"HLSG", "HorizontalAttack"}},
    ["HLCog"] = {{"TSNeckEntrance", "False"}, {"HLStatue", "CanWarp"}},
    ["HLGate"] = {{"HL", "CanWarp"}, {"HoMTop", "((Has(Feather) or Has(Grapple Claw)) and IsDead(Griffin) and IsDead(Arachne) and IsDead(Scylla)) or Start(HL)"}},
    ["HLSG"] = {{"HL", "True"}, {"ITRight", "SoulGateCost(er_heavens_labyrinth_soul_gate__e_5)"}},
    ["HLSpun"] = {{"HLGate", "(Has(Feather) or Has(Grapple Claw)) and IsDead(Glasya Labolas)"}, {"HLStatue", "IsDead(Scylla)"}, {"HLSG", "HorizontalAttack"}},
    ["HoMLeft"] = {{"HoMTop", "Has(HoM Ladder)"}, {"HoMRight", "CanWarp or HorizontalAttack"}, {"IBBoat", "Has(Death Sigil) and ((CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (((CanUse(Caltrops) or (OutOfLogic and Has(Caltrops))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb))) or (Has(Spaulder) and (Has(Knife) or Has(Leather Whip) or Has(Rapier) or Has(Katana)))) and Has(Feather))) and (CanWarp or IsDead(HoM Middle Path)) and SoulGateCost(er_hall_of_malice_soul_gate__d_3)"}},
    ["HoMRight"] = {{"HoMLeft", "HorizontalAttack"}, {"ACBlood", "CanSpinCorridor"}, {"SotFGBlood", "CanSpinCorridor"}, {"EPDEntrance", "CanSpinCorridor and CanChant(Sun) and CanChant(Moon) and CanChant(Sea) and CanWarp"}},
    ["HoMTop"] = {{"HoMAwoken", "Has(Cog of Antiquity) and (Has(Life Sigil) or Setting(Not Life for HoM))"}, {"HoMLeft", "True"}, {"HL", "False"}},
    ["IBBattery"] = {{"IBDinosaur", "Has(Grapple Claw)"}, {"ITRight", "True"}},
    ["IBBifrost"] = {{"IBTop", "CanWarp or (CanKillHere(Cetus) and HorizontalAttack and Setting(Non Random Ladders) and Setting(Non Random Unique))"}, {"AnnwfnMain", "False"}},
    ["IBBoat"] = {{"HoMLeft", "False"}, {"SpiralHell", "CanSealCorridor and Has(Secret Treasure of Life) and CanChant(Mother) and CanChant(Child)"}, {"IBMain", "CanSealCorridor"}},
    ["IBBottom"] = {{"IBMain", "MeleeAttack or Has(Claydoll Suit) or (TrickyLogic and HorizontalAttack)"}, {"IBLadder", "IsDead(Cetus)"}, {"IBLeft", "Has(IB Left Shortcut)"}},
    ["IBCetusLadder"] = {{"AnnwfnOneWay", "True"}, {"IBTop", "CanWarp or CanKillHere(Cetus) or CanReach(IBMain)"}},
    ["IBDinosaur"] = {{"IBBattery", "Has(Grapple Claw) or Glitch(Costume Clip)"}, {"IBMoon", "Glitch(Costume Clip) and Has(Feather) and (Has(Life Sigil) or CanWarp)"}},
    ["IBLadder"] = {{"ITLeft", "True"}},
    ["IBLeft"] = {{"RoYTopRight", "False"}, {"IBBottom", "CanWarp or Has(Birth Sigil)"}, {"IBLeftSG", "CanWarp or Has(Birth Sigil)"}},
    ["IBLeftSG"] = {{"TSEntrance", "SoulGateCost(er_immortal_battlefield_bottom_left_gate__b_7)"}, {"IBBottom", "True"}},
    ["IBMain"] = {{"IBTopLeft", "True"}, {"IBRight", "True"}, {"IBDinosaur", "(Has(Anchor) or Has(Fish Suit) or Has(Claydoll Suit)) and (IsDead(Cetus) or Has(Feather) or CanWarp)"}, {"IBBottom", "True"}, {"GotD", "SoulGateCost(er_immortal_battlefield_top_right_gate__h_2) and HorizontalAttack"}, {"AltarLeft", "Has(Dinosaur Figure)"}, {"AltarRight", "Has(Dinosaur Figure) and HorizontalAttack"}},
    ["IBMoon"] = {{"IBDinosaur", "Has(Life Sigil) and (CanWarp or (CanReach(IBMain) and (Has(Anchor) or Has(Fish Suit) or Has(Claydoll Suit)) and (IsDead(Cetus) or Has(Feather) or CanWarp)) or Has(Grapple Claw) or Glitch(Costume Clip))"}, {"ITRightLeftLadder", "False"}},
    ["IBRight"] = {{"IBMain", "(HorizontalAttack and (Has(Feather) or Has(Grapple Claw))) or (TrickyLogic and HorizontalAttack)"}, {"Cavern", "True"}},
    ["IBTop"] = {{"IBTopLeft", "CanWarp or (Has(Feather) and ((CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (CanUse(Chakram) or (OutOfLogic and Has(Chakram))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb))) or (CanUse(Rolling Shuriken) or (OutOfLogic and Has(Rolling Shuriken))) or (CanUse(Caltrops) or (OutOfLogic and Has(Caltrops))) or (CanUse(Flare Gun) or (OutOfLogic and Has(Flare Gun))))) or (Has(Glove) and ((CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (CanUse(Chakram) or (OutOfLogic and Has(Chakram))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb))) or (CanUse(Rolling Shuriken) or (OutOfLogic and Has(Rolling Shuriken))) or (CanUse(Caltrops) or (OutOfLogic and Has(Caltrops)))))"}, {"IBMain", "IsDead(Cetus)"}, {"IBCetusLadder", "IsDead(Cetus)"}},
    ["IBTopLeft"] = {{"IBTop", "(Has(Feather) and ((CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (CanUse(Chakram) or (OutOfLogic and Has(Chakram))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb))) or (CanUse(Rolling Shuriken) or (OutOfLogic and Has(Rolling Shuriken))) or (CanUse(Caltrops) or (OutOfLogic and Has(Caltrops))) or (CanUse(Flare Gun) or (OutOfLogic and Has(Flare Gun))))) or (Has(Glove) and ((CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (CanUse(Chakram) or (OutOfLogic and Has(Chakram))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb))) or (CanUse(Rolling Shuriken) or (OutOfLogic and Has(Rolling Shuriken))) or (CanUse(Caltrops) or (OutOfLogic and Has(Caltrops)))))"}, {"IBMain", "Glitch(Costume Clip)"}},
    ["ITBottom"] = {{"ITSinmara", "True"}, {"ITRight", "Has(Feather) or (Has(Gale Fibula) and (Has(Leather Whip) or Has(Axe) or (CanUse(Shuriken) or (OutOfLogic and Has(Shuriken))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb))) or (CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (CanUse(Flare Gun) or (OutOfLogic and Has(Flare Gun))) or ((CanUse(Chakram) or (OutOfLogic and Has(Chakram))) and Has(Ring))))"}, {"ITVidofnir", "CanChant(Moon) and CanChant(Sun) and CanWarp"}},
    ["ITEntrance"] = {{"RoYTopMiddle", "False"}, {"ITBottom", "CanWarp or Has(Claydoll Suit) or Has(Ice Cloak) or OrbCount(2) or (Has(Feather) and Has(Grapple Claw))"}, {"ITSinmara", "Has(Claydoll Suit) or Has(Ice Cloak) or OrbCount(2)"}, {"ITRight", "Has(Grapple Claw) and (CanWarp or Has(Feather) or CanReach(ITSinmara))"}},
    ["ITLeft"] = {{"ITSinmara", "HorizontalAttack or IsDead(Vedfolnir)"}, {"ITEntrance", "Glitch(Costume Clip) and (Has(Claydoll Suit) or Has(Ice Cloak) or OrbCount(2) or CanWarp)"}, {"IBLadder", "True"}},
    ["ITRight"] = {{"ITBottom", "CanWarp or Has(Feather) or (Has(Gale Fibula) and (Has(Leather Whip) or Has(Axe) or (CanUse(Shuriken) or (OutOfLogic and Has(Shuriken))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb))) or (CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (CanUse(Flare Gun) or (OutOfLogic and Has(Flare Gun))) or ((CanUse(Chakram) or (OutOfLogic and Has(Chakram))) and Has(Ring))))"}, {"ITEntrance", "Has(Feather) and Has(Grapple Claw)"}, {"ITRightLeftLadder", "Has(Life Sigil)"}, {"IBBattery", "True"}, {"HLSG", "(Has(Anchor) or Has(Fish Suit) or Has(Claydoll Suit)) and IsDead(Ratatoskr 3) and SoulGateCost(er_icefire_treetop_under_ratatoskr_soul_gate__g_3)"}},
    ["ITRightLeftLadder"] = {{"IBMoon", "True"}},
    ["ITSinmara"] = {{"ITEntrance", "Setting(Remove IT Statue) and (Has(Claydoll Suit) or Has(Ice Cloak) or OrbCount(2))"}, {"ITBottom", "HorizontalAttack"}, {"ITLeft", "True"}},
    ["ITVidofnir"] = {{"EPG", "IsDead(Vidofnir) and SoulGateCost(er_icefire_treetop_vidofnir_soul_gate__d_6) and CanWarp"}},
    ["InfernoCavern"] = {{"VoD", "False"}},
    ["MausoleumofGiants"] = {{"GateofGuidance", "True"}, {"GateofGuidanceLeft", "True"}, {"MausoleumofGiantsRubble", "True"}},
    ["MausoleumofGiantsRubble"] = {{"EndlessCorridor", "CanReach(Annwfn Main)"}, {"MausoleumofGiants", "CanWarp or CanReach(AnnwfnMain)"}},
    ["Nibiru"] = {{"DSLMPyramid", "False"}},
    ["RoY"] = {{"RoYTopLeft", "IsDead(Ratatoskr 1)"}, {"RoYTopMiddle", "IsDead(Nidhogg)"}, {"RoYTopRight", "Has(Feather) or Has(Grapple Claw)"}, {"RoYMiddle", "True"}, {"RoYBottom", "True"}},
    ["RoYBottom"] = {{"DFEntrance", "SoulGateCost(er_roots_of_yggdrasil_bottom_soul_gate__d_6)"}, {"RoYMiddle", "True"}, {"RoYBottomLeft", "Has(Origin Sigil)"}},
    ["RoYBottomLeft"] = {{"AnnwfnMain", "True"}},
    ["RoYMiddle"] = {{"GateofIllusion", "False"}, {"RoY", "HorizontalAttack"}},
    ["RoYTopLeft"] = {{"AnnwfnPoison", "(CanUse(Rolling Shuriken) or (OutOfLogic and Has(Rolling Shuriken))) or (CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (CanUse(Caltrops) or (OutOfLogic and Has(Caltrops))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb)))"}},
    ["RoYTopMiddle"] = {{"ITEntrance", "True"}, {"RoY", "CanWarp or CanKillHere(Nidhogg)"}},
    ["RoYTopRight"] = {{"IBLeft", "Has(Birth Sigil)"}, {"RoY", "CanWarp or Has(Birth Sigil)"}},
    ["SotFGBalor"] = {{"ValhallaTopRight", "Has(Claydoll Suit) and SoulGateCost(er_shrine_of_the_frost_giants_balor_soul_gate__e_1) and IsDead(Balor)"}},
    ["SotFGBlood"] = {{"SotFGBloodTez", "True"}, {"ACBlood", "CanWarp or CanSpinCorridor"}, {"HoMRight", "CanSpinCorridor"}, {"DSLMTop", "CanSpinCorridor"}, {"ValhallaMain", "CanSpinCorridor"}, {"EPDEntrance", "CanSpinCorridor and CanChant(Sun) and CanChant(Moon) and CanChant(Sea) and CanWarp"}},
    ["SotFGBloodTez"] = {{"SotFGLeft", "Has(Grapple Claw) and IsDead(Tezcatlipoca)"}, {"SotFGBlood", "CanKill(Tezcatlipoca) and (CanWarp or Has(Grapple Claw))"}},
    ["SotFGGrail"] = {{"SotFGMain", "True"}},
    ["SotFGLeft"] = {{"SotFGMain", "CanWarp or HorizontalAttack"}, {"SotFGGrail", "CanWarp"}, {"SotFGBloodTez", "False"}},
    ["SotFGMain"] = {{"AnnwfnSG", "SoulGateCost(er_shrine_of_the_frost_giants_main_soul_gate__e_4)"}, {"SotFGGrail", "True"}, {"SotFGTop", "IsDead(Badhbh Cath) and Has(Grapple Claw) and HorizontalAttack"}, {"SotFGLeft", "Start(SotFGGrail)"}},
    ["SotFGTop"] = {{"SotFGBalor", "Has(Feather) and PuzzleFinished(Bergelmir)"}},
    ["Start"] = {{"VoD", "True"}},
    ["TSBlood"] = {{"ACBlood", "SoulGateCost(er_takamagahara_shrine_belial_soul_gate__b_1)"}},
    ["TSBottom"] = {{"TSCorridor", "Start(TSLeft) or CanWarp or Glitch(Costume Clip) or (CanUse(Shuriken) or (OutOfLogic and Has(Shuriken))) or (CanUse(Rolling Shuriken) or (OutOfLogic and Has(Rolling Shuriken))) or (CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (CanUse(Caltrops) or (OutOfLogic and Has(Caltrops))) or (CanUse(Chakram) or (OutOfLogic and Has(Chakram))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb))) or MeleeAttack"}, {"ACBottom", "HorizontalAttack or Start(TSLeft)"}},
    ["TSCorridor"] = {{"TSMain", "True"}, {"TSBottom", "Start(TSLeft) or Glitch(Costume Clip) or (CanUse(Shuriken) or (OutOfLogic and Has(Shuriken))) or (CanUse(Rolling Shuriken) or (OutOfLogic and Has(Rolling Shuriken))) or (CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (CanUse(Caltrops) or (OutOfLogic and Has(Caltrops))) or (CanUse(Chakram) or (OutOfLogic and Has(Chakram))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb))) or MeleeAttack"}},
    ["TSEntrance"] = {{"TSLeft", "Has(Katana) or (CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb)))"}, {"TSMain", "Has(Knife) or Has(Katana) or Has(Rapier) or Has(Axe) or (CanUse(Rolling Shuriken) or (OutOfLogic and Has(Rolling Shuriken))) or (CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (CanUse(Caltrops) or (OutOfLogic and Has(Caltrops))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb))) or (Has(Leather Whip) and (Has(Spaulder) or Has(Vajra)))"}, {"IBLeftSG", "SoulGateCost(er_takamagahara_shrine_top_main_soul_gate__d_1)"}},
    ["TSLeft"] = {{"TSMain", "True"}},
    ["TSMain"] = {{"TSCorridor", "Has(Katana) or (CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb))) or Start(TSLeft)"}, {"TSNeck", "IsDead(Raijin and Fujin)"}, {"TSEntrance", "Has(Leather Whip) or (Has(Knife) and Has(Gauntlet) and Has(Vajra) and Has(Spaulder)) or Has(Axe) or Has(Katana) or (CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (CanUse(Caltrops) or (OutOfLogic and Has(Caltrops))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb))) or ((CanUse(Flare Gun) or (OutOfLogic and Has(Flare Gun))) and HorizontalAttack)"}, {"TSRaijinFujin", "True"}},
    ["TSNeck"] = {{"TSMain", "CanKillHere(Raijin and Fujin) or (CanStopTime and CanWarp)"}, {"TSNeckEntrance", "True"}, {"TSRaijinFujin", "True"}},
    ["TSNeckEntrance"] = {{"TSNeck", "CanWarp or (CanChant(Heaven) and CanChant(Earth) and CanChant(Sea) and CanChant(Fire) and CanChant(Wind))"}, {"HLCog", "CanChant(Earth) and CanChant(Wind) and CanChant(Fire) and CanChant(Sea) and CanChant(Heaven) and CanWarp"}},
    ["ValhallaMain"] = {{"ValhallaTop", "Has(Feather) or CanChant(Heaven)"}, {"DFMain", "True"}, {"SotFGBlood", "CanWarp or CanSpinCorridor or (CanReach(SotFGMain) and CanKill(Tezcatlipoca) and Has(Grapple Claw) and Setting(Non Random Gates))"}, {"ACBlood", "CanSpinCorridor"}, {"HoMRight", "CanSpinCorridor"}, {"DSLMTop", "CanSpinCorridor"}, {"EPDEntrance", "CanSpinCorridor and CanChant(Sun) and CanChant(Moon) and CanChant(Sea) and CanWarp"}},
    ["ValhallaTop"] = {{"ValhallaMain", "True"}},
    ["ValhallaTopRight"] = {{"ValhallaTop", "Has(Feather)"}, {"ValhallaMain", "CanWarp or Has(Feather) or (Has(Claydoll Suit) and CanChant(Heaven))"}, {"SotFGBalor", "Has(Claydoll Suit) and SoulGateCost(er_valhalla_soul_gate__e_2)"}},
    ["VoD"] = {{"GateofGuidance", "True"}, {"Start", "True"}, {"VoDLadder", "Has(Feather)"}},
    ["VoDLadder"] = {{"InfernoCavern", "Has(Feather)"}},

    -- =================================================================
    -- DLC regions: Spring in the Sky / Tower of Oannes / Bailey / Eden.
    -- =================================================================
    ["GateofGuidanceRightLadder"] = {{"GateofGuidance", "IsDead(Heimdall)"}, {"SpringintheSky", "True"}},
    ["SpringintheSky"] = {{"GateofGuidanceRightLadder", "True"}, {"TowerOfOannesLeftA", "Has(Feather) and Has(Rebirth Sigil)"}},
    ["TowerOfOannesLeftA"] = {{"SpringintheSky", "CanWarp or Has(Feather)"}, {"BaileyBottom", "True"}, {"TowerOfOannesLeftATopGate", "Has(Feather)"}},
    ["TowerOfOannesLeftATopGate"] = {{"BaileyLevel1", "True"}, {"TowerOfOannesLeftA", "CanWarp or Has(Feather)"}},
    ["TowerOfOannesLeftB"] = {{"BaileyLevel1", "True"}, {"TowerOfOannesLeftBTopGate", "Has(Feather)"}},
    ["TowerOfOannesLeftBTopGate"] = {{"BaileyLevel2", "IsDead(Fish-Valusa Re-gyo-ded)"}, {"TowerOfOannesLeftB", "CanWarp or IsDead(Fish-Valusa Re-gyo-ded)"}},
    ["TowerOfOannesLeftC"] = {{"BaileyLevel2", "True"}, {"BaileyLevel3", "IsDead(Fish-Slime Zero) and (HorizontalAttack)"}, {"TowerOfOannesLeftCTop", "HorizontalAttack"}},
    ["TowerOfOannesLeftCTop"] = {{"BaileyBottom", "True"}, {"TowerOfOannesLeftC", "Has(Feather)"}},
    ["TowerOfOannesRightA"] = {{"BaileyRight", "True"}, {"TowerOfOannesRightASlide", "Has(Feather) and CanWarp"}, {"TowerOfOannesRightB", "Has(Feather) and CanWarp"}},
    ["TowerOfOannesRightASlide"] = {{"BaileyBottom", "HorizontalAttack"}, {"TowerOfOannesRightA", "Has(Feather) and CanWarp"}},
    ["TowerOfOannesRightB"] = {{"TowerOfOannesRightA", "False"}, {"TowerOfOannesRightBCrystal", "Has(Feather)"}},
    ["TowerOfOannesRightBCrystal"] = {{"BaileyBottom", "True"}, {"TowerOfOannesRightB", "CanWarp or Has(Feather)"}},
    ["BaileyBottom"] = {{"TowerOfOannesLeftA", "True"}},
    ["BaileyLevel1"] = {{"TowerOfOannesLeftA", "True"}, {"TowerOfOannesLeftB", "True"}, {"BaileyBottom", "CanWarp"}},
    ["BaileyLevel2"] = {{"TowerOfOannesLeftB", "True"}, {"TowerOfOannesLeftC", "Has(Feather)"}, {"BaileyLevel1", "CanWarp"}},
    ["BaileyLevel3"] = {{"TowerOfOannesLeftC", "True"}, {"BaileyLevel2", "CanWarp"}, {"BaileyRight", "Has(Gale Fibula) and CanWarp"}},
    ["BaileyRight"] = {{"TowerOfOannesRightA", "True"}, {"BaileyBottom", "CanWarp"}},
    ["Eden"] = {{"VoD", "True"}}
}

-- ============================================================
-- Iterative Flood-Fill CanReach
-- Computes all reachable areas from starting area in one pass.
-- Cached and invalidated when tracker state changes.
-- ============================================================

local _computing = false
local _current_reachable = {}
local _reach_valid = false
local _glitch_valid = false
-- Two cached reachable sets per evaluation cycle: the normal (intuitive) graph
-- and the glitch graph, which additionally traverses TrickyLogic()-gated edges.
local _reach_normal = {}
local _reach_glitch = {}

-- Run one flood-fill pass. `glitch` selects whether TrickyLogic()-gated edges
-- are traversable. _current_reachable points at the in-progress set so that
-- CanReach() called from edge logic sees the partial result for THIS pass.
local function _flood_one(glitch)
    _GLITCH_ACTIVE = glitch
    local start_id = GetStartingAreaID()
    local reach = {[start_id] = true}
    _current_reachable = reach

    local changed = true
    local iterations = 0
    while changed and iterations < 200 do
        changed = false
        iterations = iterations + 1
        for area_id, exits in pairs(FORWARD_EXITS) do
            if reach[area_id] then
                for _, edge in ipairs(exits) do
                    local target = edge[1]
                    local logic = edge[2]
                    if not reach[target] and FDCGate(area_id, target, target)
                        and eval_logic_bool(logic) then
                        reach[target] = true
                        changed = true
                    end
                end
            end
        end
    end
    return reach
end

-- Now the pass runs under pcall, the flags are restored on every path, and a
-- failed pass keeps the last good set rather than publishing a partial one.
local function _flood_pass(glitch)
    local prev = _GLITCH_ACTIVE
    _computing = true
    local ok, err = pcall(function()
        local reach = _flood_one(glitch)
        if glitch then _reach_glitch = reach else _reach_normal = reach end
    end)
    _computing = false
    -- Restore the caller's pass; _flood_one toggled _GLITCH_ACTIVE internally.
    _GLITCH_ACTIVE = prev
    _current_reachable = glitch and _reach_glitch or _reach_normal
    if glitch then _glitch_valid = true else _reach_valid = true end
    if not ok then
        print("LM2 Logic: reachability pass aborted, keeping previous result: " .. tostring(err))
    end
end

function CanReach(area_name)
    local id = area_name:gsub("%s+", "")

    -- During flood-fill, use the in-progress reachable set for this pass.
    if _computing then
        return _current_reachable[id] == true
    end

    -- The two passes are computed independently and on demand: pass 2 of
    -- lm2_logic only runs for rules that came out red, so a batch where
    -- everything is already reachable never builds the glitch set at all.
    if _GLITCH_ACTIVE then
        if not _glitch_valid then _flood_pass(true) end
        return _reach_glitch[id] == true
    end
    if not _reach_valid then _flood_pass(false) end
    return _reach_normal[id] == true
end

-- ============================================================
-- Populate LOGIC_FUNCS
-- ============================================================

LOGIC_FUNCS = {
    Has=Has, IsDead=IsDead, PuzzleFinished=PuzzleFinished, CanWarp=CanWarp,
    CanChant=CanChant, CanUse=CanUse, CanReach=CanReach, CanStopTime=CanStopTime,
    CanSpinCorridor=CanSpinCorridor, CanSealCorridor=CanSealCorridor, CanKill=CanKill,
    CanKillHere=CanKillHere, ERVanilla=ERVanilla,
    MeleeAttack=MeleeAttack, HorizontalAttack=HorizontalAttack,
    OrbCount=OrbCount, SkullCount=SkullCount, GuardianKills=GuardianKills,
    SoulGateCost=SoulGateCost, SpiralBoatGate=SpiralBoatGate,
    Setting=Setting, Glitch=Glitch, Dissonance=Dissonance, Start=Start,
    NotVoDStart=NotVoDStart, HasAnkhFor=HasAnkhFor,
    NibiruSkullCheck=NibiruSkullCheck,
    Cursed=Cursed, TrickyLogic=TrickyLogic, MinimalLogic=MinimalLogic,
    OutOfLogic=OutOfLogic, LogicLevel=LogicLevel,
    WorldLevel=WorldLevel,
}

-- ============================================================
-- lm2_logic(expression) - entry point
-- ============================================================


ScriptHost:AddWatchForCode("invalidate_reach_cache", "*", function(code)
    _reach_valid = false
    _glitch_valid = false
end)

function lm2_logic(expression)
    -- Reachability cache is invalidated by the "invalidate_reach_cache" watch
    -- when items/entrances change, so it's safe to reuse across rule evals.

    local function run()
        local tokens = tokenize(expression)
        if #tokens == 0 then return false end
        return parse_expr(tokens, 1) and true or false
    end

    -- Pass 1: intuitive / in-logic.
    _GLITCH_ACTIVE = false
    local ok, val = pcall(run)
    if not ok then
        print("LM2 Logic error: " .. tostring(val) .. " in: " .. expression)
        return ACCESS_RED
    end
    if val then return ACCESS_GREEN end

    -- Pass 2: allow TrickyLogic()/OutOfLogic() edges. Reachable only here ->
    -- yellow, unless the player has turned the sequence-break view off.
    if ShowSequenceBreak() then
        _GLITCH_ACTIVE = true
        local ok2, val2 = pcall(run)
        _GLITCH_ACTIVE = false
        if ok2 and val2 then return ACCESS_YELLOW end
    end

    return ACCESS_RED
end

-- NPC door shuffle (npc_entrances) is ER-only. The shared location files wrap
-- every NPC-room check as ^$lm2_npc|<key>|<rule> and hide them behind
-- $lm2_npc_off; var_0er/scripts/logic.lua swaps in the room-based rule. Here
-- the option does not exist, so the original rule always applies.
function lm2_npc(key, expression)
    return lm2_logic(expression or "False")
end
function lm2_npc_cursed(key, id, expression)
    return lm2_cursed(id, expression or "False")
end
function lm2_npc_on() return false end
function lm2_npc_off() return true end
-- Extra OR'd rule on an area's top-level location (see var_0er); no pockets here.
function lm2_npc_area(expression) return ACCESS_RED end

function lm2_cursed(id, reachability)
    -- A cursed chest cannot be opened until the Mulana Talisman is found, so
    -- show it as unreachable (red) rather than yellow until then.
    if Cursed(id) and not Has("Mulana Talisman") then
        return ACCESS_RED
    end

    -- Reachability via the normal (intuitive) pass.
    _GLITCH_ACTIVE = false
    local reachable = eval_logic_bool(reachability)
    if reachable then
        return ACCESS_GREEN
    end

    -- Reachable only with TrickyLogic()/OutOfLogic() relaxations -> yellow,
    -- unless the player has turned the sequence-break view off.
    if ShowSequenceBreak() then
        _GLITCH_ACTIVE = true
        local glitch_reachable = eval_logic_bool(reachability)
        _GLITCH_ACTIVE = false
        if glitch_reachable then return ACCESS_YELLOW end
    end

    return ACCESS_RED
end

-- Soul gate map markers (locations/soul_gates.json). `reachability` is the
-- rule for standing in front of the gate; the cost is layered on top so a
-- reachable-but-unaffordable gate reads differently from an unreachable one:
--   green  - standing there and the cost is paid
--   yellow - only reachable via the out-of-logic pass
--   red    - can't get there, or can't pay
function lm2_soulgate(gate_code, reachability)
    _GLITCH_ACTIVE = false
    if not eval_logic_bool(reachability) then
        if ShowSequenceBreak() then
            _GLITCH_ACTIVE = true
            local glitch_reachable = eval_logic_bool(reachability)
            _GLITCH_ACTIVE = false
            if glitch_reachable then return ACCESS_YELLOW end
        end
        return ACCESS_RED
    end

    if SoulGateCost(gate_code) then
        return ACCESS_GREEN
    end

    return ACCESS_RED
end

print("LM2 Logic: loaded with flood-fill CanReach + starting area + auto-complete!")
print("LM2 Logic: Starting area: " .. GetStartingAreaID())

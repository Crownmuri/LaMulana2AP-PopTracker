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
ACCESS_CLEARED = AccessibilityLevel.Cleared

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
    -- NPC door shuffle talk events (defined with the NPC graph below).
    local npc_event = NPC_EVENTS and NPC_EVENTS[item_name]
    if npc_event then
        if not NpcDoorsOn() then return true end
        return npc_event()
    end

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

-- Decoupled ("insanity") entrance randomization puts Warp to Start in logic by
-- design: the apworld treats CanWarp as always true there, because a one-way
-- maze can otherwise strand the player. (The escape sequence still has the
-- grail disabled, but escape_route.lua uses its own grail model rather than
-- CanWarp, so nothing there has to opt out.)
function CanWarp() return has("holy_grail") or has("setting_decoupled_entrances") end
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
local GUARDIAN_KILL_CODES = {"fafnir", "vritra", "kujata", "aten_ra", "jormungand", "anu", "surtr", "echidna", "hel"}
-- shuffle_guardian_souls: GuardianKills(N) counts the Guardian Souls held
-- instead of kills (apworld player_state.guardian_count_names). That covers
-- every soul gate, the Spiral Boat gate and the Spiral Hell door. IsDead() and
-- GuardianKillCount() (the shared-ankh model) still mean actual kills.
function GuardianKills(n)
    if has("setting_shuffle_guardian_souls") then
        return count("guardian_souls") >= n
    end
    return GuardianKillCount() >= n
end

-- Number of guardians currently marked defeated (manual boss_* toggles).
function GuardianKillCount()
    local total = 0
    for _, g in ipairs(GUARDIAN_KILL_CODES) do
        if has("boss_" .. g) then total = total + 1 end
    end
    return total
end

-- Soul gate cost check: reads the manually-toggled cost from the "cost_<gate_code>"
-- progressive item. Stage 0 (Untracked) returns false so the gate stays blocked
-- until the player sets a real value. Stages 1-10 map to 0-9 souls.
function SoulGateCost(gate_code)
    local cost_obj = Tracker:FindObjectForCode("cost_" .. gate_code)
    if not cost_obj or cost_obj.CurrentStage <= 0 or cost_obj.CurrentStage > 10 then
        return false
    end
    return GuardianKills(cost_obj.CurrentStage - 1)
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
    -- AP: bool(random_soul_gate_value). Not setting_random_soul_gates, which
    -- also turns on for include_nine_soul_gates (it only shows gate markers).
    if name == "Random Soul Gates" then
        return RANDOM_SOUL_GATE_VALUE == true
    end
    local m = {
        ["AutoScan"]="setting_autoscan",
        --["Random Gates"]="setting_random_gates",
        --["Random Soul Gates"]="setting_random_soul_gates",
        ["CostumeClip"]="setting_costume_clip",
        ["Remove IT Statue"]="setting_remove_it_statue",
        --["Non Random Ladders"]="setting_non_random_ladders",
        -- No "Non Random Ladders" here: this variant knows the actual pairings,
        -- so the ladder rules ask ERVanilla(<code>) instead of the seed option.
    }
    if m[name] then return has(m[name]) end

    -- Gate randomization is a genuine seed-wide question, not a per-entrance
    -- one. Five gates are ONE-WAY until opened from the far side, and
    -- World.json gives the closed side "False or Setting(Random Gates)": it
    -- opens only because randomization moved the gate. ERVanilla() cannot
    -- answer this -- a shuffled gate can still land on its vanilla partner,
    -- and it would then still be open. Defaults to closed (vanilla) when
    -- there is no slot_data, which is the stricter reading for a manual run.
    if name == "Random Gates" then
        return has("setting_gate_entrances")
    end
    if name == "Non Random Gates" then
        return not has("setting_gate_entrances")
    end

    -- Ladders / unique / soul gates stay per-entrance: those rules ask
    -- ERVanilla(<code>) or SoulGateCost(<code>) instead.
    -- Unknown name: warn rather than return false silently -- that is how the
    -- Valhalla -> SotFGBlood corridor escape went missing in the base variant.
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
--                 of tricky. In-logic at Minimal (level >= 2). NOTE: no location
--                 strings gate on MinimalLogic yet (the AP HardLogic overrides
--                 still need porting), so Minimal currently behaves like Tricky.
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
-- ERVanilla(code): is that entrance currently mapped to its vanilla partner?
-- Resolved through the global so it picks up ERIsVanillaPair from
-- entrance_mapping.lua, which init.lua loads after this file.
function ERVanilla(code)
    if ERIsVanillaPair then return ERIsVanillaPair(code) end
    return false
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

-- Advance past a primary without evaluating it.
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

-- NPC door pockets: events moved into a pocket (NPC_POCKET_EVENTS, generated;
-- e.g. Garm Statue Puzzle and Ratatoskr 4 in EPGLeft) use the pocket's reach
-- and replacement rule while npc_entrances is on. Tiers are already folded in.
local NPC_EVENT_LOGIC, NPC_EVENT_REQS = {}, {}
for _k, _e in pairs(NPC_POCKET_EVENTS or {}) do
    NPC_EVENT_REQS[_k] = _e.logic
    NPC_EVENT_LOGIC[_k] = "CanReach(" .. _e.pocket .. ") and (" .. _e.logic .. ")"
end
local function _event_logic(key)
    if NPC_EVENT_LOGIC[key] and NpcDoorsOn() then return NPC_EVENT_LOGIC[key] end
    return EVENT_LOGIC[key]
end
local function _event_reqs(key)
    if NPC_EVENT_REQS[key] and NpcDoorsOn() then return NPC_EVENT_REQS[key] end
    return EVENT_REQS[key]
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
        return eval_logic_bool(_event_logic(boss_key))
    end

    -- 3. Fallback (warn about missing entries, default to true)
    print("LM2 Logic WARNING: no EVENT_LOGIC for boss '" .. boss_key .. "' - defaulting to true")
    return true
end

function PuzzleFinished(p)
    local puzzle_key = string.lower(p):gsub("%s+","_"):gsub("'","")
    
    if EVENT_LOGIC[puzzle_key] then
        -- NpcRewrite: Sakit Puzzle needs Hades talked to under NPC door shuffle.
        return eval_logic_bool(NpcRewrite(_event_logic(puzzle_key)))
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
        return eval_logic_bool(_event_reqs(boss_key))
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
        return eval_logic_bool(_event_reqs(boss_key))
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
-- RequireFDC / RequireTotem gates (AP parity: Randomiser.fix_fdc_logic_post_er)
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

-- Areas flagged IsBackside in World.json. Used for ER-shuffled edges, whose
-- live destination is not in FDC_BACKSIDE_ENTRIES' vanilla pair table.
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
-- is); it is listed only so this table stays byte-identical to the one in
-- scripts/logic.lua, whose graph merges the two regions. Inert here.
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
-- entrance edges, which are exactly the non-internal exits.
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
    ["ACBlood"] = {{"ACMain", "Glitch(Costume Clip) and CanWarp"}, {"DSLMTop", "CanSpinCorridor"}, {"HoMRight", "CanWarp or CanSpinCorridor"}, {"EPDEntrance", "CanSpinCorridor and CanChant(Sun) and CanChant(Moon) and CanChant(Sea) and CanWarp"}},
    ["ACBottom"] = {{"ACTablet", "IsDead(Ki sikil lil la ke)"}, {"ACWind", "Has(Grapple Claw)"}},
    ["ACMain"] = {{"ACTablet", "True"}, {"ACWind", "True"}, {"ACBlood", "(CanUse(Bomb) or (OutOfLogic and Has(Bomb)))"}},
    ["ACTablet"] = {{"ACMain", "True"}},
    ["ACWind"] = {{"ACMain", "Has(Feather)"}, {"ACBottom", "True"}},
    ["AltarLeft"] = {{"AltarRight", "CanWarp"}},
    ["AnnwfnMain"] = {{"AnnwfnSG", "Has(Glove) or Has(Feather)"}, {"AnnwfnRight", "Has(Annwfn Right Shortcut)"},{"AnnwfnOneWay", "HorizontalAttack"}},
    ["AnnwfnOneWay"] = {{"AnnwfnMain", "HorizontalAttack and (CanWarp or (ERVanilla(er_immortal_battlefield_cetus_up_ladder__f_1) and ERVanilla(er_annwfn_bifrost)))"}},
    ["AnnwfnPoison"] = {{"AnnwfnRight", "(CanUse(Rolling Shuriken) or (OutOfLogic and Has(Rolling Shuriken))) or Has(Claydoll Suit) or CanStopTime or (OrbCount(3) and Has(Gale Fibula))"}},
    ["AnnwfnRight"] = {{"AnnwfnMain", "IsDead(Ixtab)"}, {"AnnwfnPoison", "True"}, {"Eden", "IsDead(Heimdall) and CanReach(DFTop) and Has(Vessel) and CanChant(Earth) and CanChant(Sun) and CanChant(Wind) and CanChant(Mother) and CanChant(Child) and CanChant(Night)"}},
    ["AnnwfnSG"] = {{"AnnwfnMain", "Has(Glove) or Has(Feather) or CanWarp"}},
    ["DFEntrance"] = {{"DFRight", "(CanUse(Shuriken) or (OutOfLogic and Has(Shuriken))) or (CanUse(Chakram) or (OutOfLogic and Has(Chakram))) or Has(Claydoll Suit) or (CanUse(Pistol) or (OutOfLogic and Has(Pistol))) or Glitch(Costume Clip)"}},
    ["DFMain"] = {{"DFTop", "Has(Feather) or Has(Grapple Claw)"}, {"DFRight", "(HorizontalAttack and CanWarp) or (Has(Leather Whip) or Has(Rapier) or Has(Katana) or (CanUse(Shuriken) or (OutOfLogic and Has(Shuriken))) or (CanUse(Rolling Shuriken) or (OutOfLogic and Has(Rolling Shuriken))) or (CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (CanUse(Chakram) or (OutOfLogic and Has(Chakram))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb))) or (CanUse(Caltrops) or (OutOfLogic and Has(Caltrops))) or (CanUse(Pistol) or (OutOfLogic and Has(Pistol))) or Has(Claydoll Suit))"}},
    ["DFRight"] = {{"DFMain", "(CanUse(Shuriken) or (OutOfLogic and Has(Shuriken))) or (CanUse(Chakram) or (OutOfLogic and Has(Chakram))) or Has(Claydoll Suit) or (CanUse(Pistol) or (OutOfLogic and Has(Pistol))) or ((CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) and Has(Ring))"}, {"DFEntrance", "True"}},
    ["DFTop"] = {{"DFMain", "True"}, {"DFRight", "True"}},
    ["DSLMMain"] = {{"DSLMTop", "Has(Feather)"}, {"DSLMPyramid", "Has(Grapple Claw) and Has(Mjolnir)"}},
    ["DSLMTop"] = {{"DSLMMain", "Has(Feather) or CanWarp"}, {"ValhallaMain", "CanWarp or CanSpinCorridor"}, {"SotFGBlood", "CanSpinCorridor"}, {"ACBlood", "CanSpinCorridor"}, {"HoMRight", "CanSpinCorridor"}, {"EPDEntrance", "CanSpinCorridor and CanChant(Sun) and CanChant(Moon) and CanChant(Sea) and CanWarp"}},
    ["EPDEntrance"] = {{"EPDMain", "True"}, {"ACBlood", "CanSpinCorridor"}, {"HoMRight", "CanSpinCorridor"}},
    ["EPDMain"] = {{"EPDEntrance", "IsDead(Hraesvelgr) and Has(Feather)"}, {"EPDTop", "Has(Feather) and Has(Grapple Claw) and Has(Glove)"}, {"EPG", "Has(Grapple Claw) and (Has(Gale Fibula) or CanStopTime or TrickyLogic) and (Has(Claydoll Suit) or (Has(Ice Cloak) and OrbCount(1) and Has(Anchor)))"},{"DFTop", "True"}, {"VoD", "True"}, {"ITRight", "True"}, {"TSBottom", "True"}},
    ["EPDTop"] = {{"EPDHel", "(IsDead(Vidofnir) and SoulGateCost(er_icefire_treetop_vidofnir_soul_gate__d_6)) and IsDead(Hraesvelgr) and PuzzleFinished(Garm Statue Puzzle) and (CanUse(Bomb) or (OutOfLogic and Has(Bomb))) and Has(Holy Grail) and Has(Grapple Claw) and Has(Gale Fibula) and Has(Claydoll Suit) and Has(Glove) and Has(Anchor) and Has(Feather) and (Has(Hand Scanner) or Setting(AutoScan))"}, {"DFTop", "(OrbCount(3) or Has(Ice Cloak) or Has(Claydoll Suit)) or (Start(EPDHel) and HorizontalAttack)"}, {"VoD", "(OrbCount(3) or Has(Ice Cloak) or Has(Claydoll Suit)) or (Start(EPDHel) and HorizontalAttack)"}, {"ITRight", "(OrbCount(3) or Has(Ice Cloak) or Has(Claydoll Suit)) or (Start(EPDHel) and HorizontalAttack)"}, {"TSBottom", "(OrbCount(3) or Has(Ice Cloak) or Has(Claydoll Suit)) or (Start(EPDHel) and HorizontalAttack)"}},
    ["EPDHel"] = {{"EPDTop", "True"}, {"VoD", "True"}},
    ["EPG"] = {{"EPDMain", "(Has(Claydoll Suit) or (Has(Ice Cloak) and OrbCount(1)) or Has(Grapple Claw)) and Has(Feather)"}, {"EPDTop", "Has(Death Sigil) and (Has(Feather) or ((Has(Hand Scanner) or Setting(AutoScan)) and Has(Future Development Company) and CanWarp))"}, {"DFTop", "True"}, {"VoD", "True"}, {"ITRight", "True"}, {"TSBottom", "True"}},
    ["GateofGuidance"] = {{"GateofGuidanceRightLadder", "IsDead(Heimdall)"}},
    ["GateofGuidanceLeft"] = {{"GateofGuidance", "CanReach(Mausoleum of Giants)"}},
    ["GotD"] = {{"GotDWedjet", "True"}},
    ["GotDWedjet"] = {{"GotD", "CanWarp or (Has(Pepper) and Has(Birth Sigil) and CanChant(Sun) and CanKillHere(Unicorn))"}},
    ["HL"] = {{"HLSpun", "CanChant(Heaven)"}, {"HLGate", "Start(HL)"}, {"HLStatue", "CanWarp"}, {"HLSG", "HorizontalAttack"}},
    ["HLCog"] = {{"HLStatue", "CanWarp"}},
    ["HLGate"] = {{"HL", "CanWarp"}},
    ["HLSG"] = {{"HL", "True"}},
    ["HLSpun"] = {{"HLGate", "(Has(Feather) or Has(Grapple Claw)) and IsDead(Glasya Labolas)"}, {"HLStatue", "IsDead(Scylla)"}, {"HLSG", "HorizontalAttack"}},
    ["HoMLeft"] = {{"HoMTop", "Has(HoM Ladder)"}, {"HoMRight", "CanWarp or HorizontalAttack"}},
    ["HoMRight"] = {{"HoMLeft", "HorizontalAttack"}, {"ACBlood", "CanSpinCorridor"}, {"SotFGBlood", "CanSpinCorridor"}, {"EPDEntrance", "CanSpinCorridor and CanChant(Sun) and CanChant(Moon) and CanChant(Sea) and CanWarp"}},
    ["HoMTop"] = {{"HoMAwoken", "Has(Cog of Antiquity) and (Has(Life Sigil) or Setting(Not Life for HoM))"}, {"HoMLeft", "True"}},
    ["IBBattery"] = {{"IBDinosaur", "Has(Grapple Claw)"}},
    ["IBBifrost"] = {{"IBTop", "CanWarp or (CanKillHere(Cetus) and HorizontalAttack and ERVanilla(er_immortal_battlefield_cetus_up_ladder__f_1) and ERVanilla(er_annwfn_bifrost))"}},
    ["IBBoat"] = {{"SpiralHell", "CanSealCorridor and Has(Secret Treasure of Life) and CanChant(Mother) and CanChant(Child)"}, {"IBMain", "CanSealCorridor"}},
    ["IBBottom"] = {{"IBMain", "MeleeAttack or Has(Claydoll Suit) or (TrickyLogic and HorizontalAttack)"}, {"IBLadder", "IsDead(Cetus)"}, {"IBLeft", "Has(IB Left Shortcut)"}},
    ["IBCetusLadder"] = {{"IBTop", "CanWarp or CanKillHere(Cetus) or CanReach(IBMain)"}},
    ["IBDinosaur"] = {{"IBBattery", "Has(Grapple Claw) or (Glitch(Costume Clip) and (CanWarp or ERVanilla(er_immortal_battlefield_alviss_down_ladder__g_7)))"}, {"IBMoon", "Glitch(Costume Clip) and Has(Feather) and (Has(Life Sigil) or CanWarp)"}},
    ["IBLeft"] = {{"IBBottom", "CanWarp or Has(Birth Sigil)"}, {"IBLeftSG", "CanWarp or Has(Birth Sigil)"}},
    ["IBLeftSG"] = {{"IBBottom", "True"}},
    ["IBMain"] = {{"IBTopLeft", "True"}, {"IBRight", "True"}, {"IBDinosaur", "(Has(Anchor) or Has(Fish Suit) or Has(Claydoll Suit)) and (IsDead(Cetus) or Has(Feather) or CanWarp)"}, {"IBBottom", "True"}},
    ["IBMoon"] = {{"IBDinosaur", "Has(Life Sigil) and (CanWarp or (CanReach(IBMain) and (Has(Anchor) or Has(Fish Suit) or Has(Claydoll Suit)) and (IsDead(Cetus) or Has(Feather) or CanWarp)) or ((Has(Grapple Claw) or Glitch(Costume Clip)) and ERVanilla(er_immortal_battlefield_alviss_down_ladder__g_7)))"}},
    ["IBRight"] = {{"IBMain", "(HorizontalAttack and (Has(Feather) or Has(Grapple Claw))) or (TrickyLogic and HorizontalAttack)"}},
    ["IBTop"] = {{"IBTopLeft", "CanWarp or (Has(Feather) and ((CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (CanUse(Chakram) or (OutOfLogic and Has(Chakram))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb))) or (CanUse(Rolling Shuriken) or (OutOfLogic and Has(Rolling Shuriken))) or (CanUse(Caltrops) or (OutOfLogic and Has(Caltrops))) or (CanUse(Flare Gun) or (OutOfLogic and Has(Flare Gun))))) or (Has(Glove) and ((CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (CanUse(Chakram) or (OutOfLogic and Has(Chakram))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb))) or (CanUse(Rolling Shuriken) or (OutOfLogic and Has(Rolling Shuriken))) or (CanUse(Caltrops) or (OutOfLogic and Has(Caltrops)))))"}, {"IBMain", "IsDead(Cetus)"}, {"IBCetusLadder", "IsDead(Cetus)"}},
    ["IBTopLeft"] = {{"IBTop", "(Has(Feather) and ((CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (CanUse(Chakram) or (OutOfLogic and Has(Chakram))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb))) or (CanUse(Rolling Shuriken) or (OutOfLogic and Has(Rolling Shuriken))) or (CanUse(Caltrops) or (OutOfLogic and Has(Caltrops))) or (CanUse(Flare Gun) or (OutOfLogic and Has(Flare Gun))))) or (Has(Glove) and ((CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (CanUse(Chakram) or (OutOfLogic and Has(Chakram))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb))) or (CanUse(Rolling Shuriken) or (OutOfLogic and Has(Rolling Shuriken))) or (CanUse(Caltrops) or (OutOfLogic and Has(Caltrops)))))"}, {"IBMain", "Glitch(Costume Clip)"}},
    ["ITBottom"] = {{"ITSinmara", "True"}, {"ITRight", "Has(Feather) or (Has(Gale Fibula) and (Has(Leather Whip) or Has(Axe) or (CanUse(Shuriken) or (OutOfLogic and Has(Shuriken))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb))) or (CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (CanUse(Flare Gun) or (OutOfLogic and Has(Flare Gun))) or ((CanUse(Chakram) or (OutOfLogic and Has(Chakram))) and Has(Ring))))"}, {"ITVidofnir", "CanChant(Moon) and CanChant(Sun) and CanWarp"}},
    ["ITEntrance"] = {{"ITBottom", "CanWarp or Has(Claydoll Suit) or Has(Ice Cloak) or OrbCount(2) or (Has(Feather) and Has(Grapple Claw))"}, {"ITSinmara", "Has(Claydoll Suit) or Has(Ice Cloak) or OrbCount(2)"}, {"ITRight", "Has(Grapple Claw) and (CanWarp or Has(Feather) or CanReach(ITSinmara))"}},
    ["ITLeft"] = {{"ITSinmara", "HorizontalAttack or IsDead(Vedfolnir)"}, {"ITEntrance", "Glitch(Costume Clip) and (Has(Claydoll Suit) or Has(Ice Cloak) or OrbCount(2) or CanWarp)"}},
    ["ITRight"] = {{"ITBottom", "CanWarp or Has(Feather) or (Has(Gale Fibula) and (Has(Leather Whip) or Has(Axe) or (CanUse(Shuriken) or (OutOfLogic and Has(Shuriken))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb))) or (CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (CanUse(Flare Gun) or (OutOfLogic and Has(Flare Gun))) or ((CanUse(Chakram) or (OutOfLogic and Has(Chakram))) and Has(Ring))))"}, {"ITEntrance", "Has(Feather) and Has(Grapple Claw)"}, {"ITRightLeftLadder", "Has(Life Sigil)"}},
    ["ITSinmara"] = {{"ITEntrance", "Setting(Remove IT Statue) and (Has(Claydoll Suit) or Has(Ice Cloak) or OrbCount(2))"}, {"ITBottom", "HorizontalAttack"}, {"ITLeft", "True"}},
    ["MausoleumofGiants"] = {{"GateofGuidance", "True"}, {"GateofGuidanceLeft", "True"}, {"MausoleumofGiantsRubble", "True"}},
    ["MausoleumofGiantsRubble"] = {{"MausoleumofGiants", "CanWarp or CanReach(AnnwfnMain)"}},
    ["RoY"] = {{"RoYTopLeft", "IsDead(Ratatoskr 1)"}, {"RoYTopMiddle", "IsDead(Nidhogg)"}, {"RoYTopRight", "Has(Feather) or Has(Grapple Claw)"}, {"RoYMiddle", "True"}, {"RoYBottom", "True"}},
    ["RoYBottom"] = {{"RoYMiddle", "True"}, {"RoYBottomLeft", "Has(Origin Sigil)"}},
    ["RoYMiddle"] = {{"RoY", "HorizontalAttack"}},
    ["RoYTopMiddle"] = {{"RoY", "CanWarp or CanKillHere(Nidhogg)"}},
    ["RoYTopRight"] = {{"RoY", "CanWarp or Has(Birth Sigil)"}},
    ["SotFGBlood"] = {{"SotFGBloodTez", "True"}, {"ACBlood", "CanWarp or CanSpinCorridor"}, {"HoMRight", "CanSpinCorridor"}, {"DSLMTop", "CanSpinCorridor"}, {"ValhallaMain", "CanSpinCorridor"}, {"EPDEntrance", "CanSpinCorridor and CanChant(Sun) and CanChant(Moon) and CanChant(Sea) and CanWarp"}},
    ["SotFGBloodTez"] = {{"SotFGBlood", "CanKill(Tezcatlipoca) and (CanWarp or Has(Grapple Claw))"}},
    ["SotFGGrail"] = {{"SotFGMain", "True"}},
    ["SotFGLeft"] = {{"SotFGMain", "CanWarp or HorizontalAttack"}, {"SotFGGrail", "CanWarp"}},
    ["SotFGMain"] = {{"SotFGGrail", "True"}, {"SotFGTop", "IsDead(Badhbh Cath) and Has(Grapple Claw) and HorizontalAttack"}, {"SotFGLeft", "Start(SotFGGrail)"}},
    ["SotFGTop"] = {{"SotFGBalor", "Has(Feather) and PuzzleFinished(Bergelmir)"}},
    ["TSBottom"] = {{"TSCorridor", "Start(TSLeft) or CanWarp or Glitch(Costume Clip) or (CanUse(Shuriken) or (OutOfLogic and Has(Shuriken))) or (CanUse(Rolling Shuriken) or (OutOfLogic and Has(Rolling Shuriken))) or (CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (CanUse(Caltrops) or (OutOfLogic and Has(Caltrops))) or (CanUse(Chakram) or (OutOfLogic and Has(Chakram))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb))) or MeleeAttack"}},
    ["TSCorridor"] = {{"TSMain", "True"}, {"TSBottom", "Start(TSLeft) or Glitch(Costume Clip) or (CanUse(Shuriken) or (OutOfLogic and Has(Shuriken))) or (CanUse(Rolling Shuriken) or (OutOfLogic and Has(Rolling Shuriken))) or (CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (CanUse(Caltrops) or (OutOfLogic and Has(Caltrops))) or (CanUse(Chakram) or (OutOfLogic and Has(Chakram))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb))) or MeleeAttack"}},
    ["TSEntrance"] = {{"TSLeft", "Has(Katana) or (CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb)))"}, {"TSMain", "Has(Knife) or Has(Katana) or Has(Rapier) or Has(Axe) or (CanUse(Rolling Shuriken) or (OutOfLogic and Has(Rolling Shuriken))) or (CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (CanUse(Caltrops) or (OutOfLogic and Has(Caltrops))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb))) or (Has(Leather Whip) and (Has(Spaulder) or Has(Vajra)))"}},
    ["TSLeft"] = {{"TSMain", "True"}},
    ["TSMain"] = {{"TSCorridor", "Has(Katana) or (CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb))) or Start(TSLeft)"}, {"TSNeck", "IsDead(Raijin and Fujin)"}, {"TSEntrance", "Has(Leather Whip) or (Has(Knife) and Has(Gauntlet) and Has(Vajra) and Has(Spaulder)) or Has(Axe) or Has(Katana) or (CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (CanUse(Caltrops) or (OutOfLogic and Has(Caltrops))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb))) or ((CanUse(Flare Gun) or (OutOfLogic and Has(Flare Gun))) and HorizontalAttack)"}, {"TSRaijinFujin", "True"}},

    ["TSNeck"] = {{"TSMain", "CanKillHere(Raijin and Fujin) or (CanStopTime and CanWarp)"}, {"TSNeckEntrance", "True"}, {"TSRaijinFujin", "True"}},

    ["TSNeckEntrance"] = {{"TSNeck", "CanWarp or (CanChant(Heaven) and CanChant(Earth) and CanChant(Sea) and CanChant(Fire) and CanChant(Wind))"}},
    ["ValhallaMain"] = {{"ValhallaTop", "Has(Feather) or CanChant(Heaven)"}, {"SotFGBlood", "CanWarp or CanSpinCorridor or (CanReach(SotFGMain) and CanKill(Tezcatlipoca) and Has(Grapple Claw) and ERVanilla(er_shrine_of_the_frost_giants_backside_gate__b_2))"}, {"ACBlood", "CanSpinCorridor"}, {"HoMRight", "CanSpinCorridor"}, {"DSLMTop", "CanSpinCorridor"}, {"EPDEntrance", "CanSpinCorridor and CanChant(Sun) and CanChant(Moon) and CanChant(Sea) and CanWarp"}},
    ["ValhallaTop"] = {{"ValhallaMain", "True"}},
    ["ValhallaTopRight"] = {{"ValhallaTop", "Has(Feather)"}, {"ValhallaMain", "CanWarp or Has(Feather) or (Has(Claydoll Suit) and CanChant(Heaven))"}},
    ["VoD"] = {{"VoDLadder", "Has(Feather)"}},
    -- =================================================================
    -- DLC regions: Spring in the Sky / Tower of Oannes / Bailey / Eden.
    -- =================================================================
    ["GateofGuidanceRightLadder"] = {{"GateofGuidance", "IsDead(Heimdall)"}},
    ["SpringintheSky"] = {{"SpringintheSkyTop", "Has(Feather)"}},
    ["SpringintheSkyTop"] = {{"SpringintheSky", "CanWarp or Has(Feather)"}},
    ["TowerOfOannesLeftA"] = {{"TowerOfOannesLeftATopGate", "Has(Feather)"}},
    ["TowerOfOannesLeftATopGate"] = {{"TowerOfOannesLeftA", "CanWarp or Has(Feather)"}},
    ["TowerOfOannesLeftB"] = {{"TowerOfOannesLeftBTopGate", "Has(Feather)"}},
    ["TowerOfOannesLeftBTopGate"] = {{"TowerOfOannesLeftB", "CanWarp or IsDead(Fish-Valusa Re-gyo-ded)"}},
    ["TowerOfOannesLeftC"] = {{"TowerOfOannesLeftCTop", "HorizontalAttack"}},
    ["TowerOfOannesLeftCTop"] = {{"TowerOfOannesLeftC", "Has(Feather)"}},
    ["TowerOfOannesRightA"] = {{"TowerOfOannesRightASlide", "Has(Feather) and CanWarp"}, {"TowerOfOannesRightB", "Has(Feather) and CanWarp"}},
    ["TowerOfOannesRightASlide"] = {{"TowerOfOannesRightA", "Has(Feather) and CanWarp"}},
    ["TowerOfOannesRightB"] = {{"TowerOfOannesRightA", "False"}, {"TowerOfOannesRightBCrystal", "Has(Feather)"}},
    ["TowerOfOannesRightBCrystal"] = {{"TowerOfOannesRightB", "CanWarp or Has(Feather)"}},
    ["BaileyLevel1"] = {{"BaileyBottom", "CanWarp"}},
    ["BaileyLevel2"] = {{"BaileyLevel1", "CanWarp"}},
    ["BaileyLevel3"] = {{"BaileyLevel2", "CanWarp"}, {"BaileyRight", "Has(Gale Fibula) and CanWarp"}},
    ["BaileyRight"] = {{"BaileyBottom", "CanWarp"}},
    ["Eden"] = {{"VoD", "True"}}
}

--FORWARD_EXITS = {
--    ["ACBlood"] = {{"TSBlood", "Has(Feather) and (GuardianKills(5) or Setting(Random Soul Gates))"}, {"ACMain", "Glitch(Costume Clip) and CanWarp"}, {"DSLMTop", "CanSpinCorridor"}, {"HoM", "CanWarp or CanSpinCorridor"}, {"EPDEntrance", "CanSpinCorridor and CanChant(Sun) and CanChant(Moon) and CanChant(Sea) and CanWarp"}},
--    ["ACBottom"] = {{"ACTablet", "IsDead(Ki sikil lil la ke)"}, {"ACWind", "Has(Grapple Claw)"}, {"TSBottom", "True"}},
--    ["ACMain"] = {{"ACTablet", "True"}, {"ACWind", "True"}, {"ACBlood", "CanUse(Bomb)"}},
--    ["ACTablet"] = {{"ACMain", "True"}},
--    ["ACWind"] = {{"ACMain", "Has(Feather)"}, {"ACBottom", "True"}},
--    ["AltarLeft"] = {{"IBMain", "False"}, {"AltarRight", "CanWarp"}},
--    ["AltarRight"] = {{"IBMain", "True"}},
--    ["AnnwfnMain"] = {{"RoYBottomLeft", "True"}, {"AnnwfnSG", "Has(Glove) or Has(Feather)"}, {"AnnwfnRight", "Has(Annwfn Right Shortcut)"}, {"IBBifrost", "True"}},
--    ["AnnwfnOneWay"] = {{"AnnwfnMain", "CanWarp and HorizontalAttack"}, {"IBCetusLadder", "False"}},
--    ["AnnwfnPoison"] = {{"RoYTopLeft", "False"}, {"AnnwfnRight", "CanUse(Rolling Shuriken) or Has(Claydoll Suit) or CanStopTime"}},
--    ["AnnwfnRight"] = {{"AnnwfnMain", "IsDead(Ixtab)"}, {"AnnwfnPoison", "True"}},
--    ["AnnwfnSG"] = {{"AnnwfnMain", "Has(Glove) or Has(Feather) or CanWarp"}, {"SotFGMain", "(GuardianKills(2) or Setting(Random Soul Gates)) and Has(Origin Sigil)"}},
--    ["Cavern"] = {{"IBRight", "True"}, {"Cliff", "True"}},
--    ["Cliff"] = {{"Cavern", "False"}},
--    ["DFEntrance"] = {{"DFRight", "CanUse(Shuriken) or CanUse(Chakram) or Has(Claydoll Suit) or CanUse(Pistol)"}, {"RoYMiddle", "GuardianKills(1) or Setting(Random Soul Gates)"}},
--    ["DFMain"] = {{"DFTop", "Has(Feather) or Has(Grapple Claw)"}, {"DFRight", "Has(Leather Whip) or Has(Rapier) or Has(Katana) or CanUse(Shuriken) or CanUse(Rolling Shuriken) or CanUse(Earth Spear) or CanUse(Chakram) or CanUse(Bomb) or CanUse(Caltrops) or CanUse(Pistol) or Has(Claydoll Suit)"}, {"ValhallaMain", "True"}},
--    ["DFRight"] = {{"DFMain", "CanUse(Shuriken) or CanUse(Chakram) or Has(Claydoll Suit) or CanUse(Pistol) or (CanUse(Earth Spear) and Has(Ring))"}, {"DFEntrance", "True"}},
--    ["DFTop"] = {{"DFMain", "True"}, {"DFRight", "True"}},
--    ["DSLMMain"] = {{"DSLMTop", "Has(Feather)"}, {"DSLMPyramid", "Has(Grapple Claw) and Has(Mjolnir)"}, {"GotDWedjet", "False or Setting(Random Gates)"}},
--    ["DSLMPyramid"] = {{"Nibiru", "Has(Pyramid Crystal) and Has(Destiny Tablet) and CanChant(Heaven) and CanChant(Moon) and CanChant(Fire) and CanChant(Sea) and CanChant(Sun)"}},
--    ["DSLMTop"] = {{"DSLMMain", "Has(Feather) or CanWarp"}, {"ValhallaMain", "CanWarp or CanSpinCorridor"}, {"SotFGBlood", "CanSpinCorridor"}, {"ACBlood", "CanSpinCorridor"}, {"HoM", "CanSpinCorridor"}, {"EPDEntrance", "CanSpinCorridor and CanChant(Sun) and CanChant(Moon) and CanChant(Sea) and CanWarp"}},
--    ["EPDEntrance"] = {{"EPDMain", "True"}, {"ACBlood", "CanSpinCorridor"}, {"HoM", "CanSpinCorridor"}},
--    ["EPDMain"] = {{"EPDEntrance", "IsDead(Hraesvelgr) and Has(Feather)"}, {"EPDTop", "Has(Feather) and Has(Grapple Claw)"}, {"EPG", "Has(Grapple Claw) and (Has(Gale Fibula) or CanStopTime) and (Has(Claydoll Suit) or (Has(Ice Cloak) and OrbCount(1) and Has(Anchor)))"}, {"DFTop", "True"}, {"VoD", "True"}, {"ITRight", "True"}, {"TSBottom", "True"}},
--    ["EPDTop"] = {{"EPDHel", "((IsDead(Vidofnir) and GuardianKills(5)) or Setting(Random Soul Gates)) and IsDead(Hraesvelgr) and PuzzleFinished(Garm Statue Puzzle) and CanUse(Bomb) and Has(Holy Grail) and Has(Grapple Claw) and Has(Gale Fibula) and Has(Claydoll Suit) and Has(Glove) and Has(Anchor) and Has(Feather) and (Has(Hand Scanner) or Setting(AutoScan))"}},
--    ["EPG"] = {{"EPDMain", "(Has(Claydoll Suit) or (Has(Ice Cloak) and OrbCount(1)) or Has(Grapple Claw)) and Has(Feather)"}, {"EPDTop", "Has(Death Sigil) and (Has(Feather) or ((Has(Hand Scanner) or Setting(AutoScan)) and Has(Future Development Company) and CanWarp))"}, {"ITVidofnir", "GuardianKills(5) or Setting(Random Soul Gates)"}, {"DFTop", "True"}, {"VoD", "True"}, {"ITRight", "True"}, {"TSBottom", "True"}},
--    ["EndlessCorridor"] = {{"MausoleumofGiantsRubble", "True"}},
--    ["GateofGuidance"] = {{"VoD", "True"}, {"MausoleumofGiants", "True"}},
--    ["GateofGuidanceLeft"] = {{"GateofIllusion", "True"}, {"GateofGuidance", "CanReach(Mausoleum of Giants)"}},
--    ["GateofIllusion"] = {{"RoYMiddle", "HorizontalAttack"}, {"GateofGuidanceLeft", "True"}},
--    ["GotD"] = {{"IBMain", "GuardianKills(2) or Setting(Random Soul Gates)"}, {"GotDWedjet", "True"}},
--    ["GotDWedjet"] = {{"DSLMMain", "PuzzleFinished(White Pedestals)"}, {"GotD", "CanWarp or (Has(Pepper) and Has(Birth Sigil) and CanChant(Sun) and CanKill(Unicorn))"}},
--    ["HL"] = {{"HLSpun", "CanChant(Heaven)"}, {"ITRight", "GuardianKills(3) or Setting(Random Soul Gates)"}},
--    ["HLCog"] = {{"TSNeckEntrance", "False"}},
--    ["HLGate"] = {{"HL", "CanWarp"}, {"HoMTop", "(Has(Feather) or Has(Grapple Claw)) and IsDead(Griffin) and IsDead(Arachne) and IsDead(Scylla)"}},
--    ["HLSpun"] = {{"HLGate", "(Has(Feather) or Has(Grapple Claw)) and IsDead(Glasya Labolas)"}},
--    ["HoM"] = {{"HoMTop", "Has(HoM Ladder)"}, {"ACBlood", "CanSpinCorridor"}, {"SotFGBlood", "CanSpinCorridor"}, {"EPDEntrance", "CanSpinCorridor and CanChant(Sun) and CanChant(Moon) and CanChant(Sea) and CanWarp"}, {"IBBoat", "Has(Death Sigil) and CanUse(Earth Spear) and (CanWarp or IsDead(HoM Middle Path)) and (GuardianKills(9) or Setting(Random Soul Gates))"}},
--    ["HoMTop"] = {{"HoMAwoken", "Has(Cog of Antiquity) and (Has(Life Sigil) or Setting(Not Life for HoM))"}, {"HoM", "True"}, {"HL", "False or Setting(Random Gates)"}},
--    ["IBBattery"] = {{"IBDinosaur", "Has(Grapple Claw)"}, {"ITRight", "True"}},
--    ["IBBifrost"] = {{"IBTop", "CanWarp or (CanKill(Cetus) and Setting(Non Random Ladders))"}, {"AnnwfnMain", "False"}},
--    ["IBBoat"] = {{"HoM", "False"}, {"SpiralHell", "CanSealCorridor and Has(Secret Treasure of Life) and CanChant(Mother) and CanChant(Child)"}, {"IBMain", "CanSealCorridor"}},
--    ["IBBottom"] = {{"IBMain", "HorizontalAttack"}, {"IBLadder", "IsDead(Cetus)"}, {"IBLeft", "Has(IB Left Shortcut)"}},
--    ["IBCetusLadder"] = {{"AnnwfnOneWay", "True"}, {"IBTop", "CanWarp or CanKill(Cetus) or CanReach(IBMain)"}},
--    ["IBDinosaur"] = {{"IBBattery", "Has(Grapple Claw) or (Glitch(Costume Clip) and CanWarp)"}, {"IBMoon", "Glitch(Costume Clip) and Has(Feather) and CanWarp"}},
--    ["IBLadder"] = {{"ITLeft", "True"}},
--    ["IBLeft"] = {{"RoYTopRight", "False"}, {"IBBottom", "CanWarp or Has(Birth Sigil)"}, {"IBLeftSG", "CanWarp or Has(Birth Sigil)"}},
--    ["IBLeftSG"] = {{"TSEntrance", "GuardianKills(3) or Setting(Random Soul Gates)"}, {"IBBottom", "True"}},
--    ["IBMain"] = {{"IBTopLeft", "True"}, {"IBRight", "True"}, {"IBDinosaur", "(Has(Anchor) or Has(Fish Suit) or Has(Claydoll Suit)) and (IsDead(Cetus) or Has(Feather) or CanWarp)"}, {"IBBottom", "True"}, {"GotD", "(GuardianKills(2) or Setting(Random Soul Gates)) and HorizontalAttack"}, {"AltarLeft", "Has(Dinosaur Figure)"}, {"AltarRight", "Has(Dinosaur Figure)"}},
--    ["IBMoon"] = {{"IBDinosaur", "Has(Life Sigil) and (CanWarp or (Has(Grapple Claw) and Setting(Non Random Ladders)))"}, {"ITRightLeftLadder", "False"}},
--    ["IBRight"] = {{"IBMain", "Has(Feather) or Has(Grapple Claw)"}},
--    ["IBTop"] = {{"IBTopLeft", "CanWarp or ((Has(Feather) or Has(Glove)) and (CanUse(Earth Spear) or CanUse(Chakram) or CanUse(Bomb) or CanUse(Rolling Shuriken) or CanUse(Caltrops)))"}, {"IBMain", "IsDead(Cetus)"}, {"IBCetusLadder", "IsDead(Cetus)"}},
--    ["IBTopLeft"] = {{"IBTop", "(Has(Feather) and (CanUse(Earth Spear) or CanUse(Chakram) or CanUse(Bomb) or CanUse(Rolling Shuriken) or CanUse(Caltrops))) or (Has(Glove) and (CanUse(Earth Spear) or CanUse(Chakram) or CanUse(Bomb) or CanUse(Rolling Shuriken) or CanUse(Caltrops)))"}, {"IBMain", "Glitch(Costume Clip)"}},
--    ["ITBottom"] = {{"ITSinmara", "True"}, {"ITRight", "Has(Feather) or (Has(Gale Fibula) and (Has(Leather Whip) or Has(Axe) or CanUse(Shuriken) or CanUse(Bomb) or CanUse(Earth Spear) or CanUse(Flare Gun) or (CanUse(Chakram) and Has(Ring))))"}, {"ITVidofnir", "CanChant(Moon) and CanChant(Sun) and CanWarp"}},
--    ["ITEntrance"] = {{"RoYTopMiddle", "False or Setting(Random Gates)"}, {"ITBottom", "CanWarp or Has(Claydoll Suit) or Has(Ice Cloak) or OrbCount(2) or (Has(Feather) and Has(Grapple Claw))"}, {"ITSinmara", "Has(Claydoll Suit) or Has(Ice Cloak) or OrbCount(2)"}, {"ITRight", "Has(Grapple Claw) and (CanWarp or Has(Feather) or CanReach(ITSinmara))"}},
--    ["ITLeft"] = {{"ITSinmara", "HorizontalAttack"}, {"ITEntrance", "Glitch(Costume Clip) and (Has(Claydoll Suit) or Has(Ice Cloak) or OrbCount(2) or CanWarp)"}, {"IBLadder", "True"}},
--    ["ITRight"] = {{"ITBottom", "CanWarp or Has(Feather) or (Has(Gale Fibula) and (Has(Leather Whip) or Has(Axe) or CanUse(Shuriken) or CanUse(Bomb) or CanUse(Earth Spear) or CanUse(Flare Gun) or (CanUse(Chakram) and Has(Ring))))"}, {"ITEntrance", "Has(Feather) and Has(Grapple Claw)"}, {"ITRightLeftLadder", "Has(Life Sigil)"}, {"IBBattery", "True"}, {"HL", "(Has(Anchor) or Has(Fish Suit) or Has(Claydoll Suit)) and IsDead(Ratatoskr 3) and (GuardianKills(3) or Setting(Random Soul Gates))"}},
--    ["ITRightLeftLadder"] = {{"IBMoon", "True"}},
--    ["ITSinmara"] = {{"ITEntrance", "Setting(Remove IT Statue) and (Has(Claydoll Suit) or Has(Ice Cloak) or OrbCount(2))"}, {"ITBottom", "HorizontalAttack"}, {"ITLeft", "True"}},
--    ["ITVidofnir"] = {{"EPG", "IsDead(Vidofnir) and ((GuardianKills(5) and CanWarp) or Setting(Random Soul Gates))"}},
--    ["InfernoCavern"] = {{"VoD", "False"}},
--    ["MausoleumofGiants"] = {{"GateofGuidance", "True"}, {"GateofGuidanceLeft", "True"}, {"MausoleumofGiantsRubble", "True"}},
--    ["MausoleumofGiantsRubble"] = {{"EndlessCorridor", "CanReach(Annwfn Main)"}, {"MausoleumofGiants", "CanWarp or CanReach(AnnwfnMain)"}},
--    ["Nibiru"] = {{"DSLMPyramid", "False"}},
--    ["RoY"] = {{"RoYTopLeft", "IsDead(Ratatoskr 1)"}, {"RoYTopMiddle", "IsDead(Nidhogg)"}, {"RoYTopRight", "Has(Feather) or Has(Grapple Claw)"}, {"RoYMiddle", "True"}, {"RoYBottom", "True"}},
--    ["RoYBottom"] = {{"DFEntrance", "GuardianKills(1) or Setting(Random Soul Gates)"}, {"RoYMiddle", "True"}, {"RoYBottomLeft", "Has(Origin Sigil)"}},
--    ["RoYBottomLeft"] = {{"AnnwfnMain", "True"}},
--    ["RoYMiddle"] = {{"GateofIllusion", "False or Setting(Random Gates)"}, {"RoY", "HorizontalAttack"}},
--    ["RoYTopLeft"] = {{"AnnwfnPoison", "CanUse(Rolling Shuriken) or CanUse(Earth Spear) or CanUse(Caltrops) or CanUse(Bomb)"}},
--    ["RoYTopMiddle"] = {{"ITEntrance", "True"}, {"RoY", "CanWarp or CanKill(Nidhogg)"}},
--    ["RoYTopRight"] = {{"IBLeft", "Has(Birth Sigil)"}, {"RoY", "CanWarp or Has(Birth Sigil)"}},
--    ["SotFGBalor"] = {{"ValhallaTopRight", "Has(Claydoll Suit) and (GuardianKills(5) or Setting(Random Soul Gates)) and IsDead(Balor)"}},
--    ["SotFGBlood"] = {{"SotFGBloodTez", "True"}, {"ACBlood", "CanWarp or CanSpinCorridor"}, {"HoM", "CanSpinCorridor"}, {"DSLMTop", "CanSpinCorridor"}, {"ValhallaMain", "CanSpinCorridor"}, {"EPDEntrance", "CanSpinCorridor and CanChant(Sun) and CanChant(Moon) and CanChant(Sea) and CanWarp"}},
--    ["SotFGBloodTez"] = {{"SotFGLeft", "Has(Grapple Claw) and IsDead(Tezcatlipoca)"}, {"SotFGBlood", "CanKill(Tezcatlipoca) and (CanWarp or Has(Grapple Claw))"}},
--    ["SotFGGrail"] = {{"SotFGMain", "HorizontalAttack or Start(SotFGGrail)"}},
--    ["SotFGLeft"] = {{"SotFGMain", "True"}, {"SotFGGrail", "CanWarp or HorizontalAttack"}, {"SotFGBloodTez", "False or Setting(Random Gates)"}},
--    ["SotFGMain"] = {{"AnnwfnSG", "GuardianKills(2)  or Setting(Random Soul Gates)"}, {"SotFGGrail", "CanWarp or HorizontalAttack"}, {"SotFGTop", "IsDead(Badhbh Cath) and Has(Grapple Claw) and HorizontalAttack"}, {"SotFGLeft", "Start(SotFGGrail)"}},
--    ["SotFGTop"] = {{"SotFGBalor", "Has(Feather) and PuzzleFinished(Bergelmir)"}},
--    ["Start"] = {{"VoD", "True"}},
--    ["TSBlood"] = {{"ACBlood", "GuardianKills(5) or Setting(Random Soul Gates)"}},
--    ["TSBottom"] = {{"TSMain", "True"}, {"ACBottom", "HorizontalAttack or Start(TSLeft)"}},
--    ["TSEntrance"] = {{"TSLeft", "Has(Katana) or CanUse(Earth Spear) or CanUse(Bomb)"}, {"TSMain", "Has(Knife) or Has(Katana) or Has(Rapier) or Has(Axe) or CanUse(Rolling Shuriken) or CanUse(Earth Spear) or CanUse(Caltrops) or CanUse(Bomb) or (Has(Leather Whip) and (Has(Spaulder) or Has(Vajra)))"}, {"IBLeftSG", "GuardianKills(3) or Setting(Random Soul Gates)"}},
--    ["TSLeft"] = {{"TSMain", "True"}},
--    ["TSMain"] = {{"TSBottom", "Has(Katana) or CanUse(Earth Spear) or CanUse(Bomb) or Start(TSLeft)"}, {"TSNeck", "IsDead(Raijin and Fujin)"}, {"TSEntrance", "Has(Leather Whip) or Has(Axe) or CanUse(Earth Spear) or (Has(Katana) and Has(Vajra)) or (CanUse(Flare Gun) and HorizontalAttack)"}},
--    ["TSNeck"] = {{"TSMain", "CanKill(Raijin and Fujin) or (CanStopTime and CanWarp)"}, {"TSNeckEntrance", "True"}},
--    ["TSNeckEntrance"] = {{"TSNeck", "CanWarp or (CanChant(Heaven) and CanChant(Earth) and CanChant(Sea) and CanChant(Fire) and CanChant(Wind))"}, {"HLCog", "CanChant(Earth) and CanChant(Wind) and CanChant(Fire) and CanChant(Sea) and CanChant(Heaven) and CanWarp"}},
--    ["ValhallaMain"] = {{"ValhallaTop", "Has(Feather) or CanChant(Heaven)"}, {"DFMain", "True"}, {"SotFGBlood", "CanWarp or CanSpinCorridor or (CanReach(SotFG Main) and CanKill(Tezcatlipoca) and Setting(Non Random Gates))"}, {"ACBlood", "CanSpinCorridor"}, {"HoM", "CanSpinCorridor"}, {"DSLMTop", "CanSpinCorridor"}, {"EPDEntrance", "CanSpinCorridor and CanChant(Sun) and CanChant(Moon) and CanChant(Sea) and CanWarp"}},
--    ["ValhallaTop"] = {{"ValhallaMain", "True"}},
--    ["ValhallaTopRight"] = {{"ValhallaTop", "Has(Feather)"}, {"ValhallaMain", "CanWarp or Has(Feather) or (Has(Claydoll Suit) and CanChant(Heaven))"}, {"SotFGBalor", "Has(Claydoll Suit) and (GuardianKills(5) or Setting(Random Soul Gates))"}},
--    ["VoD"] = {{"GateofGuidance", "True"}, {"Start", "True"}, {"VoDLadder", "Has(Feather)"}},
--    ["VoDLadder"] = {{"InfernoCavern", "Has(Feather)"}}
--}

ER_ENTRANCE_DATA = {
    ["er_altar_left_door__a_1"] = { area = "AltarLeft" },
    ["er_immortal_battlefield_left_altar_door__d_3"] = { area = "IBMain" },
    ["er_altar_right_door__c_1"] = { area = "AltarRight" },
    ["er_immortal_battlefield_right_altar_door__f_3"] = { area = "IBMain" },
    ["er_ancient_chaos_gate__d_6"] = { area = "ACBottom" },
    ["er_takamagahara_shrine_bottom_gate__c_7"] = { area = "TSBottom" },
    ["er_annwfn_bifrost"] = { area = "AnnwfnMain" },
    ["er_immortal_battlefield_bifrost_fall"] = { area = "IBBifrost" },
    ["er_annwfn_bottom_one_way_ladder__e_5"] = { area = "AnnwfnOneWay" },
    ["er_immortal_battlefield_cetus_up_ladder__f_1"] = { area = "IBCetusLadder" },
    ["er_annwfn_ladder_up__c_1"] = { area = "AnnwfnMain" },
    ["er_roots_of_yggdrasil_ladder_down__c_5"] = { area = "RoYBottomLeft" },
    ["er_annwfn_right_gate__g_4"] = { area = "AnnwfnPoison" },
    ["er_roots_of_yggdrasil_top_left_switch_gate__a_1"] = { area = "RoYTopLeft" },
    ["er_cavern_left_door__a_1"] = { area = "Cavern" },
    ["er_immortal_battlefield_right_door__h_4"] = { area = "IBRight" },
    ["er_cavern_right_door__d_1"] = { area = "Cavern" },
    ["er_cliff__a_1"] = { area = "Cliff" },
    ["er_dark_star_lord_s_mausoleum_gate__d_7"] = { area = "DSLMMain" },
    ["er_gate_of_the_dead_wedjat_gate__f_5"] = { area = "GotDWedjet" },
    ["er_dark_star_lord_s_mausoleum_pyramid"] = { area = "DSLMPyramid" },
    ["er_nibiru_spaceship"] = { area = "Nibiru" },
    ["er_divine_fortress_left_gate__a_3"] = { area = "DFMain" },
    ["er_valhalla_gate__a_2"] = { area = "ValhallaMain" },
    ["er_endless_corridor__c_1"] = { area = "EndlessCorridor" },
    ["er_mausoleum_of_giants_left_door__a_5"] = { area = "MausoleumofGiantsRubble" },
    ["er_gate_of_guidance_ladder_down__a_6"] = { area = "GateofGuidance" },
    ["er_mausoleum_of_giants_ladder_up__a_1"] = { area = "MausoleumofGiants" },
    ["er_gate_of_guidance_left_gate__a_3"] = { area = "GateofGuidanceLeft" },
    ["er_gate_of_illusion_left_gate__a_1"] = { area = "GateofIllusion" },
    ["er_gate_of_guidance_main_entrance__c_1"] = { area = "GateofGuidance" },
    ["er_village_of_departure_main__f_5"] = { area = "VoD" },
    ["er_gate_of_illusion_right_gate__c_1"] = { area = "GateofIllusion" },
    ["er_roots_of_yggdrasil_main_gate__d_4"] = { area = "RoYMiddle" },
    ["er_hall_of_malice_gate__c_1"] = { area = "HoMTop" },
    ["er_heavens_labyrinth_gate__d_1"] = { area = "HLGate" },
    ["er_heavens_labyrinth_monster_s_jaw"] = { area = "HLCog" },
    ["er_takamagahara_shrine_neck"] = { area = "TSNeckEntrance" },
    ["er_icefire_treetop_fire_side_up_ladder__c_1"] = { area = "ITLeft" },
    ["er_immortal_battlefield_down_ladder_near_spinning_wheel__d_7"] = { area = "IBLadder" },
    ["er_icefire_treetop_ice_side_left_ladder__f_1"] = { area = "ITRightLeftLadder" },
    ["er_immortal_battlefield_moon_altar_hallway__g_7"] = { area = "IBMoon" },
    ["er_icefire_treetop_ice_side_right_ladder__f_1"] = { area = "ITRight" },
    ["er_immortal_battlefield_alviss_down_ladder__g_7"] = { area = "IBBattery" },
    ["er_icefire_treetop_middle_gate__d_3"] = { area = "ITEntrance" },
    ["er_roots_of_yggdrasil_top_middle_nidhogg_gate__d_1"] = { area = "RoYTopMiddle" },
    ["er_immortal_battlefield_left_gate__a_6"] = { area = "IBLeft" },
    ["er_roots_of_yggdrasil_top_right_birth_gate__g_1"] = { area = "RoYTopRight" },
    ["er_inferno_cavern__b_1"] = { area = "InfernoCavern" },
    ["er_village_of_departure_ladder_down__f_3"] = { area = "VoDLadder" },
    ["er_shrine_of_the_frost_giants_backside_gate__b_2"] = { area = "SotFGBloodTez" },
    ["er_shrine_of_the_frost_giants_bergelmir_gate__b_4"] = { area = "SotFGLeft" },
    ["er_starting_area"] = { area = "Start" },
    ["er_village_of_departure_next_to_xelpud"] = { area = "VoD" },
    ["er_immortal_battlefield_spiral_boat_soul_gate_d_4"] = { area = "IBBoat" },
    ["er_hall_of_malice_soul_gate__d_3"] = { area = "HoMLeft" },
    ["er_heavens_labyrinth_soul_gate__e_5"] = { area = "HLSG" },
    ["er_icefire_treetop_under_ratatoskr_soul_gate__g_3"] = { area = "ITRight" },
    ["er_takamagahara_shrine_top_main_soul_gate__d_1"] = { area = "TSEntrance" },
    ["er_immortal_battlefield_bottom_left_gate__b_7"] = { area = "IBLeftSG" },
    ["er_divine_fortress_soul_gate__c_5"] = { area = "DFEntrance" },
    ["er_roots_of_yggdrasil_bottom_soul_gate__d_6"] = { area = "RoYBottom" },
    ["er_ancient_chaos_soul_gate__c_1"] = { area = "ACBlood" },
    ["er_takamagahara_shrine_belial_soul_gate__b_1"] = { area = "TSBlood" },
    ["er_immortal_battlefield_top_right_gate__h_2"] = { area = "IBMain" },
    ["er_gate_of_the_dead_soul_gate__c_4"] = { area = "GotD" },
    ["er_shrine_of_the_frost_giants_main_soul_gate__e_4"] = { area = "SotFGMain" },
    ["er_annwfn_soul_gate__a_4"] = { area = "AnnwfnSG" },
    ["er_shrine_of_the_frost_giants_balor_soul_gate__e_1"] = { area = "SotFGBalor" },
    ["er_valhalla_soul_gate__e_2"] = { area = "ValhallaTopRight" },
    ["er_icefire_treetop_vidofnir_soul_gate__d_6"] = { area = "ITVidofnir" },
    ["er_eternal_prison_gloom_soul_gate__d_2"] = { area = "EPG" },
    -- DLC entrances (Spring in the Sky / Tower of Oannes / Bailey)
    ["er_gate_of_guidance_right_ladder__e_2"] = { area = "GateofGuidanceRightLadder" },
    ["er_spring_in_the_sky_ladder_down__a_6"] = { area = "SpringintheSky" },
    ["er_spring_in_the_sky_ladder_up__c_1"] = { area = "SpringintheSkyTop" },
    ["er_tower_of_oannes_left_a_ladder_down__b_16"] = { area = "TowerOfOannesLeftA" },
    ["er_tower_of_oannes_fish_slime_zero_escape__c_1"] = { area = "TowerOfOannesLeftCTop" },
    ["er_tower_of_oannes_left_a_bottom_gate__c_15"] = { area = "TowerOfOannesLeftA" },
    ["er_tower_of_oannes_left_a_top_gate__c_10"] = { area = "TowerOfOannesLeftATopGate" },
    ["er_tower_of_oannes_left_b_bottom_gate__c_9"] = { area = "TowerOfOannesLeftB" },
    ["er_tower_of_oannes_left_b_top_gate__c_7"] = { area = "TowerOfOannesLeftBTopGate" },
    ["er_tower_of_oannes_left_c_bottom_gate__c_6"] = { area = "TowerOfOannesLeftC" },
    ["er_tower_of_oannes_left_c_top_gate__c_5"] = { area = "TowerOfOannesLeftC" },
    ["er_tower_of_oannes_right_entrance_gate__d_12"] = { area = "TowerOfOannesRightA" },
    ["er_tower_of_oannes_moving_tiles_escape__d_10"] = { area = "TowerOfOannesRightASlide" },
    ["er_tower_of_oannes_evil_fish_crystal_escape__e_6"] = { area = "TowerOfOannesRightBCrystal" },
    ["er_bailey_left_gyonin_drop__b_1"] = { area = "BaileyBottom" },
    ["er_bailey_bottom_gate__a_11"] = { area = "BaileyBottom" },
    ["er_bailey_level_1_lower_gate__a_6"] = { area = "BaileyLevel1" },
    ["er_bailey_level_1_upper_gate__a_5"] = { area = "BaileyLevel1" },
    ["er_bailey_level_2_lower_gate__a_3"] = { area = "BaileyLevel2" },
    ["er_bailey_level_2_upper_gate__a_3"] = { area = "BaileyLevel2" },
    ["er_bailey_level_3_gate__a_1"] = { area = "BaileyLevel3" },
    ["er_bailey_right_gate__f_8"] = { area = "BaileyRight" },
    ["er_bailey_right_one_way_exit_slide__e_6"] = { area = "BaileyBottom" },
    ["er_bailey_right_gyonin_drop__e_1"] = { area = "BaileyBottom" },
}

ER_ENTRANCES_BY_AREA = {
    ["AltarLeft"] = {
        { code = "er_altar_left_door__a_1", logic = "False", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "IBMain" },
    },
    ["IBMain"] = {
        { code = "er_immortal_battlefield_left_altar_door__d_3", logic = "Has(Dinosaur Figure)", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "AltarLeft" },
        { code = "er_immortal_battlefield_right_altar_door__f_3", logic = "Has(Dinosaur Figure) and HorizontalAttack", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "AltarRight" },
        { code = "er_immortal_battlefield_top_right_gate__h_2", logic = "HorizontalAttack", is_soul_gate = true, vanilla_cost = 2, vanilla_target_area = "GotD" },
    },
    ["AltarRight"] = {
        { code = "er_altar_right_door__c_1", logic = "True", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "IBMain" },
    },
    ["ACBottom"] = {
        { code = "er_ancient_chaos_gate__d_6", logic = "True", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "TSBottom" },
    },
    ["TSBottom"] = {
        { code = "er_takamagahara_shrine_bottom_gate__c_7", logic = "HorizontalAttack or Start(TSLeft)", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "ACBottom" },
    },
    ["AnnwfnMain"] = {
        { code = "er_annwfn_bifrost", logic = "True", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "IBBifrost" },
        { code = "er_annwfn_ladder_up__c_1", logic = "True", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "RoYBottomLeft" },
    },
    ["IBBifrost"] = {
        { code = "er_immortal_battlefield_bifrost_fall", logic = "False", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "AnnwfnMain" },
    },
    ["AnnwfnOneWay"] = {
        { code = "er_annwfn_bottom_one_way_ladder__e_5", logic = "False", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "IBCetusLadder" },
    },
    ["IBCetusLadder"] = {
        { code = "er_immortal_battlefield_cetus_up_ladder__f_1", logic = "True", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "AnnwfnOneWay" },
    },
    ["RoYBottomLeft"] = {
        { code = "er_roots_of_yggdrasil_ladder_down__c_5", logic = "True", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "AnnwfnMain" },
    },
    ["AnnwfnPoison"] = {
        { code = "er_annwfn_right_gate__g_4", logic = "False", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "RoYTopLeft" },
    },
    ["RoYTopLeft"] = {
        { code = "er_roots_of_yggdrasil_top_left_switch_gate__a_1", logic = "(CanUse(Rolling Shuriken) or (OutOfLogic and Has(Rolling Shuriken))) or (CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (CanUse(Caltrops) or (OutOfLogic and Has(Caltrops))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb)))", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "AnnwfnPoison" },
    },
    ["Cavern"] = {
        { code = "er_cavern_left_door__a_1", logic = "True", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "IBRight" },
        { code = "er_cavern_right_door__d_1", logic = "True", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "Cliff" },
    },
    ["IBRight"] = {
        { code = "er_immortal_battlefield_right_door__h_4", logic = "True", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "Cavern" },
    },
    ["Cliff"] = {
        { code = "er_cliff__a_1", logic = "False", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "Cavern" },
    },
    ["DSLMMain"] = {
        { code = "er_dark_star_lord_s_mausoleum_gate__d_7", logic = "Setting(Random Gates)", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "GotDWedjet" },
    },
    ["GotDWedjet"] = {
        { code = "er_gate_of_the_dead_wedjat_gate__f_5", logic = "PuzzleFinished(White Pedestals) or Start(GotD)", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "DSLMMain" },
    },
    ["DSLMPyramid"] = {
        { code = "er_dark_star_lord_s_mausoleum_pyramid", logic = "Has(Pyramid Crystal) and Has(Destiny Tablet) and CanChant(Heaven) and CanChant(Moon) and CanChant(Fire) and CanChant(Sea) and CanChant(Sun)", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "Nibiru" },
    },
    ["Nibiru"] = {
        { code = "er_nibiru_spaceship", logic = "False", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "DSLMPyramid" },
    },
    ["DFMain"] = {
        { code = "er_divine_fortress_left_gate__a_3", logic = "HorizontalAttack", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "ValhallaMain" },
    },
    ["ValhallaMain"] = {
        { code = "er_valhalla_gate__a_2", logic = "True", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "DFMain" },
    },
    ["EndlessCorridor"] = {
        { code = "er_endless_corridor__c_1", logic = "True", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "MausoleumofGiantsRubble" },
    },
    ["MausoleumofGiantsRubble"] = {
        { code = "er_mausoleum_of_giants_left_door__a_5", logic = "CanReach(Annwfn Main)", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "EndlessCorridor" },
    },
    ["GateofGuidance"] = {
        { code = "er_gate_of_guidance_ladder_down__a_6", logic = "True", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "MausoleumofGiants" },
        { code = "er_gate_of_guidance_main_entrance__c_1", logic = "True", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "VoD" },
    },
    ["GateofGuidanceRightLadder"] = {
        { code = "er_gate_of_guidance_right_ladder__e_2", logic = "True", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "SpringintheSky" },
    },
    ["MausoleumofGiants"] = {
        { code = "er_mausoleum_of_giants_ladder_up__a_1", logic = "True", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "GateofGuidance" },
    },
    ["GateofGuidanceLeft"] = {
        { code = "er_gate_of_guidance_left_gate__a_3", logic = "True", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "GateofIllusion" },
    },
    ["GateofIllusion"] = {
        { code = "er_gate_of_illusion_left_gate__a_1", logic = "True", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "GateofGuidanceLeft" },
        { code = "er_gate_of_illusion_right_gate__c_1", logic = " HorizontalAttack", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "RoYMiddle" },
    },
    ["VoD"] = {
        { code = "er_village_of_departure_main__f_5", logic = "True", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "GateofGuidance" },
        { code = "er_village_of_departure_next_to_xelpud", logic = "True", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "Start" },
    },
    ["RoYMiddle"] = {
        { code = "er_roots_of_yggdrasil_main_gate__d_4", logic = "Setting(Random Gates)", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "GateofIllusion" },
    },
    ["HoMTop"] = {
        { code = "er_hall_of_malice_gate__c_1", logic = "Setting(Random Gates)", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "HLGate" },
    },
    ["HLGate"] = {
        { code = "er_heavens_labyrinth_gate__d_1", logic = "((Has(Feather) or Has(Grapple Claw)) and IsDead(Griffin) and IsDead(Arachne) and IsDead(Scylla)) or Start(HL)", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "HoMTop" },
    },
    ["HLCog"] = {
        { code = "er_heavens_labyrinth_monster_s_jaw", logic = "False", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "TSNeckEntrance" },
    },
    ["TSNeckEntrance"] = {
        { code = "er_takamagahara_shrine_neck", logic = "CanChant(Earth) and CanChant(Wind) and CanChant(Fire) and CanChant(Sea) and CanChant(Heaven) and CanWarp", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "HLCog" },
    },
    ["ITLeft"] = {
        { code = "er_icefire_treetop_fire_side_up_ladder__c_1", logic = "True", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "IBLadder" },
    },
    ["IBLadder"] = {
        { code = "er_immortal_battlefield_down_ladder_near_spinning_wheel__d_7", logic = "True", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "ITLeft" },
    },
    ["ITRightLeftLadder"] = {
        { code = "er_icefire_treetop_ice_side_left_ladder__f_1", logic = "True", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "IBMoon" },
    },
    ["IBMoon"] = {
        { code = "er_immortal_battlefield_moon_altar_hallway__g_7", logic = "False", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "ITRightLeftLadder" },
    },
    ["ITRight"] = {
        { code = "er_icefire_treetop_ice_side_right_ladder__f_1", logic = "True", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "IBBattery" },
        { code = "er_icefire_treetop_under_ratatoskr_soul_gate__g_3", logic = "(Has(Anchor) or Has(Fish Suit) or Has(Claydoll Suit)) and IsDead(Ratatoskr 3)", is_soul_gate = true, vanilla_cost = 3, vanilla_target_area = "HLSG" },
    },
    ["IBBattery"] = {
        { code = "er_immortal_battlefield_alviss_down_ladder__g_7", logic = "True", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "ITRight" },
    },
    ["ITEntrance"] = {
        { code = "er_icefire_treetop_middle_gate__d_3", logic = "Setting(Random Gates)", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "RoYTopMiddle" },
    },
    ["RoYTopMiddle"] = {
        { code = "er_roots_of_yggdrasil_top_middle_nidhogg_gate__d_1", logic = "True", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "ITEntrance" },
    },
    ["IBLeft"] = {
        { code = "er_immortal_battlefield_left_gate__a_6", logic = "False", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "RoYTopRight" },
    },
    ["RoYTopRight"] = {
        { code = "er_roots_of_yggdrasil_top_right_birth_gate__g_1", logic = "Has(Birth Sigil)", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "IBLeft" },
    },
    ["InfernoCavern"] = {
        { code = "er_inferno_cavern__b_1", logic = "False", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "VoDLadder" },
    },
    ["VoDLadder"] = {
        { code = "er_village_of_departure_ladder_down__f_3", logic = "Has(Feather)", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "InfernoCavern" },
    },
    ["SotFGBloodTez"] = {
        { code = "er_shrine_of_the_frost_giants_backside_gate__b_2", logic = "Has(Grapple Claw) and IsDead(Tezcatlipoca)", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "SotFGLeft" },
    },
    ["SotFGLeft"] = {
        { code = "er_shrine_of_the_frost_giants_bergelmir_gate__b_4", logic = "Setting(Random Gates)", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "SotFGBloodTez" },
    },
    ["Start"] = {
        { code = "er_starting_area", logic = "True", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "VoD" },
    },
    ["IBBoat"] = {
        { code = "er_immortal_battlefield_spiral_boat_soul_gate_d_4", logic = "False", is_soul_gate = true, vanilla_cost = 9, vanilla_target_area = "HoMLeft" },
    },
    ["HoMLeft"] = {
        { code = "er_hall_of_malice_soul_gate__d_3", logic = "Has(Death Sigil) and ((CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (((CanUse(Caltrops) or (OutOfLogic and Has(Caltrops))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb))) or (Has(Spaulder) and (Has(Knife) or Has(Leather Whip) or Has(Rapier) or Has(Katana)))) and Has(Feather))) and (CanWarp or IsDead(HoM Middle Path))", is_soul_gate = true, vanilla_cost = 9, vanilla_target_area = "IBBoat" },
    },
    ["HLSG"] = {
        { code = "er_heavens_labyrinth_soul_gate__e_5", logic = "True", is_soul_gate = true, vanilla_cost = 3, vanilla_target_area = "ITRight" },
    },
    ["TSEntrance"] = {
        { code = "er_takamagahara_shrine_top_main_soul_gate__d_1", logic = "True", is_soul_gate = true, vanilla_cost = 3, vanilla_target_area = "IBLeftSG" },
    },
    ["IBLeftSG"] = {
        { code = "er_immortal_battlefield_bottom_left_gate__b_7", logic = "True", is_soul_gate = true, vanilla_cost = 3, vanilla_target_area = "TSEntrance" },
    },
    ["DFEntrance"] = {
        { code = "er_divine_fortress_soul_gate__c_5", logic = "True", is_soul_gate = true, vanilla_cost = 1, vanilla_target_area = "RoYBottom" },
    },
    ["RoYBottom"] = {
        { code = "er_roots_of_yggdrasil_bottom_soul_gate__d_6", logic = "True", is_soul_gate = true, vanilla_cost = 1, vanilla_target_area = "DFEntrance" },
    },
    ["ACBlood"] = {
        { code = "er_ancient_chaos_soul_gate__c_1", logic = "Has(Feather)", is_soul_gate = true, vanilla_cost = 5, vanilla_target_area = "TSBlood" },
    },
    ["TSBlood"] = {
        { code = "er_takamagahara_shrine_belial_soul_gate__b_1", logic = "True", is_soul_gate = true, vanilla_cost = 5, vanilla_target_area = "ACBlood" },
    },
    ["GotD"] = {
        { code = "er_gate_of_the_dead_soul_gate__c_4", logic = "True", is_soul_gate = true, vanilla_cost = 2, vanilla_target_area = "IBMain" },
    },
    ["SotFGMain"] = {
        { code = "er_shrine_of_the_frost_giants_main_soul_gate__e_4", logic = "True", is_soul_gate = true, vanilla_cost = 2, vanilla_target_area = "AnnwfnSG" },
    },
    ["AnnwfnSG"] = {
        { code = "er_annwfn_soul_gate__a_4", logic = "Has(Origin Sigil)", is_soul_gate = true, vanilla_cost = 2, vanilla_target_area = "SotFGMain" },
    },
    ["SotFGBalor"] = {
        { code = "er_shrine_of_the_frost_giants_balor_soul_gate__e_1", logic = "Has(Claydoll Suit) and IsDead(Balor)", is_soul_gate = true, vanilla_cost = 5, vanilla_target_area = "ValhallaTopRight" },
    },
    ["ValhallaTopRight"] = {
        { code = "er_valhalla_soul_gate__e_2", logic = "Has(Claydoll Suit)", is_soul_gate = true, vanilla_cost = 5, vanilla_target_area = "SotFGBalor" },
    },
    ["ITVidofnir"] = {
        { code = "er_icefire_treetop_vidofnir_soul_gate__d_6", logic = "IsDead(Vidofnir) and (CanWarp or Setting(Random Soul Gates))", is_soul_gate = true, vanilla_cost = 5, vanilla_target_area = "EPG" },
    },
    ["EPG"] = {
        { code = "er_eternal_prison_gloom_soul_gate__d_2", logic = "True", is_soul_gate = true, vanilla_cost = 5, vanilla_target_area = "ITVidofnir" },
    },
    -- DLC entrances (Spring in the Sky / Tower of Oannes / Bailey)
    ["SpringintheSky"] = {
        { code = "er_spring_in_the_sky_ladder_down__a_6", logic = "True", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "GateofGuidanceRightLadder" },
    },
    ["SpringintheSkyTop"] = {
        { code = "er_spring_in_the_sky_ladder_up__c_1", logic = "Has(Feather) and Has(Rebirth Sigil)", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "TowerOfOannesLeftA" },
    },
    ["TowerOfOannesLeftA"] = {
        { code = "er_tower_of_oannes_left_a_ladder_down__b_16", logic = "True", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "SpringintheSkyTop" },
        { code = "er_tower_of_oannes_left_a_bottom_gate__c_15", logic = "True", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "BaileyBottom" },
    },
    ["TowerOfOannesLeftATopGate"] = {
        { code = "er_tower_of_oannes_left_a_top_gate__c_10", logic = "True", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "BaileyLevel1" },
    },
    ["TowerOfOannesLeftB"] = {
        { code = "er_tower_of_oannes_left_b_bottom_gate__c_9", logic = "True", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "BaileyLevel1" },
    },
    ["TowerOfOannesLeftBTopGate"] = {
        { code = "er_tower_of_oannes_left_b_top_gate__c_7", logic = "IsDead(Fish-Valusa Re-gyo-ded)", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "BaileyLevel2" },
    },
    ["TowerOfOannesLeftC"] = {
        { code = "er_tower_of_oannes_left_c_bottom_gate__c_6", logic = "True", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "BaileyLevel2" },
        { code = "er_tower_of_oannes_left_c_top_gate__c_5", logic = "IsDead(Fish-Slime Zero) and HorizontalAttack", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "BaileyLevel3" },
    },
    ["TowerOfOannesLeftCTop"] = {
        { code = "er_tower_of_oannes_fish_slime_zero_escape__c_1", logic = "True", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "BaileyBottom" },
    },
    ["TowerOfOannesRightA"] = {
        { code = "er_tower_of_oannes_right_entrance_gate__d_12", logic = "True", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "BaileyRight" },
    },
    ["TowerOfOannesRightASlide"] = {
        { code = "er_tower_of_oannes_moving_tiles_escape__d_10", logic = "HorizontalAttack", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "BaileyBottom" },
    },
    ["TowerOfOannesRightBCrystal"] = {
        { code = "er_tower_of_oannes_evil_fish_crystal_escape__e_6", logic = "True", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "BaileyBottom" },
    },
    ["BaileyBottom"] = {
        { code = "er_bailey_bottom_gate__a_11", logic = "True", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "TowerOfOannesLeftA" },
        { code = "er_bailey_left_gyonin_drop__b_1", logic = "False", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "TowerOfOannesLeftCTop" },
        { code = "er_bailey_right_one_way_exit_slide__e_6", logic = "False", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "TowerOfOannesRightASlide" },
        { code = "er_bailey_right_gyonin_drop__e_1", logic = "False", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "TowerOfOannesRightBCrystal" },
    },
    ["BaileyLevel1"] = {
        { code = "er_bailey_level_1_lower_gate__a_6", logic = "True", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "TowerOfOannesLeftA" },
        { code = "er_bailey_level_1_upper_gate__a_5", logic = "True", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "TowerOfOannesLeftB" },
    },
    ["BaileyLevel2"] = {
        { code = "er_bailey_level_2_lower_gate__a_3", logic = "True", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "TowerOfOannesLeftB" },
        { code = "er_bailey_level_2_upper_gate__a_3", logic = "Has(Feather)", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "TowerOfOannesLeftC" },
    },
    ["BaileyLevel3"] = {
        { code = "er_bailey_level_3_gate__a_1", logic = "True", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "TowerOfOannesLeftC" },
    },
    ["BaileyRight"] = {
        { code = "er_bailey_right_gate__f_8", logic = "True", is_soul_gate = false, vanilla_cost = nil, vanilla_target_area = "TowerOfOannesRightA" },
    },
}

-- ============================================================
-- NPC door shuffle (npc_entrances; worlds/lamulana2/npc_doors.py)
-- Each door spot is one more shuffleable entrance in its Door.AreaID, taken
-- with the door's logic. Each NPC room is a dead-end pseudo-area
-- "NPCRoom<ID>" with no exits, reached through ER_PAIRINGS like any other
-- arrival: ER_PAIRINGS[door or gate] = room code. A door spot as an arrival
-- puts you in its AreaID. The door entries are tagged npc = true and are
-- skipped while the option is off, so the vanilla graph is untouched.
-- Data: npc_doors_data.lua (generated from NpcDoors.json).
-- ============================================================
function NpcDoorsOn() return has("setting_npc_entrances") end

NPC_ROOM_CODES = {}
NPC_DOOR_CODES = {}
-- Pockets (NpcDoors.json "Pockets"; npc_doors.py create_npc_regions): door
-- spots behind an obstacle inside their area sit in a pocket region
-- (NPC_POCKETS, generated; d.area = the pocket) that exists only while
-- npc_entrances is on. Entries lead in from other areas, Exits lead out
-- (none = the doors are the only way out). A gate paired with a door spot
-- lands in its pocket. The apworld gives a pocket its AreaID as game_area_id,
-- so it inherits that area's backside / Oannes checkpoint flags, which the
-- RequireFDC / RequireTotem gates read.
NPC_POCKET_ENTRIES = {}  -- from area -> { {pocket region, logic} }
for region, p in pairs(NPC_POCKETS or {}) do
    for _, e in ipairs(p.entries) do
        NPC_POCKET_ENTRIES[e[1]] = NPC_POCKET_ENTRIES[e[1]] or {}
        table.insert(NPC_POCKET_ENTRIES[e[1]], { region, e[2] })
    end
    if BACKSIDE_AREAS[p.area] then BACKSIDE_AREAS[region] = true end
    if OANNES_CHECKPOINT_AREAS[p.area] then OANNES_CHECKPOINT_AREAS[region] = true end
end
if NPC_DOORS then
    for _, d in ipairs(NPC_DOORS) do
        NPC_DOOR_CODES[d.code] = d
        ER_ENTRANCE_DATA[d.code] = { area = d.area }
        local list = ER_ENTRANCES_BY_AREA[d.area]
        if not list then
            list = {}
            ER_ENTRANCES_BY_AREA[d.area] = list
        end
        list[#list + 1] = { code = d.code, logic = d.logic, is_soul_gate = false, vanilla_cost = nil,
                            vanilla_target_area = NPC_ROOMS[d.room].area, npc = true }
    end
    for _, r in pairs(NPC_ROOMS) do
        NPC_ROOM_CODES[r.code] = r
        ER_ENTRANCE_DATA[r.code] = { area = r.area }
    end
end

-- Talk events (server-side event locations in the apworld): "can reach that
-- NPC's room". Only referenced through the swaps below, which apply only
-- while the option is on; off, they answer true so nothing changes.
-- Room IDs can be renamed in NpcDoors.json (Freyr -> Frey was requested):
-- the first ID that exists wins.
local function _room_reach(...)
    for _, id in ipairs({ ... }) do
        if NPC_ROOMS and NPC_ROOMS[id] then return CanReach("NPCRoom" .. id) end
    end
    return false
end
NPC_EVENTS = {
    ["Talked to Xelpud"] = function() return _room_reach("Xelpud") end,
    ["Talked to Hades"] = function() return _room_reach("Hades") end,
    ["Talked to Frey"] = function() return _room_reach("Frey", "Freyr") end,
    ["Talked to Voluspa"] = function() return _room_reach("Voluspa") end,
    ["Talked to Horus"] = function() return _room_reach("HorusRa") end,
    ["Talked to Aten-Ra A"] = function() return _room_reach("AtenRaA") end,
    ["Talked to Aten-Ra B"] = function() return _room_reach("AtenRaB") end,
    ["Freya's Pendant Delivered"] = function()
        return _room_reach("Frey", "Freyr") and Has("Freya's Pendant")
    end,
    ["Talked to Anubis"] = function() return _room_reach("Anubis") end,
    ["Light Scythe Delivered"] = function()
        return _room_reach("Sinmara") and Has("Light Scythe")
    end,
    ["Talked to Eros"] = function() return _room_reach("Eros") end,
    ["Talked to Brokkr"] = function() return _room_reach("Brokkr") end,
    ["Talked to Eitri"] = function() return _room_reach("Eitri") end,
    ["Talked to Shennong"] = function() return _room_reach("Shennong") end,
}

-- World.json rules that stand in for "can talk to NPC X", rewritten while the
-- option is on (npc_doors.py TALK_LOGIC_EDITS). Each pattern is matched
-- literally and is specific to the rules it targets: the three fairies, the
-- Kujata fight (both its normal and minimal branch start with this), and the
-- Sakit puzzle + its glossary. The Mausoleum A-5 exit, the rubble exit and the
-- f01Right Xelpud gate are edge rules, patched in get_dynamic_exits.
local NPC_RULE_SUBS = {
    { "HasAnkhFor(Kujata) and", "HasAnkhFor(Kujata) and Has(Talked to Frey) and Has(Talked to Voluspa) and" },
    { "HasAnkhFor(Aten Ra) and", "HasAnkhFor(Aten Ra) and Has(Talked to Horus) and Has(Talked to Aten-Ra A) and Has(Talked to Aten-Ra B) and" },
    { "(Has(Enga Musica) and IsDead(Vidofnir))", "(Has(Talked to Hades) and IsDead(Vidofnir))" },
    { "HasAnkhFor(Surtr) and", "HasAnkhFor(Surtr) and Has(Light Scythe Delivered) and" },
    { "CanReach(HL) and IsDead(Fenrir)", "Has(Talked to Eros) and IsDead(Fenrir)" },
    { "IsDead(Ixtab) and (Has(Origin Sigil) or Has(Feather) or Has(Grapple Claw))", "IsDead(Ixtab) and (Has(Origin Sigil) or Has(Feather) or Has(Grapple Claw)) and Has(Talked to Brokkr) and Has(Talked to Eitri)" },
    { "CanReach(DF Main) and Has(Glove)", "Has(Talked to Brokkr) and Has(Talked to Eitri) and Has(Glove)" },
    { "CanReach(AC Tablet) and IsDead(Ammit)", "Has(Talked to Shennong) and IsDead(Ammit)" },
}
local _npc_rewrite_cache = {}
local function _plain(s) return (s:gsub("[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0")) end
function NpcRewrite(expr)
    if not NpcDoorsOn() then return expr end
    local cached = _npc_rewrite_cache[expr]
    if cached then return cached end
    local out = expr
    for _, sub in ipairs(NPC_RULE_SUBS) do
        out = out:gsub(_plain(sub[1]), (sub[2]:gsub("%%", "%%%%")))
    end
    _npc_rewrite_cache[expr] = out
    return out
end

-- Edge-rule swaps (npc_doors.py): exit, area -> replacement while on.
NPC_EDGE_LOGIC = {
    -- Mausoleum of Giants Left Door (A-5): CanReach(Annwfn Main) -> Talked to Frey
    ["er_mausoleum_of_giants_left_door__a_5"] = function(logic) return "Has(Talked to Frey)" end,
    -- f01Right (VoD Main F-5 -> GoG): Xelpud opens the way to the ruins
    ["er_village_of_departure_main__f_5"] = function(logic)
        return "(" .. logic .. ") and Has(Talked to Xelpud)"
    end,
}

-- ExitLogic(code): the exit's own edge rule as the flood fill uses it (with
-- the NPC_EDGE_LOGIC swap while npc_entrances is on). Entrance markers whose
-- exit is NPC-gated call this instead of hard-coding the World.json rule, so
-- e.g. the Mausoleum A-5 marker follows "Talked to Frey" when Frey's room was
-- shuffled away from Annwfn.
function ExitLogic(code)
    local data = ER_ENTRANCE_DATA[code]
    local list = data and ER_ENTRANCES_BY_AREA[data.area]
    if not list then return false end
    for _, e in ipairs(list) do
        if e.code == code then
            local logic = e.logic
            if NpcDoorsOn() and NPC_EDGE_LOGIC[code] then
                logic = NPC_EDGE_LOGIC[code](logic)
            end
            return eval_logic_bool(logic)
        end
    end
    return false
end

ENTRANCE_CODES = {}

for code, _ in pairs(ER_ENTRANCE_DATA) do
    table.insert(ENTRANCE_CODES, code)
end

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
local _exit_cache = {}

local function get_dynamic_exits(area_id)
    local cached = _exit_cache[area_id]
    if cached then return cached end

    local exits = {}
    local er_enabled = true

    -- 1. Add static, non-shuffleable exits (intra-area movement)
    if FORWARD_EXITS[area_id] then
        for _, edge in ipairs(FORWARD_EXITS[area_id]) do
            local target_area = edge[1]
            local edge_logic = edge[2]

            -- Mirror _update_epg_logic from entrances.py. Soul gates stay
            -- coupled even on decoupled seeds, so this lookup is two-way.
            if target_area == "EPDHel" and ER_PAIRINGS then
                local epg_code = "er_eternal_prison_gloom_soul_gate__d_2"
                local vidofnir_code = "er_icefire_treetop_vidofnir_soul_gate__d_6"
                
                if ER_PAIRINGS[epg_code] then
                    local is_paired_with_vidofnir = (ER_PAIRINGS[epg_code] == vidofnir_code)
                    
                    -- Dynamically pull the cost from the progressive toggle
                    local sg_cost_logic = string.format("SoulGateCost(%s)", epg_code)
                    local base_hel_logic = "IsDead(Hraesvelgr) and PuzzleFinished(Garm Statue Puzzle) and CanUse(Bomb) and Has(Holy Grail) and Has(Grapple Claw) and Has(Gale Fibula) and Has(Claydoll Suit) and Has(Glove) and Has(Anchor) and Has(Feather) and (Has(Hand Scanner) or Setting(AutoScan))"
                    
                    if is_paired_with_vidofnir then
                        edge_logic = string.format("IsDead(Vidofnir) and %s and %s", sg_cost_logic, base_hel_logic)
                    else
                        edge_logic = string.format("%s and %s", sg_cost_logic, base_hel_logic)
                    end
                end
            end

            -- NPC door shuffle: Freyr opens the Mausoleum rubble instead of
            -- merely reaching Annwfn (npc_doors.py TALK_LOGIC_EDITS).
            if area_id == "MausoleumofGiantsRubble" and target_area == "MausoleumofGiants"
                and NpcDoorsOn() then
                edge_logic = "CanWarp or Has(Talked to Frey)"
            end

            -- Static exits are never re-pointed, so live target == vanilla.
            table.insert(exits, {target_area, edge_logic, target_area})
        end
    end

    -- 1b. NPC door pockets (npc_entrances only): Entries in, Exits out.
    -- Internal edges (slot 4 nil): no FDC gate, as in the apworld.
    if NpcDoorsOn() then
        for _, e in ipairs(NPC_POCKET_ENTRIES[area_id] or {}) do
            table.insert(exits, {e[1], e[2], e[1]})
        end
        local p = NPC_POCKETS and NPC_POCKETS[area_id]
        if p then
            for _, e in ipairs(p.exits) do
                table.insert(exits, {e[1], e[2], e[1]})
            end
        end
    end

    -- 2. Add ER mapped exits OR Vanilla exits based on the setting
    if ER_ENTRANCES_BY_AREA and ER_ENTRANCES_BY_AREA[area_id] then
        local npc_on = NpcDoorsOn()
        for _, entrance in ipairs(ER_ENTRANCES_BY_AREA[area_id]) do
          -- NPC door spots only exist while npc_entrances is on.
          if npc_on or not entrance.npc then
            local edge_logic = entrance.logic
            if npc_on and NPC_EDGE_LOGIC[entrance.code] then
                edge_logic = NPC_EDGE_LOGIC[entrance.code](edge_logic)
            end

            -- Inject soul gate cost check using the manually-toggled cost item.
            if entrance.is_soul_gate then
                edge_logic = string.format("(%s) and SoulGateCost(%s)", edge_logic, entrance.code)
            end
            
            if er_enabled then
                -- ER is ON: Route to the mapped connection via ER_PAIRINGS table.
                -- Forward lookup only (exit -> arrival), so one-way links from a
                -- decoupled seed need no special handling here.
                local target_code = ER_PAIRINGS and ER_PAIRINGS[entrance.code]
                if target_code then
                    
                    -- Mirror _fix_soul_gate_logic from entrances.py
                    local extra_logic = ""
                    if target_code == "er_eternal_prison_gloom_soul_gate__d_2" then 
                        -- f14GateN6
                        extra_logic = " and CanWarp"
                    elseif target_code == "er_shrine_of_the_frost_giants_balor_soul_gate__e_1" then 
                        -- f06GateN7
                        extra_logic = " and (CanWarp or Has(Feather)) and Has(Claydoll Suit)"
                    elseif target_code == "er_ancient_chaos_soul_gate__c_1" then 
                        -- f12GateN8
                        extra_logic = " and (CanWarp or Has(Feather))"
                    elseif target_code == "er_hall_of_malice_soul_gate__d_3" then 
                        -- f13GateN9
                        extra_logic = " and False"
                    end
                    
                    if extra_logic ~= "" then
                        edge_logic = string.format("(%s)%s", edge_logic, extra_logic)
                    end

                    local target_data = ER_ENTRANCE_DATA[target_code]
                    if target_data then
                        -- Slot 3 = the pre-shuffle destination (kept for edges
                        -- ER left alone); slot 4 marks this as a shuffleable
                        -- entrance edge, i.e. a non-internal exit. Both
                        -- RequireFDC gates read the LIVE target in slot 1.
                        -- See FDCGate.
                        table.insert(exits, {target_data.area, edge_logic,
                                             entrance.vanilla_target_area, true})
                    end
                end
            else
                -- ER is OFF: Route to the vanilla destination natively
                if entrance.vanilla_target_area and entrance.vanilla_target_area ~= "UNKNOWN" then
                    table.insert(exits, {entrance.vanilla_target_area, edge_logic,
                                         entrance.vanilla_target_area, true})
                end
            end
          end
        end
    end

    _exit_cache[area_id] = exits
    return exits
end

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
    -- Cap is a safety valve only; the fixpoint below converges in <= graph-depth
    -- passes. Kept well above the ~108-region count so it never truncates.
    while changed and iterations < 200 do
        changed = false
        iterations = iterations + 1

        -- Snapshot the currently-reachable area IDs BEFORE exploring. We must not
        -- add keys to `reach` while iterating it with pairs() -- that is undefined
        -- behavior in Lua (a rehash mid-traversal makes pairs() visit only an
        -- arbitrary subset), which previously left the flood-fill needing far more
        -- than the old 20-pass cap to converge and thus dropping reachable regions.
        local frontier = {}
        for area_id in pairs(reach) do
            frontier[#frontier + 1] = area_id
        end

        -- Iterate the snapshot array and explore dynamic exits. Re-scanning every
        -- reachable area each pass (rather than a one-shot BFS) is required so that
        -- CanReach()-gated edges open once their prerequisite area is reached.
        for _, area_id in ipairs(frontier) do
            local exits = get_dynamic_exits(area_id)
            for _, edge in ipairs(exits) do
                local target = edge[1]
                local logic = edge[2]
                if not reach[target]
                    and FDCGate(area_id, edge[3] or target, target, edge[4])
                    and eval_logic_bool(logic) then
                    reach[target] = true
                    changed = true
                end
            end
        end
    end
    return reach
end

-- Now the passes run under pcall, the flags are restored on every path, and a
-- failed pass keeps the last good set (built into locals and swapped in only on
-- success) rather than publishing a partial one. It is still marked valid so a
-- failure cannot turn into a re-flood storm across the rest of the batch; the
-- next state change invalidates and retries.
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

    if _GLITCH_ACTIVE then
        if not _glitch_valid then _flood_pass(true) end
        return _reach_glitch[id] == true
    end
    if not _reach_valid then _flood_pass(false) end
    return _reach_normal[id] == true
end

-- Drop the cached reachable sets. The "*" item watch below covers item state
-- changes, but the entrance graph also moves when ER_PAIRINGS is edited, which
-- is not an item change -- entrance_mapping.lua calls this after every pairing
-- edit so the next CanReach re-floods over the new graph.
function InvalidateReachCache()
    _reach_valid = false
    _glitch_valid = false
    _exit_cache = {}
end

-- ============================================================
-- Populate LOGIC_FUNCS
-- ============================================================

LOGIC_FUNCS = {
    Has=Has, IsDead=IsDead, PuzzleFinished=PuzzleFinished, CanWarp=CanWarp,
    CanChant=CanChant, CanUse=CanUse, CanReach=CanReach, CanStopTime=CanStopTime,
    CanSpinCorridor=CanSpinCorridor, CanSealCorridor=CanSealCorridor, CanKill=CanKill,
    CanKillHere=CanKillHere, ERVanilla=ERVanilla, ExitLogic=ExitLogic,
    MeleeAttack=MeleeAttack, HorizontalAttack=HorizontalAttack,
    OrbCount=OrbCount, SkullCount=SkullCount, GuardianKills=GuardianKills,
    SoulGateCost=SoulGateCost,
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
    InvalidateReachCache()
end)

function lm2_logic(expression)
    -- Reachability cache is invalidated by the "invalidate_reach_cache" watch
    -- when items/entrances change, so it's safe to reuse across rule evals.
    expression = NpcRewrite(expression)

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

-- NPC door shuffle rule for an NPC-room check (generated into the shared
-- location files as ^$lm2_npc|<key>|<original rule>):
--   key "loc:<ap id>"  -> one check: reach its room(s) and its room Logic
--   key "room:<A,B>"   -> a location holding room checks: reach any room
-- With the option off the original World.json rule applies unchanged.
local _npc_expr_cache = {}
local function _npc_expr(key)
    local cached = _npc_expr_cache[key]
    if cached then return cached end
    local kind, rest = key:match("^(%a+):(.*)$")
    local rooms, logic
    if kind == "fairy" then
        -- A Fairy Guild officer unlocks his fairy once Freya's Pendant is
        -- with Frey: reach his room (wherever it was shuffled).
        local expr = "CanReach(NPCRoom" .. rest .. ") and Has(Fairy Guild Pass) and Has(Freya's Pendant Delivered)"
        _npc_expr_cache[key] = expr
        return expr
    elseif kind == "event" then
        -- Map marker of a pocket event (puzzle / miniboss): the pocket reach
        -- plus CanKillHere, which honours a ticked marker (boss_* toggle) and
        -- reads the pocket's requirements while the option is on.
        local p = NPC_POCKET_EVENTS and NPC_POCKET_EVENTS[rest]
        if not p then return nil end
        local expr = "CanReach(" .. p.pocket .. ") and CanKillHere(" .. rest .. ")"
        _npc_expr_cache[key] = expr
        return expr
    elseif kind == "eg" then
        -- Enemy glossary with pocket spawn areas (NPC_ENEMY_RULES, generated):
        -- the whole recomposed rule.
        local expr = NPC_ENEMY_RULES and NPC_ENEMY_RULES[rest]
        if not expr then return nil end
        _npc_expr_cache[key] = expr
        return expr
    elseif kind == "loc" then
        local rule = NPC_LOC_RULES and NPC_LOC_RULES[tonumber(rest)]
        if not rule then return nil end
        if rule.pocket then
            -- Pocket check: moved into the door's pocket region.
            local expr = "CanReach(" .. rule.pocket .. ")"
            if rule.logic ~= "True" then expr = expr .. " and (" .. rule.logic .. ")" end
            _npc_expr_cache[key] = expr
            return expr
        end
        rooms, logic = rule.rooms, rule.logic
    elseif kind == "room" then
        rooms = {}
        for r in rest:gmatch("[^,]+") do rooms[#rooms + 1] = r end
    else
        return nil
    end
    local reach = {}
    for _, r in ipairs(rooms) do reach[#reach + 1] = "CanReach(NPCRoom" .. r .. ")" end
    local expr = "(" .. table.concat(reach, " or ") .. ")"
    if logic and logic ~= "True" then expr = expr .. " and (" .. logic .. ")" end
    _npc_expr_cache[key] = expr
    return expr
end

function lm2_npc(key, expression)
    if NpcDoorsOn() then
        local expr = _npc_expr(key)
        if expr then return lm2_logic(expr) end
        print("LM2 Logic: unknown NPC rule key " .. tostring(key))
        return ACCESS_RED
    end
    return lm2_logic(expression or "False")
end
-- Cursed chest moved into a pocket: ^$lm2_npc_cursed|<key>|<id>|<original>.
-- Keeps the Mulana Talisman gate; only the reach rule swaps.
function lm2_npc_cursed(key, id, expression)
    if NpcDoorsOn() then
        local expr = _npc_expr(key)
        if expr then return lm2_cursed(id, expr) end
        print("LM2 Logic: unknown NPC rule key " .. tostring(key))
        return ACCESS_RED
    end
    return lm2_cursed(id, expression or "False")
end
function lm2_npc_on() return NpcDoorsOn() end
function lm2_npc_off() return not NpcDoorsOn() end
-- Extra OR'd rule on an area's top-level location: ^$lm2_npc_area|CanReach(
-- NPCPocketA) or ... (generated). PopTracker ANDs a parent's rule into every
-- child and stops there when it fails, so without this a pocket check reached
-- only through an NPC door (its home area unreachable) would stay red even
-- though its own rule is green. Red while the option is off: no effect then.
function lm2_npc_area(expression)
    if not NpcDoorsOn() then return ACCESS_RED end
    return lm2_logic(expression or "False")
end

function lm2_cursed(id, reachability)
    -- A cursed chest cannot be opened until the Mulana Talisman is found, so
    -- show it as unreachable (red) rather than yellow until then.
    if Cursed(id) and not Has("Mulana Talisman") then
        return ACCESS_RED
    end

    -- NPC talk swaps (Anchor / Maat's Feather / Four Trials are cursed chests).
    reachability = NpcRewrite(reachability)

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

function lm2_soulgate(gate_code, reachability)
    -- Reachability via the normal (intuitive) pass.
    _GLITCH_ACTIVE = false
    if not eval_logic_bool(reachability) then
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

    local cost_obj = Tracker:FindObjectForCode("cost_" .. gate_code)
    if cost_obj and cost_obj.CurrentStage == 0 then
        return ACCESS_BLUE
    end

    if SoulGateCost(gate_code) then
        return ACCESS_GREEN
    end

    return ACCESS_RED
end

print("LM2 Logic: loaded with flood-fill CanReach + starting area + auto-complete!")
print("LM2 Logic: Starting area: " .. GetStartingAreaID())


NPC_DOORS = {
    { id = "VeDoor", code = "npc_vedoor", label = "RoY Ve (E-6)", area = "RoYBottom", room = "Ve",
      logic = "True" },
    { id = "ViliDoor", code = "npc_vilidoor", label = "RoY Vili (E-4)", area = "NPCPocketRoYVili", room = "Vili",
      logic = "True" },
    { id = "SigynDoor", code = "npc_sigyndoor", label = "RoY Sigyn (B-3)", area = "RoY", room = "Sigyn",
      logic = "True" },
    { id = "KorobockDoor", code = "npc_korobockdoor", label = "RoY Korobock (C-5)", area = "RoYBottom", room = "Korobock",
      logic = "True" },
    { id = "XelpudDoor", code = "npc_xelpuddoor", label = "VoD Xelpud (D-4)", area = "VoD", room = "Xelpud",
      logic = "True" },
    { id = "NeburDoor", code = "npc_neburdoor", label = "VoD Nebur (C-4)", area = "NPCPocketVoDNebur", room = "Nebur",
      logic = "(True) and Has(Talked to Xelpud)" },
    { id = "AlsedanaGiltoriyoDoor", code = "npc_alsedanagiltoriyodoor", label = "VoD Alsedana (B-3)", area = "NPCPocketVoDAlsedana", room = "AlsedanaGiltoriyo",
      logic = "(True) and Has(Talked to Xelpud)" },
    { id = "ModroDoor", code = "npc_modrodoor", label = "VoD Modro (E-4)", area = "NPCPocketVoDModro", room = "Modro",
      logic = "(True) and Has(Talked to Xelpud)" },
    { id = "SidroDoor", code = "npc_sidrodoor", label = "VoD Sidro (E-4)", area = "NPCPocketVoDSidro", room = "Sidro",
      logic = "(True) and Has(Talked to Xelpud)" },
    { id = "FreyrDoor", code = "npc_freyrdoor", label = "Ann Frey (B-2)", area = "AnnwfnMain", room = "Freyr",
      logic = "True" },
    { id = "PymDoor", code = "npc_pymdoor", label = "Ann Pym (D-1)", area = "NPCPocketAnnwfnPym", room = "Pym",
      logic = "True" },
    { id = "VoluspaDoor", code = "npc_voluspadoor", label = "Ann Voluspa (D-4)", area = "AnnwfnMain", room = "Voluspa",
      logic = "True" },
    { id = "PeibalusaDoor", code = "npc_peibalusadoor", label = "IB Peibalusa (E-1)", area = "IBTop", room = "Peibalusa",
      logic = "True" },
    { id = "YamaDoor", code = "npc_yamadoor", label = "IB Yama (E-6)", area = "NPCPocketIBYama", room = "Yama",
      logic = "True" },
    { id = "SomaDoor", code = "npc_somadoor", label = "IB Soma (F-2)", area = "IBMain", room = "Soma",
      logic = "True" },
    { id = "MulbrukDoor", code = "npc_mulbrukdoor", label = "IB Mulbruk (G-3)", area = "NPCPocketIBMulbruk", room = "Mulbruk",
      logic = "CanReach(AnnwfnMain)" },
    { id = "KuberaDoor", code = "npc_kuberadoor", label = "IB Kubera (B-2)", area = "IBTopLeft", room = "Kubera",
      logic = "True" },
    { id = "AlvissDoor", code = "npc_alvissdoor", label = "IB Alviss (G-7)", area = "IBDinosaur", room = "Alviss",
      logic = "True" },
    { id = "HiroRoderickDoor", code = "npc_hiroroderickdoor", label = "IB Hiro Roderick (G-6)", area = "NPCPocketIBHiro", room = "HiroRoderick",
      logic = "IsDead(Cetus)" },
    { id = "Flash6Door", code = "npc_flash6door", label = "IT Bounce Shot (D-4)", area = "NPCPocketITFlash", room = "Flash6",
      logic = "True" },
    { id = "Flash8Door", code = "npc_flash8door", label = "IT Miracle Witch (D-4)", area = "NPCPocketITFlash", room = "Flash8",
      logic = "True" },
    { id = "Flash2Door", code = "npc_flash2door", label = "IT Rose & Camellia (D-4)", area = "NPCPocketITFlash", room = "Flash2",
      logic = "True" },
    { id = "Flash1Door", code = "npc_flash1door", label = "IT Death Village (D-4)", area = "NPCPocketITFlash", room = "Flash1",
      logic = "True" },
    { id = "BTKDoor", code = "npc_btkdoor", label = "IT BTK (A-1)", area = "NPCPocketITBTK", room = "BTK",
      logic = "True" },
    { id = "Flash5Door", code = "npc_flash5door", label = "IT Mekuri Master (D-4)", area = "NPCPocketITFlash", room = "Flash5",
      logic = "True" },
    { id = "Flash4Door", code = "npc_flash4door", label = "IT Space Capstar (D-4)", area = "NPCPocketITFlash", room = "Flash4",
      logic = "True" },
    { id = "SinmaraDoor", code = "npc_sinmaradoor", label = "IT Sinmara (C-3)", area = "ITSinmara", room = "Sinmara",
      logic = "True" },
    { id = "InannaDoor", code = "npc_inannadoor", label = "IT Inanna (F-3)", area = "NPCPocketITInanna", room = "Inanna",
      logic = "True" },
    { id = "ModgudDoor", code = "npc_modguddoor", label = "IT Modgud (E-1)", area = "ITRight", room = "Modgud",
      logic = "Has(Life Sigil)" },
    { id = "Flash7Door", code = "npc_flash7door", label = "IT FDC (D-4)", area = "NPCPocketITFlash", room = "Flash7",
      logic = "True" },
    { id = "Flash3Door", code = "npc_flash3door", label = "IT Lonely House (D-4)", area = "NPCPocketITFlash", room = "Flash3",
      logic = "True" },
    { id = "MinoDoor", code = "npc_minodoor", label = "IT Mino (C-4)", area = "NPCPocketITMino", room = "Mino",
      logic = "True" },
    { id = "ShuhokaDoor", code = "npc_shuhokadoor", label = "DF Shuhoka (B-5)", area = "NPCPocketDFShuhoka", room = "Shuhoka",
      logic = "True" },
    { id = "BrokkrDoor", code = "npc_brokkrdoor", label = "DF Brokkr (A-3)", area = "DFMain", room = "Brokkr",
      logic = "True" },
    { id = "EitriDoor", code = "npc_eitridoor", label = "DF Eitri (A-3)", area = "DFMain", room = "Eitri",
      logic = "True" },
    { id = "HermodDoor", code = "npc_hermoddoor", label = "DF Hermod (D-4)", area = "DFRight", room = "Hermod",
      logic = "True" },
    { id = "TyrDoor", code = "npc_tyrdoor", label = "DF Tyr (E-4)", area = "DFRight", room = "Tyr",
      logic = "True" },
    { id = "ThorDoor", code = "npc_thordoor", label = "DF Thor (C-2)", area = "DFTop", room = "Thor",
      logic = "True" },
    { id = "MnemosyneDoor", code = "npc_mnemosynedoor", label = "SFG Mnemosyne (B-4)", area = "NPCPocketSotFGMnemosyne", room = "Mnemosyne",
      logic = "True" },
    { id = "FairyGeneralDoor", code = "npc_fairygeneraldoor", label = "SFG Fairy General (C-4)", area = "SotFGMain", room = "FairyGeneral",
      logic = "True" },
    { id = "ThrymrDoor", code = "npc_thrymrdoor", label = "SFG Thrymr (D-5)", area = "NPCPocketSotFGThrymr", room = "Thrymr",
      logic = "True" },
    { id = "GerdDoor", code = "npc_gerddoor", label = "SFG Gerd (E-4)", area = "SotFGMain", room = "Gerd",
      logic = "True" },
    { id = "HydlitDoor", code = "npc_hydlitdoor", label = "SFG Hydlit (A-5)", area = "NPCPocketSotFGHydlit", room = "Hydlit",
      logic = "True" },
    { id = "NekhbetDoor", code = "npc_nekhbetdoor", label = "GotD Nekhbet (A-4)", area = "GotD", room = "Nekhbet",
      logic = "True" },
    { id = "NekhbetFlippedDoor", code = "npc_nekhbetflippeddoor", label = "GotD Nekhbet Flip (A-4)", area = "GotD", room = "NekhbetFlipped",
      logic = "True" },
    { id = "ThothDoor", code = "npc_thothdoor", label = "GotD Thoth (B-5)", area = "GotD", room = "Thoth",
      logic = "True" },
    { id = "NephthysDoor", code = "npc_nephthysdoor", label = "GotD Nephthys (D-6)", area = "GotD", room = "Nephthys",
      logic = "True" },
    { id = "IsisDoor", code = "npc_isisdoor", label = "GotD Isis (D-4)", area = "GotD", room = "Isis",
      logic = "True" },
    { id = "HorusRaDoor", code = "npc_horusradoor", label = "GotD Horus / Ra (E-5)", area = "GotD", room = "HorusRa",
      logic = "True" },
    { id = "AytumDoor", code = "npc_aytumdoor", label = "GotD Aytum (B-3)", area = "GotD", room = "Aytum",
      logic = "True" },
    { id = "AmenDoor", code = "npc_amendoor", label = "GotD Amen (B-2)", area = "GotD", room = "Amen",
      logic = "True" },
    { id = "IzanagiDoor", code = "npc_izanagidoor", label = "TS Izanagi (C-3)", area = "TSLeft", room = "Izanagi",
      logic = "True" },
    { id = "AshGeenDoor", code = "npc_ashgeendoor", label = "TS Ash Geen (C-4)", area = "TSMain", room = "AshGeen",
      logic = "True" },
    { id = "ShitateruhimeDoor", code = "npc_shitateruhimedoor", label = "TS Shitateruhime (D-7)", area = "TSBottom", room = "Shitateruhime",
      logic = "True" },
    { id = "KamiMusubiDoor", code = "npc_kamimusubidoor", label = "TS Kami-musubi (D-1)", area = "NPCPocketTSKamiMusubi", room = "KamiMusubi",
      logic = "True" },
    { id = "AmenotokotachiDoor", code = "npc_amenotokotachidoor", label = "TS Amenotokotachi (D-6)", area = "TSCorridor", room = "Amenotokotachi",
      logic = "True" },
    { id = "ErosDoor", code = "npc_erosdoor", label = "HL Eros (A-3)", area = "HL", room = "Eros",
      logic = "True" },
    { id = "OrpheusDoor", code = "npc_orpheusdoor", label = "HL Orpheus (A-2)", area = "HL", room = "Orpheus",
      logic = "True" },
    { id = "BaphometDoor", code = "npc_baphometdoor", label = "HL Baphomet (B-1)", area = "NPCPocketHLBaphomet", room = "Baphomet",
      logic = "True" },
    { id = "MegarockDoor", code = "npc_megarockdoor", label = "HL Megarock (A-3)", area = "NPCPocketHLMegarock", room = "Megarock",
      logic = "True" },
    { id = "HermesDoor", code = "npc_hermesdoor", label = "HL Hermes (C-5)", area = "HL", room = "Hermes",
      logic = "True" },
    { id = "HoenirDoor", code = "npc_hoenirdoor", label = "Val Hoenir (A-3)", area = "ValhallaMain", room = "Hoenir",
      logic = "True" },
    { id = "BargainDuckDoor", code = "npc_bargainduckdoor", label = "Val Bargain Duck (D-4)", area = "NPCPocketValhallaDuck", room = "BargainDuck",
      logic = "True" },
    { id = "BhagaDoor", code = "npc_bhagadoor", label = "Val Bhaga (A-4)", area = "ValhallaMain", room = "Bhaga",
      logic = "True" },
    { id = "PushanDoor", code = "npc_pushandoor", label = "Val Pushan (C-1)", area = "ValhallaMain", room = "Pushan",
      logic = "True" },
    { id = "AtenRaBDoor", code = "npc_atenrabdoor", label = "DSLM Aten-Ra B (C-6)", area = "DSLMMain", room = "AtenRaB",
      logic = "True" },
    { id = "AtenRaADoor", code = "npc_atenraadoor", label = "DSLM Aten-Ra A (C-5)", area = "DSLMMain", room = "AtenRaA",
      logic = "True" },
    { id = "FairyLieutenantDoor", code = "npc_fairylieutenantdoor", label = "DSLM Fairy Lieut. (B-6)", area = "NPCPocketDSLMFairy", room = "FairyLieutenant",
      logic = "HorizontalAttack" },
    { id = "AmunetDoor", code = "npc_amunetdoor", label = "DSLM Amunet (B-3)", area = "NPCPocketDSLMAmunet", room = "Amunet",
      logic = "True" },
    { id = "KeroDoor", code = "npc_kerodoor", label = "DSLM Kero (C-2)", area = "NPCPocketDSLMKero", room = "Kero",
      logic = "True" },
    { id = "SetDoor", code = "npc_setdoor", label = "DSLM Set (B-5)", area = "DSLMMain", room = "Set",
      logic = "True" },
    { id = "NunDoor", code = "npc_nundoor", label = "DSLM Nun (B-2)", area = "NPCPocketDSLMStars", room = "Nun",
      logic = "True" },
    { id = "ShennongDoor", code = "npc_shennongdoor", label = "AC Shennong (A-4)", area = "ACTablet", room = "Shennong",
      logic = "True" },
    { id = "PanguDoor", code = "npc_pangudoor", label = "AC Pangu (C-5)", area = "ACBottom", room = "Pangu",
      logic = "True" },
    { id = "VenumDoor", code = "npc_venumdoor", label = "AC Venum (C-6)", area = "NPCPocketACVenum", room = "Venum",
      logic = "True" },
    { id = "ZhuanxuDoor", code = "npc_zhuanxudoor", label = "AC Zhuanxu (D-5)", area = "ACWind", room = "Zhuanxu",
      logic = "True" },
    { id = "FairylanDoor", code = "npc_fairylandoor", label = "HoM Fairylan (G-4)", area = "NPCPocketHoMFairylan", room = "Fairylan",
      logic = "True" },
    { id = "AlcyoneusDoor", code = "npc_alcyoneusdoor", label = "HoM Alcyoneus (F-3)", area = "NPCPocketHoMAlcyoneus", room = "Alcyoneus",
      logic = "True" },
    { id = "EurytusDoor", code = "npc_eurytusdoor", label = "HoM Eurytus (E-2)", area = "HoMLeft", room = "Eurytus",
      logic = "True" },
    { id = "PorphyrionDoor", code = "npc_porphyriondoor", label = "HoM Porphyrion (B-4)", area = "HoMLeft", room = "Porphyrion",
      logic = "True" },
    { id = "EreshkigalDoor", code = "npc_ereshkigaldoor", label = "EPG Ereshkigal (F-2)", area = "NPCPocketEPGEreshkigal", room = "Ereshkigal",
      logic = "True" },
    { id = "HadesDoor", code = "npc_hadesdoor", label = "EPG Hades (B-5)", area = "NPCPocketEPGHades", room = "Hades",
      logic = "True" },
    { id = "FairyCorporalDoor", code = "npc_fairycorporaldoor", label = "EPG Fairy Corporal (D-6)", area = "EPG", room = "FairyCorporal",
      logic = "True" },
    { id = "IzanamiDoor", code = "npc_izanamidoor", label = "EPG Izanami (C-7)", area = "EPG", room = "Izanami",
      logic = "True" },
    { id = "AnubisDoor", code = "npc_anubisdoor", label = "EPD Anubis (E-5)", area = "NPCPocketEPDAnubis", room = "Anubis",
      logic = "True" },
    { id = "NetiDoor", code = "npc_netidoor", label = "EPD Neti (D-4)", area = "EPDMain", room = "Neti",
      logic = "True" },
    { id = "OsirisDoor", code = "npc_osirisdoor", label = "EPD Osiris (E-5)", area = "NPCPocketEPDOsiris", room = "Osiris",
      logic = "True" },
    { id = "HinerDoor", code = "npc_hinerdoor", label = "GoG Hiner (B-4)", area = "GateofGuidance", room = "Hiner",
      logic = "True" },
    { id = "FreyjaL08Door", code = "npc_freyjal08door", label = "EC Freya (A-1)", area = "EndlessCorridor", room = "FreyjaL08",
      logic = "True" },
}

-- Pockets (npc_entrances only): region -> { area = AreaID (backside/Oannes
-- flags), entries = { {from, logic} }, exits = { {to, logic} } }. Logic has
-- TrickyLogic folded in and CanUse translated. No exits = only the doors.
NPC_POCKETS = {
    ["NPCPocketITBTK"] = { area = "ITLeft", label = "ITBTK",
      entries = { { "ITLeft", "((HorizontalAttack and Has(Feather)) or MeleeAttack or (CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or ((CanUse(Flare Gun) or (OutOfLogic and Has(Flare Gun))) and (CanWarp or Has(Feather))) or (CanUse(Caltrops) or (OutOfLogic and Has(Caltrops))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb))) or Has(Claydoll Suit)) or (TrickyLogic and ((HorizontalAttack and Has(Feather)) or MeleeAttack or (CanUse(Shuriken) or (OutOfLogic and Has(Shuriken))) or (CanUse(Rolling Shuriken) or (OutOfLogic and Has(Rolling Shuriken))) or (CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or ((CanUse(Flare Gun) or (OutOfLogic and Has(Flare Gun))) and (CanWarp or Has(Feather))) or (CanUse(Caltrops) or (OutOfLogic and Has(Caltrops))) or (CanUse(Chakram) or (OutOfLogic and Has(Chakram))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb))) or (CanUse(Pistol) or (OutOfLogic and Has(Pistol))) or Has(Claydoll Suit)))" } },
      exits = { { "ITLeft", "((HorizontalAttack and (Has(Feather) or CanWarp)) or (MeleeAttack or (CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (CanUse(Caltrops) or (OutOfLogic and Has(Caltrops))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb))) or Has(Claydoll Suit)) or (Has(Feather) and (CanWarp or (CanUse(Flare Gun) or (OutOfLogic and Has(Flare Gun)))))) or (TrickyLogic and ((HorizontalAttack and (Has(Feather) or CanWarp)) or (MeleeAttack or (CanUse(Shuriken) or (OutOfLogic and Has(Shuriken))) or (CanUse(Rolling Shuriken) or (OutOfLogic and Has(Rolling Shuriken))) or (CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (CanUse(Caltrops) or (OutOfLogic and Has(Caltrops))) or (CanUse(Chakram) or (OutOfLogic and Has(Chakram))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb))) or (CanUse(Pistol) or (OutOfLogic and Has(Pistol))) or Has(Claydoll Suit)) or (Has(Feather) and (CanWarp or (CanUse(Flare Gun) or (OutOfLogic and Has(Flare Gun)))))))" } } },
    ["NPCPocketRoYVili"] = { area = "RoYMiddle", label = "RoYVili",
      entries = { { "RoYMiddle", "True" } },
      exits = { { "RoY", "HorizontalAttack" } } },
    ["NPCPocketACVenum"] = { area = "ACBottom", label = "ACVenum",
      entries = { { "ACBottom", "Has(Claydoll Suit) or (Has(Ice Cloak) and OrbCount(4)) or (Has(Ice Cloak) and OrbCount(2) and CanWarp)" } },
      exits = { { "ACBottom", "Has(Claydoll Suit) or (Has(Ice Cloak) and OrbCount(2))" } } },
    ["NPCPocketSotFGMnemosyne"] = { area = "SotFGLeft", label = "SotFGMnemosyne",
      entries = { { "SotFGLeft", "PuzzleFinished(Bergelmir)" } },
      exits = {  } },
    ["NPCPocketSotFGThrymr"] = { area = "SotFGMain", label = "SotFGThrymr",
      entries = { { "SotFGMain", "Has(Birth Sigil)" } },
      exits = {  } },
    ["NPCPocketDSLMFairy"] = { area = "DSLMMain", label = "DSLMFairy",
      entries = { { "DSLMMain", "True" } },
      exits = { { "DSLMMain", "HorizontalAttack or CanWarp" } } },
    ["NPCPocketVoDNebur"] = { area = "VoD", label = "VoDNebur",
      entries = { { "VoD", "True" } },
      exits = { { "VoD", "(Has(Talked to Xelpud)) or CanWarp" } } },
    ["NPCPocketVoDModro"] = { area = "VoD", label = "VoDModro",
      entries = { { "VoD", "True" } },
      exits = { { "VoD", "(Has(Talked to Xelpud)) or CanWarp" } } },
    ["NPCPocketVoDSidro"] = { area = "VoD", label = "VoDSidro",
      entries = { { "VoD", "True" } },
      exits = { { "VoD", "(Has(Talked to Xelpud)) or CanWarp" } } },
    ["NPCPocketVoDAlsedana"] = { area = "VoD", label = "VoDAlsedana",
      entries = { { "VoD", "True" } },
      exits = { { "VoD", "(Has(Talked to Xelpud)) or CanWarp" } } },
    ["NPCPocketIBMulbruk"] = { area = "IBMain", label = "IBMulbruk",
      entries = { { "IBMain", "True" } },
      exits = { { "IBMain", "(CanReach(AnnwfnMain)) or CanWarp" } } },
    ["NPCPocketIBHiro"] = { area = "IBRight", label = "IBHiro",
      entries = { { "IBRight", "True" } },
      exits = { { "IBRight", "(IsDead(Cetus)) or CanWarp" }, { "IBMain", "(IsDead(Cetus) and (Has(Feather) or Has(Grapple Claw))) or (TrickyLogic and (IsDead(Cetus)))" } } },
    ["NPCPocketSotFGHydlit"] = { area = "SotFGLeft", label = "SotFGHydlit",
      entries = { { "SotFGLeft", "(((Has(Snow Shoes) and Has(Gale Fibula)) or CanStopTime) and PuzzleFinished(Bergelmir)) or (TrickyLogic and (PuzzleFinished(Bergelmir)))" } },
      exits = { { "SotFGLeft", "((((Has(Snow Shoes) and Has(Gale Fibula)) or CanStopTime) and PuzzleFinished(Bergelmir)) or CanWarp) or (TrickyLogic and ((PuzzleFinished(Bergelmir)) or CanWarp))" } } },
    ["NPCPocketSotFGSnowDrop"] = { area = "SotFGLeft", label = "SotFGSnowDrop",
      entries = { { "SotFGLeft", "MeleeAttack or Has(Claydoll Suit) or (CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (CanUse(Caltrops) or (OutOfLogic and Has(Caltrops))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb))) or (CanUse(Pistol) or (OutOfLogic and Has(Pistol))) or ((CanUse(Flare Gun) or (OutOfLogic and Has(Flare Gun))) and Has(Feather))" }, { "NPCPocketSotFGHydlit", "((MeleeAttack or Has(Claydoll Suit) or (CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (CanUse(Caltrops) or (OutOfLogic and Has(Caltrops))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb))) or (CanUse(Pistol) or (OutOfLogic and Has(Pistol))) or (CanUse(Flare Gun) or (OutOfLogic and Has(Flare Gun)))) and ((((Has(Snow Shoes) and Has(Gale Fibula)) or CanStopTime) and PuzzleFinished(Bergelmir)) or CanWarp)) or (TrickyLogic and ((MeleeAttack or Has(Claydoll Suit) or (CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (CanUse(Caltrops) or (OutOfLogic and Has(Caltrops))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb))) or (CanUse(Pistol) or (OutOfLogic and Has(Pistol))) or (CanUse(Flare Gun) or (OutOfLogic and Has(Flare Gun)))) and ((PuzzleFinished(Bergelmir)) or CanWarp)))" } },
      exits = {  } },
    ["NPCPocketSotFGBergelmir"] = { area = "SotFGLeft", label = "SotFGBergelmir",
      entries = { { "SotFGLeft", "Has(Feather) or HorizontalAttack" }, { "NPCPocketSotFGHydlit", "CanWarp" } },
      exits = {  } },
    ["NPCPocketAnnwfnPym"] = { area = "AnnwfnMain", label = "AnnwfnPym",
      entries = { { "AnnwfnMain", "(IsDead(Kaliya) or Has(Feather)) and Has(Glove)" } },
      exits = { { "AnnwfnMain", "((IsDead(Kaliya) or Has(Feather)) and Has(Glove)) or CanWarp" } } },
    ["NPCPocketIBYama"] = { area = "IBMain", label = "IBYama",
      entries = { { "IBMain", "(Has(Feather) or Has(Grapple Claw) or IsDead(Cetus)) or (TrickyLogic and (True))" } },
      exits = { { "IBMain", "((Has(Feather) or IsDead(Cetus)) or CanWarp) or (TrickyLogic and ((True) or CanWarp))" } } },
    ["NPCPocketITInanna"] = { area = "ITRight", label = "ITInanna",
      entries = { { "ITRight", "Has(Feather) or (Has(Grapple Claw) and CanReach(ITEntrance)) or CanReach(EPDMain) or CanReach(EPG)" } },
      exits = { { "ITRight", "(Has(Feather) or (Has(Grapple Claw) and CanReach(ITEntrance)) or CanReach(EPDMain) or CanReach(EPG)) or CanWarp" } } },
    ["NPCPocketITKimono"] = { area = "ITRight", label = "ITKimono",
      entries = { { "ITRight", "HorizontalAttack or Has(Feather) or CanReach(EPG) or CanReach(EPDMain) or (CanReach(ITEntrance) and Has(Grapple Claw))" }, { "NPCPocketITInanna", "CanWarp" } },
      exits = {  } },
    ["NPCPocketITMino"] = { area = "ITBottom", label = "ITMino",
      entries = { { "ITBottom", "(Has(Feather) or Glitch(Costume Clip)) or (TrickyLogic and (True))" } },
      exits = { { "ITBottom", "((Has(Feather) or Glitch(Costume Clip)) or CanWarp) or (TrickyLogic and ((True) or CanWarp))" } } },
    ["NPCPocketDFShuhoka"] = { area = "DFMain", label = "DFShuhoka",
      entries = { { "DFMain", "Has(Birth Sigil)" } },
      exits = { { "DFMain", "(Has(Birth Sigil)) or CanWarp" } } },
    ["NPCPocketHLMegarock"] = { area = "HL", label = "HLMegarock",
      entries = { { "HL", "Has(Grapple Claw) and Has(Feather)" } },
      exits = { { "HL", "(Has(Grapple Claw) and Has(Feather)) or CanWarp" } } },
    ["NPCPocketHLAfterMegarock"] = { area = "HL", label = "HLAfterMegarock",
      entries = { { "HL", "Has(Feather) and Has(Grapple Claw)" }, { "NPCPocketHLMegarock", "CanWarp" } },
      exits = {  } },
    ["NPCPocketHLBelowMegarock"] = { area = "HL", label = "HLBelowMegarock",
      entries = { { "HL", "Has(Grapple Claw)" }, { "NPCPocketHLMegarock", "CanWarp" } },
      exits = {  } },
    ["NPCPocketHLCrystalSkull"] = { area = "HL", label = "HLCrystalSkull",
      entries = { { "HL", "Has(Grapple Claw) or Glitch(Costume Clip)" }, { "NPCPocketHLMegarock", "CanWarp" } },
      exits = {  } },
    ["NPCPocketDSLMKero"] = { area = "DSLMMain", label = "DSLMKero",
      entries = { { "DSLMMain", "Has(Feather)" } },
      exits = { { "DSLMMain", "(Has(Feather)) or CanWarp" } } },
    ["NPCPocketDSLMKeroPot"] = { area = "DSLMMain", label = "DSLMKeroPot",
      entries = { { "DSLMMain", "HorizontalAttack and (CanReach(DSLMTop) or Has(Grapple Claw) or Has(Feather))" }, { "NPCPocketDSLMKero", "HorizontalAttack and (Has(Feather) or CanWarp)" } },
      exits = {  } },
    ["NPCPocketDSLMAtumPot"] = { area = "DSLMMain", label = "DSLMAtumPot",
      entries = { { "DSLMMain", "(HorizontalAttack and (CanReach(DSLMTop) or Has(Grapple Claw) or Has(Feather))) or ((CanUse(Flare Gun) or (OutOfLogic and Has(Flare Gun))) and Has(Feather))" }, { "NPCPocketDSLMKero", "HorizontalAttack and (Has(Feather) or CanWarp)" } },
      exits = {  } },
    ["NPCPocketDSLMStars"] = { area = "DSLMTop", label = "DSLMStars",
      entries = { { "DSLMTop", "Has(Feather)" } },
      exits = { { "DSLMTop", "Has(Feather) or CanWarp" } } },
    ["NPCPocketDSLMAmmitReward"] = { area = "DSLMTop", label = "DSLMAmmitReward",
      entries = { { "DSLMTop", "True" }, { "NPCPocketDSLMStars", "True" } },
      exits = {  } },
    ["NPCPocketHoMFairylan"] = { area = "HoMRight", label = "HoMFairylan",
      entries = { { "HoMRight", "Has(Claydoll Suit)" } },
      exits = { { "HoMRight", "Has(Claydoll Suit)" } } },
    ["NPCPocketHLBaphomet"] = { area = "HL", label = "HLBaphomet",
      entries = { { "HL", "HorizontalAttack or CanReach(HLSpun)" } },
      exits = { { "HL", "HorizontalAttack or CanReach(HLSpun) or CanChant(Heaven) or CanWarp" } } },
    ["NPCPocketITFlash"] = { area = "ITBottom", label = "ITFlash",
      entries = { { "ITBottom", "True" } },
      exits = { { "ITBottom", "(MeleeAttack) or (TrickyLogic and (MeleeAttack or HorizontalAttack))" } } },
    ["NPCPocketTSKamiMusubi"] = { area = "TSEntrance", label = "TSKamiMusubi",
      entries = { { "TSEntrance", "(Has(Leather Whip) and (Has(Vajra) or Has(Spaulder))) or Has(Knife) or Has(Rapier) or Has(Axe) or Has(Katana) or (CanUse(Rolling Shuriken) or (OutOfLogic and Has(Rolling Shuriken))) or (CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (CanUse(Caltrops) or (OutOfLogic and Has(Caltrops))) or (CanUse(Chakram) or (OutOfLogic and Has(Chakram))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb))) or (CanReach(TSMain) and (CanUse(Flare Gun) or (OutOfLogic and Has(Flare Gun))) and HorizontalAttack)" } },
      exits = { { "TSEntrance", "HorizontalAttack" }, { "TSLeft", "Has(Katana) or (CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb)))" }, { "TSMain", "Has(Knife) or Has(Katana) or Has(Rapier) or Has(Axe) or (CanUse(Rolling Shuriken) or (OutOfLogic and Has(Rolling Shuriken))) or (CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (CanUse(Caltrops) or (OutOfLogic and Has(Caltrops))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb))) or (Has(Leather Whip) and (Has(Spaulder) or Has(Vajra)))" } } },
    ["NPCPocketHoMAlcyoneus"] = { area = "HoMAwoken", label = "HoMAlcyoneus",
      entries = { { "HoMAwoken", "IsDead(HoM Right Path)" } },
      exits = {  } },
    ["NPCPocketEPDAnubis"] = { area = "EPDMain", label = "EPDAnubis",
      entries = { { "EPDMain", "(Has(Maat's Feather) or Has(Claydoll Suit)) and HorizontalAttack" } },
      exits = {  } },
    ["NPCPocketEPDOsiris"] = { area = "EPDMain", label = "EPDOsiris",
      entries = { { "NPCPocketEPDAnubis", "((Has(Maat's Feather) and Has(Djed Pillar) and (Has(Claydoll Suit) or (Has(Ice Cloak) and OrbCount(1))) and (Has(Feather) or (CanReach(EPDEntrance) and CanReach(EPG))) and ((Has(Gale Fibula) or CanStopTime) or CanReach(EPG)) and (MeleeAttack or Has(Claydoll Suit))) and Has(Talked to Anubis)) or (TrickyLogic and ((Has(Maat's Feather) and Has(Djed Pillar) and (Has(Claydoll Suit) or (Has(Ice Cloak) and OrbCount(1))) and (Has(Feather) or (CanReach(EPDEntrance) and CanReach(EPG))) and (MeleeAttack or Has(Claydoll Suit))) and Has(Talked to Anubis)))" } },
      exits = { { "NPCPocketEPDAnubis", "((Has(Maat's Feather) and Has(Djed Pillar) and (Has(Claydoll Suit) or (Has(Ice Cloak) and OrbCount(1))) and (Has(Feather) or (CanReach(EPDEntrance) and CanReach(EPG))) and ((Has(Gale Fibula) or CanStopTime) or CanReach(EPG)) and (MeleeAttack or Has(Claydoll Suit))) and Has(Talked to Anubis)) or (TrickyLogic and ((Has(Maat's Feather) and Has(Djed Pillar) and (Has(Claydoll Suit) or (Has(Ice Cloak) and OrbCount(1))) and (Has(Feather) or (CanReach(EPDEntrance) and CanReach(EPG))) and (MeleeAttack or Has(Claydoll Suit))) and Has(Talked to Anubis)))" } } },
    ["NPCPocketDSLMAmunet"] = { area = "DSLMTop", label = "DSLMAmunet",
      entries = { { "DSLMTop", "CanWarp or HorizontalAttack" } },
      exits = { { "DSLMTop", "HorizontalAttack" }, { "DSLMMain", "(CanUse(Bomb) or (OutOfLogic and Has(Bomb))) and (Has(Feather) or CanWarp)" } } },
    ["NPCPocketEPGEreshkigal"] = { area = "EPG", label = "EPGEreshkigal",
      entries = { { "EPG", "((Has(Feather) or Has(Grapple Claw)) and HorizontalAttack) or IsDead(Vidofnir)" } },
      exits = { { "EPG", "HorizontalAttack or IsDead(Vidofnir)" } } },
    ["NPCPocketEPGLeft"] = { area = "EPG", label = "EPGLeft",
      entries = { { "EPG", "Has(Enga Musica)" } },
      exits = { { "EPDMain", "PuzzleFinished(Garm Statue Puzzle) and (Has(Claydoll Suit) or (Has(Ice Cloak) and OrbCount(1)) or Has(Grapple Claw)) and Has(Feather)" }, { "EPDTop", "PuzzleFinished(Garm Statue Puzzle) and Has(Death Sigil)" } } },
    ["NPCPocketEPGHades"] = { area = "EPG", label = "EPGHades",
      entries = { { "NPCPocketEPGLeft", "Has(Feather)" } },
      exits = { { "NPCPocketEPGLeft", "Has(Feather)" } } },
    ["NPCPocketValhallaDuck"] = { area = "ValhallaMain", label = "ValhallaDuck",
      entries = { { "ValhallaMain", "True" } },
      exits = { { "ValhallaMain", "HorizontalAttack" } } },
}

-- Rooms: dead-end pseudo-areas "NPCRoom<ID>" reached through ER_PAIRINGS.
NPC_ROOMS = {
    ["Ve"] = { code = "room_ve", label = "Ve", area = "NPCRoomVe" },
    ["Vili"] = { code = "room_vili", label = "Vili", area = "NPCRoomVili" },
    ["Sigyn"] = { code = "room_sigyn", label = "Sigyn", area = "NPCRoomSigyn" },
    ["Korobock"] = { code = "room_korobock", label = "Korobock", area = "NPCRoomKorobock" },
    ["Xelpud"] = { code = "room_xelpud", label = "Xelpud", area = "NPCRoomXelpud" },
    ["Nebur"] = { code = "room_nebur", label = "Nebur", area = "NPCRoomNebur" },
    ["AlsedanaGiltoriyo"] = { code = "room_alsedanagiltoriyo", label = "Alsedana", area = "NPCRoomAlsedanaGiltoriyo" },
    ["Modro"] = { code = "room_modro", label = "Modro", area = "NPCRoomModro" },
    ["Sidro"] = { code = "room_sidro", label = "Sidro", area = "NPCRoomSidro" },
    ["Freyr"] = { code = "room_freyr", label = "Frey", area = "NPCRoomFreyr" },
    ["Pym"] = { code = "room_pym", label = "Pym", area = "NPCRoomPym" },
    ["Voluspa"] = { code = "room_voluspa", label = "Voluspa", area = "NPCRoomVoluspa" },
    ["Peibalusa"] = { code = "room_peibalusa", label = "Peibalusa", area = "NPCRoomPeibalusa" },
    ["Yama"] = { code = "room_yama", label = "Yama", area = "NPCRoomYama" },
    ["Soma"] = { code = "room_soma", label = "Soma", area = "NPCRoomSoma" },
    ["Mulbruk"] = { code = "room_mulbruk", label = "Mulbruk", area = "NPCRoomMulbruk" },
    ["Kubera"] = { code = "room_kubera", label = "Kubera", area = "NPCRoomKubera" },
    ["Alviss"] = { code = "room_alviss", label = "Alviss", area = "NPCRoomAlviss" },
    ["HiroRoderick"] = { code = "room_hiroroderick", label = "Hiro Roderick", area = "NPCRoomHiroRoderick" },
    ["Flash6"] = { code = "room_flash6", label = "Bounce Shot", area = "NPCRoomFlash6" },
    ["Flash8"] = { code = "room_flash8", label = "Miracle Witch", area = "NPCRoomFlash8" },
    ["Flash2"] = { code = "room_flash2", label = "Rose & Camellia", area = "NPCRoomFlash2" },
    ["Flash1"] = { code = "room_flash1", label = "Death Village", area = "NPCRoomFlash1" },
    ["BTK"] = { code = "room_btk", label = "BTK", area = "NPCRoomBTK" },
    ["Flash5"] = { code = "room_flash5", label = "Mekuri Master", area = "NPCRoomFlash5" },
    ["Flash4"] = { code = "room_flash4", label = "Space Capstar", area = "NPCRoomFlash4" },
    ["Sinmara"] = { code = "room_sinmara", label = "Sinmara", area = "NPCRoomSinmara" },
    ["Inanna"] = { code = "room_inanna", label = "Inanna", area = "NPCRoomInanna" },
    ["Modgud"] = { code = "room_modgud", label = "Modgud", area = "NPCRoomModgud" },
    ["Flash7"] = { code = "room_flash7", label = "FDC", area = "NPCRoomFlash7" },
    ["Flash3"] = { code = "room_flash3", label = "Lonely House", area = "NPCRoomFlash3" },
    ["Mino"] = { code = "room_mino", label = "Mino", area = "NPCRoomMino" },
    ["Shuhoka"] = { code = "room_shuhoka", label = "Shuhoka", area = "NPCRoomShuhoka" },
    ["Brokkr"] = { code = "room_brokkr", label = "Brokkr", area = "NPCRoomBrokkr" },
    ["Eitri"] = { code = "room_eitri", label = "Eitri", area = "NPCRoomEitri" },
    ["Hermod"] = { code = "room_hermod", label = "Hermod", area = "NPCRoomHermod" },
    ["Tyr"] = { code = "room_tyr", label = "Tyr", area = "NPCRoomTyr" },
    ["Thor"] = { code = "room_thor", label = "Thor", area = "NPCRoomThor" },
    ["Mnemosyne"] = { code = "room_mnemosyne", label = "Mnemosyne", area = "NPCRoomMnemosyne" },
    ["FairyGeneral"] = { code = "room_fairygeneral", label = "Fairy General", area = "NPCRoomFairyGeneral" },
    ["Thrymr"] = { code = "room_thrymr", label = "Thrymr", area = "NPCRoomThrymr" },
    ["Gerd"] = { code = "room_gerd", label = "Gerd", area = "NPCRoomGerd" },
    ["Hydlit"] = { code = "room_hydlit", label = "Hydlit", area = "NPCRoomHydlit" },
    ["Nekhbet"] = { code = "room_nekhbet", label = "Nekhbet", area = "NPCRoomNekhbet" },
    ["NekhbetFlipped"] = { code = "room_nekhbetflipped", label = "Nekhbet Flip", area = "NPCRoomNekhbetFlipped" },
    ["Thoth"] = { code = "room_thoth", label = "Thoth", area = "NPCRoomThoth" },
    ["Nephthys"] = { code = "room_nephthys", label = "Nephthys", area = "NPCRoomNephthys" },
    ["Isis"] = { code = "room_isis", label = "Isis", area = "NPCRoomIsis" },
    ["HorusRa"] = { code = "room_horusra", label = "Horus / Ra", area = "NPCRoomHorusRa" },
    ["Aytum"] = { code = "room_aytum", label = "Aytum", area = "NPCRoomAytum" },
    ["Amen"] = { code = "room_amen", label = "Amen", area = "NPCRoomAmen" },
    ["Izanagi"] = { code = "room_izanagi", label = "Izanagi", area = "NPCRoomIzanagi" },
    ["AshGeen"] = { code = "room_ashgeen", label = "Ash Geen", area = "NPCRoomAshGeen" },
    ["Shitateruhime"] = { code = "room_shitateruhime", label = "Shitateruhime", area = "NPCRoomShitateruhime" },
    ["KamiMusubi"] = { code = "room_kamimusubi", label = "Kami-musubi", area = "NPCRoomKamiMusubi" },
    ["Amenotokotachi"] = { code = "room_amenotokotachi", label = "Amenotokotachi", area = "NPCRoomAmenotokotachi" },
    ["Eros"] = { code = "room_eros", label = "Eros", area = "NPCRoomEros" },
    ["Orpheus"] = { code = "room_orpheus", label = "Orpheus", area = "NPCRoomOrpheus" },
    ["Baphomet"] = { code = "room_baphomet", label = "Baphomet", area = "NPCRoomBaphomet" },
    ["Megarock"] = { code = "room_megarock", label = "Megarock", area = "NPCRoomMegarock" },
    ["Hermes"] = { code = "room_hermes", label = "Hermes", area = "NPCRoomHermes" },
    ["Hoenir"] = { code = "room_hoenir", label = "Hoenir", area = "NPCRoomHoenir" },
    ["BargainDuck"] = { code = "room_bargainduck", label = "Bargain Duck", area = "NPCRoomBargainDuck" },
    ["Bhaga"] = { code = "room_bhaga", label = "Bhaga", area = "NPCRoomBhaga" },
    ["Pushan"] = { code = "room_pushan", label = "Pushan", area = "NPCRoomPushan" },
    ["AtenRaB"] = { code = "room_atenrab", label = "Aten-Ra B", area = "NPCRoomAtenRaB" },
    ["AtenRaA"] = { code = "room_atenraa", label = "Aten-Ra A", area = "NPCRoomAtenRaA" },
    ["FairyLieutenant"] = { code = "room_fairylieutenant", label = "Fairy Lieut.", area = "NPCRoomFairyLieutenant" },
    ["Amunet"] = { code = "room_amunet", label = "Amunet", area = "NPCRoomAmunet" },
    ["Kero"] = { code = "room_kero", label = "Kero", area = "NPCRoomKero" },
    ["Set"] = { code = "room_set", label = "Set", area = "NPCRoomSet" },
    ["Nun"] = { code = "room_nun", label = "Nun", area = "NPCRoomNun" },
    ["Shennong"] = { code = "room_shennong", label = "Shennong", area = "NPCRoomShennong" },
    ["Pangu"] = { code = "room_pangu", label = "Pangu", area = "NPCRoomPangu" },
    ["Venum"] = { code = "room_venum", label = "Venum", area = "NPCRoomVenum" },
    ["Zhuanxu"] = { code = "room_zhuanxu", label = "Zhuanxu", area = "NPCRoomZhuanxu" },
    ["Fairylan"] = { code = "room_fairylan", label = "Fairylan", area = "NPCRoomFairylan" },
    ["Alcyoneus"] = { code = "room_alcyoneus", label = "Alcyoneus", area = "NPCRoomAlcyoneus" },
    ["Eurytus"] = { code = "room_eurytus", label = "Eurytus", area = "NPCRoomEurytus" },
    ["Porphyrion"] = { code = "room_porphyrion", label = "Porphyrion", area = "NPCRoomPorphyrion" },
    ["Ereshkigal"] = { code = "room_ereshkigal", label = "Ereshkigal", area = "NPCRoomEreshkigal" },
    ["Hades"] = { code = "room_hades", label = "Hades", area = "NPCRoomHades" },
    ["FairyCorporal"] = { code = "room_fairycorporal", label = "Fairy Corporal", area = "NPCRoomFairyCorporal" },
    ["Izanami"] = { code = "room_izanami", label = "Izanami", area = "NPCRoomIzanami" },
    ["Anubis"] = { code = "room_anubis", label = "Anubis", area = "NPCRoomAnubis" },
    ["Neti"] = { code = "room_neti", label = "Neti", area = "NPCRoomNeti" },
    ["Osiris"] = { code = "room_osiris", label = "Osiris", area = "NPCRoomOsiris" },
    ["Hiner"] = { code = "room_hiner", label = "Hiner", area = "NPCRoomHiner" },
    ["FreyjaL08"] = { code = "room_freyjal08", label = "Freya", area = "NPCRoomFreyjaL08" },
}

-- Room checks: AP location id -> rooms it sits in + its room Logic.
-- Used by lm2_npc while npc_entrances is on (replaces the World.json rule).
NPC_LOC_RULES = {
    [430183] = { rooms = { "AlsedanaGiltoriyo" }, logic = "IsDead(Vritra) or (GuardianKills(6) and CanReach(VoD))" }, -- Alsedana Item
    [430185] = { rooms = { "Xelpud" }, logic = "True" }, -- Xelpud Item
    [430187] = { rooms = { "FreyjaL08" }, logic = "True" }, -- Freyas Item
    [430190] = { rooms = { "Mulbruk" }, logic = "GuardianKills(4)" }, -- Mulbruk Item
    [430191] = { rooms = { "Osiris" }, logic = "True" }, -- Osiris Item
    [430192] = { rooms = { "Nebur" }, logic = "True" }, -- Nebur Shop 1
    [430193] = { rooms = { "Nebur" }, logic = "True" }, -- Nebur Shop 2
    [430194] = { rooms = { "Nebur" }, logic = "True" }, -- Nebur Shop 3
    [430195] = { rooms = { "Modro" }, logic = "True" }, -- Modro Shop 1
    [430196] = { rooms = { "Modro" }, logic = "True" }, -- Modro Shop 2
    [430197] = { rooms = { "Modro" }, logic = "True" }, -- Modro Shop 3
    [430198] = { rooms = { "Sidro" }, logic = "True" }, -- Sidro Shop 1
    [430199] = { rooms = { "Sidro" }, logic = "True" }, -- Sidro Shop 2
    [430200] = { rooms = { "Sidro" }, logic = "True" }, -- Sidro Shop 3
    [430201] = { rooms = { "Hiner" }, logic = "CanReach(Gate of Illusion) and HorizontalAttack" }, -- Hiner Shop 1
    [430202] = { rooms = { "Hiner" }, logic = "CanReach(Gate of Illusion) and HorizontalAttack" }, -- Hiner Shop 2
    [430203] = { rooms = { "Hiner" }, logic = "CanReach(Gate of Illusion) and HorizontalAttack" }, -- Hiner Shop 3
    [430204] = { rooms = { "Hiner" }, logic = "CanReach(Gate of Illusion) and HorizontalAttack and GuardianKills(3)" }, -- Hiner Shop 4
    [430205] = { rooms = { "Korobock" }, logic = "True" }, -- Korobock Shop 1
    [430206] = { rooms = { "Korobock" }, logic = "True" }, -- Korobock Shop 2
    [430207] = { rooms = { "Korobock" }, logic = "True" }, -- Korobock Shop 3
    [430208] = { rooms = { "Shuhoka" }, logic = "True" }, -- Shuhoka Shop 1
    [430209] = { rooms = { "Shuhoka" }, logic = "True" }, -- Shuhoka Shop 2
    [430210] = { rooms = { "Shuhoka" }, logic = "True" }, -- Shuhoka Shop 3
    [430211] = { rooms = { "Pym" }, logic = "True" }, -- Pym Shop 1
    [430212] = { rooms = { "Pym" }, logic = "True" }, -- Pym Shop 2
    [430213] = { rooms = { "Pym" }, logic = "True" }, -- Pym Shop 3
    [430214] = { rooms = { "BTK" }, logic = "True" }, -- BTK Shop 1
    [430215] = { rooms = { "BTK" }, logic = "True" }, -- BTK Shop 2
    [430216] = { rooms = { "BTK" }, logic = "True" }, -- BTK Shop 3
    [430217] = { rooms = { "Mino" }, logic = "True" }, -- Mino Shop 1
    [430218] = { rooms = { "Mino" }, logic = "True" }, -- Mino Shop 2
    [430219] = { rooms = { "Mino" }, logic = "True" }, -- Mino Shop 3
    [430220] = { rooms = { "BargainDuck" }, logic = "True" }, -- Bargain Duck Shop 1
    [430221] = { rooms = { "BargainDuck" }, logic = "True" }, -- Bargain Duck Shop 2
    [430222] = { rooms = { "BargainDuck" }, logic = "True" }, -- Bargain Duck Shop 3
    [430223] = { rooms = { "Venum" }, logic = "True" }, -- Venum Shop 1
    [430224] = { rooms = { "Venum" }, logic = "True" }, -- Venum Shop 2
    [430225] = { rooms = { "Venum" }, logic = "True" }, -- Venum Shop 3
    [430226] = { rooms = { "Peibalusa" }, logic = "True" }, -- Peibalusa Shop 1
    [430227] = { rooms = { "Peibalusa" }, logic = "True" }, -- Peibalusa Shop 2
    [430228] = { rooms = { "Peibalusa" }, logic = "True" }, -- Peibalusa Shop 3
    [430229] = { rooms = { "HiroRoderick" }, logic = "True" }, -- Hiro Roderick Shop 1
    [430230] = { rooms = { "HiroRoderick" }, logic = "True" }, -- Hiro Roderick Shop 2
    [430231] = { rooms = { "HiroRoderick" }, logic = "True" }, -- Hiro Roderick Shop 3
    [430232] = { rooms = { "Hydlit" }, logic = "True" }, -- Hydlit Shop 1
    [430233] = { rooms = { "Hydlit" }, logic = "True" }, -- Hydlit Shop 2
    [430234] = { rooms = { "Hydlit" }, logic = "True" }, -- Hydlit Shop 3
    [430235] = { rooms = { "Aytum" }, logic = "True" }, -- Aytum Shop 1
    [430236] = { rooms = { "Aytum" }, logic = "True" }, -- Aytum Shop 2
    [430237] = { rooms = { "Aytum" }, logic = "True" }, -- Aytum Shop 3
    [430238] = { rooms = { "Kero" }, logic = "True" }, -- Kero Shop 1
    [430239] = { rooms = { "Kero" }, logic = "True" }, -- Kero Shop 2
    [430240] = { rooms = { "Kero" }, logic = "True" }, -- Kero Shop 3
    [430241] = { rooms = { "AshGeen" }, logic = "True" }, -- Ash Geen Shop 1
    [430242] = { rooms = { "AshGeen" }, logic = "True" }, -- Ash Geen Shop 2
    [430243] = { rooms = { "AshGeen" }, logic = "True" }, -- Ash Geen Shop 3
    [430244] = { rooms = { "Fairylan" }, logic = "True" }, -- Fairylan Shop 1
    [430245] = { rooms = { "Fairylan" }, logic = "True" }, -- Fairylan Shop 2
    [430246] = { rooms = { "Fairylan" }, logic = "True" }, -- Fairylan Shop 3
    [430247] = { rooms = { "Megarock" }, logic = "True" }, -- Megarock Shop 1
    [430248] = { rooms = { "Megarock" }, logic = "True" }, -- Megarock Shop 2
    [430249] = { rooms = { "Megarock" }, logic = "True" }, -- Megarock Shop 3
    [432009] = { rooms = { "Sigyn" }, logic = "True" }, -- [ROY B-3] NPC Glossary (Sigyn)
    [432010] = { rooms = { "Vili" }, logic = "True" }, -- [ROY E-4] NPC Glossary (Vili)
    [432011] = { rooms = { "Ve" }, logic = "True" }, -- [ROY E-6] NPC Glossary (Ve)
    [432012] = { rooms = { "Korobock" }, logic = "True" }, -- [ROY C-5] NPC Glossary (Korobock)
    [432026] = { rooms = { "Voluspa" }, logic = "True" }, -- [ANN D-4] NPC Glossary (Voluspa)
    [432027] = { rooms = { "Pym" }, logic = "True" }, -- [ANN D-1] NPC Glossary (Pym)
    [432036] = { rooms = { "Kubera" }, logic = "True" }, -- [IB B-2] NPC Glossary (Kubera)
    [432037] = { rooms = { "Soma" }, logic = "True" }, -- [IB F-2] NPC Glossary (Soma)
    [432038] = { rooms = { "Yama" }, logic = "True" }, -- [IB E-6] NPC Glossary (Yama)
    [432039] = { rooms = { "Alviss" }, logic = "True" }, -- [IB G-7] NPC Glossary (Alviss)
    [432041] = { rooms = { "Peibalusa" }, logic = "True" }, -- [IB E-1] NPC Glossary (Peibalusa)
    [432042] = { rooms = { "HiroRoderick" }, logic = "True" }, -- [IB G-6] NPC Glossary (Hiro Roderick)
    [432052] = { rooms = { "Sinmara" }, logic = "True" }, -- [IT C-3] NPC Glossary (Sinmara)
    [432053] = { rooms = { "Modgud" }, logic = "True" }, -- [IT F-3] NPC Glossary (Modgud)
    [432054] = { rooms = { "Inanna" }, logic = "True" }, -- [IT F-3] NPC Glossary (Inanna)
    [432055] = { rooms = { "BTK" }, logic = "True" }, -- [IT A-1] NPC Glossary (Porque Item Shop)
    [432056] = { rooms = { "Mino" }, logic = "True" }, -- [IT C-4] NPC Glossary (Mino the Bomb Guy)
    [432064] = { rooms = { "Hermod" }, logic = "True" }, -- [DF D-4] NPC Glossary (Hermod)
    [432065] = { rooms = { "Brokkr" }, logic = "True" }, -- [DF A-3] NPC Glossary (Brokkr)
    [432066] = { rooms = { "Eitri" }, logic = "True" }, -- [DF A-3] NPC Glossary (Eitri)
    [432067] = { rooms = { "Tyr" }, logic = "True" }, -- [DF E-4] NPC Glossary (Tyr)
    [432068] = { rooms = { "Thor" }, logic = "True" }, -- [DF C-2] NPC Glossary (Thor)
    [432069] = { rooms = { "Shuhoka" }, logic = "True" }, -- [DF B-5] NPC Glossary (Shuhoka)
    [432082] = { rooms = { "Gerd" }, logic = "True" }, -- [SFG E-4] NPC Glossary (Gerd)
    [432083] = { rooms = { "Thrymr" }, logic = "True" }, -- [SFG D-5] NPC Glossary (Thrymr)
    [432084] = { rooms = { "Mnemosyne" }, logic = "True" }, -- [SFG B-4] NPC Glossary (Mnemosyne's Remains)
    [432085] = { rooms = { "Hydlit" }, logic = "True" }, -- [SFG A-5] NPC Glossary (Hydlit)
    [432086] = { rooms = { "FairyGeneral" }, logic = "True" }, -- [SFG C-4] NPC Glossary (Fairy Guild General)
    [432092] = { rooms = { "Amen" }, logic = "True" }, -- [GOTD B-2] NPC Glossary (Amen)
    [432093] = { rooms = { "Nekhbet", "NekhbetFlipped" }, logic = "True" }, -- [GOTD A-4] NPC Glossary (Nekhbet)
    [432094] = { rooms = { "Isis" }, logic = "True" }, -- [GOTD D-4] NPC Glossary (Isis)
    [432095] = { rooms = { "HorusRa" }, logic = "True" }, -- [GOTD E-5] NPC Glossary (Horus)
    [432096] = { rooms = { "Nephthys" }, logic = "True" }, -- [GOTD D-6] NPC Glossary (Nephthys)
    [432097] = { rooms = { "Thoth" }, logic = "True" }, -- [GOTD B-5] NPC Glossary (Thoth)
    [432098] = { rooms = { "Aytum" }, logic = "True" }, -- [GOTD B-3] NPC Glossary (Aytum)
    [432108] = { rooms = { "KamiMusubi" }, logic = "True" }, -- [TS D-1] NPC Glossary (Kami-musubi)
    [432109] = { rooms = { "Izanagi" }, logic = "True" }, -- [TS C-3] NPC Glossary (Izanagi)
    [432110] = { rooms = { "Shitateruhime" }, logic = "True" }, -- [TS D-7] NPC Glossary (Shitateruhime)
    [432111] = { rooms = { "Amenotokotachi" }, logic = "True" }, -- [TS D-6] NPC Glossary (Amenotokotachi)
    [432112] = { rooms = { "AshGeen" }, logic = "True" }, -- [TS C-4] NPC Glossary (Ash Geen)
    [432120] = { rooms = { "Hermes" }, logic = "True" }, -- [HL C-5] NPC Glossary (Hermes)
    [432121] = { rooms = { "Eros" }, logic = "True" }, -- [HL A-3] NPC Glossary (Eros)
    [432122] = { rooms = { "Orpheus" }, logic = "True" }, -- [HL A-2] NPC Glossary (Orpheus)
    [432123] = { rooms = { "Baphomet" }, logic = "True" }, -- [HL B-1] NPC Glossary (Baphomet)
    [432124] = { rooms = { "Megarock" }, logic = "True" }, -- [HL A-3] NPC Glossary (Megarock)
    [432134] = { rooms = { "Hoenir" }, logic = "True" }, -- [VAL A-3] NPC Glossary (Hoenir)
    [432136] = { rooms = { "Pushan" }, logic = "True" }, -- [VAL C-1] NPC Glossary (Pushan)
    [432137] = { rooms = { "Bhaga" }, logic = "True" }, -- [VAL A-4] NPC Glossary (Bhaga)
    [432138] = { rooms = { "BargainDuck" }, logic = "True" }, -- [VAL D-4] NPC Glossary (Bargain Duck)
    [432146] = { rooms = { "AtenRaB" }, logic = "IsDead(Aten Ra)" }, -- [DSLM C-6] Glossary after Aten-Ra Defeated
    [432147] = { rooms = { "Set" }, logic = "True" }, -- [DSLM B-5] NPC Glossary (Set)
    [432148] = { rooms = { "Amunet" }, logic = "True" }, -- [DSLM B-3] NPC Glossary (Amunet)
    [432149] = { rooms = { "Nun" }, logic = "True" }, -- [DSLM B-2] NPC Glossary (Nun)
    [432150] = { rooms = { "HorusRa" }, logic = "CanReach(DSLMMain) and PuzzleFinished(White Pedestals)" }, -- [GOTD E-5] NPC Glossary (Ra)
    [432151] = { rooms = { "Kero" }, logic = "True" }, -- [DSLM C-2] NPC Glossary (Kero)
    [432152] = { rooms = { "FairyLieutenant" }, logic = "True" }, -- [DSLM B-6] NPC Glossary (Fairy Guild Lieutenant)
    [432161] = { rooms = { "Pangu" }, logic = "True" }, -- [AC C-5] NPC Glossary (Pangu)
    [432162] = { rooms = { "Shennong" }, logic = "True" }, -- [AC A-4] NPC Glossary (Shennong)
    [432163] = { rooms = { "Zhuanxu" }, logic = "True" }, -- [AC D-5] NPC Glossary (Zhuanxu)
    [432164] = { rooms = { "Venum" }, logic = "True" }, -- [AC C-6] NPC Glossary (Venum)
    [432181] = { rooms = { "Eurytus" }, logic = "True" }, -- [HOM E-2] NPC Glossary (Eurytus)
    [432182] = { rooms = { "Porphyrion" }, logic = "True" }, -- [HOM B-4] NPC Glossary (Porphyrion)
    [432183] = { rooms = { "Alcyoneus" }, logic = "True" }, -- [HOM F-3] NPC Glossary (Alcyoneus)
    [432184] = { rooms = { "Fairylan" }, logic = "True" }, -- [HOM G-4] NPC Glossary (Fairylan)
    [432194] = { rooms = { "Ereshkigal" }, logic = "True" }, -- [EPG F-2] NPC Glossary (Ereshkigal)
    [432195] = { rooms = { "Hades" }, logic = "True" }, -- [EPG B-5] NPC Glossary (Hades)
    [432198] = { rooms = { "Izanami" }, logic = "True" }, -- [EPG C-7] NPC Glossary (Izanami)
    [432200] = { rooms = { "Neti" }, logic = "True" }, -- [EPD D-4] NPC Glossary (Neti)
    [432201] = { rooms = { "Anubis" }, logic = "True" }, -- [EPD E-5] NPC Glossary (Anubis)
    [432202] = { rooms = { "Osiris" }, logic = "True" }, -- [EPD E-5] NPC Glossary (Osiris)
    [432203] = { rooms = { "FairyCorporal" }, logic = "True" }, -- [EPG D-6] NPC Glossary (Fairy Guild Corporal)
    [432224] = { rooms = { "Sidro" }, logic = "Has(Ruins Encyclopedia)" }, -- [VOD E-4] NPC Glossary (Sidro)
    [432225] = { rooms = { "Modro" }, logic = "Has(Ruins Encyclopedia)" }, -- [VOD E-4] NPC Glossary (Modro)
    [432226] = { rooms = { "Hiner" }, logic = "Has(Ruins Encyclopedia) or (CanReach(Gate of Illusion) and HorizontalAttack and GuardianKills(3))" }, -- [GOG B-4] NPC Glossary (Hiner)
    [430009] = { pocket = "NPCPocketDSLMAmmitReward", logic = "IsDead(Ammit) and HorizontalAttack" }, -- Vessel Chest
    [430057] = { pocket = "NPCPocketITKimono", logic = "True" }, -- [IT F-3] Kimono Cowgirl Costume Chest
    [430071] = { pocket = "NPCPocketEPGLeft", logic = "Has(Key Fairy) and Has(Life Sigil) and PuzzleFinished(Garm Statue Puzzle)" }, -- Bomb Puzzle Reward
    [430099] = { pocket = "NPCPocketDSLMAmunet", logic = "(CanUse(Bomb) or (OutOfLogic and Has(Bomb))) and (Has(Feather) or CanWarp or CanReach(DSLMMain))" }, -- La Mulana Chest
    [430102] = { pocket = "NPCPocketRoYVili", logic = "True" }, -- Sacred Orb Chest RoY
    [430139] = { pocket = "NPCPocketEPGLeft", logic = "IsDead(Ratatoskr 4)" }, -- Ankh Jewel
    [430147] = { pocket = "NPCPocketDSLMAmunet", logic = "SkullCount(1) and HorizontalAttack and (Has(Feather) or CanWarp or (CanReach(DSLMMain) and (CanUse(Bomb) or (OutOfLogic and Has(Bomb)))))" }, -- Crystal Skull Chest DLM
    [430149] = { pocket = "NPCPocketHLCrystalSkull", logic = "Has(Feather)" }, -- Crystal Skull Chest HL
    [430150] = { pocket = "NPCPocketHoMAlcyoneus", logic = "Has(Death Sigil) and HorizontalAttack" }, -- Crystal Skull Chest HoM
    [430164] = { pocket = "NPCPocketEPGLeft", logic = "(CanUse(Bomb) or (OutOfLogic and Has(Bomb))) and Has(Snapshot)" }, -- Mother Mantra Mural
    [430425] = { pocket = "NPCPocketRoYVili", logic = "HorizontalAttack" }, -- [ROY E-4] First Room Coin Pot
    [430546] = { pocket = "NPCPocketSotFGSnowDrop", logic = "True" }, -- [SFG A-4] Left Snow Drop Coin Pot
    [430589] = { pocket = "NPCPocketHLAfterMegarock", logic = "HorizontalAttack" }, -- [HL A-2] After Megarock Item Pot
    [430592] = { pocket = "NPCPocketHLBelowMegarock", logic = "True" }, -- [HL A-3] Below Megarock Coin Pot
    [430608] = { pocket = "NPCPocketValhallaDuck", logic = "HorizontalAttack" }, -- [VAL D-4] Below Bargain Duck Coin Pot
    [430617] = { pocket = "NPCPocketDSLMStars", logic = "HorizontalAttack or Has(Feather)" }, -- [DSLM C-2] Left Ladder to Stars Coin Pot
    [430618] = { pocket = "NPCPocketDSLMStars", logic = "True" }, -- [DSLM C-2] Right Ladder to Stars Item Pot
    [430619] = { pocket = "NPCPocketDSLMKeroPot", logic = "True" }, -- [DSLM C-2] Kero Coin Pot
    [430620] = { pocket = "NPCPocketDSLMAmunet", logic = "HorizontalAttack" }, -- [DSLM B-3] Use Crystal Skull Item Pot
    [430621] = { pocket = "NPCPocketDSLMAtumPot", logic = "True" }, -- [DSLM C-3] Altar of Atum Item Pot
    [430636] = { pocket = "NPCPocketDSLMAmunet", logic = "(CanUse(Bomb) or (OutOfLogic and Has(Bomb))) and (Has(Feather) or CanWarp or CanReach(DSLMMain))" }, -- [DSLM B-3] Bombable Wall Coin Pot
    [430679] = { pocket = "NPCPocketEPGEreshkigal", logic = "(HorizontalAttack and CanWarp) or IsDead(Vidofnir)" }, -- [EPG F-2] Right of Prison Cells Coin Pot
    [430685] = { pocket = "NPCPocketEPGLeft", logic = "HorizontalAttack" }, -- [EPG C-5] Mantra Mural Item Pot
    [430687] = { pocket = "NPCPocketEPGLeft", logic = "PuzzleFinished(Garm Statue Puzzle)" }, -- [EPG B-6] Below Garm Statue Coin Pot
    [430688] = { pocket = "NPCPocketEPGLeft", logic = "PuzzleFinished(Garm Statue Puzzle)" }, -- [EPG C-6] Weapon Vault Upper Item Pot
    [430689] = { pocket = "NPCPocketEPGLeft", logic = "PuzzleFinished(Garm Statue Puzzle) and HorizontalAttack" }, -- [EPG C-6] Weapon Vault Lower Item Pot
    [432013] = { pocket = "NPCPocketSotFGMnemosyne", logic = "Has(Hand Scanner)" }, -- [SFG B-4] Glossary Behind Eye (Scan)
    [432229] = { pocket = "NPCPocketSotFGSnowDrop", logic = "True" }, -- [SFG A-4] Glossary at Left Snow Drop
}

-- Pocket events: EVENT_LOGIC key -> pocket + replacement reqs (tiers folded).
-- While npc_entrances is on, PuzzleFinished / IsDead / CanKill read
-- CanReach(pocket) and (logic) instead of the World.json rule.
NPC_POCKET_EVENTS = {
    ["ammit"] = { pocket = "NPCPocketDSLMStars", logic = "(Has(Pyramid Crystal) and Has(Silver Shield) and OrbCount(3) and (Has(Chain Whip) or Has(Knife) or Has(Axe) or Has(Katana) or (CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb))) or (CanUse(Chakram) or (OutOfLogic and Has(Chakram))) or (CanUse(Pistol) or (OutOfLogic and Has(Pistol))))) or (MinimalLogic and (Has(Pyramid Crystal) and (MeleeAttack or (CanUse(Earth Spear) or (OutOfLogic and Has(Earth Spear))) or (CanUse(Bomb) or (OutOfLogic and Has(Bomb))) or (CanUse(Chakram) or (OutOfLogic and Has(Chakram))) or (CanUse(Pistol) or (OutOfLogic and Has(Pistol))) or (((CanUse(Shuriken) or (OutOfLogic and Has(Shuriken))) or (CanUse(Rolling Shuriken) or (OutOfLogic and Has(Rolling Shuriken))) or (CanUse(Caltrops) or (OutOfLogic and Has(Caltrops)))) and Has(Ring)))))" },
    ["bergelmir"] = { pocket = "NPCPocketSotFGBergelmir", logic = "CanChant(Earth) and CanChant(Moon) and CanChant(Heaven)" },
    ["garm_statue_puzzle"] = { pocket = "NPCPocketEPGLeft", logic = "Has(Feather) and CanChant(Fire) and CanChant(Earth) and CanChant(Sun)" },
    ["ratatoskr_4"] = { pocket = "NPCPocketEPGLeft", logic = "(Has(Feather) and IsDead(Ratatoskr 3) and (((Has(Chain Whip) or Has(Axe)) and OrbCount(7)) or ((Has(Flail Whip) or Has(Katana)) and OrbCount(6)) or ((CanUse(Pistol) or (OutOfLogic and Has(Pistol))) and OrbCount(5)))) or (MinimalLogic and (Has(Feather) and IsDead(Ratatoskr 3)))" },
}

-- Enemy glossary rules while npc_entrances is on (pocket "EnemyGlossary"):
-- EnemyGlossary.json key -> the recomposed rule (lm2_npc key "eg:<ID>").
NPC_ENEMY_RULES = {
    ["enemyF11-3"] = "((CanReach(DSLMMain) and (True)) or (CanReach(DSLMTop) and (True)) or (CanReach(NPCPocketDSLMStars) and (HorizontalAttack)))", -- Enemy Glossary (Basilisk)
    ["enemyF11-4"] = "((CanReach(DSLMMain) and (True)) or (CanReach(TowerOfOannesLeftB) and (Has(Feather))) or (CanReach(NPCPocketDSLMStars) and (HorizontalAttack)))", -- Enemy Glossary (Scarabaeus)
}

-- Door triangle sections that host each room check (appended to LOCATION_MAPPING).
NPC_EXTRA_PATHS = {
    [430183] = { "@NPC Rooms/Alsedana Room/Alsedana's Item (Vritra)" },
    [430185] = { "@NPC Rooms/Xelpud Room/Xelpud's Item" },
    [430187] = { "@NPC Rooms/Freya Room/Freya's Item" },
    [430188] = { "@NPC Rooms/Fobos Room/Fobos' Inspiration" },
    [430189] = { "@NPC Rooms/Fobos Room/Fobos' Skull Check" },
    [430190] = { "@NPC Rooms/Mulbruk Room/Mulbruk's Item (4 Guardians)" },
    [430191] = { "@NPC Rooms/Osiris Room/Anubis Trials" },
    [430192] = { "@NPC Rooms/Nebur Room/Shop Slot 1" },
    [430193] = { "@NPC Rooms/Nebur Room/Shop Slot 2" },
    [430194] = { "@NPC Rooms/Nebur Room/Shop Slot 3" },
    [430195] = { "@NPC Rooms/Modro Room/Shop Slot 1" },
    [430196] = { "@NPC Rooms/Modro Room/Shop Slot 2" },
    [430197] = { "@NPC Rooms/Modro Room/Shop Slot 3" },
    [430198] = { "@NPC Rooms/Sidro Room/Shop Slot 1" },
    [430199] = { "@NPC Rooms/Sidro Room/Shop Slot 2" },
    [430200] = { "@NPC Rooms/Sidro Room/Shop Slot 3" },
    [430201] = { "@NPC Rooms/Hiner Room/Shop Slot 1" },
    [430202] = { "@NPC Rooms/Hiner Room/Shop Slot 2" },
    [430203] = { "@NPC Rooms/Hiner Room/Shop Slot 3" },
    [430204] = { "@NPC Rooms/Hiner Room/Shop Slot 4" },
    [430205] = { "@NPC Rooms/Korobock Room/Shop Slot 1" },
    [430206] = { "@NPC Rooms/Korobock Room/Shop Slot 2" },
    [430207] = { "@NPC Rooms/Korobock Room/Shop Slot 3" },
    [430208] = { "@NPC Rooms/Shuhoka Room/Shop Slot 1" },
    [430209] = { "@NPC Rooms/Shuhoka Room/Shop Slot 2" },
    [430210] = { "@NPC Rooms/Shuhoka Room/Shop Slot 3" },
    [430211] = { "@NPC Rooms/Pym Room/Shop Slot 1" },
    [430212] = { "@NPC Rooms/Pym Room/Shop Slot 2" },
    [430213] = { "@NPC Rooms/Pym Room/Shop Slot 3" },
    [430214] = { "@NPC Rooms/BTK Room/Shop Slot 1" },
    [430215] = { "@NPC Rooms/BTK Room/Shop Slot 2" },
    [430216] = { "@NPC Rooms/BTK Room/Shop Slot 3" },
    [430217] = { "@NPC Rooms/Mino Room/Shop Slot 1" },
    [430218] = { "@NPC Rooms/Mino Room/Shop Slot 2" },
    [430219] = { "@NPC Rooms/Mino Room/Shop Slot 3" },
    [430220] = { "@NPC Rooms/Bargain Duck Room/Shop Slot 1" },
    [430221] = { "@NPC Rooms/Bargain Duck Room/Shop Slot 2" },
    [430222] = { "@NPC Rooms/Bargain Duck Room/Shop Slot 3" },
    [430223] = { "@NPC Rooms/Venum Room/Shop Slot 1" },
    [430224] = { "@NPC Rooms/Venum Room/Shop Slot 2" },
    [430225] = { "@NPC Rooms/Venum Room/Shop Slot 3" },
    [430226] = { "@NPC Rooms/Peibalusa Room/Shop Slot 1" },
    [430227] = { "@NPC Rooms/Peibalusa Room/Shop Slot 2" },
    [430228] = { "@NPC Rooms/Peibalusa Room/Shop Slot 3" },
    [430229] = { "@NPC Rooms/Hiro Roderick Room/Shop Slot 1" },
    [430230] = { "@NPC Rooms/Hiro Roderick Room/Shop Slot 2" },
    [430231] = { "@NPC Rooms/Hiro Roderick Room/Shop Slot 3" },
    [430232] = { "@NPC Rooms/Hydlit Room/Shop Slot 1" },
    [430233] = { "@NPC Rooms/Hydlit Room/Shop Slot 2" },
    [430234] = { "@NPC Rooms/Hydlit Room/Shop Slot 3" },
    [430235] = { "@NPC Rooms/Aytum Room/Shop Slot 1" },
    [430236] = { "@NPC Rooms/Aytum Room/Shop Slot 2" },
    [430237] = { "@NPC Rooms/Aytum Room/Shop Slot 3" },
    [430238] = { "@NPC Rooms/Kero Room/Shop Slot 1" },
    [430239] = { "@NPC Rooms/Kero Room/Shop Slot 2" },
    [430240] = { "@NPC Rooms/Kero Room/Shop Slot 3" },
    [430241] = { "@NPC Rooms/Ash Geen Room/Shop Slot 1" },
    [430242] = { "@NPC Rooms/Ash Geen Room/Shop Slot 2" },
    [430243] = { "@NPC Rooms/Ash Geen Room/Shop Slot 3" },
    [430244] = { "@NPC Rooms/Fairylan Room/Shop Slot 1" },
    [430245] = { "@NPC Rooms/Fairylan Room/Shop Slot 2" },
    [430246] = { "@NPC Rooms/Fairylan Room/Shop Slot 3" },
    [430247] = { "@NPC Rooms/Megarock Room/Shop Slot 1" },
    [430248] = { "@NPC Rooms/Megarock Room/Shop Slot 2" },
    [430249] = { "@NPC Rooms/Megarock Room/Shop Slot 3" },
    [432009] = { "@NPC Rooms/Sigyn Room/NPC Glossary (Sigyn)" },
    [432010] = { "@NPC Rooms/Vili Room/NPC Glossary (Vili)" },
    [432011] = { "@NPC Rooms/Ve Room/NPC Glossary (Ve)" },
    [432012] = { "@NPC Rooms/Korobock Room/NPC Glossary (Korobock)" },
    [432026] = { "@NPC Rooms/Voluspa Room/NPC Glossary (Voluspa)" },
    [432027] = { "@NPC Rooms/Pym Room/NPC Glossary (Pym)" },
    [432036] = { "@NPC Rooms/Kubera Room/NPC Glossary (Kubera)" },
    [432037] = { "@NPC Rooms/Soma Room/NPC Glossary (Soma)" },
    [432038] = { "@NPC Rooms/Yama Room/NPC Glossary (Yama)" },
    [432039] = { "@NPC Rooms/Alviss Room/NPC Glossary (Alviss)" },
    [432041] = { "@NPC Rooms/Peibalusa Room/NPC Glossary (Peibalusa)" },
    [432042] = { "@NPC Rooms/Hiro Roderick Room/NPC Glossary (Hiro Roderick)" },
    [432043] = { "@NPC Rooms/Haja Room/NPC Glossary (Haja)" },
    [432052] = { "@NPC Rooms/Sinmara Room/NPC Glossary (Sinmara)" },
    [432053] = { "@NPC Rooms/Modgud Room/NPC Glossary (Modgud)" },
    [432054] = { "@NPC Rooms/Inanna Room/NPC Glossary (Inanna)" },
    [432055] = { "@NPC Rooms/BTK Room/NPC Glossary (Porque Item Shop)" },
    [432056] = { "@NPC Rooms/Mino Room/NPC Glossary (Mino the Bomb Guy)" },
    [432057] = { "@NPC Rooms/Enimul Room/NPC Glossary (Enimul)" },
    [432064] = { "@NPC Rooms/Hermod Room/NPC Glossary (Hermod)" },
    [432065] = { "@NPC Rooms/Brokkr Room/NPC Glossary (Brokkr)" },
    [432066] = { "@NPC Rooms/Eitri Room/NPC Glossary (Eitri)" },
    [432067] = { "@NPC Rooms/Tyr Room/NPC Glossary (Tyr)" },
    [432068] = { "@NPC Rooms/Thor Room/NPC Glossary (Thor)" },
    [432069] = { "@NPC Rooms/Shuhoka Room/NPC Glossary (Shuhoka)" },
    [432082] = { "@NPC Rooms/Gerd Room/NPC Glossary (Gerd)" },
    [432083] = { "@NPC Rooms/Thrymr Room/NPC Glossary (Thrymr)" },
    [432084] = { "@NPC Rooms/Mnemosyne Room/NPC Glossary (Mnemosyne's Remains)" },
    [432085] = { "@NPC Rooms/Hydlit Room/NPC Glossary (Hydlit)" },
    [432086] = { "@NPC Rooms/Fairy General Room/NPC Glossary (Fairy Guild General)" },
    [432092] = { "@NPC Rooms/Amen Room/NPC Glossary (Amen)" },
    [432093] = { "@NPC Rooms/Nekhbet Room/NPC Glossary (Nekhbet)", "@NPC Rooms/Nekhbet Flip Room/NPC Glossary (Nekhbet)" },
    [432094] = { "@NPC Rooms/Isis Room/NPC Glossary (Isis)" },
    [432095] = { "@NPC Rooms/Horus / Ra Room/NPC Glossary (Horus)" },
    [432096] = { "@NPC Rooms/Nephthys Room/NPC Glossary (Nephthys)" },
    [432097] = { "@NPC Rooms/Thoth Room/NPC Glossary (Thoth)" },
    [432098] = { "@NPC Rooms/Aytum Room/NPC Glossary (Aytum)" },
    [432108] = { "@NPC Rooms/Kami-musubi Room/NPC Glossary (Kami-musubi)" },
    [432109] = { "@NPC Rooms/Izanagi Room/NPC Glossary (Izanagi)" },
    [432110] = { "@NPC Rooms/Shitateruhime Room/NPC Glossary (Shitateruhime)" },
    [432111] = { "@NPC Rooms/Amenotokotachi Room/NPC Glossary (Amenotokotachi)" },
    [432112] = { "@NPC Rooms/Ash Geen Room/NPC Glossary (Ash Geen)" },
    [432120] = { "@NPC Rooms/Hermes Room/NPC Glossary (Hermes)" },
    [432121] = { "@NPC Rooms/Eros Room/NPC Glossary (Eros)" },
    [432122] = { "@NPC Rooms/Orpheus Room/NPC Glossary (Orpheus)" },
    [432123] = { "@NPC Rooms/Baphomet Room/NPC Glossary (Baphomet)" },
    [432124] = { "@NPC Rooms/Megarock Room/NPC Glossary (Megarock)" },
    [432134] = { "@NPC Rooms/Hoenir Room/NPC Glossary (Hoenir)" },
    [432135] = { "@NPC Rooms/Brihaspathi Room/NPC Glossary (Brihaspathi)" },
    [432136] = { "@NPC Rooms/Pushan Room/NPC Glossary (Pushan)" },
    [432137] = { "@NPC Rooms/Bhaga Room/NPC Glossary (Bhaga)" },
    [432138] = { "@NPC Rooms/Bargain Duck Room/NPC Glossary (Bargain Duck)" },
    [432146] = { "@NPC Rooms/Aten-Ra B Room/Glossary after Aten-Ra Defeated" },
    [432147] = { "@NPC Rooms/Set Room/NPC Glossary (Set)" },
    [432148] = { "@NPC Rooms/Amunet Room/NPC Glossary (Amunet)" },
    [432149] = { "@NPC Rooms/Nun Room/NPC Glossary (Nun)" },
    [432150] = { "@NPC Rooms/Horus / Ra Room/NPC Glossary (Ra)" },
    [432151] = { "@NPC Rooms/Kero Room/NPC Glossary (Kero)" },
    [432152] = { "@NPC Rooms/Fairy Lieut. Room/NPC Glossary (Fairy Guild Lieutenant)" },
    [432161] = { "@NPC Rooms/Pangu Room/NPC Glossary (Pangu)" },
    [432162] = { "@NPC Rooms/Shennong Room/NPC Glossary (Shennong)" },
    [432163] = { "@NPC Rooms/Zhuanxu Room/NPC Glossary (Zhuanxu)" },
    [432164] = { "@NPC Rooms/Venum Room/NPC Glossary (Venum)" },
    [432165] = { "@NPC Rooms/Sykick Room/NPC Glossary (Sykick)" },
    [432181] = { "@NPC Rooms/Eurytus Room/NPC Glossary (Eurytus)" },
    [432182] = { "@NPC Rooms/Porphyrion Room/NPC Glossary (Porphyrion)" },
    [432183] = { "@NPC Rooms/Alcyoneus Room/NPC Glossary (Alcyoneus)" },
    [432184] = { "@NPC Rooms/Fairylan Room/NPC Glossary (Fairylan)" },
    [432194] = { "@NPC Rooms/Ereshkigal Room/NPC Glossary (Ereshkigal)" },
    [432195] = { "@NPC Rooms/Hades Room/NPC Glossary (Hades)" },
    [432198] = { "@NPC Rooms/Izanami Room/NPC Glossary (Izanami)" },
    [432200] = { "@NPC Rooms/Neti Room/NPC Glossary (Neti)" },
    [432201] = { "@NPC Rooms/Anubis Room/NPC Glossary (Anubis)" },
    [432202] = { "@NPC Rooms/Osiris Room/NPC Glossary (Osiris)" },
    [432203] = { "@NPC Rooms/Fairy Corporal Room/NPC Glossary (Fairy Guild Corporal)" },
    [432224] = { "@NPC Rooms/Sidro Room/NPC Glossary (Sidro)" },
    [432225] = { "@NPC Rooms/Modro Room/NPC Glossary (Modro)" },
    [432226] = { "@NPC Rooms/Hiner Room/NPC Glossary (Hiner)" },
}

-- ExitID enum name -> int (ids.py), for npc_door_map / datastorage tokens.
NPC_EXIT_NAME_TO_ID = {
    ["fLLeft"] = 1,
    ["fL02Left"] = 2,
    ["fP00Left"] = 3,
    ["fP02Left"] = 4,
    ["f01Right"] = 5,
    ["f03Right"] = 6,
    ["fL08Right"] = 7,
    ["fP00Right"] = 8,
    ["f00Down"] = 9,
    ["f01Down"] = 10,
    ["f02Down"] = 11,
    ["f03Down1"] = 12,
    ["f03Down2"] = 13,
    ["f03Down3"] = 14,
    ["fLDown"] = 15,
    ["f02Up"] = 16,
    ["f03Up"] = 17,
    ["f04Up"] = 18,
    ["f04Up2"] = 19,
    ["f04Up3"] = 20,
    ["fL02Up"] = 21,
    ["fL05Up"] = 22,
    ["f00GateY0"] = 23,
    ["f00GateYA"] = 24,
    ["f00GateYB"] = 25,
    ["f00GateYC"] = 26,
    ["f02GateYA"] = 27,
    ["f03GateYC"] = 28,
    ["f04GateYB"] = 29,
    ["f05GateP1"] = 30,
    ["f06GateP0"] = 31,
    ["f06_2GateP0"] = 32,
    ["f07GateP0"] = 33,
    ["f08GateP0"] = 34,
    ["f09GateP0"] = 35,
    ["f10GateP0"] = 36,
    ["f11GateP0"] = 37,
    ["f12GateP0"] = 38,
    ["f13GateP0"] = 39,
    ["fLGate"] = 40,
    ["fL11GateY0"] = 41,
    ["fL11GateN"] = 42,
    ["f00GateN1"] = 43,
    ["f02GateN2"] = 44,
    ["f03GateN3"] = 45,
    ["f03GateN4"] = 46,
    ["f03GateN9"] = 47,
    ["f04GateN5"] = 48,
    ["f04GateN6"] = 49,
    ["f05GateN1"] = 50,
    ["f06GateN2"] = 51,
    ["f06GateN7"] = 52,
    ["f07GateN3"] = 53,
    ["f08GateN4"] = 54,
    ["f08GateN8"] = 55,
    ["f09GateN5"] = 56,
    ["f10GateN7"] = 57,
    ["f12GateN8"] = 58,
    ["f13GateN9"] = 59,
    ["f14GateN6"] = 60,
    ["fStart"] = 61,
    ["f01Start"] = 62,
    ["f02Bifrost"] = 63,
    ["f03In"] = 64,
    ["f03GateP0"] = 65,
    ["f03GateP1"] = 66,
    ["f08Neck"] = 67,
    ["f09In"] = 68,
    ["f11Pyramid"] = 69,
    ["fNibiru"] = 70,
    ["fP01Left"] = 71,
    ["fP01Right"] = 72,
    ["fLUp"] = 73,
    ["fL04Down"] = 74,
    ["fL04Up"] = 75,
    ["fEx1Down"] = 76,
    ["fEx1_Lout"] = 77,
    ["fEx1_L0"] = 78,
    ["fEx1_L1"] = 79,
    ["fEx1_L2"] = 80,
    ["fEx1_L3"] = 81,
    ["fEx1_L4"] = 82,
    ["fEx1_L5"] = 83,
    ["fEx1_R"] = 84,
    ["fEx1_Rout"] = 85,
    ["fEx1_Rout2"] = 86,
    ["fEx2_Lout"] = 87,
    ["fEx2_L0"] = 88,
    ["fEx2_L1"] = 89,
    ["fEx2_L2"] = 90,
    ["fEx2_L3"] = 91,
    ["fEx2_L4"] = 92,
    ["fEx2_L5"] = 93,
    ["fEx2_R"] = 94,
    ["fEx2_Rout"] = 95,
    ["fEx2_Rout2"] = 96,
}

-- Not shuffled; shown in the NPC Doors tab only.
NPC_FIXED_CODES = {
    "npcfixed_fobos",
    "npcfixed_haja",
    "npcfixed_enimul",
    "npcfixed_brihaspathi",
    "npcfixed_sykick",
}

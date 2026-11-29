std = "lua51"
max_line_length = 110

-- Was der Client von WoW Forever dem Addon bereitstellt.
read_globals = {
    "C_AddOns",
    "C_EquipmentSet",
    "CreateFrame",
    "CreateSimpleTextureMarkup",
    "GetLocale",
    "Settings",
    "SlashCmdList",
    "SortEquipmentSetIDs",
    "DUAL_SPEC_PRIMARY",
    "DUAL_SPEC_SECONDARY",
}

-- Was das Addon selbst global anlegt: die gespeicherten Variablen aus der
-- TOC-Datei, die Funktion für das Addon-Fach und den Slash-Befehl.
globals = {
    "SpecSetsCharDB",
    "SpecSets_OpenSettings",
    "SLASH_SPECSETS1",
}

-- Der Smoke-Test baut die Namen des Clients nach und muss sie deshalb setzen.
files["tests/smoke.lua"] = {
    allow_defined_top = true,
    ignore = { "121", "122", "131" },
}

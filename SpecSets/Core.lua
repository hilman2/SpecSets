-- Copyright (c) 2026 Manuel Hilgert <hilman2@gmail.com>

local addonName, ns = ...
local L = ns.L

-- Liefert die Zuordnung des Spielers aus den gespeicherten Variablen des
-- Charakters: eine Tabelle Skillungsgruppe -> Name des Sets. Die Gruppe ist
-- die Nummer aus C_SpecializationInfo.GetActiveSpecGroup, 1 für die primäre
-- und 2 für die sekundäre Skillung.
--
-- Gespeichert wird der Name des Sets und nicht seine ID. Ob das Spiel die ID
-- eines gelöschten Sets neu vergibt, ist nicht geprüft. Am Namen hängt die
-- Zuordnung in jedem Fall an dem Set, das der Spieler meint.
local function Assignments()
    SpecSetsCharDB = SpecSetsCharDB or {}
    SpecSetsCharDB.sets = SpecSetsCharDB.sets or {}
    return SpecSetsCharDB.sets
end

-- Liefert den Namen des Sets, das der Skillungsgruppe zugeordnet ist, oder
-- nil, wenn ihr keines zugeordnet ist.
function ns.AssignedSet(group)
    return Assignments()[group]
end

-- Ordnet der Skillungsgruppe das Set dieses Namens zu. Mit setName = nil
-- wird die Zuordnung aufgehoben.
function ns.Assign(group, setName)
    Assignments()[group] = setName
end

-- Listet die Sets des Charakters in der Reihenfolge des Ausrüstungsmanagers.
--
-- Rückgabe: eine Liste von Tabellen:
--   name (string): der Name des Sets.
--   icon (number): das Symbol des Sets als Datei-ID.
function ns.Sets()
    local sets = {}
    for _, setID in ipairs(SortEquipmentSetIDs(C_EquipmentSet.GetEquipmentSetIDs())) do
        local name, icon = C_EquipmentSet.GetEquipmentSetInfo(setID)
        if name then
            sets[#sets + 1] = { name = name, icon = icon }
        end
    end
    return sets
end

local function Announce(text)
    print("|cffd4a637" .. C_AddOns.GetAddOnMetadata(addonName, "Title") .. ":|r " .. text)
end

-- Legt das Set an, das der Skillungsgruppe zugeordnet ist. Ohne Zuordnung
-- passiert nichts. Geht es nicht, steht der Grund im Chat.
local function EquipFor(group)
    local setName = ns.AssignedSet(group)
    if not setName then
        return
    end
    local setID = C_EquipmentSet.GetEquipmentSetID(setName)
    if not setID then
        Announce(L.MISSING:format(setName))
        return
    end
    local _, _, _, isEquipped = C_EquipmentSet.GetEquipmentSetInfo(setID)
    if isEquipped then
        return
    end
    if not C_EquipmentSet.UseEquipmentSet(setID) then
        Announce(L.FAILED:format(setName))
    end
end

local listener = CreateFrame("Frame")
listener:RegisterEvent("ACTIVE_TALENT_GROUP_CHANGED")
listener:SetScript("OnEvent", function(_, _, current, previous)
    -- Das Event nennt die neue und die alte Skillungsgruppe. Angelegt wird
    -- nur, wenn der Spieler wirklich gewechselt hat.
    if current ~= previous then
        EquipFor(current)
    end
end)

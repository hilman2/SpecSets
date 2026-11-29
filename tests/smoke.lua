-- Copyright (c) 2026 Manuel Hilgert <hilman2@gmail.com>

-- Smoke-Test: lädt das Addon gegen eine nachgebaute Spiel-API und prüft für
-- den Hauptpfad, was die Einstellungsseite zeigt und welches Set beim
-- Wechsel der Skillung angelegt wird. Aufruf aus dem Projektroot:
--   lua5.1 tests/smoke.lua

-- Die Sets des Charakters in der Reihenfolge des Ausrüstungsmanagers. Die ID
-- eines Sets ist seine Stelle in dieser Liste.
local sets = { { name = "Tank" }, { name = "Heal" } }

-- Was das Addon anlegen ließ und was es in den Chat schrieb.
local used, messages = {}, {}
-- Was UseEquipmentSet dem Addon antwortet.
local useSucceeds = true

DUAL_SPEC_PRIMARY, DUAL_SPEC_SECONDARY = "Primär", "Sekundär"

local realPrint = print
function print(text)
    messages[#messages + 1] = (text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""))
end

function GetLocale()
    return "deDE"
end

C_AddOns = {
    GetAddOnMetadata = function()
        return "Spec Sets"
    end,
}

C_EquipmentSet = {
    GetEquipmentSetIDs = function()
        local ids = {}
        for i in ipairs(sets) do
            ids[i] = i
        end
        return ids
    end,
    GetEquipmentSetInfo = function(setID)
        return sets[setID].name, 1000 + setID, setID, sets[setID].equipped or false
    end,
    GetEquipmentSetID = function(name)
        for i, set in ipairs(sets) do
            if set.name == name then
                return i
            end
        end
    end,
    UseEquipmentSet = function(setID)
        used[#used + 1] = sets[setID].name
        return useSucceeds
    end,
}

function SortEquipmentSetIDs(ids)
    return ids
end

function CreateSimpleTextureMarkup(file)
    return "<" .. file .. ">"
end

-- Ein Rahmen des Addons: merkt sich Text, Haken, Sichtbarkeit und Skripte und
-- nimmt alles andere stillschweigend hin.
local function NewWidget()
    local widget = { shown = true, scripts = {} }
    local function ignore() end
    widget.SetPoint, widget.SetJustifyH = ignore, ignore
    widget.SetFontObject, widget.RegisterEvent = ignore, ignore
    function widget:SetText(text)
        self.text = text
    end
    function widget:SetShown(shown)
        self.shown = shown
    end
    function widget:Show()
        self.shown = true
    end
    function widget:Hide()
        self.shown = false
    end
    function widget:IsShown()
        return self.shown
    end
    function widget:SetChecked(checked)
        self.checked = checked
    end
    function widget:GetChecked()
        return self.checked
    end
    function widget:SetScript(name, script)
        self.scripts[name] = script
    end
    function widget.CreateFontString()
        return NewWidget()
    end
    return widget
end

-- frames sind die Rahmen des Addons in der Reihenfolge, in der es sie anlegt,
-- checks die Checkboxen der Einstellungsseite.
local frames, checks = {}, {}
function CreateFrame(frameType)
    local widget = NewWidget()
    if frameType == "CheckButton" then
        widget.Text = NewWidget()
        checks[#checks + 1] = widget
    else
        frames[#frames + 1] = widget
    end
    return widget
end

local settingsPanel, openedCategory
Settings = {
    RegisterCanvasLayoutCategory = function(frame, name)
        settingsPanel = frame
        return {
            GetID = function()
                return name
            end,
        }
    end,
    RegisterAddOnCategory = function() end,
    OpenToCategory = function(id)
        openedCategory = id
    end,
}
SlashCmdList = {}

local ns = {}
for _, file in ipairs({ "Locales.lua", "Core.lua", "Settings.lua" }) do
    assert(loadfile("SpecSets/" .. file))("SpecSets", ns)
end

local failures = 0
local function Check(what, got, want)
    if got ~= want then
        failures = failures + 1
        realPrint("FEHLER: " .. what .. "\n--- erwartet\n" .. want .. "\n--- erhalten\n" .. got .. "\n")
    end
end

-- Beschreibt die sichtbaren Checkboxen der Einstellungsseite, eine je Zeile.
-- Das Addon legt erst die der primären, dann die der sekundären Skillung an.
local function Checkboxes()
    local out = {}
    for _, check in ipairs(checks) do
        if check.shown then
            out[#out + 1] = (check.checked and "[x] " or "[ ] ") .. check.Text.text
        end
    end
    return table.concat(out, "\n")
end

-- Meldet dem Addon einen Wechsel der Skillungsgruppe und liefert, was es
-- daraufhin anlegen ließ und in den Chat schrieb.
local listener = frames[1]
local function Switch(current, previous)
    used, messages = {}, {}
    listener.scripts.OnEvent(listener, "ACTIVE_TALENT_GROUP_CHANGED", current, previous)
    return table.concat(used, ",") .. " / " .. table.concat(messages, ",")
end

settingsPanel.scripts.OnShow(settingsPanel)
Check("Einstellungen ohne Zuordnung", Checkboxes(),
    "[x] Kein Set\n[ ] <1001> Tank\n[ ] <1002> Heal\n[x] Kein Set\n[ ] <1001> Tank\n[ ] <1002> Heal")
Check("Wechsel ohne Zuordnung", Switch(2, 1), " / ")

-- Der Spieler ordnet der primären Skillung Tank und der sekundären Heal zu.
-- Ein Klick schaltet im Spiel zuerst den Haken um und ruft dann OnClick.
checks[2].checked = true
checks[2].scripts.OnClick(checks[2])
checks[6].checked = true
checks[6].scripts.OnClick(checks[6])
Check("Einstellungen nach der Zuordnung", Checkboxes(),
    "[ ] Kein Set\n[x] <1001> Tank\n[ ] <1002> Heal\n[ ] Kein Set\n[ ] <1001> Tank\n[x] <1002> Heal")

Check("Wechsel auf die sekundäre Skillung", Switch(2, 1), "Heal / ")
Check("Wechsel auf die primäre Skillung", Switch(1, 2), "Tank / ")
Check("Event ohne Wechsel", Switch(2, 2), " / ")

sets[2].equipped = true
Check("Set ist schon angelegt", Switch(2, 1), " / ")
sets[2].equipped = false

useSucceeds = false
Check("Anlegen scheitert", Switch(2, 1), "Heal / Spec Sets: Das Set \"Heal\" konnte nicht angelegt werden.")
useSucceeds = true

-- Ein zweiter Klick auf die angehakte Zeile lässt die Zuordnung stehen.
checks[6].checked = false
checks[6].scripts.OnClick(checks[6])
Check("Klick auf die angehakte Zeile", Checkboxes(),
    "[ ] Kein Set\n[x] <1001> Tank\n[ ] <1002> Heal\n[ ] Kein Set\n[ ] <1001> Tank\n[x] <1002> Heal")

-- Der Spieler löscht das Set Heal.
sets[2] = nil
Check("Zugeordnetes Set gibt es nicht mehr", Switch(2, 1),
    " / Spec Sets: Das Set \"Heal\" gibt es nicht mehr.")
settingsPanel.scripts.OnShow(settingsPanel)
Check("Einstellungen nach dem Löschen eines Sets", Checkboxes(),
    "[ ] Kein Set\n[x] <1001> Tank\n[ ] Kein Set\n[ ] <1001> Tank")

-- "Kein Set" hebt die Zuordnung auf.
checks[1].checked = true
checks[1].scripts.OnClick(checks[1])
Check("Wechsel nach aufgehobener Zuordnung", Switch(1, 2), " / ")

SlashCmdList.SPECSETS("")
Check("Slash-Befehl öffnet die Einstellungsseite", tostring(openedCategory), "Spec Sets")

if failures > 0 then
    os.exit(1)
end
realPrint("smoke: ok")

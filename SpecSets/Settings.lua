-- Copyright (c) 2026 Manuel Hilgert <hilman2@gmail.com>

-- Die Seite des Addons in den Einstellungen des Spiels: je Skillung eine
-- Spalte mit den Sets des Charakters. In jeder Spalte ist genau eine Zeile
-- angehakt, das zugeordnete Set oder "Kein Set".

local addonName, ns = ...
local L = ns.L

local title = C_AddOns.GetAddOnMetadata(addonName, "Title")

-- Abstand zwischen den linken Rändern der beiden Spalten.
local COLUMN_WIDTH = 280

-- Die Seite wird versteckt angelegt, weil ihr Inhalt in OnShow entsteht. Bei
-- einem Rahmen, der beim Registrieren schon sichtbar war, blieb die Seite auf
-- Forever beim ersten Öffnen leer. Das ist eine Beobachtung aus den Notizen
-- des Addons ForeverPlusPlus (docs/forever-api.md), hier nicht nachgestellt.
local panel = CreateFrame("Frame")
panel:Hide()

local heading = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
heading:SetPoint("TOPLEFT", 16, -16)
heading:SetText(title)

local intro = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
intro:SetPoint("TOPLEFT", heading, "BOTTOMLEFT", 0, -8)
intro:SetPoint("RIGHT", -16, 0)
intro:SetJustifyH("LEFT")
intro:SetText(L.INTRO)

local noSets = panel:CreateFontString(nil, "ARTWORK", "GameFontDisable")
noSets:SetPoint("TOPLEFT", intro, "BOTTOMLEFT", 0, -16)
noSets:SetText(L.NO_SETS)

-- Je Skillungsgruppe eine Spalte: ihre Überschrift und ihre Checkboxen von
-- oben nach unten. Der Index ist die Nummer der Gruppe, 1 für die primäre
-- und 2 für die sekundäre Skillung.
local columns = {}
for group, label in ipairs({ DUAL_SPEC_PRIMARY, DUAL_SPEC_SECONDARY }) do
    local header = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    header:SetPoint("TOPLEFT", intro, "BOTTOMLEFT", (group - 1) * COLUMN_WIDTH, -20)
    header:SetText(label)
    columns[group] = { header = header, checks = {} }
end

local Refresh

local function AcquireCheck(group, index)
    local column = columns[group]
    local check = column.checks[index]
    if not check then
        check = CreateFrame("CheckButton", nil, panel, "UICheckButtonTemplate")
        if index == 1 then
            check:SetPoint("TOPLEFT", column.header, "BOTTOMLEFT", -4, -6)
        else
            check:SetPoint("TOPLEFT", column.checks[index - 1], "BOTTOMLEFT", 0, 0)
        end
        check.Text:SetFontObject("GameFontHighlight")
        check:SetScript("OnClick", function(self)
            ns.Assign(group, self.setName)
            -- Die Checkboxen einer Spalte schließen einander aus. Refresh
            -- setzt die Haken der ganzen Spalte nach der neuen Zuordnung,
            -- auch den der Zeile, die der Klick gerade umgeschaltet hat.
            Refresh()
        end)
        column.checks[index] = check
    end
    return check
end

-- Bringt beide Spalten auf den Stand der Sets und der Zuordnung. Sets können
-- dazukommen, wegfallen und umbenannt werden, während das Spiel läuft. Die
-- Seite wird deshalb bei jedem Öffnen neu befüllt und nicht einmal beim
-- Laden.
function Refresh()
    local sets = ns.Sets()
    noSets:SetShown(#sets == 0)
    -- Die erste Zeile jeder Spalte ist "Kein Set", danach folgt eine je Set.
    -- Ohne Sets bleibt die Spalte ganz leer.
    local rows = #sets > 0 and #sets + 1 or 0
    for group, column in ipairs(columns) do
        local assigned = ns.AssignedSet(group)
        column.header:SetShown(rows > 0)
        for index = 1, rows do
            local set = sets[index - 1]
            local check = AcquireCheck(group, index)
            check.setName = set and set.name
            if set then
                check.Text:SetText(CreateSimpleTextureMarkup(set.icon, 20, 20) .. " " .. set.name)
            else
                check.Text:SetText(L.NONE)
            end
            check:SetChecked(check.setName == assigned)
            check:Show()
        end
        for index = rows + 1, #column.checks do
            column.checks[index]:Hide()
        end
    end
end

panel:SetScript("OnShow", Refresh)
panel:SetScript("OnEvent", function(self)
    if self:IsShown() then
        Refresh()
    end
end)
panel:RegisterEvent("EQUIPMENT_SETS_CHANGED")

local category = Settings.RegisterCanvasLayoutCategory(panel, title)
Settings.RegisterAddOnCategory(category)

-- Öffnet die Einstellungsseite. Die TOC-Datei nennt die Funktion als
-- AddonCompartmentFunc, das Spiel ruft sie also bei einem Klick auf den
-- Eintrag des Addons im Addon-Fach an der Minikarte auf.
function SpecSets_OpenSettings()
    Settings.OpenToCategory(category:GetID())
end

SLASH_SPECSETS1 = "/specsets"
SlashCmdList.SPECSETS = SpecSets_OpenSettings

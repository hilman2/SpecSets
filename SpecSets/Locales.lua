-- Copyright (c) 2026 Manuel Hilgert <hilman2@gmail.com>

local _, ns = ...

-- Nur die eigenen Texte stehen hier. Die Namen der beiden Skillungen kommen
-- aus den Textkonstanten des Spiels.
local L = {
    INTRO = "Choose the equipment set to put on when you switch to a talent spec.",
    NONE = "No set",
    NO_SETS = "This character has no equipment sets.",
    MISSING = "The set \"%s\" no longer exists.",
    FAILED = "The set \"%s\" could not be equipped.",
}

if GetLocale() == "deDE" then
    L.INTRO = "Wähle das Ausrüstungsset, das beim Wechsel auf eine Skillung angelegt wird."
    L.NONE = "Kein Set"
    L.NO_SETS = "Dieser Charakter hat keine Ausrüstungssets."
    L.MISSING = "Das Set \"%s\" gibt es nicht mehr."
    L.FAILED = "Das Set \"%s\" konnte nicht angelegt werden."
end

ns.L = L

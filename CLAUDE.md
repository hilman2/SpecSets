# Spec Sets

Addon für World of Warcraft: Forever (Client 1.60.1, Interface 16001). Beim Wechsel zwischen primärer und sekundärer Skillung legt es das Ausrüstungsset an, das der Spieler der Skillung zugeordnet hat. GitHub-Repo: `hilman2/SpecSets`. Schwesterprojekt mit demselben Aufbau: `hilman2/SetCompare` (lokal `~/.t3/projects/wow-forever-compare-stats`).

## Status
Alpha (vor 1.0): nur Smoke-Tests (Sekunden), keine Rückwärtskompatibilität. Regeln siehe globale CLAUDE.md.

## Befehle
- Schnell: `just fast` (luacheck, dann `tests/smoke.lua`; unter 1 s)
- Paket: `just package` baut `dist/SpecSets-<Version>-forever.zip`
- Icon: `just icon` rendert `assets/icon.svg` nach `SpecSets/icon.tga` (braucht `uv`). Nach jeder Änderung am SVG laufen lassen und die TGA mit committen.
- Voraussetzungen: `lua5.1`, `luacheck` (apt: `lua5.1`, `lua-check`), `zip`
- Am PR läuft der Check `Tests` (`.github/workflows/tests.yml`). Er ruft `just fast` auf.
- Release: Version in der `.toc` erhöhen, Tag `v<Version>` setzen, `just package`, das Archiv an das GitHub-Release hängen. WowUp installiert aus dem neuesten Release das Archiv, dessen Name auf `-forever.zip` endet.

## Struktur
- `SpecSets/`: das Addon, so wie es nach `Interface/AddOns` kommt. Der Ordner heißt wie die `.toc`, sonst lädt der Client es nicht.
  - `Core.lua`: führt die Zuordnung Skillungsgruppe -> Setname (`SpecSetsCharDB`, je Charakter) und legt bei `ACTIVE_TALENT_GROUP_CHANGED` das Set an.
  - `Settings.lua`: die Seite in den Einstellungen des Spiels mit einer Spalte je Skillung, dazu `/specsets` und der Eintrag im Addon-Fach.
  - `Locales.lua`: die eigenen Texte, Englisch und Deutsch.
  - `icon.tga`: das Icon für die Addon-Liste, erzeugt aus `assets/icon.svg`.
- `tests/smoke.lua`: baut die Spiel-API nach, lädt das Addon und prüft die Einstellungsseite und welches Set beim Wechsel angelegt wird.

## Konventionen
- Auf dieser Maschine läuft kein WoW-Client. Im Spiel testet nur Manuel. Jede Spiel-API deshalb vor der Verwendung im Quelltext des Clients nachschlagen, nicht aus Wissen über Retail oder Classic ableiten: https://github.com/Gethe/wow-ui-source, Branch `forever`. Die Signaturen stehen in `Interface/AddOns/Blizzard_APIDocumentationGenerated/`. Ob eine Datei auf Forever lädt, steht in der `.toc` daneben.
- Forever heißt im Client "Camelot" und gehört zur Familie "Mainline". Es hat die moderne API (`C_EquipmentSet`, `C_SpecializationInfo`, `Settings`) und keine alten Globals wie `GetItemInfo`.
- Die Zweitskillung ist die aus Wrath: zwei Skillungsgruppen, 1 primär und 2 sekundär (`C_SpecializationInfo.GetActiveSpecGroup`, `GetNumSpecGroups`). Das Talentfenster dazu liegt in `Blizzard_PlayerSpells/Camelot/ClassTalents`. Die Set-Zuordnung von Retail (`C_EquipmentSet.AssignSpecToEquipmentSet`) meint Klassenspezialisierungen und ist im Charakterfenster von Forever nicht angeboten.
- Das Addon läuft unter Lua 5.1 ohne `require`, `io` und `os`. Die Dateien teilen sich die Tabelle `ns` aus `local _, ns = ...`. Die Ladereihenfolge steht in der `.toc`.
- Ein neues Spiel-Global kommt in `.luacheckrc` und wird in `tests/smoke.lua` nachgebaut.
- Die Version steht nur in der `.toc`. `just package` liest sie dort.
- Alles, was auf der GitHub-Seite steht, ist Englisch: README, Repo-Beschreibung, Release-Texte, PRs, Issues und Commit-Messages. Kommentare im Code und diese Datei sind Deutsch, Bezeichner Englisch.

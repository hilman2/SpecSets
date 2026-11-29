<img src="assets/icon.svg" width="64" height="64" alt="">

# Spec Sets

An addon for World of Warcraft: Forever. When you switch between your primary
and your secondary talent spec, Spec Sets puts on the equipment set you chose
for that spec.

## Installing

With [WowUp](https://wowup.io): select your Forever installation, open
"Get Addons", choose "Install from URL" and paste the address of this
repository.

By hand: download the zip from the
[latest release](https://github.com/hilman2/SpecSets/releases/latest) and
extract it into `World of Warcraft\_forever_\Interface\AddOns\`. Then restart
the game or type `/reload`.

## Choosing a set for each spec

1. Save your equipment sets in the game's equipment manager.
2. Type `/specsets`, or open the game's settings and pick "Spec Sets" under
   AddOns.
3. The page has one column for the primary and one for the secondary spec.
   Check the set you want in each column, or "No set" to leave your equipment
   alone.

The choice is saved per character.

## What happens when you switch

As soon as the game has activated the other spec, Spec Sets equips the set you
chose for it. If that set is already on, nothing happens.

A line in the chat tells you when a set could not be equipped, or when the set
you chose no longer exists. A set is found by its name. If you rename a set,
choose it again on the settings page.

## Building from source

`just fast` runs the linter and the smoke test. `just package` builds
`dist/SpecSets-<version>-forever.zip`. Both need `lua5.1`, `luacheck`, `zip`
and [just](https://github.com/casey/just).

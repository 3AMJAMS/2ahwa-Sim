# later/ — content parked for later

The game is a small tea tycoon now: one customer at a time, tap them and Sayed makes the drink,
spend the money on upgrades, a helper and new spots. Things built ahead of time wait here until
they fit. `later/.gdignore` makes Godot skip this folder, so nothing here is imported or exported.

| Parked | Where it goes back | How |
|---|---|---|
| Mango juice (`data/menu_items.later.json`, strings in `localization/ar_EG.later.csv`) | `data/menu_items.json`, `localization/ar_EG.csv` | Copy the entry and the rows across. Drinks are made automatically, so data is all a new drink needs. Best tied to an upgrade that adds fruit drinks. |
| Blender in FIFI's trunk, fruit on Sayed's ice box, the trunk charms (`snippets/fifi3d.trunk_blender_fruit_charm.gd`) | `scripts/world/fifi3d.gd` | Paste each block back where the snippet says, gated on the upgrade that brings it. |

Gone rather than parked (git history has them):
- **The trunk scene and step-by-step drink making** (prep station, quick bar, gestures, the
  blender minigame, the lemon-squeezer rack): removed on 13 Dec when the game became a tycoon.
  The last commit with them is `eac943f`.
- **Venues 1–5 and the equipment list** (WAHSH, the ahwas, the cafés, the espresso machine):
  the venues are now the spots you buy in the shop (`data/spots.json`); equipment is now the
  upgrades (`data/upgrades.json`).

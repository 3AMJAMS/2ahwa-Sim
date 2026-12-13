# Technical Blueprint

How 2ahwa Sim is built. Companion to `roadmap.md` (what's next) and `README.md` (how it plays).

## 1. Folders
```
data/            menu_items.json, upgrades.json, spots.json, sugar_grades.json
localization/    ar_EG.csv (every string, by key)
scenes/          main.tscn (HUD, fades, environment), world/world_host.tscn
scripts/
  main.gd        the shift: orders, making, paying, the helper, spot income, day end
  autoload/      GameData, SaveSystem, Economy, DayClock, Tutorial
  save/          SaveData (the versioned save resource)
  world/         the street, FIFI, customers, traffic, Sayed, the crew at the trunk,
                 the stand's decor, the frame governor
  vox/           the block-mesh builder and blocky people
  ui/            shop, dawn receipt, tutorial overlay, FPS readout, shape helpers
shaders/         screen vignette, tutorial dimming
later/           parked content, ignored by Godot (later/README.md)
```
Everything visible is built in code from blocks (`Vox`), one mesh per object, a draw call per material.

## 2. Data
**`menu_items.json`** — one entry per drink:
```json
{ "id": "tea_koshari", "name_key": "DRINK_TEA_KOSHARI", "shout_keys": ["SHOUT_TEA_1", "..."],
  "price_egp": 5, "make": 1.0, "look": { "liquid": "#9c3d16", "foam": "#dcb88a", "vessel": "glass" },
  "sugar": ["sada", "mazboot", "ziyada"] }
```
`make` scales the base 4 seconds; `look` colours the glass or cup that flies to the customer
(`"ice": true` adds a cube). Adding a drink is adding an entry and its strings.

**`upgrades.json`** — shop order; `costs` has one price per level:
```json
{ "id": "burner", "name_key": "UP_BURNER", "desc_key": "UP_BURNER_DESC", "effect": "speed", "step": 0.15,
  "costs": [60, 140, 300, 600, 1100] }
```
Effects (in `Economy`): `speed` — make time × (1 − step)^level; `earnings` — price × (1 + step·level);
`arrivals` — the gap between customers × (1 − step)^level; `patience` — × (1 + step·level);
`night` — price × (1 + step·level·darkness). The helper is the `helper` entry: `reaction_sec` (how
soon he starts on a new order) and `speed` (his make-time factor) per level.

**`spots.json`** — bought in order; each pays `income_per_hour` every game hour (12 a day).

**`sugar_grades.json`** — the grade names used in shouts and bubbles.

## 3. The loop
```
customer arrives (one at a time) → shouts the order, bubble + patience bar
  → tap them or the trunk (or the helper starts after reaction_sec)
  → StandCrew.make(seconds): Sayed or the helper at the trunk, kanaka steaming, ring filling
  → the drink flies over → pay = price × earnings × lerp(0.75, 1.0, patience left)
  → they leave; the next one comes after a short gap
patience runs out → they leave, counted as lost
on the hour → spots pay in
4 am or روّح → dawn receipt (served, lost, from spots, takings) → next day at 4 pm
```

## 4. Save
`SaveData` (`user://save.tres`), saved at day end, on purchase and when the app pauses or closes.
Version 2 fields: `day_number`, `currency_egp`, `upgrade_levels` (id → level), `spots_owned`,
`tutorials_seen`, `settings` (`show_fps`). Older fields (`current_venue_tier`, `owned_upgrades`,
`unlocked_menu_items`) still load but aren't read. A schema change bumps `CURRENT_VERSION` and adds
a step to `SaveSystem.migrate_old_save()`. Unknown upgrade or spot ids count for nothing.
Saves are local only: the GitHub repo holds the code, not players' progress.

## 5. Tutorial
`Tutorial` plays lists of steps (text, a spotlight target, optionally a signal to wait for) once each,
remembered in `tutorials_seen`: `ui_intro` (the HUD, going home, tap the first customer),
`first_serve` (keeps that first customer patient), `first_tips` (the money), `shop_intro` (the shop).
"تخطّي الشرح" turns them off for the save.

## 6. Frame rate
- Mobile renderer; 3D at 75% (`scaling_3d/scale`), 2D UI at full resolution.
- `FrameGovernor` watches the average frame time every 3 s: over 36 ms it steps the 3D down
  (0.75 → 0.66 → 0.58 → 0.5, then glow off); under 22 ms it steps back up.
- Per-pixel lighting near the camera, per-vertex on the big flat street (`Vox.vertex_lit`); the
  ground skips the real lights; lamp pools are painted discs; flat ground casts no shadows; shadows
  reach 30 m and are off at night.
- The FPS readout (hold the money line) shows FPS, draw calls and the governor's step.

## 7. Screen and text
Portrait, 1080×1920 design size, `canvas_items` + `expand`: taller or wider screens show more street.
Arabic needs Godot's Advanced text server (on by default). Font: Cairo (OFL), Arabic + Latin.

## 8. Telemetry (Phase B)
PostHog over HTTP (batched, sent at day end and on pause) and Sentry for crashes. Events:
`session_start`, `day_complete` (earned, served, lost, from spots), `order_served` (drink, seconds
waited), `order_lost`, `upgrade_bought` (id, level, cost), `spot_bought`, `tutorial_step`.
A privacy policy before any public release.

## 9. Open items
- [ ] RTL and aspect-ratio checks on real phones (Phase A)
- [ ] Balance prices, upgrade costs and spot income over the first week (Phase B)
- [ ] What a bought spot looks like when you visit it (Phase D)

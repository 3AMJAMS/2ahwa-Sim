# 2ahwa Sim (قهوجي)

A small Egyptian tea tycoon. You're **سيد (Sayed)**, selling tea out of the trunk of his hatchback **FIFI** on a
Cairo street, and growing it into a chain: better kit, a helper, then new spots that earn while you play.

- **Engine:** Godot 4.x, blocky 3D built in code
- **Language:** Egyptian Ammiya Arabic (RTL); English later
- **Launch:** itch.io first; phone stores later, maybe
- **Roadmap:** `roadmap.md` (short) and the [live page](https://claude.ai/artifact/NtcwuP77SRERwZJrs6BeEo)

## How it plays
- **One customer at a time** pulls up by car or walks up and shouts an order (any of FIFI's twelve hot and iced
  drinks, with a sugar grade). The order stays in a bubble over them with a patience bar.
- **Tap the customer** (or FIFI's trunk): Sayed gets up, makes it at the trunk while a ring fills (a few seconds),
  and it's handed over. They pay the drink's price, a bit less if they waited long. If their patience runs out
  they leave.
- **The shop (المحل)** is where the money goes:
  - **Upgrades:** a stronger burner (faster), better tea and coffee (worth more), a sign (customers come sooner),
    chairs and tables (they wait longer), fairy lights and bunting (more takings after dark). The chairs, sign
    and lights show up round FIFI as you buy them.
  - **The helper (حمادة):** makes drinks on his own without a tap; each level he's quicker.
  - **New spots:** WAHSH, then ahwas and cafés. Each pays in every game hour.
- **A day is 15 minutes** (4 pm to 4 am). Tap **روّح** to stop early. It ends on Sayed's dawn receipt: orders
  served, customers lost, what the spots brought in, the takings.
- **Sayed's tutorial** on a new save: the street, the first customer, where the money goes, the shop.
- **Testing:** hold the day/clock/money line for a second to show the FPS readout. Five quick taps on it wipe
  the save. Space/Enter makes the order on desktop.

## Play it
- **Web / iPhone:** https://3amjams.github.io/2ahwa-Sim/ (published by `.github/workflows/web.yml` on every merge
  to `main`). On iPhone open it in Safari → Share → **Add to Home Screen**.
- **Android:** the APK (export preset "Android", arm64).
- **Godot:** open the folder in Godot 4.3+ and press Play (`scenes/main.tscn`).

## Keeping it smooth
Everything is built from blocks by `scripts/vox/vox.gd` into one mesh per object, so a car or a building is a
handful of draw calls. Lighting is per pixel near the camera and per vertex on the big flat street; the lamps'
pools are painted on rather than real lights. The 3D renders at 75% of the screen (the UI stays sharp), and
`FrameGovernor` lowers that by itself if the phone can't keep up (down to 50%, then turns the glow off) and
raises it again when there's room.

## Project layout
| Path | What |
|---|---|
| `scripts/main.gd` | The shift: orders, making and handing over, paying, the helper, spot income, day end |
| `scripts/world/world_host.gd` | The street view: camera, overlay (labels, bubbles, the making ring), taps |
| `scripts/world/stand_crew.gd` | Who makes the drinks at the trunk: Sayed, or the helper once hired |
| `scripts/world/stand_decor.gd` | The stand's clutter and what the upgrades add round FIFI (tables, sign, flag, lights) |
| `scripts/world/fifi3d.gd` | FIFI: the car, her trunk kit, hatch, LED strips, steam when a drink's on |
| `scripts/world/street3d.gd`, `day_light3d.gd` | The street, shops, streetlights; sun, moon and sky |
| `scripts/world/customer.gd`, `customer_queue.gd` | Customers on foot or by car, one at a time |
| `scripts/world/street_vehicle.gd`, `traffic.gd` | Traffic |
| `scripts/world/sidewalk_furniture.gd`, `sayed_figure.gd`, `street_cat.gd` | Sayed's chair and radio, Sayed, the cat |
| `scripts/world/frame_governor.gd` | Automatic resolution for slower phones |
| `scripts/vox/` | The block-mesh builder and blocky people |
| `scripts/ui/` | The shop, the dawn receipt, the tutorial overlay, the FPS readout |
| `scripts/autoload/` | `GameData` (JSON content), `Economy` (money, upgrades, spots), `SaveSystem`, `DayClock`, `Tutorial` |
| `data/menu_items.json` | The drinks: name, shouts, price, how long they take, colours |
| `data/upgrades.json`, `data/spots.json` | Upgrade levels and prices (the helper is one), the spots and what they pay |
| `localization/ar_EG.csv` | All the game's text |
| `later/` | Things parked for later (Godot ignores it); see `later/README.md` |

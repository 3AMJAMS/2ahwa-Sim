---
name: development-roadmap
description: 2ahwa Sim roadmap (v8, short) — a tea tycoon: where it is, phases A–G, what's cut, what's parked in later/
---

# 2ahwa Sim — Roadmap (v8)

A small Egyptian tea tycoon: Sayed sells tea out of FIFI's trunk on a Cairo street and grows it into a chain.
Godot, blocky 3D, Egyptian Arabic. Tested on a Galaxy A70. Goes on itch.io first.

## Where we are
**Done:**
- One customer at a time; tap them and Sayed makes the drink at the trunk, then it's handed over and paid
- All 12 hot and iced drinks
- The shop: 5 upgrades (shown round FIFI as you buy them), a helper who serves on his own, 5 new spots that
  pay every game hour
- A 15-minute day ending in Sayed's dawn receipt; a short tutorial; the cat
- Automatic resolution so slower phones stay smooth

**Now:** Phase A.

## Phases

### A · Frame rate and looks (now)
- Check FPS on the A70 with the readout (hold the money line)
- Cheap polish: soft corner shadows, a shiny-metal shader
- An automatic test that plays a day and checks the frame budget
- Already done: auto resolution, the trunk scene removed, the good lighting, the street detail

**Done when:** 30+ fps on the A70.

### B · A tycoon worth replaying
- Balance prices, upgrade costs and spot income over the first week
- A daily goal, and a reason to come back tomorrow
- More upgrades (more of them visible on the street) and a second helper
- A few regulars who order "the usual"
- Sound
- PostHog (how people play) and Sentry (crash reports)

**Done when:** a stranger plays a week and wants more.

### C · Put it on itch.io
- A page with Web, Android and Windows builds, a short trailer, a feedback button

**Done when:** the link is public and outside feedback comes in.

### D · Visit your spots
- Bought spots become places you can switch to: WAHSH first, its own street and customers
- A shisha corner as an upgrade line
- Fruit drinks and juices as upgrades that add drinks (mango is parked and ready)
- Cat animations

### E · Ahwas and staff
- The ahwas as full places: tables, several customers, staff to hire
- Rounder people; a Rush Hour event

### F · Polish and launch
- Original music, short voiced lines, an English option
- Paid launch on itch.io; phone stores maybe

### G · After launch
- Ramadan and seasonal events, a historic café, a modern café, a juice shop, Empire Mode

## Cut
- The trunk scene and step-by-step drink making (13 Dec): drinks are made with one tap now
- Co-op
- Full voice acting (short voiced lines only)
- Story mode (Sayed's lines on the receipt tell the story instead)

## Parked for later
Things built too early sit in `later/` (Godot ignores it): mango juice, and the blender, fruit and charms
for FIFI's model. `later/README.md` lists them.

Older, longer roadmaps are in git: `git show 64c3195:roadmap.md` (v6) and `git show eac943f:roadmap.md` (v7).

Live page: https://claude.ai/artifact/NtcwuP77SRERwZJrs6BeEo

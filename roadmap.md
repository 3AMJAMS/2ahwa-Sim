---
name: development-roadmap
description: 2ahwa Sim roadmap (v7, short) — where the game is, phases A–G, what's cut, what's parked in later/
---

# 2ahwa Sim — Roadmap (v7)

Sayed sells tea out of FIFI's trunk on a Cairo street and grows it into a café chain. Godot, blocky 3D,
Egyptian Arabic. Tested on a Galaxy A70. Goes on itch.io first.

## Where we are
**Done:** the FIFI loop: the street with customers and traffic, 12 hot and iced drinks made in the trunk,
tips, a 15-minute day ending in Sayed's dawn receipt, the tutorial, the cat.

**Now:** Phase A.

## Phases

### A · Frame rate and looks (now)
- Measure FPS on the A70 and set a limit for each view
- Low / Med / High graphics setting
- Cheap polish: soft shadows in corners, a shiny-metal shader, skip drawing what the prep camera can't see
- An automatic test that plays the drinks and checks the frame budget
- Already done: the good lighting back, more polygons in the prep station, the FPS readout

**Done when:** 30+ fps on the A70.

### B · The FIFI week
- A shop on the dawn receipt: lemon squeezer, bigger kanaka, plastic chairs, trunk decorations
- The menu grows over days 1–7
- A daily goal, and saving up for WAHSH
- A few regulars who order "the usual"
- Sound
- PostHog (how people play) and Sentry (crash reports)

**Done when:** a stranger plays the week and wants more.

### C · Put it on itch.io
- A page with Web, Android and Windows builds, a short trailer, a feedback button

**Done when:** the link is public and outside feedback comes in.

### D · WAHSH and shisha
- Buy WAHSH: dual burner, espresso machine, two glasses at once
- A shisha corner
- Customer types, snacks, mango and other fruit drinks, cat animations

### E · Ahwas and staff
- A street ahwa, then a busy one; staff; seating
- Rounder people, a Rush Hour mode, the blender and juices

### F · Polish and launch
- Original music, short voiced lines, an English option
- Paid launch on itch.io; phone stores maybe

### G · After launch
- Ramadan and seasonal events, a historic café, a modern café, a juice shop, Empire Mode

## Cut
- Co-op
- Full voice acting (short voiced lines only)
- Story mode (Sayed's lines on the receipt tell the story instead)

## Parked for later
Things built too early sit in `later/` (Godot ignores it) until their phase: the blender (E), mango (D),
the espresso machine and the other venues (D–G), the lemon squeezer (B). `later/README.md` lists them.

The old detailed roadmap (pricing, upgrade tables, risks, full history) is in git: `git show 64c3195:roadmap.md`.

Live page: https://claude.ai/artifact/NtcwuP77SRERwZJrs6BeEo

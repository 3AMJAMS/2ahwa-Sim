# Production Checklist — Status

Companion to `roadmap.md` (phases A–G) and `technical-blueprint.md`. Most items below are
resolved; kept here as a single reference so nothing gets re-litigated by accident.

Since 13 Dec 2026 the game is a small tea tycoon (one customer at a time, one tap to serve, upgrades,
a helper, new spots); the trunk scene and step-by-step drink making are gone.

---

## 1. Art & Visual Style Guide — LOCKED
Blocky 3D ("voxel" low-poly) since the 30 Sep 2026
rebuild — flat-shaded, colours in the vertices, one mesh per object, rounded where it matters. The
street is seen at a 2:1 isometric angle through an orthographic camera. Characters are blocky, ~5 heads tall. Night-street palette
(indigo base + warm amber practicals). Warm key light from the sodium streetlights and FIFI's work
bulbs; per-pixel lighting near the camera, per-vertex on the big flat street. Generic packs and signs only, no real brands. Adjustable as we go, but no longer an open gap.

## 2. Onboarding / Tutorial — BUILT (short)
Diegetic, no popup walls: Sayed talks the player through it in a speech bubble, with a spotlight
and a pointing hand. First launch: the HUD and going home, then tap the first customer; after the
first sale, where the money goes and the shop. New features add their own steps the same way
(`technical-blueprint.md` §5).

## 3. Save System — CONFIRMED (local only)
Local device saves only for v1 — confirmed, not an oversight. **Worth remembering:**
the GitHub repo backs up and version-controls the game's *source code*; it is a
completely separate system from *player save games*, which live only on each
player's own device. If cross-device save sync ever becomes a priority, that's a
distinct feature to design later — the repo doesn't already provide it.

## 4. Telemetry / Analytics — DECIDED (PostHog + Sentry)
Switched from the GameAnalytics plan on 9 Oct 2026. **PostHog** over HTTP (events posted from
GDScript, so the same code works on Web, Android and Windows) for funnels and retention;
**Sentry** (sentry-godot) for crash reporting. Integrated in Phase B (the day-3 funnel is part of
B's exit). Event list in `technical-blueprint.md` §8. A privacy policy is required
before the public link in Phase C — see §6 below.

## 5. QA / Playtest Feedback Loop — KEPT DELIBERATELY LIGHT
An optional feedback button from Phase C: a PostHog survey or a link to a short form. Nothing
mandatory, nothing blocking any phase's exit benchmark. Revisit a more structured loop later only
if it turns out to be genuinely useful.

## 6. Distribution & Legal Readiness — itch.io FIRST (lightened)
Launch platform: **itch.io**. The FIFI slice goes public in **Phase C** (Web + Android + Windows,
uploaded by butler from CI); the paid full version in **Phase F**. This keeps what used to be a
heavy Phase 5 compliance list small:
- No developer-account fee, no formal age-rating questionnaire, permissive content
  policy — the shisha content is a non-issue on itch.io specifically.
- **Needed before the Phase C link goes public:** a privacy policy, since PostHog and Sentry are
  active (see §4) — short and honest; the local-save wording on the page (§3); a final check that
  FIFI and WAHSH read as original designs.
- **Phase C, only if needed:** Google Play internal testing ($25 one-time account) if there are
  more than ~5 Android testers.
- **Deferred, not required for v1 (Phase F stretch):** Google Play / Apple ($99/yr) store releases
  and their formal age-rating paperwork — only relevant if/when mobile-store distribution is
  pursued. Expect the shisha content (from Phase D) to push any future mobile rating up a tier
  regardless of styling.

## 7. Performance Budget — SET (written per view in Phase A)
Test phone: **Samsung Galaxy A70** (Snapdragon 675 / Adreno 612) — the phone the game is
actually tested on.
- **30+ fps on the A70**; newer phones get more.
- Built: automatic resolution (`FrameGovernor`) steps the 3D down when frames run long, and back up.
- A budget (draw calls + triangles) written in Phase A from on-device numbers, checked by CI after.
- Minimum OS target: roughly Android 10+ (API 29+).

(Replaces the old floor of a Galaxy A73/A54-class phone with 60 fps on flat station minigames,
which was written for the 2D game.)

## 8. Business/Ownership — CONFIRMED (effectively solo)
Project: **2ahwa Sim**. You + AI assistance is the real team; friends' contributions
are casual AI-assisted suggestions, not formal collaboration — no revenue-share or
credit paperwork needed unless that changes down the line.

---

## Still-Open (genuinely, not just unconfirmed)
- [ ] Performance budget written from on-device numbers on the A70 (Phase A)
- [ ] Privacy-policy draft, once PostHog + Sentry are wired up (Phase B; needed before Phase C)
- [ ] Final in-game/store-page wording clarifying saves are local-only for v1 (Phase C)
- [ ] Sanity-check the supplied shisha pricing bands against a real local price-check (before Phase D balancing)

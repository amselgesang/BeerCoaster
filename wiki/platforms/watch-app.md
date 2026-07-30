---
title: Watch app
type: platform
updated: 2026-07-30
sources:
  - raw/product-brief.md
---

# Watch app

Primary logging surface during a night. Must feel fast with minimal glances and taps.

## Watch MVP screens

1. **Onboarding** — body weight, sex, short disclaimer + Accept (required before home; [003](../decisions/003-personalization-weight-sex.md))
2. **Tonight (home)** — large labeled Estimate; when logs exist: **metabolism remaining time** (e.g. `Est. ~2h 10m left`), tappable summary (`N drinks · X g left` → Session drinks), preset list; empty state: “Tap a drink to start the night” ([008](../decisions/008-fifo-remaining-alcohol.md))
3. **Session drinks** — per-drink list (newest first): time, name, original → remaining grams (1 decimal), progress bar; caption “Remaining is an estimate”; Disclaimer link
4. **Disclaimer** — full disclaimer text
5. **Session menu** — Undo last log, End night, Edit profile ([004](../decisions/004-session-autostart-manual-end.md))

## Jobs to be done

1. Tap a [drink type](../concepts/drink-type.md) preset to log into the active [session](../concepts/session.md) (first log auto-starts the session)
2. Show the live [BAC estimate](../concepts/bac-estimate.md) (see [Disclaimer](../concepts/disclaimer.md))
3. Undo last log or end the night from the session menu

## UX principles

- Ergonomic: large targets, short hierarchy, readable outdoors/at night
- Estimate always labeled “Estimate”; calm styling — no alarm-red default
- **Text-only presets** — no photos or thumbnails ([007](../decisions/007-photos-iphone-only.md))
- Tap drink → haptic + brief confirmation → refresh estimate
- Refresh Estimate, remaining grams, and metabolism time on appear and every **3 minutes** while a session is active; **immediately** on log / undo / end (single shared `now` on Tonight)
- Soft drink does not raise the estimate (0 g)

## Out of scope (Watch MVP)

- Custom drink-type editor
- Week/month [statistics](../concepts/statistics.md) UI ([011](../decisions/011-stats-first-ui.md) — iPhone-only for now)
- Drink photos
- Session goals, complications, Activity Analog/Digital faces (+ pub brewery backgrounds), logo drink-out animation, beer-coaster tally UI — see [Later releases](../concepts/later-releases.md)

## Codebase status

Xcode Watch App target (`BeerCoaster Watch App/`) — Watch MVP and bidirectional WatchConnectivity snapshot sync are shipped. It uses **`BeerCoasterCore`** and Watch App Group store `group.eu.tamascom.concepts.BeerCoaster` with one-time legacy migration on first launch.

The Watch remains authoritative for sessions and logs. Log, undo, and end-night writes enqueue JSON snapshots via `transferFile`; received iPhone snapshots apply catalog and profile updates. Drink-type tombstones are excluded from the preset list.

Related: [Persistence](../systems/persistence.md), [Alcohol math](../systems/alcohol-math.md), [Sync](../systems/sync.md).

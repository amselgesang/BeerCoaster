---
title: Watch app
type: platform
updated: 2026-12-24
sources:
  - raw/product-brief.md
---

# Watch app

Primary logging surface during a night. Must feel fast with minimal glances and taps.

## Watch MVP screens

1. **Onboarding** — body weight, sex, short disclaimer + Accept (required before home; [003](../decisions/003-personalization-weight-sex.md))
2. **Drink picker** — grid of large tiles; first screen of a new night, later behind “Other Drink”
3. **Tonight (home)** — large Estimate in ‰, time to clear, “Another …” and “Other Drink”; Undo for 5 seconds after a log ([014](../decisions/014-watch-home-redesign.md))
4. **Tonight’s drinks** — per-drink list (newest first) with remaining grams, Undo Last Drink, About the Estimate, End Night with confirmation ([008](../decisions/008-fifo-remaining-alcohol.md), [004](../decisions/004-session-autostart-manual-end.md))
5. **About the Estimate** — full [disclaimer](../concepts/disclaimer.md) text, plus read-only weight and sex

## Jobs to be done

1. Tap a [drink type](../concepts/drink-type.md) preset to log into the active [session](../concepts/session.md) (first log auto-starts the session)
2. Show the live [BAC estimate](../concepts/bac-estimate.md) (see [Disclaimer](../concepts/disclaimer.md))
3. Undo from home, or undo and end the night from the drink list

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

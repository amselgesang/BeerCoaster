---
title: Watch app
type: platform
updated: 2026-07-29
sources:
  - raw/product-brief.md
---

# Watch app

Primary logging surface during a night. Must feel fast with minimal glances and taps.

## Watch MVP screens

1. **Onboarding** — body weight, sex, short disclaimer + Accept (required before home; [003](../decisions/003-personalization-weight-sex.md))
2. **Tonight (home)** — large labeled Estimate, tonight drink count / total grams, tappable preset list; empty state: “Tap a drink to start the night”
3. **Disclaimer** — full disclaimer text
4. **Session menu** — Undo last log, End night, Edit profile ([004](../decisions/004-session-autostart-manual-end.md))

## Jobs to be done

1. Tap a [drink type](../concepts/drink-type.md) preset to log into the active [session](../concepts/session.md) (first log auto-starts the session)
2. Show the live [BAC estimate](../concepts/bac-estimate.md) (see [Disclaimer](../concepts/disclaimer.md))
3. Undo last log or end the night from the session menu

## UX principles

- Ergonomic: large targets, short hierarchy, readable outdoors/at night
- Estimate always labeled “Estimate”; calm styling — no alarm-red default
- **Text-only presets** — no photos or thumbnails ([007](../decisions/007-photos-iphone-only.md))
- Tap drink → haptic + brief confirmation → refresh estimate
- Refresh estimate on appear and every **30 seconds** while a session is active
- Soft drink does not raise the estimate (0 g)

## Out of scope (Watch MVP)

- Custom drink-type editor
- Week/month [statistics](../concepts/statistics.md) UI
- Drink photos
- [Sync](../systems/sync.md) / iPhone dependency

## Codebase status

Xcode Watch App target (`BeerMate Watch App/`) — implementation in progress on `feature/watch-mvp`.

Related: [Persistence](../systems/persistence.md), [Alcohol math](../systems/alcohol-math.md).

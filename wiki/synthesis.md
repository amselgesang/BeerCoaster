---
title: Synthesis
type: hub
updated: 2026-07-30
sources:
  - raw/product-brief.md
---

# Synthesis

## Thesis

BeerMate optimizes for **ergonomic logging on the wrist** and **catalog + stats on the phone**. The alcohol number on screen is a **personal estimate for the night**, not a clinical or legal BAC.

## Priorities

1. Watch: onboarding, preset drink logging, live labeled estimate, undo / end night — SwiftData via **`SharedStore`** (Watch App Group store)
2. Shared models/math in **`BeerMateCore`** ([009](decisions/009-app-group-shared-store.md))
3. iPhone stats UI (totals + daily chart) — **shipped** in `StatsView` (**iPhone-local** data until sync); catalog CRUD and photos deferred
4. **WatchConnectivity** snapshot sync for Watch ↔ iPhone alignment — **in progress** ([002](decisions/002-sync-watchconnectivity.md), [013](decisions/013-sync-role-ownership.md)); always `transferFile`; App Group is per-device only
5. Clear disclaimer near every estimate

## Decisions so far

- [BAC as estimate](decisions/001-bac-as-estimate.md) — Widmark-style, labeled, non-medical
- [WatchConnectivity sync](decisions/002-sync-watchconnectivity.md) — bidirectional snapshot sync via `transferFile`; CloudKit deferred
- [Sync role ownership](decisions/013-sync-role-ownership.md) — Watch: sessions/logs; iPhone: drink types/profile; soft-delete + deletedIds
- [Personalization — weight and sex](decisions/003-personalization-weight-sex.md) — r = 0.68 / 0.55; fixed β = 0.015 g/dL/h
- [Session auto-start, manual end](decisions/004-session-autostart-manual-end.md) — first log starts; End night only
- [Default drink presets](decisions/005-default-drink-presets.md) — beer, wine, shot, soft drink
- [Statistics in pure alcohol grams](decisions/006-stats-alcohol-grams.md) — forward-looking iPhone metric
- [Photos iPhone-only](decisions/007-photos-iphone-only.md) — Watch text-only MVP; no photos
- [FIFO remaining alcohol](decisions/008-fifo-remaining-alcohol.md) — per-drink remaining grams + Tonight clear time; session Estimate formula unchanged; 3-minute shared refresh
- [App Group shared store](decisions/009-app-group-shared-store.md) — `group.eu.tamascom.concepts.BeerMate` + `BeerMateCore`; per-device store; Watch legacy migration; does not sync across devices
- [Stats windows and inclusion](decisions/010-stats-windows-and-inclusion.md) — calendar default, rolling toggle; include by `loggedAt`
- [Stats first UI](decisions/011-stats-first-ui.md) — totals + one daily bar chart; queries in Core
- [Instant absorption](decisions/012-instant-absorption.md) — instant at log time for v1

## Later release ideas

Collected on [Later releases](concepts/later-releases.md) (not scheduled): session goals, complications, Activity Analog/Digital faces with pub brewery backgrounds, logo drink-out animation, beer-coaster tally UI.

## Open questions

_(Sync conflict and source-of-truth questions closed by [013](decisions/013-sync-role-ownership.md).)_

## Contradictions / gaps

- Product brief also calls for iPhone catalog CRUD and photos; only the **stats-only shell** is implemented so far — see [iPhone app](platforms/iphone-app.md).
- Watch night logs are not visible on iPhone until sync ships ([009](decisions/009-app-group-shared-store.md) amendment).

---
title: Index
type: hub
updated: 2026-07-30
sources: []
---

# Wiki Index

Catalog of BeerCoaster wiki pages. Agents: read this first on query.

## Hubs

- [Overview](overview.md) — what BeerCoaster is
- [Synthesis](synthesis.md) — thesis, priorities, open questions
- [Log](log.md) — activity timeline

## Concepts

- [Session](concepts/session.md) — a night out / drinking period
- [Drink type](concepts/drink-type.md) — catalog entry (ABV, size, photo)
- [BAC estimate](concepts/bac-estimate.md) — on-device alcohol-level estimate
- [Statistics](concepts/statistics.md) — week and month consumption views
- [Disclaimer](concepts/disclaimer.md) — not medical / not for legal use
- [Later releases](concepts/later-releases.md) — deferred feature ideas (goals, complications, Activity faces, logo animation, coaster UI)

## Platforms

- [Watch app](platforms/watch-app.md) — logging + live estimate
- [iPhone app](platforms/iphone-app.md) — Stats / Drinks / Profile; catalog CRUD + WC sync shipped

## Systems

- [Alcohol math](systems/alcohol-math.md) — grams alcohol + Widmark-style estimate
- [Sync](systems/sync.md) — Watch ↔ iPhone alignment
- [Persistence](systems/persistence.md) — App Group shared SwiftData store

## Decisions

- [001 BAC as estimate](decisions/001-bac-as-estimate.md) — labeled estimate + disclaimer
- [002 WatchConnectivity sync](decisions/002-sync-watchconnectivity.md) — bidirectional snapshot sync via `transferFile`; App Group is per-device
- [013 Sync role ownership](decisions/013-sync-role-ownership.md) — Watch owns sessions/logs; iPhone owns drink types/profile
- [003 Personalization — weight and sex](decisions/003-personalization-weight-sex.md) — r and fixed β
- [004 Session auto-start, manual end](decisions/004-session-autostart-manual-end.md) — first log starts; End night only
- [005 Default drink presets](decisions/005-default-drink-presets.md) — beer, wine, shot, soft drink
- [006 Statistics in pure alcohol grams](decisions/006-stats-alcohol-grams.md) — forward-looking iPhone metric
- [007 Photos iPhone-only](decisions/007-photos-iphone-only.md) — Watch text-only MVP
- [008 FIFO remaining alcohol](decisions/008-fifo-remaining-alcohol.md) — per-drink remaining + time to clear
- [009 App Group shared store](decisions/009-app-group-shared-store.md) — per-device App Group + BeerCoasterCore; not cross-device sync
- [010 Stats windows and inclusion](decisions/010-stats-windows-and-inclusion.md) — calendar default, rolling toggle
- [011 Stats first UI](decisions/011-stats-first-ui.md) — totals + daily bar chart
- [012 Instant absorption](decisions/012-instant-absorption.md) — instant at log time for v1
- [014 Watch home redesign and two languages](decisions/014-watch-home-redesign.md) — big buttons, quick undo, per mille, English + Hungarian

## Queries

_(none yet)_

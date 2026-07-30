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

## Priorities (Watch MVP slice)

1. Watch: onboarding, preset drink logging, live labeled estimate, undo / end night — local SwiftData (migrating to App Group shared store)
2. Shared SwiftData models in **`BeerMateCore`** for iPhone stats + paired alignment ([009](decisions/009-app-group-shared-store.md))
3. iPhone stats UI (totals + daily chart) — **in progress** in BeerMateCore + App Group plan; catalog CRUD and photos deferred
4. App Group shared store for paired Watch + iPhone; WatchConnectivity deferred ([002](decisions/002-sync-watchconnectivity.md))
5. Clear disclaimer near every estimate

## Decisions so far

- [BAC as estimate](decisions/001-bac-as-estimate.md) — Widmark-style, labeled, non-medical
- [WatchConnectivity sync](decisions/002-sync-watchconnectivity.md) — App Group primary for paired store; WC deferred
- [Personalization — weight and sex](decisions/003-personalization-weight-sex.md) — r = 0.68 / 0.55; fixed β = 0.015 g/dL/h
- [Session auto-start, manual end](decisions/004-session-autostart-manual-end.md) — first log starts; End night only
- [Default drink presets](decisions/005-default-drink-presets.md) — beer, wine, shot, soft drink
- [Statistics in pure alcohol grams](decisions/006-stats-alcohol-grams.md) — forward-looking iPhone metric
- [Photos iPhone-only](decisions/007-photos-iphone-only.md) — Watch text-only MVP; no photos
- [FIFO remaining alcohol](decisions/008-fifo-remaining-alcohol.md) — per-drink remaining grams + Tonight clear time; session Estimate formula unchanged; 3-minute shared refresh
- [App Group shared store](decisions/009-app-group-shared-store.md) — `group.eu.tamascom.concepts.BeerMate` + `BeerMateCore`; one-time Watch-local migration
- [Stats windows and inclusion](decisions/010-stats-windows-and-inclusion.md) — calendar default, rolling toggle; include by `loggedAt`
- [Stats first UI](decisions/011-stats-first-ui.md) — totals + one daily bar chart; queries in Core
- [Instant absorption](decisions/012-instant-absorption.md) — instant at log time for v1

## Open questions

> Open question: Sync conflict rules when both devices edit catalog offline — moot for v1 paired App Group store; revisit with WatchConnectivity if unpaired editing ships

## Contradictions / gaps

- Product brief requires iPhone features; the Xcode project has an iOS **container** target (`BeerMate`, watchapp2-container) that embeds the Watch app. iPhone gains a **stats-only app shell** in the BeerMateCore + App Group plan; catalog CRUD remains deferred — see [iPhone app](platforms/iphone-app.md).

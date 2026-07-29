---
title: Synthesis
type: hub
updated: 2026-07-29
sources:
  - raw/product-brief.md
---

# Synthesis

## Thesis

BeerMate optimizes for **ergonomic logging on the wrist** and **catalog + stats on the phone**. The alcohol number on screen is a **personal estimate for the night**, not a clinical or legal BAC.

## Priorities (Watch MVP slice)

1. Watch: onboarding, preset drink logging, live labeled estimate, undo / end night — local SwiftData only
2. Shared SwiftData models designed for later iPhone catalog + sync
3. iPhone catalog CRUD, optional photos, week/month stats — **deferred** after Watch MVP
4. WatchConnectivity sync — deferred ([002](decisions/002-sync-watchconnectivity.md) provisional)
5. Clear disclaimer near every estimate

## Decisions so far

- [BAC as estimate](decisions/001-bac-as-estimate.md) — Widmark-style, labeled, non-medical
- [WatchConnectivity sync](decisions/002-sync-watchconnectivity.md) — provisional until iPhone feature sources exist
- [Personalization — weight and sex](decisions/003-personalization-weight-sex.md) — r = 0.68 / 0.55; fixed β = 0.015 g/dL/h
- [Session auto-start, manual end](decisions/004-session-autostart-manual-end.md) — first log starts; End night only
- [Default drink presets](decisions/005-default-drink-presets.md) — beer, wine, shot, soft drink
- [Statistics in pure alcohol grams](decisions/006-stats-alcohol-grams.md) — forward-looking iPhone metric
- [Photos iPhone-only](decisions/007-photos-iphone-only.md) — Watch text-only MVP; no photos
- [FIFO remaining alcohol](decisions/008-fifo-remaining-alcohol.md) — per-drink remaining grams + Tonight clear time; session Estimate formula unchanged; 3-minute shared refresh

## Open questions

> Open question: Model absorption delay or assume instant absorption for v1?
> Open question: Stats time windows — calendar week/month vs rolling 7/30 days?
> Open question: Stats UI — charts vs simple totals on first iPhone stats slice?
> Open question: App Group shared container once iPhone feature sources exist?
> Open question: Sync conflict rules when both devices edit catalog ([sync](systems/sync.md))

## Contradictions / gaps

- Product brief requires iPhone features; the Xcode project has an iOS **container** target (`BeerMate`, watchapp2-container) that embeds the Watch app but has **no phone feature sources** yet — see [iPhone app](platforms/iphone-app.md). Watch MVP ships first without iPhone feature UI.

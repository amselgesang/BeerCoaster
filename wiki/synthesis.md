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

## Priorities (v1 framing)

1. Watch: few-tap drink logging + visible running estimate
2. Shared drink catalog (types with ABV, volume, optional photo)
3. iPhone: manage catalog; week and month consumption stats
4. Sync drink types and session logs between Watch and iPhone
5. Clear disclaimer near every estimate

## Decisions so far

- [BAC as estimate](decisions/001-bac-as-estimate.md) — Widmark-style, labeled, non-medical
- [WatchConnectivity sync](decisions/002-sync-watchconnectivity.md) — provisional until iPhone target exists

## Open questions

> Open question: Which user parameters do we collect for the estimate (body weight, sex/r-factor, custom elimination rate)?
> Open question: When does a session start/end — manual, time-based, or "until sober estimate ≈ 0"?
> Open question: Default drink presets (beer, wine, shot) and default volumes?
> Open question: Where is drink photo stored (app container vs shared group) and does Watch need thumbnails?
> Open question: Stats metric — pure alcohol grams, standard drinks, or estimated peak BAC per session?

## Contradictions / gaps

- Product brief requires iPhone features; repo has Watch-only scaffold — tracked on [iPhone app](platforms/iphone-app.md).
- **Clarification (2026-07-29):** Earlier wiki framing said “no iPhone target.” The project **does** have an iOS container target (`BeerMate`, watchapp2-container) that embeds the Watch app, but it has no Sources phase and no phone feature code. The gap is missing iPhone **implementation**, not a missing target — see [iPhone app](platforms/iphone-app.md).

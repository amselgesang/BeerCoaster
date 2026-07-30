---
title: Statistics
type: concept
updated: 2026-07-30
sources:
  - raw/product-brief.md
---

# Statistics

Time-based views of alcohol consumed, shown on the [iPhone app](../platforms/iphone-app.md). **Not in Watch MVP UI** — metric and windows are locked for the iPhone stats slice.

## Metric

Decision: [006 — Statistics in pure alcohol grams](../decisions/006-stats-alcohol-grams.md).

Aggregate **pure alcohol grams** from stored `alcoholGrams` on each drink log (computed at log time via [alcohol math](../systems/alcohol-math.md)). Do not use standard drinks, raw drink counts, or peak [BAC estimate](bac-estimate.md) as the primary stats metric.

## Windows and inclusion

Decision: [010 — Stats windows and inclusion](../decisions/010-stats-windows-and-inclusion.md).

| Scope | Calendar (default) | Rolling (toggle) |
|---|---|---|
| Week | Current calendar week (locale week start) | Last 7×24h from `now` |
| Month | Current calendar month (1st → end) | Last 30×24h from `now` |

Include every `DrinkLog` whose `loggedAt` falls in the window. Session `endedAt` does not gate inclusion — an active tonight session counts if timestamps fall in range.

## First UI

Decision: [011 — Stats first UI](../decisions/011-stats-first-ui.md).

Scope (Week / Month), mode toggle (Calendar / Rolling), headline total grams (+ optional drink count), one daily bar chart. Query helpers (`totalGrams`, `dailyBuckets`) live in `BeerCoasterCore`.

## Inputs

Sum stored `alcoholGrams` from drink logs in the chosen time window, using [drink type](drink-type.md) metadata from [persistence](../systems/persistence.md).

Related: [Persistence](../systems/persistence.md), [iPhone app](../platforms/iphone-app.md).

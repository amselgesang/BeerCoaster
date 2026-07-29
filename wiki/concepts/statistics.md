---
title: Statistics
type: concept
updated: 2026-07-29
sources:
  - raw/product-brief.md
---

# Statistics

Time-based views of alcohol consumed, shown on the [iPhone app](../platforms/iphone-app.md). **Not in Watch MVP UI** — metric is locked for the forward-looking iPhone slice.

## Metric

Decision: [006 — Statistics in pure alcohol grams](../decisions/006-stats-alcohol-grams.md).

Aggregate **pure alcohol grams** from stored `alcoholGrams` on each drink log (computed at log time via [alcohol math](../systems/alcohol-math.md)). Do not use standard drinks, raw drink counts, or peak [BAC estimate](bac-estimate.md) as the primary stats metric.

## Planned scopes (iPhone slice)

| Scope | Intent |
|---|---|
| Week | Consumption over a 7-day window (calendar vs rolling — TBD) |
| Month | Consumption over ~30 days (calendar vs rolling — TBD) |

## Inputs

Aggregates ended [session](session.md) logs and [drink type](drink-type.md) alcohol amounts from [persistence](../systems/persistence.md).

> Open question: Calendar week/month vs rolling windows?
> Open question: Charts vs simple totals for first iPhone stats UI?

Related: [Persistence](../systems/persistence.md).

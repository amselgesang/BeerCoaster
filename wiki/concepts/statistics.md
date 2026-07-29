---
title: Statistics
type: concept
updated: 2026-07-29
sources:
  - raw/product-brief.md
---

# Statistics

Time-based views of alcohol consumed, shown on the [iPhone app](../platforms/iphone-app.md).

## v1 scopes

| Scope | Intent |
|---|---|
| Week | Consumption over the last 7 days (or calendar week — TBD) |
| Month | Consumption over the last ~30 days (or calendar month — TBD) |

## Inputs

Aggregates [session](session.md) logs and [drink type](drink-type.md) alcohol amounts via [alcohol math](../systems/alcohol-math.md).

> Open question: Metric = grams of pure alcohol, standard drinks, drink counts, or [estimated peak BAC](bac-estimate.md) (see [Disclaimer](disclaimer.md))?
> Open question: Calendar week/month vs rolling windows?
> Open question: Charts vs simple totals for v1?

Related: [Persistence](../systems/persistence.md).

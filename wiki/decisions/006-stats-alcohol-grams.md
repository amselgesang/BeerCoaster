---
title: "ADR 006: Statistics in pure alcohol grams"
type: decision
updated: 2026-07-30
sources: []
---

# ADR 006: Statistics in pure alcohol grams

## Status

Accepted (2026-07-29)

## Context

[iPhone statistics](../concepts/statistics.md) need a canonical consumption metric. Options included standard drinks, drink counts, and peak [BAC estimate](../concepts/bac-estimate.md) per session.

## Decision

Use **pure alcohol grams** as the forward-looking statistics metric. Each [drink log](../concepts/session.md) stores `alcoholGrams` at log time (see [alcohol math](../systems/alcohol-math.md)). Week and month aggregation sums grams across sessions in the chosen time window.

Watch MVP ships **without** week/month stats UI; this decision locks the metric for the later iPhone stats slice.

## Consequences

- Stats views aggregate stored `alcoholGrams`, not re-derived peak BAC
- Windows and inclusion: [010 — Stats windows and inclusion](010-stats-windows-and-inclusion.md) (calendar week/month default, rolling 7/30 toggle, include by `loggedAt`)
- First iPhone stats UI: [011 — Stats first UI](011-stats-first-ui.md) (total grams, optional drink count, one daily bar chart)
- Standard-drink and peak-BAC-per-session metrics are not v1 stats choices

Related: [Statistics](../concepts/statistics.md), [Persistence](../systems/persistence.md), [iPhone app](../platforms/iphone-app.md).

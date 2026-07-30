---
title: "ADR 011: Stats first UI"
type: decision
updated: 2026-07-30
sources: []
---

# ADR 011: Stats first UI

## Status

Accepted (2026-07-30)

## Context

The iPhone slice needs a first stats screen scope before catalog CRUD or photos. [ADR 006](../decisions/006-stats-alcohol-grams.md) and [010](../decisions/010-stats-windows-and-inclusion.md) lock metric, windows, and inclusion; UI density was still open.

## Decision

**First iPhone stats UI (v1):**

1. Scope control: Week / Month
2. Mode toggle: Calendar / Rolling ([010](../decisions/010-stats-windows-and-inclusion.md))
3. Headline: total pure alcohol grams; optional secondary line for drink count
4. One chart: daily bars of grams for days in the selected window
5. [Disclaimer](../concepts/disclaimer.md) accessible if any Estimate-related copy appears on the same surface (stats grams alone are historical totals, not BAC)

**Queries live in `BeerCoasterCore`:** `totalGrams` and `dailyBuckets` helpers for the selected window. **iPhone-only UI for now** — Watch MVP keeps no week/month stats screen.

## Consequences

- iPhone gains a real app shell in this plan slice — stats screen only; catalog CRUD deferred
- No multi-chart dashboard or trend overlays in v1
- Drink count is optional secondary display, not the primary metric
- Unit tests target `StatsQuery` in `BeerCoasterCore` (calendar week edge, month boundary, rolling 7/30, empty window, active-session logs included)

Related: [Statistics](../concepts/statistics.md), [iPhone app](../platforms/iphone-app.md), [006 — Statistics in pure alcohol grams](../decisions/006-stats-alcohol-grams.md).

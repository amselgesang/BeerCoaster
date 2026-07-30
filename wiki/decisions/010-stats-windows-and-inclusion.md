---
title: "ADR 010: Stats windows and inclusion"
type: decision
updated: 2026-07-30
sources: []
---

# ADR 010: Stats windows and inclusion

## Status

Accepted (2026-07-30)

## Context

[iPhone statistics](../concepts/statistics.md) need defined time windows and log-inclusion rules before query helpers ship in `BeerCoasterCore`. [ADR 006](../decisions/006-stats-alcohol-grams.md) locks pure alcohol grams as the metric; window semantics and active-session handling were open.

## Decision

**Windows — calendar default, rolling toggle:**

| Scope | Calendar (default) | Rolling (toggle) |
|---|---|---|
| Week | Current calendar week (locale week start) | Last 7×24h from `now` |
| Month | Current calendar month (1st → end) | Last 30×24h from `now` |

Expose a single window-mode control (calendar vs rolling) applied to the selected scope (week vs month).

**Inclusion:** Include every `DrinkLog` whose `loggedAt` falls in `[windowStart, windowEnd)`. Session `endedAt` does **not** gate inclusion — tonight's active session counts if timestamps fall in range.

## Consequences

- `StatsQuery` in `BeerCoasterCore` implements both calendar and rolling boundaries; locale week start matters for calendar-week edge cases
- Stats sum stored `alcoholGrams` ([006](../decisions/006-stats-alcohol-grams.md)); do not filter to ended sessions only
- Empty windows return zero totals and empty daily buckets

Related: [Statistics](../concepts/statistics.md), [011 — Stats first UI](../decisions/011-stats-first-ui.md), [Session](../concepts/session.md), [Persistence](../systems/persistence.md).

---
title: "ADR 005: Default drink presets"
type: decision
updated: 2026-12-24
sources: []
---

# ADR 005: Default drink presets

## Status

Accepted (2026-07-29)

## Context

Watch logging needs fast preset taps without a catalog editor on wrist. The [drink type](../concepts/drink-type.md) catalog must ship with sensible defaults and support non-alcoholic logging.

## Decision

Seed four presets on first launch if the catalog is empty:

| Preset | Volume | ABV |
|---|---|---|
| Beer | 500 ml | 5% |
| Wine | 150 ml | 12% |
| Shot | 40 ml | 40% |
| Soft drink | 330 ml | 0% |

_Amended 2026-12-24:_ Watch **and** iPhone seed the same presets with fixed IDs, and the Watch ignores an empty iPhone catalog, so the first sync no longer removes the Watch presets.

Presets are marked `isPreset: true` with a stable `sortOrder`. Soft drink logs **0 g** alcohol and does not raise the estimate. Watch MVP has **no custom drink-type editor**; catalog CRUD defers to a later iPhone slice.

## Consequences

- [Persistence](../systems/persistence.md) seeds `DrinkType` rows when the store is empty
- [Alcohol math](../systems/alcohol-math.md) computes and stores `alcoholGrams` at log time (0 for soft drink)
- Custom types and preset editing are out of scope for Watch MVP

Related: [Drink type](../concepts/drink-type.md), [Watch app](../platforms/watch-app.md).

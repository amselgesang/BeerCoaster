---
title: Persistence
type: system
updated: 2026-07-30
sources:
  - raw/product-brief.md
---

# Persistence

Local SwiftData storage configured via App Group on each device, with shared models in **`BeerMateCore`**.

## Technology

**SwiftData** with App Group id `group.eu.tamascom.concepts.BeerMate` ([009](../decisions/009-app-group-shared-store.md)). Models and query helpers live in **`BeerMateCore`**.

**Important:** Watch and iPhone each open an App Group store on **their own device**. That is **not** one shared database across the pair. Cross-device sync is [WatchConnectivity / CloudKit](sync.md) ([002](../decisions/002-sync-watchconnectivity.md)).

**Watch migration:** On first Watch launch after App Group adoption, if the Watch App Group store is empty and a legacy Watch-local store exists, copy into the Watch App Group store. Idempotent afterward.

## Models

| Model | Key fields |
|---|---|
| `UserProfile` | `bodyWeightKg`, `sex` (male/female → *r*), `disclaimerAcceptedAt` |
| `DrinkType` | `id`, `name`, `abvPercent`, `volumeMl`, `isPreset`, `sortOrder` — no photo fields |
| `Session` | `id`, `startedAt`, `endedAt?` (`nil` = active) |
| `DrinkLog` | `id`, `sessionId`, `drinkTypeId`, `loggedAt`, `alcoholGrams` |

## Seeding

On first launch, if the drink catalog is empty, seed four [presets](../decisions/005-default-drink-presets.md): beer, wine, shot, soft drink.

## Alignment

| Data | Watch | iPhone (pre-sync) |
|---|---|---|
| Drink types | Watch App Group store | Separate iPhone store (seeded presets) |
| Session + logs | Watch App Group store | iPhone-local only until WC/CloudKit |
| Drink photos | Not stored | Deferred ([007](../decisions/007-photos-iphone-only.md)) |
| User profile | Watch store | Separate until sync |

Related: [Statistics](../concepts/statistics.md), [Sync](sync.md).

---
title: Persistence
type: system
updated: 2026-07-30
sources:
  - raw/product-brief.md
---

# Persistence

Local SwiftData storage configured via App Group on each device, with shared models in **`BeerCoasterCore`**.

## Technology

**SwiftData** with App Group id `group.eu.tamascom.concepts.BeerCoaster` ([009](../decisions/009-app-group-shared-store.md)). Models and query helpers live in **`BeerCoasterCore`**.

**Important:** Watch and iPhone each open an App Group store on **their own device**. That is **not** one shared database across the pair. Cross-device sync is [WatchConnectivity / CloudKit](sync.md) ([002](../decisions/002-sync-watchconnectivity.md)).

**Watch migration:** On first Watch launch after App Group adoption, if the Watch App Group store is empty and a legacy Watch-local store exists, copy into the Watch App Group store. Idempotent afterward.

## Models

| Model | Key fields |
|---|---|
| `UserProfile` | `bodyWeightKg`, `sex` (male/female → *r*), `disclaimerAcceptedAt`, `updatedAt` |
| `DrinkType` | `id`, `name`, `abvPercent`, `volumeMl`, `isPreset`, `sortOrder`, `updatedAt`, `deletedAt?` — no photo fields |
| `Session` | `id`, `startedAt`, `endedAt?` (`nil` = active), `updatedAt` |
| `DrinkLog` | `id`, `sessionId`, `drinkTypeId`, `loggedAt`, `alcoholGrams`, `updatedAt` |

## Seeding

On first launch, if the drink catalog is empty, seed four [presets](../decisions/005-default-drink-presets.md): beer, wine, shot, soft drink.

## Alignment

| Data | Authoritative store | Peer replica |
|---|---|---|
| Drink types | iPhone App Group store | Watch copy via WatchConnectivity, including soft-delete tombstones |
| Session + logs | Watch App Group store | iPhone copy via WatchConnectivity; hard deletes use ID tombstones |
| Drink photos | Not stored | Deferred ([007](../decisions/007-photos-iphone-only.md)) |
| User profile | iPhone App Group store | Watch copy via WatchConnectivity |

Each device still owns a separate SwiftData file. Sync copies role-owned snapshots between those files; it does not turn the App Group into cross-device storage.

Related: [Statistics](../concepts/statistics.md), [Sync](sync.md).

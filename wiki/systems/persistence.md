---
title: Persistence
type: system
updated: 2026-07-30
sources:
  - raw/product-brief.md
---

# Persistence

Local storage for Watch MVP and shared Watch + iPhone data via App Group.

## Technology

**SwiftData** in a shared **App Group** container: `group.eu.tamascom.concepts.BeerMate` ([009](../decisions/009-app-group-shared-store.md)). Models and query helpers live in local Swift package **`BeerMateCore`**; both Watch and iPhone targets open the same store URL.

**One-time migration:** On first launch after App Group adoption, if the shared store is empty and a legacy Watch-local SwiftData store exists, copy/migrate into the App Group container. Second launch is idempotent.

## Models

| Model | Key fields |
|---|---|
| `UserProfile` | `bodyWeightKg`, `sex` (male/female → *r*), `disclaimerAcceptedAt` |
| `DrinkType` | `id`, `name`, `abvPercent`, `volumeMl`, `isPreset`, `sortOrder` — no photo fields |
| `Session` | `id`, `startedAt`, `endedAt?` (`nil` = active) |
| `DrinkLog` | `id`, `sessionId`, `drinkTypeId`, `loggedAt`, `alcoholGrams` |

## Seeding

On first launch, if the drink catalog is empty, seed four [presets](../decisions/005-default-drink-presets.md): beer, wine, shot, soft drink.

## Alignment (paired devices)

| Data | Watch MVP (pre-migration) | App Group + BeerMateCore |
|---|---|---|
| Drink types | Local presets | Shared store — both targets |
| Session + logs | Watch-local | Shared store — both targets |
| Drink photos | Not stored | iPhone catalog slice deferred ([007](../decisions/007-photos-iphone-only.md)) |
| User profile | Local | Shared store |

Paired Watch + iPhone read/write one on-device store; no dual-store conflict merge for v1. [WatchConnectivity](../decisions/002-sync-watchconnectivity.md) deferred; CloudKit deferred.

Related: [Statistics](../concepts/statistics.md) reads historical logs from this store, [Sync](sync.md).

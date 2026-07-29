---
title: Persistence
type: system
updated: 2026-07-29
sources:
  - raw/product-brief.md
---

# Persistence

Local storage for Watch MVP and models shared with future iPhone slices.

## Technology

**SwiftData** on Watch for MVP. Models are designed to share with iPhone later; App Group container defers until iPhone feature sources exist.

## Watch MVP models

| Model | Key fields |
|---|---|
| `UserProfile` | `bodyWeightKg`, `sex` (male/female → *r*), `disclaimerAcceptedAt` |
| `DrinkType` | `id`, `name`, `abvPercent`, `volumeMl`, `isPreset`, `sortOrder` — no photo fields |
| `Session` | `id`, `startedAt`, `endedAt?` (`nil` = active) |
| `DrinkLog` | `id`, `sessionId`, `drinkTypeId`, `loggedAt`, `alcoholGrams` |

## Seeding

On first launch, if the drink catalog is empty, seed four [presets](../decisions/005-default-drink-presets.md): beer, wine, shot, soft drink.

## Sync (deferred)

| Data | Watch MVP | Later |
|---|---|---|
| Drink types | Local presets | Sync via [WatchConnectivity](sync.md) |
| Session + logs | Local only | Sync to iPhone |
| Drink photos | Not stored | iPhone catalog slice ([007](../decisions/007-photos-iphone-only.md)) |
| User profile | Local | Sync when paired editor exists |

Related: [Statistics](../concepts/statistics.md) reads historical sessions from this store.

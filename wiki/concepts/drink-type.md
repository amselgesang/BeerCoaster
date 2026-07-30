---
title: Drink type
type: concept
updated: 2026-07-30
sources:
  - raw/product-brief.md
---

# Drink type

A reusable catalog entry describing a drink the user can log.

## Fields (Watch MVP)

| Field | Meaning |
|---|---|
| Name | Display label (e.g. “Beer”, “Wine”) |
| ABV % | Alcohol by volume (0…100) |
| Volume | Serving size in ml |
| isPreset | Shipped default vs user-created |
| sortOrder | Display order on Watch |
| updatedAt | Last-write timestamp used by sync merge |
| deletedAt | Optional soft-delete tombstone |

Photo fields are **omitted in Watch MVP** — see [007 — Photos iPhone-only](../decisions/007-photos-iphone-only.md).

## Default presets

Decision: [005 — Default drink presets](../decisions/005-default-drink-presets.md). Seeded on first launch if the catalog is empty:

| Preset | Volume | ABV |
|---|---|---|
| Beer | 500 ml | 5% |
| Wine | 150 ml | 12% |
| Shot | 40 ml | 40% |
| Soft drink | 330 ml | 0% |

Soft drink logs **0 g** alcohol. Watch has no catalog editor. Catalog CRUD is shipped on [iPhone](../platforms/iphone-app.md); optional photos remain deferred.

## Where managed

- **Watch:** Select / log active entries during a [session](session.md); receive iPhone-owned catalog snapshots
- **iPhone:** Create / edit / soft-delete catalog entries; writes enqueue sync

Deleted entries retain their stable IDs and `deletedAt` tombstones so deletion propagates to Watch. Both UIs hide tombstoned entries.

## Derived quantity

Pure alcohol mass uses [alcohol math](../systems/alcohol-math.md): volume × ABV × ethanol density (0.789 g/ml). Stored on each log as `alcoholGrams`.

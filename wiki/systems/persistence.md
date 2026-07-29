---
title: Persistence
type: system
updated: 2026-07-29
sources:
  - raw/product-brief.md
---

# Persistence

Local storage assumptions for v1.

## Draft model

| Data | Stored where (intent) | Sync? |
|---|---|---|
| Drink types | Both devices (shared model) | Yes — catalog |
| Drink photos | iPhone primary; Watch optional thumbnail | Metadata / thumbs TBD |
| Session + log events | Both devices for active/recent nights | Yes — events |
| User estimate profile | Both (weight, etc. when collected) | Yes |

## Technology (provisional)

> Open question: SwiftData vs Core Data vs simple JSON files for v1?
> Open question: App Group shared container once iPhone feature sources exist?

Until iPhone feature code exists, Watch can use a local store that is designed to sync later ([sync](sync.md)).

Related: [Statistics](../concepts/statistics.md) reads historical sessions from this store.

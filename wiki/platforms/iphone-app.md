---
title: iPhone app
type: platform
updated: 2026-07-30
sources:
  - raw/product-brief.md
---

# iPhone app

Management and analytics surface.

## Jobs to be done

1. CRUD [drink types](../concepts/drink-type.md): name, ABV %, size, optional photo — **deferred** after stats slice
2. Show [week and month statistics](../concepts/statistics.md) — **first slice in BeerMateCore + App Group plan** ([011](../decisions/011-stats-first-ui.md))
3. Configure estimate personalization when those inputs are decided
4. Share data with Watch via App Group ([009](../decisions/009-app-group-shared-store.md)); [sync](../systems/sync.md) protocol deferred

## Stats UI (shipped)

Per [011](../decisions/011-stats-first-ui.md):

- Scope: Week / Month; mode toggle: Calendar / Rolling ([010](../decisions/010-stats-windows-and-inclusion.md))
- Headline total pure alcohol grams (+ drink count)
- One daily bar chart of grams
- [Disclaimer](../concepts/disclaimer.md) if Estimate-related copy appears on the same surface

Query helpers live in **`BeerMateCore`** (`StatsQuery`). **`StatsView`** is the iPhone root screen — Watch keeps no stats screen.

## Codebase status

The iOS **container** target `BeerMate` (`com.apple.product-type.application.watchapp2-container`) embeds the Watch app and now includes a **stats-only app shell**: `BeerMateApp` → `ContentView` → `StatsView`, backed by **`SharedStore.makeContainer`** and the App Group shared SwiftData store ([009](../decisions/009-app-group-shared-store.md)).

**Still deferred:** catalog CRUD (name, ABV, size, photo), estimate personalization UI, and any Estimate copy on the stats surface.

Related: [Disclaimer](../concepts/disclaimer.md) for any estimate UI mirrored on phone, [Persistence](../systems/persistence.md).

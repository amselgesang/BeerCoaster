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
2. Show [week and month statistics](../concepts/statistics.md) — **shipped** UI ([011](../decisions/011-stats-first-ui.md)); data is **iPhone-local** until sync
3. Configure estimate personalization when those inputs are decided
4. Sync with Watch via [WatchConnectivity](../decisions/002-sync-watchconnectivity.md) — **not shipped**; App Group alone does not cross devices ([009](../decisions/009-app-group-shared-store.md))

## Stats UI (shipped)

Per [011](../decisions/011-stats-first-ui.md):

- Scope: Week / Month; mode toggle: Calendar / Rolling ([010](../decisions/010-stats-windows-and-inclusion.md))
- Headline total pure alcohol grams (+ drink count)
- One daily bar chart of grams
- [Disclaimer](../concepts/disclaimer.md) if Estimate-related copy appears on the same surface

Query helpers live in **`BeerMateCore`** (`StatsQuery`). **`StatsView`** is the iPhone root screen.

**Data scope:** Until sync ships, totals reflect drinks logged **on the iPhone store only**. Watch night logs do not appear here yet.

## Codebase status

The iOS target `BeerMate` is a real companion application (`com.apple.product-type.application`) embedding the Watch app, with a **stats-only shell**: `BeerMateApp` → `ContentView` → `StatsView`, using **`SharedStore.makeContainer`** and App Group entitlements ([009](../decisions/009-app-group-shared-store.md)).

**Still deferred:** catalog CRUD, photos, WatchConnectivity sync, estimate personalization UI.

Related: [Disclaimer](../concepts/disclaimer.md), [Persistence](../systems/persistence.md), [Sync](../systems/sync.md).

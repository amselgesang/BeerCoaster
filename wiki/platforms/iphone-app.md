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

1. CRUD [drink types](../concepts/drink-type.md): name, ABV %, and size — **shipped**; optional photos remain deferred
2. Show [week and month statistics](../concepts/statistics.md) — **shipped** UI ([011](../decisions/011-stats-first-ui.md)); paired Watch logs appear after sync delivery
3. Configure estimate personalization when those inputs are decided
4. Sync with Watch via [WatchConnectivity](../decisions/002-sync-watchconnectivity.md) — **shipped** as bidirectional JSON snapshots over `transferFile`; App Group alone does not cross devices ([009](../decisions/009-app-group-shared-store.md))

## Stats UI (shipped)

Per [011](../decisions/011-stats-first-ui.md):

- Scope: Week / Month; mode toggle: Calendar / Rolling ([010](../decisions/010-stats-windows-and-inclusion.md))
- Headline total pure alcohol grams (+ drink count)
- One daily bar chart of grams
- [Disclaimer](../concepts/disclaimer.md) if Estimate-related copy appears on the same surface

Query helpers live in **`BeerCoasterCore`** (`StatsQuery`). **`StatsView`** is the Stats tab (alongside Drinks and Profile).

**Data scope:** Stats query the iPhone store. Once a paired Watch snapshot is delivered and applied, its sessions and logs are copied into that store and included in Stats.

## Codebase status

The iOS target `BeerCoaster` is a real companion application (`com.apple.product-type.application`) embedding the Watch app. `ContentView` provides **Stats**, **Drinks**, and **Profile** tabs, using **`SharedStore.makeContainer`** and App Group entitlements ([009](../decisions/009-app-group-shared-store.md)).

Drink-type add/edit/delete and minimal profile editing are shipped. Catalog/profile writes enqueue iPhone-owned snapshots; incoming Watch-owned sessions/logs feed Stats.

**Still deferred:** drink photos and broader estimate-personalization UX.

Related: [Disclaimer](../concepts/disclaimer.md), [Persistence](../systems/persistence.md), [Sync](../systems/sync.md).

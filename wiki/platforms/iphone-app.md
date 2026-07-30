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

## First stats UI (this plan)

Per [011](../decisions/011-stats-first-ui.md):

- Scope: Week / Month; mode toggle: Calendar / Rolling ([010](../decisions/010-stats-windows-and-inclusion.md))
- Headline total pure alcohol grams (+ optional drink count)
- One daily bar chart of grams
- [Disclaimer](../concepts/disclaimer.md) if Estimate-related copy appears on the same surface

Query helpers live in **`BeerMateCore`**. iPhone-only UI for now — Watch keeps no stats screen.

## Codebase status

**Gap:** Product brief requires iPhone features; the repo has no iPhone **feature code** yet.

The Xcode project already includes an iOS **container** target `BeerMate` (`com.apple.product-type.application.watchapp2-container`). That target embeds the Watch app and has **no Sources build phase** — only Resources and Embed Watch Content. Do **not** add a second iOS target; add Swift sources to this existing container when implementing the stats shell.

This plan adds a **real app shell** (stats screen only) plus App Group shared store via **`BeerMateCore`** ([009](../decisions/009-app-group-shared-store.md)). Catalog CRUD and photos remain later slices.

Related: [Disclaimer](../concepts/disclaimer.md) for any estimate UI mirrored on phone, [Persistence](../systems/persistence.md).

---
title: iPhone app
type: platform
updated: 2026-07-29
sources:
  - raw/product-brief.md
---

# iPhone app

Management and analytics surface.

## Jobs to be done

1. CRUD [drink types](../concepts/drink-type.md): name, ABV %, size, optional photo
2. Show [week and month statistics](../concepts/statistics.md)
3. Configure estimate personalization when those inputs are decided
4. Pair/sync with Watch ([sync](../systems/sync.md))

## Codebase status

**Gap:** Product brief requires iPhone features, but the repo has no iPhone **feature code** yet.

The Xcode project already includes an iOS **container** target `BeerMate` (`com.apple.product-type.application.watchapp2-container`). That target embeds the Watch app and has **no Sources build phase** — only Resources and Embed Watch Content. Do **not** add a second iOS target; prefer adding Swift sources to this existing container when implementing phone UI.

> Open question: Single shared Swift package/model vs thin Watch + thicker iPhone first?

Related: [Disclaimer](../concepts/disclaimer.md) for any estimate UI mirrored on phone.

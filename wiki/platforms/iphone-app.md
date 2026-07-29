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

**Gap:** Product brief requires iPhone features, but the Xcode project currently has **Watch only**. Adding an iPhone target (and shared model/package) is a prerequisite for implementing this page’s jobs.

> Open question: Single shared Swift package/model vs thin Watch + thicker iPhone first?

Related: [Disclaimer](../concepts/disclaimer.md) for any estimate UI mirrored on phone.

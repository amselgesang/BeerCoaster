---
title: Overview
type: hub
updated: 2026-07-30
sources:
  - raw/product-brief.md
---

# BeerMate Overview

BeerMate is a two-device companion for a night of drinking:

- **[Watch app](platforms/watch-app.md)** — log drinks quickly and see a live **[alcohol-level estimate](concepts/bac-estimate.md)**
- **[iPhone app](platforms/iphone-app.md)** — manage **[drink types](concepts/drink-type.md)** (ABV, size, optional photo) and view **[week/month statistics](concepts/statistics.md)**

A night is modeled as a **[session](concepts/session.md)**. Math lives in **[alcohol math](systems/alcohol-math.md)**. Paired Watch + iPhone share one SwiftData store via **App Group** ([009](decisions/009-app-group-shared-store.md)); see **[persistence](systems/persistence.md)** and **[sync](systems/sync.md)**.

Read the current thesis in **[synthesis](synthesis.md)**. Always see the **[disclaimer](concepts/disclaimer.md)** before trusting any estimate.

## Current codebase status

- **Watch app** — MVP logging, estimate, session drinks ([watch app](platforms/watch-app.md))
- **`BeerMateCore`** — shared models, alcohol math, `StatsQuery`, `SharedStore` (App Group `group.eu.tamascom.concepts.BeerMate`)
- **iPhone app** — stats-only shell (`StatsView`: week/month, calendar/rolling, totals + daily chart); catalog CRUD still deferred ([iPhone app](platforms/iphone-app.md))

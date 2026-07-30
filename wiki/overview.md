---
title: Overview
type: hub
updated: 2026-07-30
sources:
  - raw/product-brief.md
---

# BeerCoaster Overview

BeerCoaster is a two-device companion for a night of drinking:

- **[Watch app](platforms/watch-app.md)** — log drinks quickly and see a live **[alcohol-level estimate](concepts/bac-estimate.md)**
- **[iPhone app](platforms/iphone-app.md)** — manage **[drink types](concepts/drink-type.md)** (ABV, size, optional photo) and view **[week/month statistics](concepts/statistics.md)**

A night is modeled as a **[session](concepts/session.md)**. Math lives in **[alcohol math](systems/alcohol-math.md)**. Both apps use **`BeerCoasterCore`** and separate per-device App Group stores ([009](decisions/009-app-group-shared-store.md)); shipped **WatchConnectivity** snapshots keep their role-owned data aligned ([sync](systems/sync.md)).

Read the current thesis in **[synthesis](synthesis.md)**. Always see the **[disclaimer](concepts/disclaimer.md)** before trusting any estimate.

## Current codebase status

- **Watch app** — MVP logging, estimate, session drinks ([watch app](platforms/watch-app.md))
- **`BeerCoasterCore`** — shared models, alcohol math, `StatsQuery`, `SharedStore`, and snapshot merge/apply logic (App Group id `group.eu.tamascom.concepts.BeerCoaster`, **per device**)
- **iPhone app** — Stats, drink-type CRUD, and profile tabs; paired Watch logs appear in Stats after snapshot delivery ([iPhone app](platforms/iphone-app.md))
- **Sync** — bidirectional role-owned JSON snapshots sent through `WCSession.transferFile`; CloudKit remains deferred

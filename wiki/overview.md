---
title: Overview
type: hub
updated: 2026-07-29
sources:
  - raw/product-brief.md
---

# BeerMate Overview

BeerMate is a two-device companion for a night of drinking:

- **[Watch app](platforms/watch-app.md)** — log drinks quickly and see a live **[alcohol-level estimate](concepts/bac-estimate.md)**
- **[iPhone app](platforms/iphone-app.md)** — manage **[drink types](concepts/drink-type.md)** (ABV, size, optional photo) and view **[week/month statistics](concepts/statistics.md)**

A night is modeled as a **[session](concepts/session.md)**. Math lives in **[alcohol math](systems/alcohol-math.md)**. Watch and iPhone stay in sync via **[sync](systems/sync.md)** and **[persistence](systems/persistence.md)**.

Read the current thesis in **[synthesis](synthesis.md)**. Always see the **[disclaimer](concepts/disclaimer.md)** before trusting any estimate.

## Current codebase gap

The Xcode project has a Watch app scaffold plus an iOS **container** target that embeds it, but no iPhone feature sources yet — phone UI is product intent, not implemented in the repo.

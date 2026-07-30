---
title: "ADR 002: WatchConnectivity sync"
type: decision
updated: 2026-07-30
sources:
  - raw/product-brief.md
---

# ADR 002: WatchConnectivity sync

## Status

Accepted (2026-07-30) — **amended:** WatchConnectivity (or CloudKit) is required for Watch ↔ iPhone data alignment; App Group alone cannot sync across devices ([009](009-app-group-shared-store.md))

## Context

Watch and iPhone must share drink types and session logs for true companion stats/catalog. App Groups only share storage among processes on the **same** physical device. An earlier wording deferred WatchConnectivity in favor of App Group “shared store”; that does not move rows from Watch storage to iPhone storage.

## Decision

- Use **WatchConnectivity** (message / file / application context transfer) as the **primary near-term** Watch ↔ iPhone sync mechanism when shipping cross-device alignment.
- Keep **App Group + BeerMateCore** for per-device store layout and same-device extensions ([009](009-app-group-shared-store.md)).
- **Defer CloudKit/iCloud** until multi-device-beyond-pair or offline multi-phone needs appear.
- Until WC (or CloudKit) ships, iPhone stats remain **iPhone-local**.

## Consequences

- First iPhone stats shell can ship without WC (may show empty until phone-side logs or sync)
- Conflict rules and source-of-truth for active session become required when WC lands ([sync](../systems/sync.md))
- Do not document App Group as Watch↔iPhone sync

Related: [Sync](../systems/sync.md), [Persistence](../systems/persistence.md), [009 — App Group](009-app-group-shared-store.md), [iPhone app](../platforms/iphone-app.md).

---
title: "ADR 009: App Group shared store"
type: decision
updated: 2026-07-30
sources: []
---

# ADR 009: App Group shared store

## Status

Accepted (2026-07-30)

## Context

Watch MVP stores data in a Watch-local SwiftData container. The iPhone slice needs the same catalog, sessions, and logs without dual-store conflict rules. [ADR 002](../decisions/002-sync-watchconnectivity.md) defers WatchConnectivity for v1 paired dual-app; a shared on-device store aligns both targets.

## Decision

- **App Group:** `group.eu.tamascom.concepts.BeerMate` — both Watch and iPhone targets open SwiftData against the shared container URL.
- **Shared package:** Local Swift package **`BeerMateCore`** holds SwiftData models, [alcohol math](../systems/alcohol-math.md), and stats query helpers. Both app targets depend on it.
- **One store:** A single SwiftData store in the App Group container. Catalog and session records are the same objects on both devices.
- **One-time migration:** On first launch after this change, if the App Group store is empty and a legacy Watch-local store exists, copy/migrate existing data into the shared store. Second launch is idempotent.

## Consequences

- Supersedes Watch-local-only persistence for Watch after migration ([persistence](../systems/persistence.md))
- Editors on paired Watch + iPhone do not need offline conflict merge rules for v1
- Catalog CRUD and full iPhone UI remain separate follow-on slices; this ADR locks storage and package boundaries only
- Both targets must enable the same App Group entitlement in simulator and device builds

Related: [Persistence](../systems/persistence.md), [Sync](../systems/sync.md), [002 — WatchConnectivity deferred](../decisions/002-sync-watchconnectivity.md), [iPhone app](../platforms/iphone-app.md), [Watch app](../platforms/watch-app.md).

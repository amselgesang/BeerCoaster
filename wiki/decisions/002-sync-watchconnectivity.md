---
title: "ADR 002: WatchConnectivity sync"
type: decision
updated: 2026-07-30
sources:
  - raw/product-brief.md
  - docs/superpowers/specs/2026-07-30-watchconnectivity-sync-design.md
---

# ADR 002: WatchConnectivity sync

## Status

Accepted (2026-07-30) — **amended:** bidirectional snapshot sync via `WCSession.transferFile`; role-based ownership in [013](013-sync-role-ownership.md); CloudKit deferred

## Context

Watch and iPhone must share drink types and session logs for true companion stats/catalog. App Groups only share storage among processes on the **same** physical device ([009](009-app-group-shared-store.md)). An earlier wording deferred WatchConnectivity in favor of App Group “shared store”; that does not move rows from Watch storage to iPhone storage.

The next sync slice ships **bidirectional** alignment: Watch nights appear in iPhone Stats; iPhone catalog and profile edits propagate to Watch.

## Decision

- Use **WatchConnectivity** as the **primary near-term** Watch ↔ iPhone sync mechanism.
- **Direction:** bidirectional — each device sends snapshots of entities it owns (see [013](013-sync-role-ownership.md)).
- **Transport:** **snapshot sync** — encode a `SyncSnapshot` JSON payload and deliver via **`WCSession.transferFile`** for all outbound snapshots (single code path; avoids dual routing by payload size).
- Keep **App Group + BeerCoasterCore** for per-device store layout and same-device extensions ([009](009-app-group-shared-store.md)).
- **Defer CloudKit/iCloud** until multi-device-beyond-pair or offline multi-phone needs appear.
- **Defer** live `sendMessage`-only paths, conflict UI, and photos ([007](007-photos-iphone-only.md)).
- Triggers: after authoritative local write, on `WCSession` activation/reachability; iPhone may expose **Sync now**. Apply is idempotent.

## Consequences

- iPhone stats include Watch nights only after a Watch snapshot is delivered and applied; unpaired or undelivered state stays iPhone-local
- Role ownership and delete semantics are documented in [013](013-sync-role-ownership.md) and [sync](../systems/sync.md)
- `BeerCoasterCore` gains `SyncSnapshot`, `SyncMerge`, and codec helpers testable without WC hardware
- Do not document App Group as Watch↔iPhone sync

Related: [013 — Role ownership](013-sync-role-ownership.md), [Sync](../systems/sync.md), [Persistence](../systems/persistence.md), [009 — App Group](009-app-group-shared-store.md), [iPhone app](../platforms/iphone-app.md).

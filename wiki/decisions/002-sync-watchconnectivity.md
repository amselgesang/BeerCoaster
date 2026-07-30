---
title: "ADR 002: WatchConnectivity sync"
type: decision
updated: 2026-07-30
sources:
  - raw/product-brief.md
---

# ADR 002: WatchConnectivity sync

## Status

Accepted (2026-07-30) — WatchConnectivity deferred for v1 dual-app; App Group is primary for paired store alignment ([009](../decisions/009-app-group-shared-store.md))

## Context

Watch and iPhone must share drink types and session logs. For paired devices on the same phone, a shared on-device store avoids dual-editor conflict rules. WatchConnectivity remains useful when devices are unpaired or as a future wake/fallback channel.

## Decision

For **paired Watch + iPhone**, use a shared **App Group SwiftData store** as the primary alignment mechanism ([009](../decisions/009-app-group-shared-store.md)). **Defer WatchConnectivity** as a sync protocol for v1 dual-app — revisit only if App Group is insufficient when devices are unpaired.

**Defer CloudKit/iCloud** until a clear multi-device-beyond-pair need appears.

## Consequences

- App Group + [BeerMateCore](../decisions/009-app-group-shared-store.md) replace the provisional WatchConnectivity-first preference for paired store sharing
- WatchConnectivity remains available as a future wake/fallback tool; not required to ship first iPhone features that read/write the shared store
- Offline catalog conflict rules are moot for v1 paired use (single shared store on device)
- Revisit WatchConnectivity if unpaired multi-device sync becomes a product requirement

Related: [Sync](../systems/sync.md), [Persistence](../systems/persistence.md), [iPhone app](../platforms/iphone-app.md).

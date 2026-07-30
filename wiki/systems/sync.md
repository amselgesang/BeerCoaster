---
title: Sync
type: system
updated: 2026-07-30
sources:
  - raw/product-brief.md
---

# Sync

Keep Watch and iPhone aligned on drink types and session logs.

## Paired dual-app (v1)

For paired Watch + iPhone on the same device, **App Group shared SwiftData** is the primary alignment mechanism — not WatchConnectivity message/file transfer ([009](../decisions/009-app-group-shared-store.md), [002](../decisions/002-sync-watchconnectivity.md)). Both targets open the same store; catalog and session records are the same objects. Offline dual-editor conflict rules are moot for v1 paired use.

## Deferred

- **WatchConnectivity** — revisit only if App Group is insufficient when devices are unpaired; may serve as future wake/fallback
- **CloudKit / iCloud** — until multi-device-beyond-pair need appears

Related: [Persistence](persistence.md), [Watch](../platforms/watch-app.md), [iPhone](../platforms/iphone-app.md).

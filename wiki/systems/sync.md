---
title: Sync
type: system
updated: 2026-07-30
sources:
  - raw/product-brief.md
---

# Sync

Keep Watch and iPhone aligned on drink types and session logs.

## Current reality

**App Group does not sync Watch ↔ iPhone.** Each device has its own store ([009](../decisions/009-app-group-shared-store.md)). iPhone [stats](../concepts/statistics.md) show **iPhone-local** logs until a transport ships.

## Planned (not shipped)

Use **WatchConnectivity** as the near-term Watch ↔ iPhone sync mechanism ([002](../decisions/002-sync-watchconnectivity.md)):

- Drink type catalog
- Session events (drink logged, session start/end)

**CloudKit / iCloud** deferred until multi-device-beyond-pair need appears.

> Open question: Conflict rules if both devices edit catalog offline?
> Open question: Is the phone or watch the source of truth for active session events?

Related: [Persistence](persistence.md), [Watch](../platforms/watch-app.md), [iPhone](../platforms/iphone-app.md).

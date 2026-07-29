---
title: Sync
type: system
updated: 2026-07-29
sources:
  - raw/product-brief.md
---

# Sync

Keep Watch and iPhone aligned on drink types and session logs.

## Provisional approach

Use **WatchConnectivity** for near-term Watch ↔ iPhone transfer of:

- Drink type catalog (including photo references / thumbnails strategy TBD)
- Session events (drink logged, session start/end)

Decision: [002 — WatchConnectivity](../decisions/002-sync-watchconnectivity.md).

> Open question: Conflict rules if both devices edit catalog offline?
> Open question: Is the phone or watch the source of truth for active session events?
> Open question: When (if ever) introduce CloudKit / iCloud for multi-device beyond the paired phone?

Related: [Persistence](persistence.md), [Watch](../platforms/watch-app.md), [iPhone](../platforms/iphone-app.md).

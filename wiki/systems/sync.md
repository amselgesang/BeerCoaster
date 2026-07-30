---
title: Sync
type: system
updated: 2026-07-30
sources:
  - raw/product-brief.md
  - docs/superpowers/specs/2026-07-30-watchconnectivity-sync-design.md
---

# Sync

Keep Watch and iPhone aligned on drink types and session logs.

## Current reality

**WatchConnectivity snapshot sync is shipped.** App Group still does not sync Watch ↔ iPhone: each device has its own store ([009](../decisions/009-app-group-shared-store.md)). Once a Watch snapshot is delivered and applied, iPhone [stats](../concepts/statistics.md) include the copied Watch sessions and logs.

## Snapshot implementation

**Bidirectional** snapshot sync over WatchConnectivity ([002](../decisions/002-sync-watchconnectivity.md)) with **role-based ownership** ([013](../decisions/013-sync-role-ownership.md)):

| Entity | Authoritative device |
|---|---|
| `DrinkingSession`, `DrinkLog` | Watch |
| `DrinkType`, `UserProfile` | iPhone |

**Transport:** encode a `SyncSnapshot` as JSON and send via **`WCSession.transferFile`** for all outbound snapshots.

**Deletes:** soft-delete tombstones (`deletedAt`) on drink types; Watch snapshots include `deletedSessionIds` / `deletedDrinkLogIds` for removed sessions/logs.

**Triggers:** after authoritative local write, on session activation/reachability; optional iPhone **Sync now**. Apply is idempotent via `SyncMerge` in `BeerCoasterCore`.

**Deferred:** CloudKit/iCloud, live `sendMessage`-only path, conflict UI, photos ([007](../decisions/007-photos-iphone-only.md)).

Related: [Persistence](persistence.md), [Watch](../platforms/watch-app.md), [iPhone](../platforms/iphone-app.md), [013 — Role ownership](../decisions/013-sync-role-ownership.md).

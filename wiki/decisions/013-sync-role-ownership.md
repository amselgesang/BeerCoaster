---
title: "ADR 013: Sync role ownership"
type: decision
updated: 2026-07-30
sources:
  - docs/superpowers/specs/2026-07-30-watchconnectivity-sync-design.md
---

# ADR 013: Sync role ownership

## Status

Accepted (2026-07-30)

## Context

Bidirectional Watch ↔ iPhone sync ([002](002-sync-watchconnectivity.md)) needs conflict rules without manual merge UI. Watch is the logging surface; iPhone is the catalog and profile editor. Each device should be the sole writer for its domain; the peer upserts read-only copies from snapshots.

## Decision

### Role ownership

| Entity | Authoritative writer | Peer behavior |
|---|---|---|
| `DrinkingSession` | Watch | iPhone upserts from Watch snapshots; does not push sessions |
| `DrinkLog` | Watch | iPhone upserts; Watch may send `deletedDrinkLogIds` for removed logs |
| `DrinkType` | iPhone | Watch upserts (including tombstones); Watch does not invent catalog edits after first sync |
| `UserProfile` | iPhone | Watch upserts; Watch onboarding fills profile only if still empty |

### Apply rules (`SyncMerge`)

1. Ignore entities the local device owns when they appear in a peer snapshot (except empty-store bootstrap: if local has zero drink types and peer sends types, accept once).
2. For peer-owned entities: upsert by stable `id`; if incoming `updatedAt` is older than the local copy of a **peer-owned** row, skip.
3. All DTOs carry `id` (UUID) and `updatedAt`.

### Deletes

- **Drink types (iPhone):** soft-delete via `deletedAt` tombstone on `DrinkType`. UI hides deleted types; Watch preset list excludes rows where `deletedAt != nil`.
- **Sessions and logs (Watch):** hard delete on the Watch store; propagate removal to iPhone via `deletedSessionIds` and `deletedDrinkLogIds` in the Watch snapshot. iPhone removes matching rows if present.

### Wire snapshot (summary)

`SyncSnapshot` includes `schemaVersion`, `sentAt`, `source` (`watch` | `iphone`), and optional arrays/DTOs for peer-owned entities plus Watch-side delete-id lists. The full wire shape is documented in the [WatchConnectivity sync design spec](../../docs/superpowers/specs/2026-07-30-watchconnectivity-sync-design.md#wire-format); [sync](../systems/sync.md) documents the operational summary.

## Consequences

- No conflict UI or manual merge screens in this slice
- Schema migration adds `updatedAt` on sync entities and `deletedAt` on `DrinkType`
- iPhone gains minimal drink-type CRUD and profile edit; Watch continues logging and receives catalog/profile updates
- Unit tests target `SyncMerge` in `BeerCoasterCore` without paired hardware

Related: [002 — WatchConnectivity](002-sync-watchconnectivity.md), [Sync](../systems/sync.md), [Drink type](../concepts/drink-type.md), [Session](../concepts/session.md), [Persistence](../systems/persistence.md).

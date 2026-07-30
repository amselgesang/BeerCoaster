# BeerCoaster WatchConnectivity Sync + Catalog CRUD — Design Spec

Date: 2026-07-30  
Status: Approved for implementation planning  
Depends on: `docs/superpowers/specs/2026-07-30-iphone-blocking-decisions-design.md` (amended: App Group is per-device); wiki ADRs 002, 009

## Purpose

Ship **bidirectional Watch ↔ iPhone sync** so iPhone Stats reflect Watch nights, and add **minimal iPhone drink-type CRUD** so the phone can own the catalog. App Group remains per-device storage; WatchConnectivity is the transport.

## Decisions locked in this design

| Topic | Choice |
|---|---|
| Direction | **Bidirectional** |
| Conflicts | **Role-based:** Watch owns `DrinkingSession` + `DrinkLog`; iPhone owns `DrinkType` + `UserProfile` |
| Slice scope | **Sync plumbing + minimal catalog CRUD** (Stats already shipped) |
| Transport | **Snapshot sync** via `WCSession.transferUserInfo` (small) / `transferFile` (large) |
| Deletes | Soft-delete tombstones on `DrinkType`; Watch snapshot includes `deletedIds` for sessions/logs |
| Photos | Still deferred ([007](../../wiki/decisions/007-photos-iphone-only.md)) |
| CloudKit | Deferred |

## Goals

- After a Watch night, paired iPhone Stats show the same pure-alcohol grams (once sync delivers)
- iPhone can add/edit/delete drink types; Watch catalog updates after sync
- Profile (weight, sex) editable on iPhone and applied on Watch after sync
- Merge/apply logic unit-tested in `BeerCoasterCore` without WC hardware

## Non-goals

- Drink photos
- CloudKit / iCloud
- Live `sendMessage`-only path (may be used as optional fast path later, not required)
- Conflict UI / manual merge screens
- Multi-phone or unpaired multi-device beyond the WatchConnectivity pair
- Changing Estimate / FIFO math

## Architecture

```
BeerCoasterCore
├── Models (+ updatedAt, DrinkType.deletedAt)
├── Sync/
│   ├── SyncSnapshot (Codable wire DTOs)
│   ├── SyncMerge (role-based apply, pure)
│   └── SyncPayloadCodec (JSON encode/decode, size routing hint)
└── StatsQuery (unchanged)

BeerCoaster (iOS)                    BeerCoaster Watch App
├── SyncService (WCSession)       ├── SyncService (WCSession)
├── Catalog UI (CRUD)             ├── NightStore (triggers outbound)
├── StatsView (existing)          └── receives catalog/profile
└── Profile edit (minimal)
```

Each app keeps its own App Group SwiftData store ([009](../../wiki/decisions/009-app-group-shared-store.md)). Sync copies authoritative entities across the link.

### Ownership

| Entity | Authoritative writer | Peer behavior |
|---|---|---|
| `DrinkingSession` | Watch | iPhone upserts from Watch snapshots; does not push sessions |
| `DrinkLog` | Watch | iPhone upserts; Watch may send `deletedIds` for removed logs |
| `DrinkType` | iPhone | Watch upserts (including tombstones); Watch does not invent catalog edits after first sync |
| `UserProfile` | iPhone | Watch upserts; Watch onboarding fills profile only if still empty |

### Wire format

```text
SyncSnapshot
  schemaVersion: Int        // start at 1
  sentAt: Date
  source: "watch" | "iphone"
  drinkTypes: [DrinkTypeDTO]?      // present when source is iphone (or full bootstrap)
  userProfile: UserProfileDTO?     // iphone
  sessions: [SessionDTO]?          // watch
  drinkLogs: [DrinkLogDTO]?        // watch
  deletedSessionIds: [UUID]?       // watch
  deletedDrinkLogIds: [UUID]?      // watch
```

DTOs carry stable `id` UUIDs and `updatedAt`. `DrinkTypeDTO` includes optional `deletedAt`.

**Size policy:** encode JSON; if payload ≲ 50 KB use `transferUserInfo` (dictionary with base64 or fragmented keys as needed — prefer single `transferFile` with JSON file when simpler); if larger, always `transferFile`. Implementation may use `transferFile` for all snapshots to reduce code paths (acceptable if documented).

### Triggers

- After local authoritative write (log drink, end night, undo, catalog save, profile save)
- When `WCSession` activates / becomes reachable
- iPhone: optional **Sync now** control

Outbound snapshots are queued by the system (`transferUserInfo` / `transferFile` queues). Apply is idempotent.

### Apply rules (`SyncMerge`)

1. Ignore entities the local device owns when they appear in a peer snapshot (except empty-store bootstrap: if local has zero drink types and peer sends types, accept once).
2. For peer-owned entities: upsert by `id`; if incoming `updatedAt` is older than local copy of a **peer-owned** row, skip (should be rare under role ownership).
3. Soft-deleted drink types: set `deletedAt`; UI hides them; Watch presets list excludes `deletedAt != nil`.
4. Apply `deletedSessionIds` / `deletedDrinkLogIds` on iPhone by removing matching rows if present.

## iPhone catalog UI

- Navigation: **Stats** | **Drink types** (and a simple **Profile** entry: weight + sex).
- Drink types: list name, volume, ABV; add / edit sheet; delete (sets `deletedAt`, then sync).
- No photos.
- After catalog or profile save → enqueue iPhone snapshot.

## Watch behavior

- Continue logging against local store; after log/undo/end → enqueue Watch snapshot (sessions + logs + deletedIds).
- On receiving iPhone snapshot: replace/upsert catalog and profile; refresh Tonight preset list.
- If catalog empty on first launch, still seed presets; iPhone may later overwrite via sync.

## Schema migration

SwiftData lightweight migration (or recreate-with-defaults for debug) to add:

- `updatedAt: Date` on `UserProfile`, `DrinkType`, `DrinkingSession`, `DrinkLog` (default `.now` on existing rows at migration)
- `deletedAt: Date?` on `DrinkType` (default `nil`)

Bump any store metadata as required by the project’s SwiftData versioning practice.

## Testing

| Layer | Cases |
|---|---|
| `SyncMerge` unit | Watch log appears on empty iPhone; iPhone drink type appears on Watch; peer cannot overwrite owned entity; tombstone hides type; deletedIds remove log; older `updatedAt` skipped |
| Manual | Paired devices: log on Watch → Stats on iPhone; edit type on iPhone → Watch list updates |

## Wiki / ADR outcomes

- Amend [002](../../wiki/decisions/002-sync-watchconnectivity.md) with role ownership + snapshot transport
- New ADR: role-based sync ownership (or fold into 002)
- Update [sync](../../wiki/systems/sync.md), [persistence](../../wiki/systems/persistence.md), [iphone-app](../../wiki/platforms/iphone-app.md), [drink-type](../../wiki/concepts/drink-type.md), [synthesis](../../wiki/synthesis.md)

## Open questions closed by this design

- Direction → bidirectional  
- Conflicts → role-based ownership  
- Slice → sync + catalog CRUD  
- Transport → WC snapshot (userInfo/file)  
- Catalog deletes → soft tombstones  

> Open question: Prefer always-`transferFile` vs dual path by size? (Implementer may choose always-file; document in plan.)

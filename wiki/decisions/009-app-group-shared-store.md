---
title: "ADR 009: App Group shared store"
type: decision
updated: 2026-07-30
sources: []
---

# ADR 009: App Group shared store

## Status

Accepted (2026-07-30) — **amended same day:** App Group is per-device only; does **not** sync Watch ↔ iPhone

## Context

Watch MVP stores data in a Watch-local SwiftData container. We wanted shared models and a single store configuration for both targets via **`BeerCoasterCore`**. An earlier assumption treated App Group as a Watch↔iPhone sync mechanism; Apple App Groups share storage among processes on the **same physical device** only (app + extensions/widgets). Watch and iPhone are separate devices with separate filesystems.

## Decision

- **App Group:** `group.eu.tamascom.concepts.BeerCoaster` — each target opens SwiftData with the same App Group id for **same-device** sharing (e.g. future widgets/extensions) and consistent store configuration.
- **Shared package:** Local Swift package **`BeerCoasterCore`** holds SwiftData models, [alcohol math](../systems/alcohol-math.md), and stats query helpers. Both app targets depend on it.
- **Per-device store:** Watch and iPhone each have their **own** SwiftData store (each using the App Group container on that device). They are **not** the same on-disk database across devices.
- **Cross-device sync:** **Not** provided by App Group. Watch ↔ iPhone alignment uses shipped [WatchConnectivity](002-sync-watchconnectivity.md) snapshots ([013](013-sync-role-ownership.md)); CloudKit remains deferred for multi-device-beyond-pair.
- **One-time migration (Watch):** On first Watch launch after App Group adoption, if that device’s App Group store is empty and a legacy Watch-local store exists, copy into the App Group store on the Watch. Idempotent on later launches.

## Consequences

- `BeerCoasterCore` + App Group entitlements remain valuable for shared code and same-device extensions
- iPhone [stats](../concepts/statistics.md) include Watch nights only after a Watch snapshot is delivered and applied
- [ADR 002](002-sync-watchconnectivity.md) + [013](013-sync-role-ownership.md) define role-owned snapshot sync; App Group stays per-device only
- Role ownership avoids dual-editor conflicts for the same entity family

Related: [Persistence](../systems/persistence.md), [Sync](../systems/sync.md), [002 — WatchConnectivity](002-sync-watchconnectivity.md), [iPhone app](../platforms/iphone-app.md), [Watch app](../platforms/watch-app.md).

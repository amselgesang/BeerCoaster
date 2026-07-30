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

Watch MVP stores data in a Watch-local SwiftData container. We wanted shared models and a single store configuration for both targets via **`BeerMateCore`**. An earlier assumption treated App Group as a Watch↔iPhone sync mechanism; Apple App Groups share storage among processes on the **same physical device** only (app + extensions/widgets). Watch and iPhone are separate devices with separate filesystems.

## Decision

- **App Group:** `group.eu.tamascom.concepts.BeerMate` — each target opens SwiftData with the same App Group id for **same-device** sharing (e.g. future widgets/extensions) and consistent store configuration.
- **Shared package:** Local Swift package **`BeerMateCore`** holds SwiftData models, [alcohol math](../systems/alcohol-math.md), and stats query helpers. Both app targets depend on it.
- **Per-device store:** Watch and iPhone each have their **own** SwiftData store (each using the App Group container on that device). They are **not** the same on-disk database across devices.
- **Cross-device sync:** **Not** provided by App Group. Watch logs do not appear on iPhone until a real transport ships ([WatchConnectivity](002-sync-watchconnectivity.md) and/or CloudKit). Until then, iPhone [stats](../concepts/statistics.md) reflect **iPhone-local** logs only.
- **One-time migration (Watch):** On first Watch launch after App Group adoption, if that device’s App Group store is empty and a legacy Watch-local store exists, copy into the App Group store on the Watch. Idempotent on later launches.

## Consequences

- `BeerMateCore` + App Group entitlements remain valuable for shared code and same-device extensions
- iPhone `StatsView` can ship empty until drinks are logged on iPhone **or** sync lands
- [ADR 002](002-sync-watchconnectivity.md) is the path for Watch↔iPhone alignment (no longer deferred as “optional” for that goal)
- No dual-editor conflict rules until both devices can edit a shared logical catalog via sync

Related: [Persistence](../systems/persistence.md), [Sync](../systems/sync.md), [002 — WatchConnectivity](002-sync-watchconnectivity.md), [iPhone app](../platforms/iphone-app.md), [Watch app](../platforms/watch-app.md).

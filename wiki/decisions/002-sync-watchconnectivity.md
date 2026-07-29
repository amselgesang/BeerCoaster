---
title: "ADR 002: WatchConnectivity sync"
type: decision
updated: 2026-07-29
sources:
  - raw/product-brief.md
---

# ADR 002: WatchConnectivity sync

## Status

Provisional (2026-07-29) — revisit when iPhone target exists

## Context

Watch and iPhone must share drink types and session logs. No iPhone target in the Xcode project yet.

## Decision

Prefer **WatchConnectivity** for paired-device sync as the first approach. Defer CloudKit/iCloud until a clear multi-device-beyond-pair need appears.

## Consequences

- Design models to transfer as small messages / file transfers
- Define conflict rules before shipping dual editors ([sync](../systems/sync.md) open questions)
- Revisit this ADR when adding the iPhone target and shared package

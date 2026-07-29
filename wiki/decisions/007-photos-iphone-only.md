---
title: "ADR 007: Photos iPhone-only (Watch text MVP)"
type: decision
updated: 2026-07-29
sources: []
---

# ADR 007: Photos iPhone-only (Watch text MVP)

## Status

Accepted (2026-07-29)

## Context

[Drink types](../concepts/drink-type.md) may eventually include optional photos for catalog identity. Watch screen space and MVP scope favor fast text-based logging.

## Decision

- **Watch MVP:** Text-only drink labels — **no photos or thumbnails** on Watch.
- **Later iPhone slice:** Optional drink photos managed on iPhone; not in Watch MVP data model (`photoURL` / image data omitted from MVP `DrinkType`).
- No Watch thumbnail sync in MVP.

## Consequences

- Watch UI uses name + preset layout only
- [Persistence](../systems/persistence.md) MVP models omit photo fields
- Photo storage location (app container vs App Group) defers until iPhone catalog CRUD ships
- [Sync](../systems/sync.md) photo transfer rules remain TBD for a later slice

Related: [Drink type](../concepts/drink-type.md), [Watch app](../platforms/watch-app.md), [iPhone app](../platforms/iphone-app.md).

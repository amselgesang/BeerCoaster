---
title: Watch app
type: platform
updated: 2026-07-29
sources:
  - raw/product-brief.md
---

# Watch app

Primary logging surface during a night. Must feel fast with minimal glances and taps.

## Jobs to be done

1. Pick a [drink type](../concepts/drink-type.md) and log it into the active [session](../concepts/session.md)
2. Show the live [BAC estimate](../concepts/bac-estimate.md) (see [Disclaimer](../concepts/disclaimer.md))
3. Optionally undo last log / glance session total

## UX principles

- Ergonomic: large targets, short hierarchy, readable outdoors/at night
- Estimate always labeled as estimate
- Prefer one-handed Digital Crown / tap flows over deep menus

## Codebase status

Exists as Xcode Watch App scaffold (`BeerMate Watch App/`) with placeholder UI. Product behavior not implemented yet.

Related: [Sync](../systems/sync.md), [Persistence](../systems/persistence.md).

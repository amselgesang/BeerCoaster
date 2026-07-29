---
title: Session
type: concept
updated: 2026-07-29
sources:
  - raw/product-brief.md
---

# Session

A **session** is one night out (or continuous drinking period): a timeline of logged drinks plus a running [BAC estimate](bac-estimate.md) (see [Disclaimer](disclaimer.md)).

## Responsibilities

- Group drink log events with timestamps
- Drive the Watch “tonight” UI
- Feed [statistics](statistics.md) after the night

## Lifecycle (draft)

1. Session becomes active when the user logs the first drink (or explicitly starts)
2. Each log references a [drink type](drink-type.md) (or a one-off custom amount — if supported later)
3. Estimate updates as drinks are added and as time passes (elimination)
4. Session ends when the user ends it or by a rule still to be decided

> Open question: Auto-start vs explicit start?
> Open question: Auto-end after N hours with no drinks, or only manual end?
> Open question: Can multiple sessions exist the same calendar day?

Related: [Watch app](../platforms/watch-app.md), [Persistence](../systems/persistence.md).

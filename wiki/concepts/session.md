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
- Drive the Watch “Tonight” home UI
- Feed [statistics](statistics.md) after the night (grams aggregated per [ADR 006](../decisions/006-stats-alcohol-grams.md))

## Lifecycle

Decision: [004 — Session auto-start, manual end](../decisions/004-session-autostart-manual-end.md).

1. **Start:** The first drink log creates an active session if none exists (`endedAt == nil`). At most one active session at a time.
2. **Log:** Each entry references a [drink type](drink-type.md); `alcoholGrams` is computed and stored at log time.
3. **Estimate:** Updates when drinks are added and as time passes (elimination); clamped to ≥ 0.
4. **Undo:** Removes the most recent log in the active session (no-op if empty).
5. **End:** User chooses **End night** in the session menu; sets `endedAt = now` (no-op if no active session).
6. **Next night:** The next log after end starts a new session. Multiple sessions on the same calendar day are allowed.

Related: [Watch app](../platforms/watch-app.md), [Persistence](../systems/persistence.md).

---
title: Session
type: concept
updated: 2026-07-30
sources:
  - raw/product-brief.md
---

# Session

A **session** is one night out (or continuous drinking period): a timeline of logged drinks plus a running [BAC estimate](bac-estimate.md) (see [Disclaimer](disclaimer.md)).

## Responsibilities

- Group drink log events with timestamps
- Drive the Watch “Tonight” home UI
- Provide per-drink **remaining alcohol grams** and **time to clear** via FIFO metabolism ([008](../decisions/008-fifo-remaining-alcohol.md); math in [Alcohol math](../systems/alcohol-math.md))
- Feed [statistics](statistics.md) after the night (grams aggregated per [ADR 006](../decisions/006-stats-alcohol-grams.md))

## Lifecycle

Decision: [004 — Session auto-start, manual end](../decisions/004-session-autostart-manual-end.md).

1. **Start:** The first drink log creates an active session if none exists (`endedAt == nil`). At most one active session at a time.
2. **Log:** Each entry references a [drink type](drink-type.md); `alcoholGrams` is computed and stored at log time.
3. **Estimate:** Widmark session formula unchanged; updates when drinks are added and as time passes; clamped to ≥ 0.
4. **Remaining / clear time:** FIFO remaining grams per drink and total metabolism time (`totalRemainingGrams / gramsPerHour`); shown on Tonight and **Session drinks** detail list. Refreshes with the same 3-minute clock as Estimate, plus immediately on log change.
5. **Undo:** Removes the most recent log in the active session (no-op if empty).
6. **End:** User chooses **End night** in the session menu; sets `endedAt = now` (no-op if no active session).
7. **Next night:** The next log after end starts a new session. Multiple sessions on the same calendar day are allowed.

Related: [Watch app](../platforms/watch-app.md), [Persistence](../systems/persistence.md), [Later releases](later-releases.md) (session goals idea).

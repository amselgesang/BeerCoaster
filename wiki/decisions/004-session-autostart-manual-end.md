---
title: "ADR 004: Session auto-start, manual end"
type: decision
updated: 2026-07-29
sources: []
---

# ADR 004: Session auto-start, manual end

## Status

Accepted (2026-07-29)

## Context

A [session](../concepts/session.md) groups tonight's drink logs and drives the live estimate on Watch. The product needed a clear lifecycle rule that minimizes taps while letting the user close out a night explicitly.

## Decision

- **Auto-start:** The first drink log creates an active session if none exists (`endedAt == nil`).
- **Manual end only:** The user ends the night via **End night** in the session menu; no auto-end on time or sobriety estimate.
- **At most one active session** at a time.
- **Undo** removes the most recent log in the active session (no-op if empty).
- **End night** sets `endedAt = now` on the active session (no-op if none).
- The next log after end starts a **new** session.

## Consequences

- Watch session menu includes Undo last log, End night, Edit profile
- Empty state copy: “Tap a drink to start the night” (logging both starts the session and adds the drink)
- No time-based or estimate-based session closure in MVP
- Multiple sessions on the same calendar day are allowed (each ended night is its own session)

Related: [Session](../concepts/session.md), [Watch app](../platforms/watch-app.md), [Persistence](../systems/persistence.md).

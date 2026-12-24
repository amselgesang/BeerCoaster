---
title: "ADR 008: FIFO remaining alcohol"
type: decision
updated: 2026-12-24
sources: []
---

# ADR 008: FIFO remaining alcohol

## Status

Accepted (2026-07-29)

## Context

Users want to see how each logged drink’s alcohol is estimated to clear over time, plus a **time to clear** signal on Tonight. The headline [BAC estimate](../concepts/bac-estimate.md) originally used a single Widmark pass over the whole [session](../concepts/session.md); remaining grams need a separate, educational breakdown that reuses the same β, weight, and *r*.

## Decision

- **Remaining model:** FIFO burn — oldest drink first; constant grams/hour derived from β (see [Alcohol math](../systems/alcohol-math.md)).
- **Session Estimate %:** derived from total FIFO remaining grams ([001](../decisions/001-bac-as-estimate.md)). _Amended 2026-12-24:_ the original single pass from the earliest log showed 0 after a soft drink or a cleared gap.
- **Metabolism time on Tonight:** `totalRemainingGrams / gramsPerHour`; display e.g. `Est. ~2h 10m left` or `Clear` when zero.
- **Session drinks Disclaimer:** link to Disclaimer from the detail screen header.
- **UI:** Summary on Tonight (metabolism time + tappable drink count / grams left); full **Session drinks** detail list on [Watch app](../platforms/watch-app.md) — newest first rows, FIFO compute oldest first.
- **Refresh:** Single shared `now` on Tonight — every **3 minutes** while session active, plus immediately on log / undo / end and on appear. Estimate % and remaining stay in sync.
- **Soft drinks:** `alcoholGrams == 0` → remaining always 0; no burn budget consumed.
- **Not persisted:** Remaining grams are computed at read time, not stored on disk.

## Consequences

- Pure `SessionMetabolism` + `eliminationGramsPerHour` in app code; unit-testable with fixed clocks (70 kg male ≈ 7.14 g/h fixture).
- [Session](../concepts/session.md) concept gains drink-list + clear-time responsibilities; undo last remains the edit path (no per-row delete).
- Remaining labels carry **estimate** disclaimer ([Disclaimer](../concepts/disclaimer.md)).
- iPhone UI for session drink list is out of scope for this slice.

Related: [Alcohol math](../systems/alcohol-math.md), [Session](../concepts/session.md), [Watch app](../platforms/watch-app.md).

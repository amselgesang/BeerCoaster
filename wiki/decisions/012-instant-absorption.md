---
title: "ADR 012: Instant absorption"
type: decision
updated: 2026-07-30
sources: []
---

# ADR 012: Instant absorption

## Status

Accepted (2026-07-30)

## Context

The [BAC estimate](../concepts/bac-estimate.md) Widmark pass and [FIFO remaining](../decisions/008-fifo-remaining-alcohol.md) model need a rule for when logged alcohol enters the estimate. Options included instant absorption at log time vs a delay or absorption ramp.

## Decision

**Instant absorption for v1:** Alcohol grams enter the estimate and FIFO remaining model at `loggedAt`. Keep current Widmark + FIFO behavior ([001](../decisions/001-bac-as-estimate.md), [008](../decisions/008-fifo-remaining-alcohol.md)). No absorption delay or ramp in this slice.

UI labeling and [disclaimer](../concepts/disclaimer.md) policy unchanged.

## Consequences

- Closes the absorption-timing open question on [BAC estimate](../concepts/bac-estimate.md) and [synthesis](../synthesis.md)
- Custom β or absorption delay/ramp remain out of scope until explicitly revisited
- Log-time `alcoholGrams` is the single source of truth for both estimate and stats aggregation

Related: [Alcohol math](../systems/alcohol-math.md), [BAC estimate](../concepts/bac-estimate.md), [008 — FIFO remaining alcohol](../decisions/008-fifo-remaining-alcohol.md).

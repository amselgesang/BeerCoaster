---
title: "ADR 001: BAC as estimate"
type: decision
updated: 2026-07-29
sources:
  - raw/product-brief.md
---

# ADR 001: BAC as estimate

## Status

Accepted (2026-07-29)

## Context

The product needs a calculated alcohol level on Watch during a night. True BAC requires clinical measurement; user parameters and metabolism vary widely.

## Decision

Ship a **Widmark-style estimate**, always labeled as an estimate, with a prominent [Disclaimer](../concepts/disclaimer.md). Do not claim medical or legal accuracy.

## Consequences

- UI copy must say "Estimate"
- [Alcohol math](../systems/alcohol-math.md) documents formula and open parameters
- Personalization settled in [003](../decisions/003-personalization-weight-sex.md) (weight + sex; fixed β)
- Avoid HealthKit "medical" positioning for v1

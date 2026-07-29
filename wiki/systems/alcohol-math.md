---
title: Alcohol math
type: system
updated: 2026-07-29
sources:
  - raw/product-brief.md
---

# Alcohol math

How BeerMate turns drink logs into grams of alcohol and an **estimated** BAC. Always pair with [Disclaimer](../concepts/disclaimer.md).

## Grams of pure alcohol (per drink)

Using ethanol density **0.789 g/ml**:

$$
\text{grams} = \text{volume\_ml} \times (\text{ABV\%} / 100) \times 0.789
$$

Example: 500 ml at 5% ABV → $500 \times 0.05 \times 0.789 ≈ 19.7$ g. Soft drink (0% ABV) → 0 g.

`alcoholGrams` is computed at log time and stored on each drink log ([persistence](persistence.md)).

## Widmark-style BAC estimate

Working unit: **g/dL** (percent BAC style). Display shows numeric estimate with `%` and caption “Estimate”.

$$
\text{BAC\_g\_per\_dL} \approx \left(\frac{\text{alcohol\_grams}}{\text{body\_weight\_grams} \times r}\right) \times 100 - (\beta \times \text{hours})
$$

### Settled constants

Decision: [003 — Personalization](../decisions/003-personalization-weight-sex.md).

| Parameter | Value |
|---|---|
| Distribution ratio *r* (male) | 0.68 |
| Distribution ratio *r* (female) | 0.55 |
| Elimination rate β | 0.015 g/dL/hour |
| Ethanol density | 0.789 g/ml |

The **× 100** factor converts mass fraction into g/dL (body-water density ≈ 1 g/mL). Denominator is body-water mass (`body_weight_grams × r`).

Policy: [001 — BAC as estimate](../decisions/001-bac-as-estimate.md). Product concept: [BAC estimate](../concepts/bac-estimate.md).

> Open question: Model absorption delay or assume instant absorption for v1?

## Session aggregation

Sum `alcoholGrams` from logs in the active [session](../concepts/session.md) with timestamps; subtract β × elapsed hours; clamp display to **≥ 0**. Watch refreshes estimate on appear and every **30 seconds** while a session is active.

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

Using ethanol density ≈ 0.789 g/ml:

$$
\text{grams} = \text{volume\_ml} \times (\text{ABV\%} / 100) \times 0.789
$$

Example: 500 ml at 5% ABV → $500 \times 0.05 \times 0.789 ≈ 19.7$ g.

## Widmark-style BAC estimate (draft)

Working unit: **g/dL** (percent BAC style). A common simplified form:

$$
\text{BAC\_g\_per\_dL} \approx \left(\frac{\text{alcohol\_grams}}{\text{body\_weight\_grams} \times r}\right) \times 100 - (\beta \times \text{hours})
$$

Where:

- $r$ is a distribution ratio (often ~0.68 male / ~0.55 female in textbook examples — **not settled for BeerMate**)
- $\beta$ is an elimination rate in **g/dL per hour** (textbook crude value ≈ 0.015 g/dL/hour — **not settled**)

The conventional **× 100** factor converts that mass fraction into g/dL (assuming body-water density ≈ 1 g/mL) so $\beta$ and BAC share the same unit. The denominator is body-water mass (`body_weight_grams × r`), not raw body weight.

Policy: [001 — BAC as estimate](../decisions/001-bac-as-estimate.md). Product concept: [BAC estimate](../concepts/bac-estimate.md).

> Open question: Exact units for on-screen BAC (e.g. ‰ vs g/dL)?
> Open question: Default $r$ / $\beta$ if user skips personalization?
> Open question: Model absorption delay or assume instant absorption for v1?

## Session aggregation

Sum drinks in the [session](../concepts/session.md) with timestamps; recompute estimate as time advances (Watch timeline / periodic refresh).

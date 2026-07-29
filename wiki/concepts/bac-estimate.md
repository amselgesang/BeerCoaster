---
title: BAC estimate
type: concept
updated: 2026-07-29
sources:
  - raw/product-brief.md
---

# BAC estimate

The on-device **estimated** blood alcohol concentration (or equivalent display) computed from logged drinks over a [session](session.md).

**Read [Disclaimer](disclaimer.md) first.** This number is for personal awareness during a night — not medical or legal use.

## Product role

- Primary glanceable metric on the [Watch](../platforms/watch-app.md)
- Updates when a drink is logged and as elimination progresses over time
- Policy decision: [001 — BAC as estimate](../decisions/001-bac-as-estimate.md)

## Widmark-style estimate

BeerMate uses a simplified **Widmark-style** model: pure alcohol from logged drinks, distributed across body water, minus linear elimination over elapsed time. The result is an **estimate** for personal awareness — not a measured BAC.

### Inputs

| Input | Source / role |
|---|---|
| Alcohol grams | Derived from each logged [drink type](drink-type.md): volume × ABV × ethanol density (≈ 0.789 g/ml) (see [alcohol math](../systems/alcohol-math.md)) |
| Elapsed hours | Time since each drink in the active [session](session.md) |
| Body weight | User parameter for the Widmark denominator |
| Distribution ratio (*r*) | Body-water fraction in the Widmark denominator |
| Elimination rate (β) | Per-hour alcohol clearance subtracted over elapsed time (g/dL/hour in the [alcohol math](../systems/alcohol-math.md) convention) |

> Open question: Absorption timing — does v1 assume instant absorption, or model a delay/ramp?
> Open question: Required body-weight input — collect at onboarding, default placeholder, or hide estimate until set?
> Open question: How is *r* chosen (sex-based default, user-selectable, other)?
> Open question: Fixed β, user-adjustable, or profile-derived?

Full formula, unit conventions, and implementation detail: [alcohol math](../systems/alcohol-math.md).

## Display guidance (draft)

- Label it as “Estimate” in the UI
- Keep disclaimer accessible from estimate screens
- Prefer calm, readable typography over alarmist styling for v1

> Open question: Display as ‰, %, or a simpler relative “level” scale?
> Open question: Which personalization inputs are required before showing a number?

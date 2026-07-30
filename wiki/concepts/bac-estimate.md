---
title: BAC estimate
type: concept
updated: 2026-07-30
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

BeerCoaster uses a simplified **Widmark-style** model: pure alcohol from logged drinks, distributed across body water, minus linear elimination over elapsed time. The result is an **estimate** for personal awareness — not a measured BAC.

### Inputs

| Input | Source / role |
|---|---|
| Alcohol grams | Stored on each log from [drink type](drink-type.md) volume × ABV × 0.789 g/ml ([alcohol math](../systems/alcohol-math.md)) |
| Elapsed hours | Time since each drink in the active [session](session.md) |
| Body weight | Required at onboarding (`bodyWeightKg`) |
| Distribution ratio (*r*) | From sex: 0.68 male / 0.55 female ([003](../decisions/003-personalization-weight-sex.md)) |
| Elimination rate (β) | Fixed 0.015 g/dL/hour for all users ([003](../decisions/003-personalization-weight-sex.md)) |

**Absorption:** Instant at `loggedAt` — alcohol grams enter the estimate and FIFO remaining model at log time ([012](../decisions/012-instant-absorption.md)). No delay or ramp in v1.

Full formula and constants: [alcohol math](../systems/alcohol-math.md).

## Display guidance

- Label as “Estimate” in the UI; show numeric value with `%` suffix
- Keep disclaimer accessible from estimate screens
- Prefer calm, readable typography over alarmist styling
- Clamp displayed value to ≥ 0
- Refresh on appear and every **3 minutes** while a session is active, plus **immediately** on log / undo / end (shared with remaining grams and metabolism time per [ADR 008](../decisions/008-fifo-remaining-alcohol.md))

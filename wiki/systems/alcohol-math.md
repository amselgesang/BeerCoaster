---
title: Alcohol math
type: system
updated: 2026-12-24
sources:
  - raw/product-brief.md
---

# Alcohol math

How BeerCoaster turns drink logs into grams of alcohol and an **estimated** BAC. Always pair with [Disclaimer](../concepts/disclaimer.md).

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

Decision: [012 — Instant absorption](../decisions/012-instant-absorption.md). Alcohol grams enter the estimate and FIFO remaining model at `loggedAt`; no absorption delay or ramp in v1.

## Session aggregation

For the active [session](../concepts/session.md):

1. Compute `totalRemainingGrams` at “now” with the FIFO model below.
2. Convert those grams with the Widmark formula, with `hours` = 0 (elimination is already applied).

Elimination therefore only runs while there is alcohol left. Soft drinks and cleared gaps do not lower the estimate of a later drink. Without such gaps the result equals a single Widmark pass from the first log.

Do **not** sum per-drink BAC estimates with separate β × hours per log — that applies elimination multiple times and understates the session estimate.

Decision: [008 — FIFO remaining alcohol](../decisions/008-fifo-remaining-alcohol.md). The headline session **Estimate %**, remaining grams and metabolism time all come from the same FIFO model.

Watch refreshes Estimate on appear and every **3 minutes** while a session is active, plus immediately when logs change; SwiftData `@Query` also refreshes on log mutations.

## Elimination rate in grams per hour

Convert β to a constant burn rate in pure alcohol grams:

$$
\text{gramsPerHour} = \beta \times \frac{\text{body\_weight\_grams} \times r}{100}
$$

With β = 0.015 g/dL/h. Example: 70 kg male (*r* = 0.68) → ≈ **7.14 g/h**.

## FIFO remaining alcohol

Per-drink **remaining grams** simulate metabolism at `gramsPerHour`, burning only the **oldest drink that still has remaining > 0** (FIFO queue). Simulation runs from the earliest `loggedAt` up to query time **`at`** — never past `at`.

1. Sort session logs **oldest → newest** by `loggedAt`.
2. A drink **enters the queue only at its `loggedAt`** — it is not eligible for burn before that time.
3. Walk the timeline from the earliest log to `at`: at each drink’s `loggedAt`, add that drink to the queue; **between events**, apply burn at constant `gramsPerHour` against the front of the queue for **already-logged drinks only** (burn does not affect drinks whose `loggedAt` is still in the future).
4. When the front drink reaches 0, burn continues against the next drink in the queue.
5. Soft drinks (`alcoholGrams == 0`): remaining always 0; they do not consume burn budget.
6. Clamp each remaining to **≥ 0**.

Output per drink: `originalGrams`, `remainingGrams`, `fractionRemaining` (0 if original is 0).

Also compute:

- `totalRemainingGrams` = sum of per-drink `remainingGrams`
- **`remainingMetabolismTime`** = `totalRemainingGrams / gramsPerHour` (hours), or `0` if `gramsPerHour == 0` or total remaining is 0

Display metabolism time compactly on Watch (e.g. `~2h 10m`; omit hours if under 1h; `Clear` / `0m` when remaining is 0). UI lists drinks **newest first**; FIFO compute order is oldest first.

Remaining grams and metabolism time are **estimates** — same β/*r*/weight and the same FIFO model as the session Estimate. See [Disclaimer](../concepts/disclaimer.md).

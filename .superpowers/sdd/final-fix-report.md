# LLM Wiki Final Fix Report

**Branch:** `feature/llm-wiki`  
**Date:** 2026-07-29

## Changes applied

### Important

1. **`wiki/systems/alcohol-math.md`** — Pinned working unit to **g/dL**; Widmark formula now includes conventional **× 100** factor; β documented as ≈ 0.015 g/dL/hour (not settled). Switched formulas from `\[...\]` to `$$...$$`. Kept disclaimer link and open questions.

2. **`wiki/concepts/bac-estimate.md`** — Merged inputs into one table (`Input | Source / role`); moved all Open question callouts below the table.

3. **iPhone/Xcode framing**
   - **`wiki/platforms/iphone-app.md`** — Documents existing `BeerMate` watchapp2-container target (no Sources phase); advises adding sources to container, not a second iOS target.
   - **`wiki/synthesis.md`** — Added contradiction note vs earlier "no iPhone target" framing.
   - **`wiki/overview.md`** — Softened gap sentence: container exists, no iPhone feature sources.

### Minor

4. **`wiki/concepts/session.md`** — Disclaimer link alongside BAC estimate mention.
5. **`wiki/concepts/statistics.md`** — Disclaimer link on estimated peak BAC open question.
6. **`AGENTS.md`** — Replaced literal `[[wikilinks]]` with "Obsidian-style double-bracket wikilinks".

### Not modified (per instructions)

- `raw/product-brief.md`
- Watch/iOS Swift sources and `project.pbxproj`

## Verification

```bash
grep -q "× 100\|* 100" wiki/systems/alcohol-math.md
grep -q '\$\$' wiki/systems/alcohol-math.md
grep -q "disclaimer.md" wiki/concepts/session.md
grep -q "disclaimer.md" wiki/concepts/statistics.md
grep -qi "container" wiki/platforms/iphone-app.md
! grep -R '\[\[' wiki/
! grep '\[\[' AGENTS.md
```

### Output

```
=== verify 1 ===
PASS
=== verify 2 ===
PASS
=== verify 3: table integrity ===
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
=== verify 4 ===
PASS
=== verify 5 ===
PASS
=== verify 6 ===
PASS
=== verify 7 ===
PASS
=== verify 8 ===
PASS
```

All eight checks passed.

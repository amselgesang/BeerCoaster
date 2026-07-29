---
title: "ADR 003: Personalization — weight and sex"
type: decision
updated: 2026-07-29
sources: []
---

# ADR 003: Personalization — weight and sex

## Status

Accepted (2026-07-29)

## Context

The [BAC estimate](../concepts/bac-estimate.md) uses a Widmark-style formula with distribution ratio *r* and elimination rate β. The product brief left personalization inputs open; the Watch MVP must collect enough data to show a number on first use without over-complicating onboarding.

## Decision

Collect **body weight (kg)** and **sex** (`male` | `female`) at onboarding. Map sex to fixed distribution ratios: **r = 0.68** (male), **r = 0.55** (female). Use a fixed elimination rate **β = 0.015 g/dL/hour** for all users (not user-adjustable in MVP).

Profile is required before the Tonight home screen; disclaimer acceptance is stored on the same profile.

## Consequences

- Onboarding must collect weight + sex + disclaimer accept before logging
- [Alcohol math](../systems/alcohol-math.md) documents settled *r* and β constants
- No custom β or advanced metabolism tuning in Watch MVP
- Absorption timing remains an open modeling question ([alcohol math](../systems/alcohol-math.md))

Related: [BAC estimate](../concepts/bac-estimate.md), [Watch app](../platforms/watch-app.md), [Persistence](../systems/persistence.md) (`UserProfile` model).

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
- Formula and units documented in [alcohol math](../systems/alcohol-math.md)
- Policy decision: [001 — BAC as estimate](../decisions/001-bac-as-estimate.md)

## Display guidance (draft)

- Label it as “Estimate” in the UI
- Keep disclaimer accessible from estimate screens
- Prefer calm, readable typography over alarmist styling for v1

> Open question: Display as ‰, %, or a simpler relative “level” scale?
> Open question: Which personalization inputs are required before showing a number?

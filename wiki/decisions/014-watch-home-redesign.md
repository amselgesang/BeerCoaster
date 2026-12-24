---
title: "ADR 014: Watch home redesign and two languages"
type: decision
updated: 2026-12-24
sources: []
---

# ADR 014: Watch home redesign and two languages

## Status

Accepted (2026-12-24)

## Context

On a real Apple Watch the first version was awkward: several lines of small text came before the drink buttons, the link to the drink list did not look tappable, the log confirmation appeared below the list, and End night sat next to Undo without a confirmation.

## Decision

- **Home:** one large [estimate](../concepts/bac-estimate.md), time to clear, and two full-width buttons: log the last drink again, or choose another.
- **New night:** opens directly on the drink picker, a grid of large tiles.
- **After logging:** for 5 seconds the home screen shows the logged drink and **Undo**. The repeat button is hidden meanwhile, so a double tap does not log twice.
- **Tonight’s drinks:** opened by tapping the estimate. Holds the list, Undo Last Drink, About the Estimate and End Night, which now asks for confirmation. The separate session menu is gone.
- **Unit:** the Watch shows per mille (‰) in every language; the internal unit stays g/dL.
- **Time to clear:** always rounded **up**, to 5 minutes under an hour and to half hours above.
- **Languages:** English and Hungarian through String Catalogs, following the device language. Untouched presets are translated on display only; they stay stored under their English name, so [sync](../systems/sync.md) is unchanged.
- **Driving:** the [disclaimer](../concepts/disclaimer.md) and onboarding say plainly not to use the estimate to decide about driving.

## Consequences

- Rounding lives in `ClearTime` in `BeerCoasterCore` and is unit tested
- New UI text needs an entry in the String Catalog of its target

Related: [Watch app](../platforms/watch-app.md), [Default drink presets](005-default-drink-presets.md).

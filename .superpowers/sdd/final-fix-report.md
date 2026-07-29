# BeerMate Watch MVP — Final review fixes

**Branch:** `feature/watch-mvp`  
**Date:** 2026-07-29

## Summary

| Finding | Severity | Status |
|---------|----------|--------|
| `NightStore.currentEstimate` summed per-drink BAC (multi β elimination) | Critical | Fixed |
| Missing regression test for session-level estimate | Critical/Important | Fixed |
| Haptic on drink log | Important | Fixed |
| Auto-clear log confirmation + clear on undo/end | Important | Fixed |
| Observe sessions/logs for structural UI updates | Important | Fixed |
| Empty `BeerMate_Watch_AppTests.swift` | Minor | Removed |
| Wiki session aggregation wording | Minor | Updated |

## Critical: Session-level BAC (`NightStore.swift`)

**Before:** Looped logs and called `estimatedBACgPerDl` per drink with hours since each `loggedAt`, summing results — β applied N times (5 beers @ T+3h → ~0.00).

**After:** Sum `alcoholGrams`, `start = min(loggedAt)`, single `estimatedBACgPerDl(totalGrams, …, hours since start)` with one clamp.

## Test evidence

```bash
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
xcodebuild test -project BeerMate.xcodeproj -scheme "BeerMate Watch App" \
  -destination 'platform=watchOS Simulator,name=Apple Watch Series 11 (46mm)' \
  -only-testing:"BeerMate Watch AppTests"
```

**Result:** `** TEST SUCCEEDED **` (2026-07-29 ~13:29 +0200)

| Test | Result |
|------|--------|
| `NightStoreTests/currentEstimateAggregatesSessionEliminationOnce()` | passed (0.081s) |
| `NightStoreTests/seedsFourPresets()` | passed |
| `NightStoreTests/firstLogStartsSession()` | passed |
| `NightStoreTests/softDrinkAddsZeroGrams()` | passed |
| `NightStoreTests/undoRemovesLastLog()` | passed |
| `NightStoreTests/endNightClearsActiveSession()` | passed |
| `AlcoholMathTests/*` (4 cases) | passed |

**Regression scenario:** 70 kg male, 5× beer (19.725 g) at time T, estimate at T+3h → ~0.162 (`abs(estimate - 0.162) < 0.01`, `estimate > 0.01`).

## UI / UX

- **TonightView:** `WKInterfaceDevice.current().play(.click)` on log (watchOS); `@Query` active sessions; `.task(id: flashMessage)` clears after 2s.
- **SessionMenuView:** `$flashMessage` binding cleared on undo / end night.

## Docs

- `wiki/systems/alcohol-math.md` — session aggregation documents single Widmark pass; warns against per-drink sum.

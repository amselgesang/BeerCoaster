# Session Drink List + FIFO Remaining Alcohol — Design Spec

Date: 2026-07-29  
Status: Approved for implementation planning  
Depends on: `docs/superpowers/specs/2026-07-29-watch-mvp-design.md`

## Purpose

Add a **session drink list** on Watch that shows each logged drink with time, name, original alcohol grams, and **remaining alcohol grams** as metabolism progresses. Remaining uses **FIFO burn** at a constant grams/hour derived from the existing Widmark β, weight, and sex.

## Decisions

| Topic | Choice |
|---|---|
| Remaining model | FIFO burn (oldest drink first) |
| Placement | Summary on Tonight + full detail screen |
| Row display | Time, name, original→remaining grams (1 decimal), progress bar; newest first |
| Session Estimate % | Unchanged (current Widmark session formula) |
| Main-screen metabolism time | Total time until FIFO remaining grams ≈ 0 |
| Remaining + Estimate refresh | Every **3 minutes**, or immediately when the log changes (also on appear) |

## Goals

- Show how each drink’s alcohol is estimated to clear over time
- Show **total remaining metabolism time** on the Tonight (main) screen
- Keep logging UX on Tonight uncluttered
- Unit-test FIFO math with fixed clocks
- Document math in the wiki

## Non-goals

- Changing the headline BAC estimate formula
- Persisting remaining on disk
- Editing/deleting individual logs from the list (undo last remains the edit path)
- iPhone UI for this list

## Metabolism math

### Grams/hour from β

\[
\text{gramsPerHour} = \beta \times \frac{\text{bodyWeightGrams} \times r}{100}
\]

With β = 0.015 g/dL/h. Example: 70 kg male (r = 0.68) → ≈ **7.14 g/h**.

### FIFO algorithm

Inputs: session logs (each with `loggedAt`, `alcoholGrams`), profile (weight, r), time `at`.

1. Sort logs **oldest → newest**.
2. Simulate from the earliest `loggedAt` to `at` at constant `gramsPerHour`.
3. Burn applies only to the **oldest drink that still has remaining > 0**.
4. Between drink events (and after the last drink until `at`), burn continues against that front of the queue.
5. Soft drinks (`alcoholGrams == 0`): remaining always 0; they do not consume burn budget.
6. Clamp each remaining to ≥ 0.

Output per drink: `originalGrams`, `remainingGrams`, `fractionRemaining = remaining/original` (0 if original is 0).

Also compute:

- `totalRemainingGrams` = sum of per-drink `remainingGrams`
- **`remainingMetabolismTime`** = `totalRemainingGrams / gramsPerHour` (hours), or `0` if `gramsPerHour == 0` or total remaining is 0

Display as compact duration on Watch, e.g. `~2h 10m` (omit hours if under 1h; show `Clear` / `0m` when remaining is 0).

### Relationship to session Estimate

- **Estimate %** continues to use sum of `alcoholGrams` and a **single** β × hours from earliest log (existing `NightStore.currentEstimate`).
- **Remaining grams / metabolism time** are a separate educational breakdown using the same β/r/weight via grams/hour.
- UI labels remaining as an **estimate**.

## UI

### Tonight (main screen)

When `tonightDrinkCount > 0`, under the estimate / totals:

1. **Metabolism time (primary remaining signal)** — e.g. `~2h 10m to clear` (estimated). Always visible while there are session logs; shows `Clear` when remaining grams are 0.
2. **Tappable summary** — e.g. `3 drinks · 12.4 g left` → navigates to Session drinks.

Hidden when there are no logs in the active session.

### Refresh cadence

| Signal | Refresh |
|---|---|
| Headline Estimate %, remaining grams, and metabolism time on Tonight | Every **3 minutes** while session active; **immediately** on log / undo / end; on appear |
| Session drinks detail rows | Same `now` as Tonight when opened; update on appear; parent’s 3-minute clock when returning |

Use a **single** `now` clock on Tonight (one 3-minute timer + poke on log mutations) so Estimate and remaining stay in sync.

### Session drinks screen

- Navigation title: e.g. “Session drinks”
- Short caption: “Remaining is an estimate”
- Optional header: same total `~Xh Ym to clear` for consistency
- List **newest first**
- Each row:
  - Time `HH:mm`
  - Drink name (from `DrinkType` via `drinkTypeId`; fallback “Drink” if missing)
  - `19.7 → 8.2 g` (1 decimal)
  - Progress bar = remaining / original

## Engineering

| Piece | Responsibility |
|---|---|
| `AlcoholMath.eliminationGramsPerHour(...)` | β → g/h |
| `SessionMetabolism` (pure) | FIFO remaining rows + `totalRemainingGrams` + `remainingMetabolismTime` |
| `NightStore` (thin wrappers optional) | Resolve drink names / call metabolism |
| `SessionDrinksView` | Detail list UI |
| `TonightView` | Metabolism time + summary `NavigationLink`; shared 3-minute `now` for Estimate + remaining; immediate refresh on log change |

No SwiftData schema changes.

## Testing

- `eliminationGramsPerHour` for 70 kg male ≈ 7.14
- One drink after 1 hour: remaining ≈ original − gramsPerHour (clamped)
- Two drinks: after enough burn, oldest reaches 0 before newest decreases
- Soft drink remaining always 0
- Sum of remainings equals FIFO total remaining
- `remainingMetabolismTime ≈ totalRemainingGrams / gramsPerHour` (fixture with known grams/hour)

## Wiki updates

- ADR `008-fifo-remaining-alcohol.md`
- Update `wiki/systems/alcohol-math.md` (FIFO + grams/hour)
- Notes on `wiki/concepts/session.md` and `wiki/platforms/watch-app.md`
- Index + log entries

## Success criteria

- Tonight shows estimated **time to clear** from FIFO remaining grams
- User can open session drink list and see time, drink, original g, remaining g, and progress
- Remaining grams/time and Estimate % refresh every **3 minutes** or immediately when the log changes
- FIFO unit tests pass
- Headline Estimate formula unchanged (refresh interval becomes 3 minutes)
- Wiki documents FIFO remaining and metabolism time

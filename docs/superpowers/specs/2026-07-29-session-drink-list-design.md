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

## Goals

- Show how each drink’s alcohol is estimated to clear over time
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

### Relationship to session Estimate

- **Estimate %** continues to use sum of `alcoholGrams` and a **single** β × hours from earliest log (existing `NightStore.currentEstimate`).
- **Remaining grams** are a separate educational breakdown using the same β/r/weight via grams/hour.
- UI labels remaining as an **estimate**.

## UI

### Tonight summary

When `tonightDrinkCount > 0`, show a tappable summary under totals, e.g.:

`3 drinks · 12.4 g left` → navigates to Session drinks.

Hidden when there are no logs in the active session.

### Session drinks screen

- Navigation title: e.g. “Session drinks”
- Short caption: “Remaining is an estimate”
- List **newest first**
- Each row:
  - Time `HH:mm`
  - Drink name (from `DrinkType` via `drinkTypeId`; fallback “Drink” if missing)
  - `19.7 → 8.2 g` (1 decimal)
  - Progress bar = remaining / original
- Refresh with shared `now` / 30s timer while session active

## Engineering

| Piece | Responsibility |
|---|---|
| `AlcoholMath.eliminationGramsPerHour(...)` | β → g/h |
| `SessionMetabolism` (pure) | FIFO remaining rows from logs + profile + `at` |
| `NightStore` (thin wrappers optional) | Resolve drink names / call metabolism |
| `SessionDrinksView` | Detail list UI |
| `TonightView` | Summary `NavigationLink` |

No SwiftData schema changes.

## Testing

- `eliminationGramsPerHour` for 70 kg male ≈ 7.14
- One drink after 1 hour: remaining ≈ original − gramsPerHour (clamped)
- Two drinks: after enough burn, oldest reaches 0 before newest decreases
- Soft drink remaining always 0
- Sum of remainings equals FIFO total remaining

## Wiki updates

- ADR `008-fifo-remaining-alcohol.md`
- Update `wiki/systems/alcohol-math.md` (FIFO + grams/hour)
- Notes on `wiki/concepts/session.md` and `wiki/platforms/watch-app.md`
- Index + log entries

## Success criteria

- User can open session drink list from Tonight and see time, drink, original g, remaining g, and progress
- Remaining updates over time (30s / on appear)
- FIFO unit tests pass
- Headline Estimate behavior unchanged
- Wiki documents FIFO remaining

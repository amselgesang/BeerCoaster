# BeerCoaster iPhone-Blocking Decisions — Design Spec

Date: 2026-07-30  
Status: Approved for implementation planning  
Depends on: Watch MVP + session drink list specs; wiki under `wiki/`

## Purpose

Lock the open product/architecture questions that block the **iPhone feature slice** (shared store, stats windows/UI, absorption). This spec is the decision package; it does **not** implement catalog CRUD or the full iPhone UI — those follow in a later plan after wiki ADRs and (optionally) the shared-package migration plan.

## Decisions locked in this design

| Topic | Choice |
|---|---|
| Shared data | **App Group SwiftData** per device + **`BeerCoasterCore`** (same-device extensions); **not** Watch↔iPhone sync |
| Sync protocol | **WatchConnectivity** required for Watch ↔ iPhone alignment (not shipped in this slice); CloudKit deferred |
| Shared code | Local Swift package **`BeerCoasterCore`** (models, alcohol math, stats queries) |
| Stats metric | Pure alcohol grams (unchanged — ADR 006) |
| Stats windows | **Calendar week/month as default**; **toggle to rolling 7 / 30 days** |
| Stats log inclusion | Any drink log whose `loggedAt` falls in the window (**active session included**) |
| Stats first UI | **Total grams** (+ optional drink count) **+ one daily bar chart** |
| Absorption | **Instant** at log time (keep current Widmark + FIFO); no delay/ramp in v1 |

## Goals

- Clear ADRs and wiki so the next iPhone implementation plan has no open blockers on these topics
- Architecture that shares **code** (`BeerCoasterCore`) and per-device App Group layout; cross-device sync is a follow-on
- Stats behavior defined enough to implement queries and a first phone stats screen (iPhone-local until sync)

## Non-goals (this decision package)

- iPhone catalog CRUD UI
- Drink photos
- CloudKit / iCloud
- WatchConnectivity message/file protocol
- Custom β or absorption delay/ramp
- Shipping the `BeerCoasterCore` migration in this doc alone (covered by a follow-on implementation plan)

## Architecture

```
BeerCoasterCore (local Swift package)
├── SwiftData models (UserProfile, DrinkType, Session, DrinkLog, …)
├── AlcoholMath + SessionMetabolism (existing pure functions)
└── StatsQuery (window → total grams, daily buckets)

BeerCoaster (iOS)        → App Group SwiftData on the iPhone
BeerCoaster Watch App    → App Group SwiftData on the Watch
         │
         └── WatchConnectivity / CloudKit (follow-on) for cross-device alignment
```

### Amendment (2026-07-30)

App Groups do **not** share one database between Watch and iPhone. Each device has its own store. The implemented `StatsView` is **iPhone-local** until sync ships. ADR 009 / 002 and wiki sync/persistence pages were amended to match.

### Persistence

- Both targets enable App Group id `group.eu.tamascom.concepts.BeerCoaster` and open SwiftData with that group container **on their own device**.
- **Watch one-time migration:** if the Watch App Group store is empty and a legacy Watch-local store exists, copy into the Watch App Group store.
- Cross-device identity of records requires sync — not App Group.

### Sync

- **WatchConnectivity** (or later CloudKit) is required for Watch ↔ iPhone alignment ([002](../../wiki/decisions/002-sync-watchconnectivity.md)).
- First iPhone stats UI can ship reading the **iPhone-local** store only.

## Statistics

### Metric

Sum stored `alcoholGrams` on `DrinkLog` rows (computed at log time). Do not use standard drinks, drink counts, or peak Estimate as the primary metric.

### Windows

| Mode | Week | Month |
|---|---|---|
| **Default — calendar** | Current calendar week (locale week start) | Current calendar month (1st → end) |
| **Toggle — rolling** | Last 7×24h from `now` | Last 30×24h from `now` |

Implementation may expose a single “window mode” control (calendar vs rolling) applied to the selected scope (week vs month).

### Inclusion

Include every `DrinkLog` with `loggedAt` inside `[windowStart, windowEnd)`. Session `endedAt` does not gate inclusion; tonight’s active night counts if timestamps fall in range.

### First iPhone UI

1. Scope control: Week / Month  
2. Mode toggle: Calendar / Rolling  
3. Headline: total pure alcohol grams (optional secondary: drink count)  
4. One chart: daily bars of grams for days in the selected window  
5. Disclaimer accessible if any Estimate-related copy appears on the same surface (stats grams alone are historical totals, not BAC)

Query helpers (`totalGrams`, `dailyBuckets`) live in `BeerCoasterCore`.

## Estimate / absorption

- Keep **instant absorption**: alcohol grams enter the estimate and FIFO remaining model at `loggedAt`.
- No absorption delay or ramp in this slice.
- UI labeling and disclaimer policy unchanged (ADR 001 / disclaimer concept).

## Wiki / ADR outcomes (when implementing or filing)

Expected wiki updates (implementation or immediate doc follow-up):

| ADR | Action |
|---|---|
| 002 WatchConnectivity | Update status: App Group primary for paired store; WC deferred |
| New — App Group shared store | Record App Group + `BeerCoasterCore` decision |
| New — Stats windows & inclusion | Calendar default, rolling toggle, include by `loggedAt` |
| New — Stats first UI | Totals + daily bar chart |
| New — Instant absorption | Close absorption open question as instant for v1 |

Also refresh: `wiki/systems/persistence.md`, `wiki/systems/sync.md`, `wiki/concepts/statistics.md`, `wiki/concepts/bac-estimate.md`, `wiki/synthesis.md`, `wiki/platforms/iphone-app.md`.

## Testing notes (for follow-on plan)

- StatsQuery: calendar week edge (locale start), month boundary, rolling 7/30; empty window; active-session logs included
- Migration: legacy Watch store → Watch App Group store; idempotent second launch
- Each target opens its **own-device** App Group store with entitlements

## Open questions explicitly closed (with amendment)

- Shared **code** + per-device App Group layout → **BeerCoasterCore + App Group** ([009](../../wiki/decisions/009-app-group-shared-store.md)); cross-device sync → **WatchConnectivity** ([002](../../wiki/decisions/002-sync-watchconnectivity.md))
- Calendar vs rolling → **both** (calendar default)
- Stats UI density → **totals + one daily chart**
- Absorption delay → **instant**
- Ended-only vs any log → **any log by timestamp**

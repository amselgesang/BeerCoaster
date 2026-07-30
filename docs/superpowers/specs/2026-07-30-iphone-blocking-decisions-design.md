# BeerMate iPhone-Blocking Decisions — Design Spec

Date: 2026-07-30  
Status: Approved for implementation planning  
Depends on: Watch MVP + session drink list specs; wiki under `wiki/`

## Purpose

Lock the open product/architecture questions that block the **iPhone feature slice** (shared store, stats windows/UI, absorption). This spec is the decision package; it does **not** implement catalog CRUD or the full iPhone UI — those follow in a later plan after wiki ADRs and (optionally) the shared-package migration plan.

## Decisions locked in this design

| Topic | Choice |
|---|---|
| Shared data | **App Group + shared SwiftData** (one on-device store for Watch + iPhone) |
| Sync protocol | **WatchConnectivity deferred** for v1 dual-app; revisit only if App Group is insufficient when unpaired |
| Shared code | Local Swift package **`BeerMateCore`** (models, alcohol math, stats queries) |
| Stats metric | Pure alcohol grams (unchanged — ADR 006) |
| Stats windows | **Calendar week/month as default**; **toggle to rolling 7 / 30 days** |
| Stats log inclusion | Any drink log whose `loggedAt` falls in the window (**active session included**) |
| Stats first UI | **Total grams** (+ optional drink count) **+ one daily bar chart** |
| Absorption | **Instant** at log time (keep current Widmark + FIFO); no delay/ramp in v1 |

## Goals

- Clear ADRs and wiki so the next iPhone implementation plan has no open blockers on these topics
- Architecture that avoids dual-store conflict rules for paired Watch + iPhone
- Stats behavior defined enough to implement queries and a first phone stats screen later

## Non-goals (this decision package)

- iPhone catalog CRUD UI
- Drink photos
- CloudKit / iCloud
- WatchConnectivity message/file protocol
- Custom β or absorption delay/ramp
- Shipping the `BeerMateCore` migration in this doc alone (covered by a follow-on implementation plan)

## Architecture

```
BeerMateCore (local Swift package)
├── SwiftData models (UserProfile, DrinkType, Session, DrinkLog, …)
├── AlcoholMath + SessionMetabolism (existing pure functions)
└── StatsQuery (window → total grams, daily buckets)

BeerMate (iOS container)  ──┐
                            ├──► App Group SwiftData store
BeerMate Watch App          ──┘
```

### Persistence

- Both targets enable the same **App Group** identifier and open SwiftData against the shared container URL.
- **One-time migration:** on first launch after the change, copy/migrate existing Watch-local SwiftData into the App Group store if the shared store is empty and a legacy store exists.
- Catalog and session records are the same objects on both devices; editors do not need offline conflict merge rules for v1.

### Sync

- Supersedes the *provisional* preference in ADR 002 for the paired dual-app phase: App Group is the primary alignment mechanism.
- WatchConnectivity remains available as a future wake/fallback tool; not required to ship first iPhone features that read/write the shared store.
- CloudKit stays deferred until a multi-device-beyond-pair need appears.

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

Query helpers (`totalGrams`, `dailyBuckets`) live in `BeerMateCore`.

## Estimate / absorption

- Keep **instant absorption**: alcohol grams enter the estimate and FIFO remaining model at `loggedAt`.
- No absorption delay or ramp in this slice.
- UI labeling and disclaimer policy unchanged (ADR 001 / disclaimer concept).

## Wiki / ADR outcomes (when implementing or filing)

Expected wiki updates (implementation or immediate doc follow-up):

| ADR | Action |
|---|---|
| 002 WatchConnectivity | Update status: App Group primary for paired store; WC deferred |
| New — App Group shared store | Record App Group + `BeerMateCore` decision |
| New — Stats windows & inclusion | Calendar default, rolling toggle, include by `loggedAt` |
| New — Stats first UI | Totals + daily bar chart |
| New — Instant absorption | Close absorption open question as instant for v1 |

Also refresh: `wiki/systems/persistence.md`, `wiki/systems/sync.md`, `wiki/concepts/statistics.md`, `wiki/concepts/bac-estimate.md`, `wiki/synthesis.md`, `wiki/platforms/iphone-app.md`.

## Testing notes (for follow-on plan)

- StatsQuery: calendar week edge (locale start), month boundary, rolling 7/30; empty window; active-session logs included
- Migration: legacy Watch store → App Group; idempotent second launch
- Both targets can open the shared store in simulator/device with App Group entitlements

## Open questions explicitly closed

- App Group vs WatchConnectivity-first for paired data → **App Group**
- Calendar vs rolling → **both** (calendar default)
- Stats UI density → **totals + one daily chart**
- Absorption delay → **instant**
- Ended-only vs any log → **any log by timestamp**

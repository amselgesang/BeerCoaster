---
title: Log
type: hub
updated: 2026-12-24
sources: []
---

# Wiki Log

Append-only record of wiki operations.

## [2026-07-29] seed | Initial LLM wiki scaffold

- Schema: `AGENTS.md`
- Raw: `raw/product-brief.md`
- Hubs: overview, synthesis, index, log
- Concepts: session, drink-type, bac-estimate, statistics, disclaimer
- Platforms: watch-app, iphone-app
- Systems: alcohol-math, sync, persistence
- Decisions: 001-bac-as-estimate, 002-sync-watchconnectivity
- Source: design spec `docs/superpowers/specs/2026-07-29-llm-wiki-design.md`

## [2026-07-29] seed | Watch MVP decisions + app slice planning

- Decisions: 003-personalization-weight-sex, 004-session-autostart-manual-end, 005-default-drink-presets, 006-stats-alcohol-grams, 007-photos-iphone-only
- Updated: synthesis, session, drink-type, statistics, bac-estimate, alcohol-math, persistence, watch-app, index
- Source: design spec `docs/superpowers/specs/2026-07-29-watch-mvp-design.md`

## [2026-07-29] seed | FIFO remaining alcohol + session drink list

- Decision: 008-fifo-remaining-alcohol
- Updated: alcohol-math, session, watch-app, index, synthesis
- Source: design spec `docs/superpowers/specs/2026-07-29-session-drink-list-design.md`

## [2026-07-30] ingest | iPhone-blocking decisions

- Updated: 002-sync-watchconnectivity (App Group primary; WC deferred)
- Decisions: 009-app-group-shared-store, 010-stats-windows-and-inclusion, 011-stats-first-ui, 012-instant-absorption
- Updated: persistence, sync, statistics, bac-estimate, synthesis, iphone-app, watch-app, overview, index
- Closed open questions: App Group vs WC, stats windows, stats UI density, absorption timing, log inclusion by timestamp
- Source: design spec `docs/superpowers/specs/2026-07-30-iphone-blocking-decisions-design.md`

## [2026-07-30] ingest | BeerCoasterCore + App Group + iPhone stats shell

- Updated: iphone-app, overview, synthesis — stats-only iPhone shell shipped; catalog CRUD still deferred
- Code: `BeerCoasterCore` package, `SharedStore`, `StatsQuery`, `StatsView`; Watch + iPhone on App Group store
- Source: plan `docs/superpowers/plans/2026-07-30-beercoastercore-app-group-stats.md`

## [2026-07-30] seed | Activity faces + pub branding idea

- Updated: [Later releases](concepts/later-releases.md) — Activity Analog / Digital progress faces; optional pub brewery logo backgrounds
- Updated: index, synthesis, watch-app

## [2026-07-30] lint | App Group is per-device (re-scope)

- Amended: 009-app-group-shared-store, 002-sync-watchconnectivity — App Group does not sync Watch ↔ iPhone
- Updated: persistence, sync, overview, iphone-app, synthesis
- iPhone StatsView documented as iPhone-local until WatchConnectivity/CloudKit
- Spec note: `docs/superpowers/specs/2026-07-30-iphone-blocking-decisions-design.md` amendment

## [2026-07-30] ingest | WatchConnectivity sync design

- Amended: 002-sync-watchconnectivity — bidirectional snapshot sync; always `transferFile`; CloudKit deferred
- Decision: 013-sync-role-ownership — Watch owns sessions/logs; iPhone owns drink types/profile; soft-delete + deletedIds
- Updated: sync, index, synthesis
- Source: design spec `docs/superpowers/specs/2026-07-30-watchconnectivity-sync-design.md`

## [2026-07-30] ingest | WatchConnectivity sync + catalog CRUD shipped

- Updated: iPhone app, Watch app, drink type, persistence, sync, overview, synthesis
- Shipped: bidirectional always-`transferFile` snapshots, role-owned merge/apply, iPhone drink-type CRUD and profile editing
- Stats can include paired Watch sessions and logs after snapshot delivery
- Corrected ADR 013 to cite the design spec for the full `SyncSnapshot` wire shape
- Verified: `BeerCoasterCore` tests; Watch scheme tests; iPhone scheme build

## [2026-07-30] lint | Sync review hardening + wiki stale claims

- Preserve Watch disclaimer when iPhone profile snapshot sends `nil`; catalog replace drops Watch-only types
- Clear pending `deletedIds` only after successful `transferFile` finish; enqueue on WC activation/reachability
- Watch profile read-only post-onboarding; seed presets only on empty catalog (not when only tombstones remain)
- Updated: index, later-releases, ADR 009/002, iphone-app wording

## [2026-07-30] lint | Product rename to BeerCoaster

- Renamed product, bundle IDs, App Group, package `BeerCoasterCore`, Xcode targets, and documentation
- App Group data not migrated (clean reset)
- Source: design `docs/superpowers/specs/2026-07-30-beercoaster-rename-design.md`

## [2026-12-24] lint | Estimate gap fix + first-sync preset loss

- Amended: 008-fifo-remaining-alcohol — Estimate now comes from FIFO remaining grams
- Amended: 005-default-drink-presets — both devices seed fixed-ID presets; empty iPhone catalog ignored by Watch
- Updated: alcohol-math, synthesis

## [2026-12-24] ingest | Watch home redesign + English/Hungarian

- Decision: 014-watch-home-redesign
- Updated: watch-app, index
- Not yet verified on a Watch or simulator

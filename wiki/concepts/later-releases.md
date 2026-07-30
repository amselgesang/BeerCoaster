---
title: Later releases
type: concept
updated: 2026-07-30
sources: []
---

# Later releases

Feature ideas deferred past the shipped Watch MVP, iPhone companion (Stats / Drinks / Profile), and WatchConnectivity snapshot sync. These are **ideas**, not settled product requirements — scope, priority, and UX still need decisions before implementation.

Already deferred elsewhere (photos, CloudKit / multi-device-beyond-pair) stays on those pages; this page collects newer backlog ideas.

## Ideas backlog

### 1. Session goals and progress

Per-[session](session.md) goal setting with visible progress toward that goal (e.g. drink count, pure-alcohol grams, or another metric TBD).

> Open question: Goal unit (drinks vs grams vs estimate ceiling), whether soft drinks count, and what happens when the goal is exceeded.

### 2. Watch complications for night progress

Complications showing progress of [alcohol-level estimate](bac-estimate.md), remaining metabolism time, and goal completion (depends on session goals above). See [Disclaimer](disclaimer.md). Related approach: [Activity Analog / Digital faces](#5-activity-analog--digital-faces-with-pub-branding) below.

> Open question: Which complication families / sizes; refresh cadence vs battery; what to show when no active session.

### 3. Logo drink-out animation

Animation of the BeerCoaster logo drinking out the beer and resolving into a check — likely as delight feedback after a successful log or when a session goal completes.

> Open question: Trigger (every log vs goal complete vs first log of the night); Watch-only vs shared brand motion on iPhone.

### 4. Beer-coaster recording UI

A beer-coaster-styled UI for recording consumption in pubs — simple tally marks / lines on a coaster surface instead of (or as an alternate to) the preset list.

> Open question: Watch face vs full screen; how lines map to drink types or counts; whether this replaces or complements the preset list on [Watch](../platforms/watch-app.md).

### 5. Activity Analog / Digital faces with pub branding

Use **Activity Analog** and **Activity Digital** watch faces (or the closest supported progress-ring faces) as an analog for night progress — rings/slots mapped to estimate progress, remaining metabolism time, and [session goal](#1-session-goals-and-progress) completion (see [Disclaimer](disclaimer.md)).

Where possible, pair with **dedicated background images** for the current pub — e.g. the logo of the key brewery on tap (in many places the house identity is derived from the brewery whose beer is poured).

> Open question: What watchOS APIs actually allow for Activity-style faces vs custom faces / complications; how rings map to BeerCoaster metrics; how the user (or app) picks the pub/brewery image; image rights and offline caching; fallback when no brewery art is available.

## Related deferred slices

- Optional drink photos — [Drink type](drink-type.md), [007](../decisions/007-photos-iphone-only.md)
- CloudKit / multi-device-beyond-pair — [Sync](../systems/sync.md), [002](../decisions/002-sync-watchconnectivity.md)

# BeerCoaster Watch-First MVP — Design Spec

Date: 2026-07-29  
Status: Approved for implementation planning  
Depends on: `docs/superpowers/specs/2026-07-29-llm-wiki-design.md`, wiki under `wiki/`

## Purpose

Ship a usable **Apple Watch** night-out loop: log drinks, see a labeled alcohol-level **estimate**, end the night — with local persistence only. Defer iPhone feature UI, sync, photos UI, and week/month charts to later slices.

## Decisions locked in this design

| Topic | Choice |
|---|---|
| Personalization | Body weight + sex (r = 0.68 male / 0.55 female); fixed β = 0.015 g/dL/h |
| Session | Auto-start on first drink log; manual **End night** only |
| Default presets | Beer 500 ml / 5%, Wine 150 ml / 12%, Shot 40 ml / 40%, Soft drink 0% |
| Stats metric (future iPhone) | Pure alcohol grams |
| Photos (v1 framing) | iPhone-only later; Watch shows text only — **no photos in this MVP** |
| First slice approach | Watch-first local MVP |

## Goals

- Ergonomic few-tap logging on Watch
- Live estimate with clear “Estimate” labeling and accessible disclaimer
- SwiftData models that can be shared with iPhone later
- File ADRs + update wiki so agent context matches the product

## Non-goals (this MVP)

- iPhone feature sources / catalog CRUD UI
- WatchConnectivity sync
- Drink photos or Watch thumbnails
- Week/month statistics UI
- HealthKit medical claims
- Custom drink-type editor on Watch

## Architecture

```
BeerCoaster Watch App
├── Onboarding (profile + disclaimer accept)
├── Tonight home (estimate + drink list)
├── Disclaimer sheet
├── Session menu (undo, end night, edit profile)
├── SwiftData store (UserProfile, DrinkType, Session, DrinkLog)
└── AlcoholMath (pure functions, unit-tested)
```

Persistence: **SwiftData** on Watch. Seed four presets on first launch if the catalog is empty.

## Data model

### UserProfile

- `bodyWeightKg: Double`
- `sex: Sex` (`male` | `female`) → distribution ratio \(r\) 0.68 / 0.55
- `disclaimerAcceptedAt: Date?`

### DrinkType

- `id: UUID`
- `name: String`
- `abvPercent: Double` (0…100)
- `volumeMl: Double`
- `isPreset: Bool`
- `sortOrder: Int`
- `photoURL` / image data: **omitted in MVP**

### Session

- `id: UUID`
- `startedAt: Date`
- `endedAt: Date?` — `nil` means active

### DrinkLog

- `id: UUID`
- `sessionId: UUID` (relationship to Session)
- `drinkTypeId: UUID` (relationship to DrinkType)
- `loggedAt: Date`
- `alcoholGrams: Double` — computed at log time and stored

### Constants

| Name | Value |
|---|---|
| Ethanol density | 0.789 g/ml |
| β (elimination) | 0.015 g/dL/hour |
| r male | 0.68 |
| r female | 0.55 |

### Session rules

- At most one active session (`endedAt == nil`)
- First log creates a session if none active
- Soft drink logs with `alcoholGrams = 0`
- Undo removes the most recent log in the active session (no-op if empty)
- End night sets `endedAt = now` on the active session (no-op if none)
- Next log after end starts a new session

## Alcohol math

Grams per drink:

\[
\text{grams} = \text{volume\_ml} \times (\text{ABV\%} / 100) \times 0.789
\]

Estimated BAC in **g/dL** (percent BAC style):

\[
\text{BAC\_g/dL} \approx \frac{\text{alcohol\_grams}}{\text{body\_weight\_grams} \times r} \times 100 - (\beta \times \text{hours})
\]

Aggregate alcohol grams over the active session’s logs (with timestamps). Display value clamped to `≥ 0`. Always labeled **Estimate**; not medical/legal (see disclaimer).

**UI display:** numeric estimate with `%` and caption “Estimate” (working unit remains g/dL internally).

## Watch UI

1. **Onboarding** — weight, sex, short disclaimer + Accept (required before home)
2. **Tonight (home)** — large Estimate, tonight drink count / total grams, tappable drink list; empty state: “Tap a drink to start the night”
3. **Disclaimer** — full disclaimer text
4. **Session menu** — Undo last log, End night, Edit profile

Interactions: tap drink → haptic + brief confirmation → refresh estimate. Soft drink does not raise estimate (0 g). Refresh estimate on appear and every **30 seconds** while a session is active. Calm styling; no alarm-red default; no photos on Watch.

## Edge cases

| Case | Behavior |
|---|---|
| No profile / disclaimer not accepted | Show onboarding |
| Undo with no logs | No-op |
| End night with no active session | No-op |
| Estimate would go negative | Show 0 |

## Wiki updates (part of delivery)

Create ADRs (or equivalent decision pages) and update hubs/concepts/systems:

- Personalization: weight + sex; fixed β
- Session: auto-start / manual end
- Presets: beer, wine, shot, soft drink
- Stats (forward-looking): pure alcohol grams
- Photos: iPhone-only later; Watch text-only for MVP
- Resolve corresponding open questions in `wiki/synthesis.md`
- Align `session.md`, `drink-type.md`, `statistics.md`, `alcohol-math.md`, `persistence.md`, `watch-app.md`

## Testing

- Unit tests for `AlcoholMath` (grams + BAC fixtures with known inputs/outputs)
- Prefer testing math and session rules in the Watch app test target
- Manual / UI smoke: onboarding → log → undo → end night

## Success criteria

- User can complete onboarding, log preset drinks, see a non-negative labeled estimate, undo, and end night — all on Watch without iPhone
- Presets seeded; soft drink logs at 0 g
- Disclaimer reachable; estimate never presented as medical/legal fact
- Wiki ADRs and pages match this spec
- Alcohol math unit tests pass

## Follow-up slices (out of scope here)

1. iPhone feature sources on existing container: catalog CRUD + optional photos
2. WatchConnectivity sync
3. Week/month stats (grams)

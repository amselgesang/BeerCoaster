# Session Drink List + FIFO Remaining Alcohol Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add Watch session drink list with FIFO remaining alcohol grams, progress bars, and Tonight “time to clear,” using a shared 3-minute refresh (plus immediate refresh on log changes).

**Architecture:** Pure `AlcoholMath.eliminationGramsPerHour` + `SessionMetabolism` FIFO simulator over drink snapshots (no SwiftData in math). UI: Tonight shows metabolism time + tappable summary; `SessionDrinksView` lists newest-first rows. Headline Estimate formula unchanged; its timer moves from 30s to 3 minutes.

**Tech Stack:** Swift, SwiftUI, SwiftData, Swift Testing, watchOS 26.5, module `BeerCoaster_Watch_App`.

## Global Constraints

- Spec: `docs/superpowers/specs/2026-07-29-session-drink-list-design.md`
- β = 0.015; r male 0.68 / female 0.55; density 0.789
- FIFO oldest-first burn; soft drinks 0 g remaining and do not consume burn
- Estimate % formula unchanged; refresh Estimate + remaining every **3 minutes** or on log change
- Display remaining as estimate; duration like `~2h 10m to clear` / `Clear`
- No schema changes; no iPhone UI; no per-row delete
- Tests via `xcodebuild` with `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer` and destination `platform=watchOS Simulator,name=Apple Watch Series 11 (46mm)`

---

## File structure (locked)

| Path | Responsibility |
|---|---|
| `BeerCoaster Watch App/Math/AlcoholMath.swift` | Add `eliminationGramsPerHour` |
| `BeerCoaster Watch App/Math/SessionMetabolism.swift` | FIFO remaining + duration helpers |
| `BeerCoaster Watch App/Math/DurationFormat.swift` | Compact `~Xh Ym` / `Clear` strings |
| `BeerCoaster Watch AppTests/AlcoholMathTests.swift` | grams/hour fixture |
| `BeerCoaster Watch AppTests/SessionMetabolismTests.swift` | FIFO fixtures |
| `BeerCoaster Watch App/Views/SessionDrinksView.swift` | Detail list |
| `BeerCoaster Watch App/Views/TonightView.swift` | Metabolism time, link, 3-min timer |
| `wiki/decisions/008-fifo-remaining-alcohol.md` + related wiki pages | Document decision |

---

### Task 1: eliminationGramsPerHour (TDD)

**Files:**
- Modify: `BeerCoaster Watch App/Math/AlcoholMath.swift`
- Modify: `BeerCoaster Watch AppTests/AlcoholMathTests.swift`

**Interfaces:**
- Produces: `AlcoholMath.eliminationGramsPerHour(bodyWeightKg:r:beta:) -> Double`

- [ ] **Step 1: Write failing test**

Append to `AlcoholMathTests.swift`:

```swift
@Test func eliminationGramsPerHourMale70kg() {
    // 0.015 * (70000 * 0.68) / 100 = 7.14
    let rate = AlcoholMath.eliminationGramsPerHour(bodyWeightKg: 70, r: 0.68)
    #expect(abs(rate - 7.14) < 0.0001)
}
```

- [ ] **Step 2: Run — expect FAIL**

```bash
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
xcodebuild test -project BeerCoaster.xcodeproj -scheme "BeerCoaster Watch App" \
  -destination 'platform=watchOS Simulator,name=Apple Watch Series 11 (46mm)' \
  -only-testing:"BeerCoaster Watch AppTests/AlcoholMathTests/eliminationGramsPerHourMale70kg"
```

- [ ] **Step 3: Implement**

Add to `AlcoholMath`:

```swift
static func eliminationGramsPerHour(
    bodyWeightKg: Double,
    r: Double,
    beta: Double = eliminationRateBeta
) -> Double {
    let bodyWeightGrams = bodyWeightKg * 1000.0
    return beta * (bodyWeightGrams * r) / 100.0
}
```

- [ ] **Step 4: Run — expect PASS**

- [ ] **Step 5: Commit**

```bash
git add "BeerCoaster Watch App/Math/AlcoholMath.swift" "BeerCoaster Watch AppTests/AlcoholMathTests.swift"
git commit -m "$(cat <<'EOF'
Add elimination grams-per-hour helper for FIFO metabolism.

EOF
)"
```

---

### Task 2: SessionMetabolism FIFO (TDD)

**Files:**
- Create: `BeerCoaster Watch App/Math/SessionMetabolism.swift`
- Create: `BeerCoaster Watch AppTests/SessionMetabolismTests.swift`

**Interfaces:**
- Produces:
```swift
struct DrinkAlcoholSnapshot: Equatable {
    let id: UUID
    let loggedAt: Date
    let alcoholGrams: Double
    let name: String
}

struct SessionDrinkRemaining: Equatable {
    let id: UUID
    let loggedAt: Date
    let name: String
    let originalGrams: Double
    let remainingGrams: Double
    var fractionRemaining: Double { originalGrams > 0 ? remainingGrams / originalGrams : 0 }
}

struct SessionMetabolismResult: Equatable {
    let rowsOldestFirst: [SessionDrinkRemaining]
    var totalRemainingGrams: Double { rowsOldestFirst.reduce(0) { $0 + $1.remainingGrams } }
    let gramsPerHour: Double
    var remainingMetabolismHours: Double {
        guard gramsPerHour > 0 else { return 0 }
        return totalRemainingGrams / gramsPerHour
    }
    var rowsNewestFirst: [SessionDrinkRemaining] { Array(rowsOldestFirst.reversed()) }
}

enum SessionMetabolism {
    static func compute(
        drinks: [DrinkAlcoholSnapshot],
        bodyWeightKg: Double,
        r: Double,
        at: Date,
        beta: Double = AlcoholMath.eliminationRateBeta
    ) -> SessionMetabolismResult
}
```

**FIFO algorithm (implement exactly):**
1. Filter/copy drinks; sort by `loggedAt` ascending (stable by id if tie).
2. `gramsPerHour = AlcoholMath.eliminationGramsPerHour(...)`.
3. Mutating `remaining[]` initialized to `max(0, alcoholGrams)` (0 for soft drinks).
4. If empty → empty result.
5. Walk timeline: `var t = drinks.first!.loggedAt`. For each next drink time `next` (and finally `at`):
   - `dtHours = max(0, next.timeIntervalSince(t) / 3600)`
   - `burn = gramsPerHour * dtHours`
   - Apply burn to oldest indices with remaining > 0 (skip zeros that are soft drinks — they already have 0 and never take burn)
   - Advance `t = next`
6. Build `SessionDrinkRemaining` for each drink in oldest-first order.

- [ ] **Step 1: Write failing tests**

```swift
import Testing
import Foundation
@testable import BeerCoaster_Watch_App

struct SessionMetabolismTests {
    let t0 = Date(timeIntervalSince1970: 1_000_000)

    @Test func oneDrinkAfterOneHour() {
        let id = UUID()
        let drinks = [DrinkAlcoholSnapshot(id: id, loggedAt: t0, alcoholGrams: 19.725, name: "Beer")]
        let at = t0.addingTimeInterval(3600)
        let result = SessionMetabolism.compute(drinks: drinks, bodyWeightKg: 70, r: 0.68, at: at)
        #expect(abs(result.gramsPerHour - 7.14) < 0.0001)
        #expect(abs(result.rowsOldestFirst[0].remainingGrams - (19.725 - 7.14)) < 0.01)
        #expect(abs(result.remainingMetabolismHours - result.totalRemainingGrams / 7.14) < 0.001)
    }

    @Test func fifoOldestClearsBeforeNewestShrinks() {
        let a = UUID(); let b = UUID()
        let drinks = [
            DrinkAlcoholSnapshot(id: a, loggedAt: t0, alcoholGrams: 10, name: "A"),
            DrinkAlcoholSnapshot(id: b, loggedAt: t0.addingTimeInterval(3600), alcoholGrams: 10, name: "B"),
        ]
        // At t0+2h: 2 hours of burn at 7.14 ≈ 14.28 g total burn.
        // From t0→t1 (1h): burn 7.14 from A → A left 2.86
        // From t1→t2 (1h): burn 7.14: finishes A (2.86) then 4.28 from B → B left 5.72
        let at = t0.addingTimeInterval(7200)
        let result = SessionMetabolism.compute(drinks: drinks, bodyWeightKg: 70, r: 0.68, at: at)
        let byId = Dictionary(uniqueKeysWithValues: result.rowsOldestFirst.map { ($0.id, $0) })
        #expect(abs(byId[a]!.remainingGrams - 0) < 0.05)
        #expect(abs(byId[b]!.remainingGrams - 5.72) < 0.05)
    }

    @Test func softDrinkStaysZeroAndDoesNotBlockBurn() {
        let soft = UUID(); let beer = UUID()
        let drinks = [
            DrinkAlcoholSnapshot(id: soft, loggedAt: t0, alcoholGrams: 0, name: "Soft drink"),
            DrinkAlcoholSnapshot(id: beer, loggedAt: t0, alcoholGrams: 19.725, name: "Beer"),
        ]
        let at = t0.addingTimeInterval(3600)
        let result = SessionMetabolism.compute(drinks: drinks, bodyWeightKg: 70, r: 0.68, at: at)
        let byId = Dictionary(uniqueKeysWithValues: result.rowsOldestFirst.map { ($0.id, $0) })
        #expect(byId[soft]!.remainingGrams == 0)
        #expect(abs(byId[beer]!.remainingGrams - (19.725 - 7.14)) < 0.01)
    }
}
```

- [ ] **Step 2: Run — expect FAIL** (types missing)

```bash
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
xcodebuild test -project BeerCoaster.xcodeproj -scheme "BeerCoaster Watch App" \
  -destination 'platform=watchOS Simulator,name=Apple Watch Series 11 (46mm)' \
  -only-testing:"BeerCoaster Watch AppTests/SessionMetabolismTests"
```

- [ ] **Step 3: Implement `SessionMetabolism.swift`** with the algorithm above (full file). Include a private helper:

```swift
private static func applyBurn(_ burn: Double, to remaining: inout [Double]) {
    var left = burn
    for i in remaining.indices {
        guard left > 0 else { return }
        let take = min(remaining[i], left)
        remaining[i] -= take
        left -= take
    }
}
```

- [ ] **Step 4: Run — expect PASS**

- [ ] **Step 5: Commit**

```bash
git add "BeerCoaster Watch App/Math/SessionMetabolism.swift" "BeerCoaster Watch AppTests/SessionMetabolismTests.swift"
git commit -m "$(cat <<'EOF'
Add FIFO session metabolism remaining-alcohol calculator.

EOF
)"
```

---

### Task 3: Duration formatting helper

**Files:**
- Create: `BeerCoaster Watch App/Math/DurationFormat.swift`
- Create: `BeerCoaster Watch AppTests/DurationFormatTests.swift`

**Interfaces:**
```swift
enum DurationFormat {
    /// hours >= 0 → "Clear" if ~0; else "~30m" / "~2h 10m" / "~2h"
    static func metabolismClearLabel(hours: Double) -> String
}
```

- [ ] **Step 1: Tests**

```swift
import Testing
@testable import BeerCoaster_Watch_App

struct DurationFormatTests {
    @Test func clearWhenZero() {
        #expect(DurationFormat.metabolismClearLabel(hours: 0) == "Clear")
        #expect(DurationFormat.metabolismClearLabel(hours: 0.001) == "Clear")
    }

    @Test func minutesOnlyUnderOneHour() {
        #expect(DurationFormat.metabolismClearLabel(hours: 0.5) == "~30m to clear")
    }

    @Test func hoursAndMinutes() {
        #expect(DurationFormat.metabolismClearLabel(hours: 2 + 10.0/60.0) == "~2h 10m to clear")
    }
}
```

Treat values `< 0.01` hours as Clear. Round minutes to nearest minute; if minutes == 0 and hours >= 1, show `~Nh to clear`.

- [ ] **Step 2–4:** FAIL → implement → PASS

```swift
import Foundation

enum DurationFormat {
    static func metabolismClearLabel(hours: Double) -> String {
        if hours < 0.01 { return "Clear" }
        let totalMinutes = Int((hours * 60.0).rounded())
        let h = totalMinutes / 60
        let m = totalMinutes % 60
        if h == 0 { return "~\(m)m to clear" }
        if m == 0 { return "~\(h)h to clear" }
        return "~\(h)h \(m)m to clear"
    }
}
```

- [ ] **Step 5: Commit**

```bash
git add "BeerCoaster Watch App/Math/DurationFormat.swift" "BeerCoaster Watch AppTests/DurationFormatTests.swift"
git commit -m "$(cat <<'EOF'
Add compact metabolism duration labels for Watch UI.

EOF
)"
```

---

### Task 4: Tonight UI — metabolism time, summary link, 3-minute timer

**Files:**
- Modify: `BeerCoaster Watch App/Views/TonightView.swift`

**Interfaces:**
- Consumes: `SessionMetabolism`, `DurationFormat`, existing `NightStore`
- Change timer from 30s to **180s**
- After log (and ensure SessionMenu undo/end still poke `now`)

- [ ] **Step 1: Add helper on TonightView** to build metabolism from active session logs + drink types + profile

```swift
private func metabolism(at date: Date) -> SessionMetabolismResult? {
    guard let session = store.activeSession(), let profile = store.profile(), !session.logs.isEmpty else { return nil }
    let typesById = Dictionary(uniqueKeysWithValues: drinks.map { ($0.id, $0) })
    let snapshots = session.logs.map { log in
        DrinkAlcoholSnapshot(
            id: log.id,
            loggedAt: log.loggedAt,
            alcoholGrams: log.alcoholGrams,
            name: typesById[log.drinkTypeId]?.name ?? "Drink"
        )
    }
    return SessionMetabolism.compute(
        drinks: snapshots,
        bodyWeightKg: profile.bodyWeightKg,
        r: profile.sex.distributionRatio,
        at: date
    )
}
```

- [ ] **Step 2: UI under estimate section** (when count > 0)

```swift
if let meta = metabolism(at: now) {
    Text(DurationFormat.metabolismClearLabel(hours: meta.remainingMetabolismHours))
        .font(.caption)
        .foregroundStyle(.secondary)
    NavigationLink {
        SessionDrinksView(now: $now)
    } label: {
        Text("\(store.tonightDrinkCount) drinks · \(String(format: "%.1f", meta.totalRemainingGrams)) g left")
            .font(.caption2)
    }
}
```

(Keep existing drink-count / grams-tonight line as-is or merge carefully so both original totals and remaining summary appear without clutter — preferred layout: Estimate → drink count · original g tonight → metabolism time → tappable remaining summary.)

- [ ] **Step 3: Change timer**

```swift
.onReceive(Timer.publish(every: 180, on: .main, in: .common).autoconnect()) { date in
    if !activeSessions.isEmpty { now = date }
}
```

- [ ] **Step 4: Build**

```bash
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
xcodebuild build -project BeerCoaster.xcodeproj -scheme "BeerCoaster Watch App" \
  -destination 'platform=watchOS Simulator,name=Apple Watch Series 11 (46mm)'
```

If `SessionDrinksView` missing, add a temporary stub `Text("Session drinks")` and replace in Task 5 — or implement Task 5 immediately after.

- [ ] **Step 5: Commit**

```bash
git add "BeerCoaster Watch App/Views/TonightView.swift"
git commit -m "$(cat <<'EOF'
Show metabolism clear time on Tonight with 3-minute refresh.

EOF
)"
```

---

### Task 5: SessionDrinksView

**Files:**
- Create: `BeerCoaster Watch App/Views/SessionDrinksView.swift`
- Remove stub if Task 4 added one

- [ ] **Step 1: Implement SessionDrinksView**

```swift
import SwiftUI
import SwiftData

struct SessionDrinksView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \DrinkType.sortOrder) private var drinkTypes: [DrinkType]
    @Binding var now: Date

    private var store: NightStore { NightStore(context: modelContext) }

    var body: some View {
        let meta = currentMetabolism()
        List {
            Section {
                Text("Remaining is an estimate")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                if let meta {
                    Text(DurationFormat.metabolismClearLabel(hours: meta.remainingMetabolismHours))
                        .font(.caption)
                }
            }
            Section("Drinks") {
                if let meta {
                    ForEach(meta.rowsNewestFirst, id: \.id) { row in
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(row.loggedAt, style: .time)
                                Text(row.name)
                                Spacer()
                            }
                            .font(.caption)
                            Text(String(format: "%.1f → %.1f g", row.originalGrams, row.remainingGrams))
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                            ProgressView(value: row.fractionRemaining)
                        }
                    }
                } else {
                    Text("No drinks yet")
                        .font(.caption2)
                }
            }
        }
        .navigationTitle("Session drinks")
        .onAppear { now = Date() }
    }

    private func currentMetabolism() -> SessionMetabolismResult? {
        guard let session = store.activeSession(), let profile = store.profile(), !session.logs.isEmpty else { return nil }
        let typesById = Dictionary(uniqueKeysWithValues: drinkTypes.map { ($0.id, $0) })
        let snapshots = session.logs.map { log in
            DrinkAlcoholSnapshot(
                id: log.id,
                loggedAt: log.loggedAt,
                alcoholGrams: log.alcoholGrams,
                name: typesById[log.drinkTypeId]?.name ?? "Drink"
            )
        }
        return SessionMetabolism.compute(
            drinks: snapshots,
            bodyWeightKg: profile.bodyWeightKg,
            r: profile.sex.distributionRatio,
            at: now
        )
    }
}
```

- [ ] **Step 2: Build + full unit tests**

```bash
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
xcodebuild test -project BeerCoaster.xcodeproj -scheme "BeerCoaster Watch App" \
  -destination 'platform=watchOS Simulator,name=Apple Watch Series 11 (46mm)' \
  -only-testing:"BeerCoaster Watch AppTests"
```

Expected: all AlcoholMath, NightStore, SessionMetabolism, DurationFormat tests pass.

- [ ] **Step 3: Commit**

```bash
git add "BeerCoaster Watch App/Views/SessionDrinksView.swift" "BeerCoaster Watch App/Views/TonightView.swift"
git commit -m "$(cat <<'EOF'
Add session drinks detail list with remaining alcohol progress.

EOF
)"
```

---

### Task 6: Wiki ADR + page updates

**Files:**
- Create: `wiki/decisions/008-fifo-remaining-alcohol.md`
- Modify: `wiki/systems/alcohol-math.md`, `wiki/concepts/session.md`, `wiki/platforms/watch-app.md`, `wiki/index.md`, `wiki/log.md`, `wiki/synthesis.md` (brief)

- [ ] **Step 1: ADR 008** — Accepted; FIFO remaining; grams/hour from β; Estimate formula unchanged; 3-minute shared refresh; links to alcohol-math / session / watch-app.

- [ ] **Step 2: Update alcohol-math.md** — add “FIFO remaining alcohol” + grams/hour formula + metabolism time = totalRemaining / gramsPerHour; note Estimate still session Widmark.

- [ ] **Step 3: Update session.md / watch-app.md** — session drink list + clear time on Tonight.

- [ ] **Step 4: Index + log**

```
## [2026-07-29] seed | FIFO remaining alcohol + session drink list
```

- [ ] **Step 5: Commit**

```bash
git add wiki/
git commit -m "$(cat <<'EOF'
Document FIFO remaining alcohol and session drink list in the wiki.

EOF
)"
```

---

## Self-review (plan author)

1. **Spec coverage:** FIFO math, duration, Tonight clear time, detail list, 3-min timer, wiki ADR — Tasks 1–6. Estimate formula unchanged.
2. **Placeholders:** None; algorithms and UI code included.
3. **Consistency:** 7.14 g/h fixture; soft drink rules; newest-first UI / oldest-first FIFO compute; timer 180 seconds.

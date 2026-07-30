# BeerCoasterCore + App Group + Stats Foundations Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** File the locked iPhone-blocking decisions in the wiki, extract shared math/models into `BeerCoasterCore`, put Watch + iPhone on one App Group SwiftData store (with one-time migration), and ship tested `StatsQuery` plus a minimal iPhone stats screen.

**Architecture:** Local Swift package `BeerCoasterCore` owns SwiftData models, alcohol math, session metabolism, shared `ModelContainer` factory, and stats window queries. Watch and iPhone apps depend on the package and open the same App Group store. WatchConnectivity stays unused. iPhone container becomes a real iOS application that embeds the Watch app.

**Tech Stack:** Swift 5, SwiftUI, SwiftData, Swift Testing, local SPM package, iOS 26.0 / watchOS 26.5, Xcode synchronized root groups, App Group `group.eu.tamascom.concepts.BeerCoaster`.

## Global Constraints

- Spec: `docs/superpowers/specs/2026-07-30-iphone-blocking-decisions-design.md`
- App Group id exactly: `group.eu.tamascom.concepts.BeerCoaster`
- Bundle ids unchanged: `eu.tamascom.concepts.BeerCoaster` (iPhone), `eu.tamascom.concepts.BeerCoaster.watchkitapp` (Watch)
- Ethanol density `0.789`; β `0.015`; r male `0.68` / female `0.55`
- Absorption remains **instant** at `loggedAt`
- Stats metric = sum of `DrinkLog.alcoholGrams`; include any log by `loggedAt` in window
- Default window mode = **calendar**; toggle = **rolling** 7 / 30 days
- First stats UI = total grams (+ drink count) + **one daily bar chart**
- No catalog CRUD, photos, CloudKit, or WatchConnectivity in this plan
- `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer`
- Watch tests destination: `platform=watchOS Simulator,name=Apple Watch Series 11 (46mm)`
- Do not invent medical/legal claims; keep disclaimer policy

---

## File structure (locked)

| Path | Responsibility |
|---|---|
| `Packages/BeerCoasterCore/Package.swift` | Local package; iOS + watchOS |
| `Packages/BeerCoasterCore/Sources/BeerCoasterCore/Math/AlcoholMath.swift` | Grams + BAC + elimination rate |
| `Packages/BeerCoasterCore/Sources/BeerCoasterCore/Math/SessionMetabolism.swift` | FIFO remaining |
| `Packages/BeerCoasterCore/Sources/BeerCoasterCore/Models/*.swift` | SwiftData models + `Sex` |
| `Packages/BeerCoasterCore/Sources/BeerCoasterCore/Persistence/SharedStore.swift` | Schema, App Group config, migration |
| `Packages/BeerCoasterCore/Sources/BeerCoasterCore/Stats/StatsQuery.swift` | Window math + aggregates |
| `Packages/BeerCoasterCore/Tests/BeerCoasterCoreTests/*.swift` | Math + StatsQuery tests |
| `BeerCoaster Watch App/*.swift` | UI + `NightStore` + `DurationFormat` + `PresetSeeder`; import BeerCoasterCore |
| `BeerCoaster Watch App/BeerCoaster.entitlements` | App Group |
| `BeerCoaster/BeerCoasterApp.swift` | iOS `@main` + shared container |
| `BeerCoaster/Views/StatsView.swift` | Week/month + calendar/rolling + chart |
| `BeerCoaster/BeerCoaster.entitlements` | App Group |
| `BeerCoaster.xcodeproj/project.pbxproj` | SPM deps; iOS app product type; Sources phase |
| `wiki/decisions/002-*.md`, `009`–`012`, hubs | Decision capture |

Delete after move (no duplicates left in Watch target):
- `BeerCoaster Watch App/Math/AlcoholMath.swift`
- `BeerCoaster Watch App/Math/SessionMetabolism.swift`
- `BeerCoaster Watch App/Models/*.swift`

Move tests: `AlcoholMathTests.swift`, `SessionMetabolismTests.swift` → package tests.

Keep on Watch:
- `DurationFormat.swift`, `NightStore.swift`, `PresetSeeder.swift`, all Views

---

### Task 1: Wiki ADRs for locked decisions

**Files:**
- Modify: `wiki/decisions/002-sync-watchconnectivity.md`
- Create: `wiki/decisions/009-app-group-shared-store.md`
- Create: `wiki/decisions/010-stats-windows-and-inclusion.md`
- Create: `wiki/decisions/011-stats-first-ui.md`
- Create: `wiki/decisions/012-instant-absorption.md`
- Modify: `wiki/systems/persistence.md`, `wiki/systems/sync.md`, `wiki/concepts/statistics.md`, `wiki/concepts/bac-estimate.md`, `wiki/synthesis.md`, `wiki/platforms/iphone-app.md`, `wiki/platforms/watch-app.md`, `wiki/index.md`, `wiki/log.md`, `wiki/overview.md`

**Interfaces:**
- Produces: ADR numbers 009–012 and updated 002 status text for later tasks to cite

- [ ] **Step 1: Update ADR 002**

Replace status/decision body so App Group is primary for paired devices; WatchConnectivity deferred. Keep CloudKit deferred. Set `updated: 2026-07-30`.

- [ ] **Step 2: Write ADRs 009–012**

Use the same frontmatter pattern as existing ADRs (`title`, `type: decision`, `updated`, `sources`). Bodies must state:

- **009:** App Group `group.eu.tamascom.concepts.BeerCoaster` + `BeerCoasterCore` package; one SwiftData store; one-time migration from Watch-local store
- **010:** Calendar week/month default; rolling 7/30 toggle; include logs by `loggedAt` (active session counts)
- **011:** Totals (grams + optional count) + one daily bar chart; iPhone-only UI for now; queries in Core
- **012:** Instant absorption for v1; closes prior open question

- [ ] **Step 3: Refresh hubs and system/concept pages**

Remove the closed open questions from `synthesis.md`, `statistics.md`, `bac-estimate.md`, `sync.md`, `persistence.md`. Point persistence at App Group + BeerCoasterCore. Note iPhone gains a real app shell in this plan (stats only). Update `index.md` decision list. Append `wiki/log.md` entry `## [2026-07-30] ingest | iPhone-blocking decisions`.

- [ ] **Step 4: Commit**

```bash
git add wiki
git commit -m "$(cat <<'EOF'
Document App Group, stats windows, and instant absorption ADRs.

Close iPhone-blocking open questions in the wiki ahead of BeerCoasterCore work.
EOF
)"
```

---

### Task 2: Create BeerCoasterCore and move pure math (TDD)

**Files:**
- Create: `Packages/BeerCoasterCore/Package.swift`
- Create: `Packages/BeerCoasterCore/Sources/BeerCoasterCore/Math/AlcoholMath.swift` (copy from Watch)
- Create: `Packages/BeerCoasterCore/Sources/BeerCoasterCore/Math/SessionMetabolism.swift` (copy from Watch)
- Create: `Packages/BeerCoasterCore/Tests/BeerCoasterCoreTests/AlcoholMathTests.swift`
- Create: `Packages/BeerCoasterCore/Tests/BeerCoasterCoreTests/SessionMetabolismTests.swift`
- Modify: `BeerCoaster.xcodeproj/project.pbxproj` — add local package + Watch product dependency (can wait until Task 3 if preferred; package must exist here)

**Interfaces:**
- Produces: module `BeerCoasterCore` with existing `AlcoholMath` / `SessionMetabolism` APIs unchanged
- Consumes: none

- [ ] **Step 1: Scaffold Package.swift**

```swift
// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "BeerCoasterCore",
    platforms: [
        .iOS(.v18),
        .watchOS(.v11)
    ],
    products: [
        .library(name: "BeerCoasterCore", targets: ["BeerCoasterCore"])
    ],
    targets: [
        .target(name: "BeerCoasterCore"),
        .testTarget(
            name: "BeerCoasterCoreTests",
            dependencies: ["BeerCoasterCore"]
        )
    ]
)
```

(If Xcode requires higher platform versions matching the app, bump to match deployment targets available in the SDK; keep both iOS and watchOS enabled.)

- [ ] **Step 2: Copy math sources into the package**

Move file contents verbatim into `Sources/BeerCoasterCore/Math/`. Keep `import Foundation` only. Types must be `public` where Watch/iPhone need them (`public enum AlcoholMath`, `public` on nested structs and methods used outside the module).

- [ ] **Step 3: Port tests to package**

Copy `AlcoholMathTests` / `SessionMetabolismTests` into `BeerCoasterCoreTests`, change:

```swift
import Testing
import BeerCoasterCore
```

(remove `@testable import BeerCoaster_Watch_App`).

- [ ] **Step 4: Run package tests**

```bash
cd Packages/BeerCoasterCore
swift test
```

Expected: PASS (all prior math/metabolism fixtures).

- [ ] **Step 5: Commit**

```bash
git add Packages/BeerCoasterCore
git commit -m "$(cat <<'EOF'
Add BeerCoasterCore package with alcohol math and metabolism.

Move pure calculation code and its unit tests into a shared library.
EOF
)"
```

---

### Task 3: Move SwiftData models into BeerCoasterCore; wire Watch

**Files:**
- Create: `Packages/BeerCoasterCore/Sources/BeerCoasterCore/Models/Sex.swift`
- Create: `Packages/BeerCoasterCore/Sources/BeerCoasterCore/Models/UserProfile.swift`
- Create: `Packages/BeerCoasterCore/Sources/BeerCoasterCore/Models/DrinkType.swift`
- Create: `Packages/BeerCoasterCore/Sources/BeerCoasterCore/Models/DrinkingSession.swift`
- Create: `Packages/BeerCoasterCore/Sources/BeerCoasterCore/Models/DrinkLog.swift`
- Modify: `BeerCoaster.xcodeproj/project.pbxproj` — `XCLocalSwiftPackageReference` + Watch `packageProductDependencies` = BeerCoasterCore
- Modify: every Watch Swift file that referenced models/math — `import BeerCoasterCore`
- Modify: `BeerCoaster Watch AppTests/*.swift` — `import BeerCoasterCore` where needed; delete Watch copies of math tests if moved
- Delete: `BeerCoaster Watch App/Models/*.swift`, `BeerCoaster Watch App/Math/AlcoholMath.swift`, `BeerCoaster Watch App/Math/SessionMetabolism.swift`

**Interfaces:**
- Consumes: BeerCoasterCore math from Task 2
- Produces: `@Model` types exported from `BeerCoasterCore` with same property names as today (`public` classes)

- [ ] **Step 1: Copy models into package**

Add `import SwiftData` on model files. Ensure `Sex` enum stays with same cases and `r` mapping. No photo fields. Mark model classes and `Sex` as `public` with `public` inits.

- [ ] **Step 2: Add local package to Xcode project**

In `project.pbxproj`:

- `XCLocalSwiftPackageReference` with `relativePath = Packages/BeerCoasterCore`
- `XCSwiftPackageProductDependency` productName `BeerCoasterCore`
- Attach to **BeerCoaster Watch App** target `packageProductDependencies`
- Add package reference to project `packageReferences`

(Xcode UI alternative: File → Add Package Dependencies → Add Local → select `Packages/BeerCoasterCore`, add to Watch target.)

- [ ] **Step 3: Update Watch imports and delete duplicates**

Add `import BeerCoasterCore` to `BeerCoasterApp`, models consumers (`NightStore`, views, seeder, tests). Delete Watch `Models/` and moved Math files. Keep `DurationFormat.swift`.

- [ ] **Step 4: Build and test Watch**

```bash
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
xcodebuild -scheme "BeerCoaster Watch App" \
  -destination 'platform=watchOS Simulator,name=Apple Watch Series 11 (46mm)' \
  CODE_SIGNING_ALLOWED=NO test
```

Expected: BUILD SUCCEEDED; all Watch + linked tests PASS.

- [ ] **Step 5: Commit**

```bash
git add Packages/BeerCoasterCore "BeerCoaster Watch App" "BeerCoaster Watch AppTests" BeerCoaster.xcodeproj
git commit -m "$(cat <<'EOF'
Share SwiftData models via BeerCoasterCore on the Watch app.

Remove duplicated model and math sources from the Watch target.
EOF
)"
```

---

### Task 4: App Group store + one-time migration

**Files:**
- Create: `Packages/BeerCoasterCore/Sources/BeerCoasterCore/Persistence/SharedStore.swift`
- Create: `Packages/BeerCoasterCore/Tests/BeerCoasterCoreTests/SharedStoreMigrationTests.swift`
- Create: `BeerCoaster Watch App/BeerCoaster.entitlements`
- Modify: `BeerCoaster Watch App/BeerCoasterApp.swift`
- Modify: `BeerCoaster.xcodeproj/project.pbxproj` — `CODE_SIGN_ENTITLEMENTS` for Watch Debug/Release

**Interfaces:**
- Produces:
  - `public enum SharedStore`
  - `public static let appGroupId = "group.eu.tamascom.concepts.BeerCoaster"`
  - `public static var schema: Schema` — UserProfile, DrinkType, DrinkingSession, DrinkLog
  - `public static func makeContainer(inMemory: Bool = false) throws -> ModelContainer`
  - `public static func migrateLegacyStoreIfNeeded(into shared: ModelContainer) throws`
  - Internal or public `MigrationCopy.copyAll(from: ModelContext, to: ModelContext) throws` for tests
- Consumes: Core models

- [ ] **Step 1: Write failing migration test**

Use two in-memory containers: seed legacy with one `DrinkType`, run copy into empty shared, expect one type in shared; run again, expect still one (idempotent via “shared already has types” or UserDefaults flag in test with suite name).

- [ ] **Step 2: Implement SharedStore**

```swift
import Foundation
import SwiftData

public enum SharedStore {
    public static let appGroupId = "group.eu.tamascom.concepts.BeerCoaster"

    public static var schema: Schema {
        Schema([UserProfile.self, DrinkType.self, DrinkingSession.self, DrinkLog.self])
    }

    public static func makeContainer(inMemory: Bool = false) throws -> ModelContainer {
        if inMemory {
            return try ModelContainer(
                for: schema,
                configurations: ModelConfiguration(isStoredInMemoryOnly: true)
            )
        }
        let config = ModelConfiguration(
            "BeerCoaster",
            schema: schema,
            groupContainer: .identifier(appGroupId)
        )
        return try ModelContainer(for: schema, configurations: [config])
    }

    /// Copies from the default on-disk store into `shared` when shared has no drink types
    /// and a legacy store has data. Safe to call on every launch.
    public static func migrateLegacyStoreIfNeeded(into shared: ModelContainer) throws {
        let defaults = UserDefaults.standard
        let flag = "BeerCoaster.didMigrateToAppGroup"
        if defaults.bool(forKey: flag) { return }

        let sharedContext = ModelContext(shared)
        let sharedTypes = try sharedContext.fetch(FetchDescriptor<DrinkType>())
        if !sharedTypes.isEmpty {
            defaults.set(true, forKey: flag)
            return
        }

        let legacyConfig = ModelConfiguration(schema: schema)
        let legacy = try ModelContainer(for: schema, configurations: [legacyConfig])
        let legacyContext = ModelContext(legacy)
        let legacyTypes = try legacyContext.fetch(FetchDescriptor<DrinkType>())
        guard !legacyTypes.isEmpty else {
            defaults.set(true, forKey: flag)
            return
        }

        try MigrationCopy.copyAll(from: legacyContext, to: sharedContext)
        try sharedContext.save()
        defaults.set(true, forKey: flag)
    }
}
```

Implement `MigrationCopy.copyAll` to insert new model instances preserving `id` UUIDs and re-link `DrinkLog.session` after sessions exist.

- [ ] **Step 3: Entitlements for Watch**

Create `BeerCoaster Watch App/BeerCoaster.entitlements` with `com.apple.security.application-groups` = `group.eu.tamascom.concepts.BeerCoaster`. Set `CODE_SIGN_ENTITLEMENTS = "BeerCoaster Watch App/BeerCoaster.entitlements"` on Watch Debug/Release.

- [ ] **Step 4: Wire BeerCoasterApp**

```swift
init() {
    do {
        let container = try SharedStore.makeContainer()
        try SharedStore.migrateLegacyStoreIfNeeded(into: container)
        self.container = container
    } catch {
        fatalError("Failed to create ModelContainer: \(error)")
    }
}
```

- [ ] **Step 5: Run package tests + Watch build**

```bash
cd Packages/BeerCoasterCore && swift test
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
xcodebuild -scheme "BeerCoaster Watch App" \
  -destination 'platform=watchOS Simulator,name=Apple Watch Series 11 (46mm)' \
  CODE_SIGNING_ALLOWED=NO build
```

Expected: tests PASS; Watch BUILD SUCCEEDED.

- [ ] **Step 6: Commit**

```bash
git add Packages/BeerCoasterCore "BeerCoaster Watch App" BeerCoaster.xcodeproj
git commit -m "$(cat <<'EOF'
Open Watch SwiftData from the shared App Group store.

Add legacy-store migration so existing Watch data survives the move.
EOF
)"
```

---

### Task 5: StatsQuery (TDD)

**Files:**
- Create: `Packages/BeerCoasterCore/Sources/BeerCoasterCore/Stats/StatsQuery.swift`
- Create: `Packages/BeerCoasterCore/Tests/BeerCoasterCoreTests/StatsQueryTests.swift`

**Interfaces:**
- Produces:
  - `public enum StatsScope { case week, month }`
  - `public enum StatsWindowMode { case calendar, rolling }`
  - `public struct StatsWindow: Equatable { public let start: Date; public let end: Date }` // end exclusive
  - `public struct DailyGrams: Equatable { public let dayStart: Date; public let grams: Double; public let drinkCount: Int }`
  - `public struct StatsSummary: Equatable { public let totalGrams: Double; public let drinkCount: Int; public let daily: [DailyGrams] }`
  - `public enum StatsQuery`
    - `static func window(scope: StatsScope, mode: StatsWindowMode, now: Date, calendar: Calendar = .current) -> StatsWindow`
    - `static func summarize(logs: [(loggedAt: Date, alcoholGrams: Double)], window: StatsWindow, calendar: Calendar = .current) -> StatsSummary`

- [ ] **Step 1: Write failing tests**

```swift
import Foundation
import Testing
import BeerCoasterCore

struct StatsQueryTests {
    let cal: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(secondsFromGMT: 0)!
        c.firstWeekday = 2 // Monday
        return c
    }()

    @Test func rollingWeekIsSevenDaysBack() {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let w = StatsQuery.window(scope: .week, mode: .rolling, now: now, calendar: cal)
        #expect(w.end == now)
        #expect(abs(w.end.timeIntervalSince(w.start) - 7 * 24 * 3600) < 0.001)
    }

    @Test func summarizeIncludesActiveNightByTimestamp() {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let w = StatsQuery.window(scope: .week, mode: .rolling, now: now, calendar: cal)
        let inside = w.start.addingTimeInterval(3600)
        let outside = w.start.addingTimeInterval(-3600)
        let summary = StatsQuery.summarize(
            logs: [
                (inside, 10),
                (outside, 99),
                (inside, 5)
            ],
            window: w,
            calendar: cal
        )
        #expect(summary.totalGrams == 15)
        #expect(summary.drinkCount == 2)
        #expect(summary.daily.map(\.grams).reduce(0, +) == 15)
    }

    @Test func calendarMonthContainsFirstOfMonth() {
        var comps = DateComponents(year: 2026, month: 1, day: 15, hour: 12)
        let now = cal.date(from: comps)!
        let w = StatsQuery.window(scope: .month, mode: .calendar, now: now, calendar: cal)
        comps = DateComponents(year: 2026, month: 1, day: 1)
        let expectedStart = cal.date(from: comps)!
        #expect(w.start == expectedStart)
        comps = DateComponents(year: 2026, month: 2, day: 1)
        #expect(w.end == cal.date(from: comps)!)
    }
}
```

- [ ] **Step 2: Run tests — expect FAIL**

```bash
cd Packages/BeerCoasterCore && swift test --filter StatsQueryTests
```

Expected: FAIL (type not found).

- [ ] **Step 3: Implement StatsQuery**

- Rolling week: `start = now - 7 days`, `end = now`
- Rolling month: `start = now - 30 days`, `end = now`
- Calendar week: `calendar.dateInterval(of: .weekOfYear, for: now)!` → start/end
- Calendar month: `dateInterval(of: .month, for: now)`
- `summarize`: filter `loggedAt >= start && loggedAt < end`; group by `calendar.startOfDay(for:)`; sort days ascending; totals = sum grams / count

- [ ] **Step 4: Run tests — expect PASS**

```bash
cd Packages/BeerCoasterCore && swift test --filter StatsQueryTests
```

- [ ] **Step 5: Commit**

```bash
git add Packages/BeerCoasterCore
git commit -m "$(cat <<'EOF'
Add StatsQuery for calendar and rolling alcohol-gram windows.

Cover inclusion by loggedAt and daily bucket aggregation in unit tests.
EOF
)"
```

---

### Task 6: iPhone app shell + StatsView

**Files:**
- Create: `BeerCoaster/BeerCoasterApp.swift`
- Create: `BeerCoaster/ContentView.swift`
- Create: `BeerCoaster/Views/StatsView.swift`
- Create: `BeerCoaster/BeerCoaster.entitlements`
- Modify: `BeerCoaster.xcodeproj/project.pbxproj` — convert container to iOS app; Sources/Frameworks; SPM; entitlements; Watch `INFOPLIST_KEY_WKWatchOnly` → `NO`
- Create: `BeerCoaster.xcodeproj/xcshareddata/xcschemes/BeerCoaster.xcscheme` if missing

**Interfaces:**
- Consumes: `SharedStore.makeContainer`, `StatsQuery`, models from Core
- Produces: runnable iPhone app showing stats from shared store

- [ ] **Step 1: Convert iPhone target to a real application**

In `project.pbxproj` for target `BeerCoaster`:

- `productType = "com.apple.product-type.application"`
- Add `PBXSourcesBuildPhase` + `PBXFrameworksBuildPhase` before Resources
- Keep Embed Watch Content
- Add `packageProductDependencies` → BeerCoasterCore
- Debug/Release settings add:
  - `CODE_SIGN_ENTITLEMENTS = BeerCoaster/BeerCoaster.entitlements`
  - `GENERATE_INFOPLIST_FILE = YES`
  - `TARGETED_DEVICE_FAMILY = "1,2"`
  - Keep `SDKROOT = iphoneos`, bundle id, team, `IPHONEOS_DEPLOYMENT_TARGET = 26.0`
  - Keep `ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon`

On Watch target Debug/Release: set `INFOPLIST_KEY_WKWatchOnly = NO`.

- [ ] **Step 2: Entitlements + app entry**

Same App Group entitlements as Watch under `BeerCoaster/BeerCoaster.entitlements`.

```swift
import SwiftUI
import SwiftData
import BeerCoasterCore

@main
struct BeerCoasterApp: App {
    private let container: ModelContainer

    init() {
        do {
            let container = try SharedStore.makeContainer()
            try SharedStore.migrateLegacyStoreIfNeeded(into: container)
            self.container = container
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .tint(Color(red: 0.91, green: 0.66, blue: 0.22))
        }
        .modelContainer(container)
    }
}
```

`ContentView` hosts `StatsView` as the root for this slice.

- [ ] **Step 3: Implement StatsView**

- Segments: Scope Week|Month; Mode Calendar|Rolling (default Calendar)
- Fetch `DrinkLog` via `@Query`, map to `(loggedAt, alcoholGrams)`, call `StatsQuery.window` + `summarize` with `Date()` and `Calendar.current`
- Show `totalGrams` (1 decimal) and `drinkCount`
- `Chart` + `BarMark` for `daily` (`import Charts`)
- Empty state when `drinkCount == 0`

- [ ] **Step 4: Build iPhone + Watch**

```bash
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
xcodebuild -scheme "BeerCoaster Watch App" \
  -destination 'platform=watchOS Simulator,name=Apple Watch Series 11 (46mm)' \
  CODE_SIGNING_ALLOWED=NO test
xcodebuild -scheme BeerCoaster \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  CODE_SIGNING_ALLOWED=NO build
```

Adjust simulator name via `xcrun simctl list devices available` if needed. Create shared `BeerCoaster` scheme if `xcodebuild -list` does not show it.

Expected: tests PASS; iOS BUILD SUCCEEDED.

- [ ] **Step 5: Commit**

```bash
git add BeerCoaster BeerCoaster.xcodeproj Packages/BeerCoasterCore "BeerCoaster Watch App"
git commit -m "$(cat <<'EOF'
Add iPhone stats shell on the shared App Group store.

Convert the container target into a companion app with week/month charts.
EOF
)"
```

---

### Task 7: Final wiki pass + verification

**Files:**
- Modify: `wiki/platforms/iphone-app.md`, `wiki/overview.md`, `wiki/synthesis.md`, `wiki/log.md`

- [ ] **Step 1: Update codebase-status paragraphs**

Remove “no phone feature sources” claims; state stats-only iPhone shell exists; catalog CRUD still deferred.

- [ ] **Step 2: Full verification**

```bash
cd Packages/BeerCoasterCore && swift test
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
xcodebuild -scheme "BeerCoaster Watch App" \
  -destination 'platform=watchOS Simulator,name=Apple Watch Series 11 (46mm)' \
  CODE_SIGNING_ALLOWED=NO test
```

Expected: all PASS.

- [ ] **Step 3: Commit**

```bash
git add wiki
git commit -m "$(cat <<'EOF'
Align wiki platform status with App Group and iPhone stats shell.
EOF
)"
```

---

## Spec coverage (self-review)

| Spec requirement | Task |
|---|---|
| App Group + shared SwiftData | 4, 6 |
| BeerCoasterCore package | 2, 3 |
| WatchConnectivity deferred | 1 (ADR 002/009) |
| Stats calendar default + rolling toggle | 5, 6 |
| Include logs by `loggedAt` | 5 |
| Totals + daily bar chart | 6 |
| Instant absorption | 1 (ADR 012); no math change |
| One-time migration | 4 |
| Wiki ADRs 002 + 009–012 | 1, 7 |
| No catalog/photos/CloudKit/WC protocol | Global constraints |

## Placeholder / consistency check

- App Group id consistent: `group.eu.tamascom.concepts.BeerCoaster`
- `StatsQuery` signatures match Task 5 ↔ Task 6
- `SharedStore.makeContainer` used by Watch and iPhone
- Models live only in BeerCoasterCore after Task 3

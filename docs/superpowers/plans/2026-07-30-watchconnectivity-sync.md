# WatchConnectivity Sync + Catalog CRUD Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Bidirectional Watch ↔ iPhone snapshot sync over WatchConnectivity so iPhone Stats show Watch nights, plus minimal iPhone drink-type CRUD and profile edit (iPhone owns catalog/profile; Watch owns sessions/logs).

**Architecture:** Pure `SyncSnapshot` / `SyncMerge` in `BeerCoasterCore`; thin `SyncApplicator` maps merge results into SwiftData; each app hosts `SyncService` (`WCSession`) that always sends JSON via `transferFile`. iPhone gains Stats | Drink types | Profile tabs.

**Tech Stack:** Swift 5, SwiftUI, SwiftData, WatchConnectivity, Swift Testing, `BeerCoasterCore`, iOS 26 / watchOS 26.5.

## Global Constraints

- Spec: `docs/superpowers/specs/2026-07-30-watchconnectivity-sync-design.md`
- App Group id: `group.eu.tamascom.concepts.BeerCoaster` (per-device stores unchanged)
- Ownership: Watch → sessions/logs; iPhone → drink types/profile
- Transport: **always `transferFile`** (JSON file); no `sendMessage` requirement
- `DrinkType` soft-delete via `deletedAt`; Watch snapshots carry `deletedSessionIds` / `deletedDrinkLogIds`
- No photos, CloudKit, or conflict UI
- `schemaVersion = 1`
- `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer`
- Package tests: `cd Packages/BeerCoasterCore && swift test`
- Watch tests: default signing (App Group); destination `platform=watchOS Simulator,name=Apple Watch Series 11 (46mm)`

---

## File structure (locked)

| Path | Responsibility |
|---|---|
| `Packages/BeerCoasterCore/Sources/BeerCoasterCore/Models/*.swift` | Add `updatedAt`; `DrinkType.deletedAt` |
| `Packages/BeerCoasterCore/Sources/BeerCoasterCore/Sync/SyncSnapshot.swift` | Codable DTOs + snapshot envelope |
| `Packages/BeerCoasterCore/Sources/BeerCoasterCore/Sync/SyncMerge.swift` | Pure role-based merge into `LocalSyncState` |
| `Packages/BeerCoasterCore/Sources/BeerCoasterCore/Sync/LocalSyncState.swift` | In-memory sync state |
| `Packages/BeerCoasterCore/Sources/BeerCoasterCore/Sync/SyncApplicator.swift` | `LocalSyncState` ↔ `ModelContext` |
| `Packages/BeerCoasterCore/Sources/BeerCoasterCore/Sync/SyncPayloadCodec.swift` | JSON encode/decode Data |
| `Packages/BeerCoasterCore/Tests/BeerCoasterCoreTests/SyncMergeTests.swift` | Merge fixtures |
| `Packages/BeerCoasterCore/Tests/BeerCoasterCoreTests/SyncApplicatorTests.swift` | In-memory SwiftData apply |
| `Packages/BeerCoasterCore/Tests/BeerCoasterCoreTests/SyncPayloadCodecTests.swift` | Codec round-trip |
| `BeerCoaster/Services/SyncService.swift` | iPhone WCSession |
| `BeerCoaster Watch App/Services/SyncService.swift` | Watch WCSession |
| `BeerCoaster/Views/DrinkTypesView.swift` | Catalog list CRUD |
| `BeerCoaster/Views/DrinkTypeEditView.swift` | Add/edit sheet |
| `BeerCoaster/Views/ProfileEditView.swift` | Weight + sex |
| `BeerCoaster/ContentView.swift` | TabView Stats \| Drinks \| Profile |
| `BeerCoaster Watch App/Services/NightStore.swift` | Touch `updatedAt`; notify sync; track deletes |
| `wiki/decisions/002-*.md`, `013-sync-role-ownership.md`, hubs | Decision capture |

---

### Task 1: Wiki ADRs for sync ownership + transport

**Files:**
- Modify: `wiki/decisions/002-sync-watchconnectivity.md`
- Create: `wiki/decisions/013-sync-role-ownership.md`
- Modify: `wiki/systems/sync.md`, `wiki/index.md`, `wiki/log.md`, `wiki/synthesis.md` (brief; full hub refresh in Task 9)

**Interfaces:**
- Produces: ADR 013 for later citation

- [ ] **Step 1: Amend ADR 002**

Document snapshot transport via always-`transferFile`, bidirectional sync in this slice, CloudKit still deferred. Set `updated: 2026-07-30`.

- [ ] **Step 2: Write ADR 013**

Role ownership table (Watch: session/log; iPhone: drink type/profile), soft-delete for types, deletedIds for sessions/logs. Frontmatter like existing ADRs.

- [ ] **Step 3: Update sync.md + index + log**

Replace “planned (not shipped)” with snapshot design summary; link 002/013. Append `## [2026-07-30] ingest | WatchConnectivity sync design`.

- [ ] **Step 4: Commit**

```bash
git add wiki
git commit -m "$(cat <<'EOF'
Document role-based WatchConnectivity snapshot sync in the wiki.

Record ownership rules and file-transfer transport ahead of implementation.
EOF
)"
```

---

### Task 2: Schema — `updatedAt` + `deletedAt`

**Files:**
- Modify: `Packages/BeerCoasterCore/Sources/BeerCoasterCore/Models/DrinkType.swift`
- Modify: `Packages/BeerCoasterCore/Sources/BeerCoasterCore/Models/DrinkLog.swift`
- Modify: `Packages/BeerCoasterCore/Sources/BeerCoasterCore/Models/DrinkingSession.swift`
- Modify: `Packages/BeerCoasterCore/Sources/BeerCoasterCore/Models/UserProfile.swift`
- Modify: `PresetSeeder`, `NightStore`, `MigrationCopy`, tests — set `updatedAt`

**Interfaces:**
- Produces: `updatedAt: Date` on all four models; `deletedAt: Date?` on `DrinkType`

- [ ] **Step 1: Extend models**

```swift
@Model
public final class DrinkType {
    @Attribute(.unique) public var id: UUID
    public var name: String
    public var abvPercent: Double
    public var volumeMl: Double
    public var isPreset: Bool
    public var sortOrder: Int
    public var updatedAt: Date
    public var deletedAt: Date?

    public init(
        id: UUID = UUID(),
        name: String,
        abvPercent: Double,
        volumeMl: Double,
        isPreset: Bool,
        sortOrder: Int,
        updatedAt: Date = .now,
        deletedAt: Date? = nil
    ) {
        self.id = id
        self.name = name
        self.abvPercent = abvPercent
        self.volumeMl = volumeMl
        self.isPreset = isPreset
        self.sortOrder = sortOrder
        self.updatedAt = updatedAt
        self.deletedAt = deletedAt
    }
}
```

Add `updatedAt` (default `.now`) to `DrinkLog`, `DrinkingSession`, `UserProfile` similarly.

- [ ] **Step 2: Fix compile breakages**

Update `PresetSeeder`, `MigrationCopy`, and NightStore mutate paths (`updatedAt = .now` on log/undo/end).

- [ ] **Step 3: Verify**

```bash
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
cd Packages/BeerCoasterCore && swift test
cd ../.. && xcodebuild -scheme "BeerCoaster Watch App" \
  -destination 'platform=watchOS Simulator,name=Apple Watch Series 11 (46mm)' build
```

Expected: PASS / BUILD SUCCEEDED.

- [ ] **Step 4: Commit**

```bash
git add Packages/BeerCoasterCore "BeerCoaster Watch App" "BeerCoaster Watch AppTests"
git commit -m "$(cat <<'EOF'
Add updatedAt and drink-type tombstones for sync.

Prepare SwiftData models for role-based WatchConnectivity snapshots.
EOF
)"
```

---

### Task 3: SyncSnapshot DTOs + codec (TDD)

**Files:**
- Create: `Packages/BeerCoasterCore/Sources/BeerCoasterCore/Sync/SyncSnapshot.swift`
- Create: `Packages/BeerCoasterCore/Sources/BeerCoasterCore/Sync/SyncPayloadCodec.swift`
- Create: `Packages/BeerCoasterCore/Tests/BeerCoasterCoreTests/SyncPayloadCodecTests.swift`

**Interfaces:**
- Produces:
  - `public enum SyncSource: String, Codable { case watch, iphone }`
  - `public struct DrinkTypeDTO: Codable, Equatable, Sendable`
  - `public struct UserProfileDTO: Codable, Equatable, Sendable`
  - `public struct SessionDTO: Codable, Equatable, Sendable`
  - `public struct DrinkLogDTO: Codable, Equatable, Sendable`
  - `public struct SyncSnapshot: Codable, Equatable, Sendable` with `public static let currentSchemaVersion = 1`
  - `public enum SyncPayloadCodec` with `encode` / `decode`
- Date strategy: `JSONEncoder`/`JSONDecoder` with `.millisecondsSince1970`

- [ ] **Step 1: Failing round-trip test**

```swift
import Foundation
import Testing
import BeerCoasterCore

struct SyncPayloadCodecTests {
    @Test func roundTripPreservesWatchSnapshot() throws {
        let id = UUID()
        let deleted = UUID()
        let snap = SyncSnapshot(
            schemaVersion: SyncSnapshot.currentSchemaVersion,
            sentAt: Date(timeIntervalSince1970: 1_800_000_000),
            source: .watch,
            drinkTypes: nil,
            userProfile: nil,
            sessions: [
                SessionDTO(
                    id: id,
                    startedAt: Date(timeIntervalSince1970: 1_800_000_000),
                    endedAt: nil,
                    updatedAt: Date(timeIntervalSince1970: 1_800_000_000)
                )
            ],
            drinkLogs: nil,
            deletedSessionIds: nil,
            deletedDrinkLogIds: [deleted]
        )
        let data = try SyncPayloadCodec.encode(snap)
        let decoded = try SyncPayloadCodec.decode(data)
        #expect(decoded == snap)
    }
}
```

- [ ] **Step 2: Run — expect FAIL**

```bash
cd Packages/BeerCoasterCore && swift test --filter SyncPayloadCodecTests
```

- [ ] **Step 3: Implement DTOs + codec**

- [ ] **Step 4: Run — expect PASS**

- [ ] **Step 5: Commit**

```bash
git add Packages/BeerCoasterCore
git commit -m "$(cat <<'EOF'
Add SyncSnapshot DTOs and JSON codec for WC transfers.

Establish schemaVersion 1 wire format shared by Watch and iPhone.
EOF
)"
```

---

### Task 4: SyncMerge (TDD, pure)

**Files:**
- Create: `Packages/BeerCoasterCore/Sources/BeerCoasterCore/Sync/LocalSyncState.swift`
- Create: `Packages/BeerCoasterCore/Sources/BeerCoasterCore/Sync/SyncMerge.swift`
- Create: `Packages/BeerCoasterCore/Tests/BeerCoasterCoreTests/SyncMergeTests.swift`

**Interfaces:**
- Produces:
  - `public struct LocalSyncState: Equatable` — `drinkTypes`, `sessions`, `drinkLogs` as `[UUID: …DTO]`; `userProfile: UserProfileDTO?`
  - `public enum SyncRole: String { case watch, iphone }`
  - `public enum SyncMerge` — `public static func apply(_ snapshot: SyncSnapshot, to state: inout LocalSyncState, localRole: SyncRole)`

**Rules:**
1. If `snapshot.source == localRole` → no-op.
2. Watch local: apply `drinkTypes` + `userProfile` from `.iphone` (upsert; skip if incoming.updatedAt < local.updatedAt).
3. iPhone local: apply `sessions`/`drinkLogs`; remove keys in deletedIds; skip older updatedAt.
4. Watch ignores sessions/logs from iphone; iPhone ignores drinkTypes/profile from watch.

- [ ] **Step 1: Write failing tests** (include at least):

```swift
import Foundation
import Testing
import BeerCoasterCore

struct SyncMergeTests {
    let t0 = Date(timeIntervalSince1970: 1_800_000_000)
    let t1 = Date(timeIntervalSince1970: 1_800_000_100)

    @Test func iphoneAppliesWatchLog() {
        var state = LocalSyncState()
        let logId = UUID()
        let sessionId = UUID()
        let typeId = UUID()
        let snap = SyncSnapshot(
            schemaVersion: 1,
            sentAt: t1,
            source: .watch,
            drinkTypes: nil,
            userProfile: nil,
            sessions: [SessionDTO(id: sessionId, startedAt: t0, endedAt: nil, updatedAt: t0)],
            drinkLogs: [
                DrinkLogDTO(
                    id: logId,
                    loggedAt: t0,
                    alcoholGrams: 19.725,
                    drinkTypeId: typeId,
                    sessionId: sessionId,
                    updatedAt: t0
                )
            ],
            deletedSessionIds: nil,
            deletedDrinkLogIds: nil
        )
        SyncMerge.apply(snap, to: &state, localRole: .iphone)
        #expect(state.drinkLogs[logId]?.alcoholGrams == 19.725)
        #expect(state.sessions[sessionId] != nil)
    }

    @Test func watchIgnoresPeerSessionOverwrite() {
        var state = LocalSyncState()
        let sessionId = UUID()
        state.sessions[sessionId] = SessionDTO(id: sessionId, startedAt: t0, endedAt: nil, updatedAt: t1)
        let snap = SyncSnapshot(
            schemaVersion: 1,
            sentAt: t1,
            source: .iphone,
            drinkTypes: nil,
            userProfile: nil,
            sessions: [SessionDTO(id: sessionId, startedAt: t0, endedAt: t0, updatedAt: t0)],
            drinkLogs: nil,
            deletedSessionIds: nil,
            deletedDrinkLogIds: nil
        )
        SyncMerge.apply(snap, to: &state, localRole: .watch)
        #expect(state.sessions[sessionId]?.endedAt == nil)
    }

    @Test func watchAppliesIphoneDrinkTypeTombstone() {
        var state = LocalSyncState()
        let id = UUID()
        state.drinkTypes[id] = DrinkTypeDTO(
            id: id, name: "Beer", abvPercent: 5, volumeMl: 500,
            isPreset: true, sortOrder: 0, updatedAt: t0, deletedAt: nil
        )
        let snap = SyncSnapshot(
            schemaVersion: 1,
            sentAt: t1,
            source: .iphone,
            drinkTypes: [
                DrinkTypeDTO(
                    id: id, name: "Beer", abvPercent: 5, volumeMl: 500,
                    isPreset: true, sortOrder: 0, updatedAt: t1, deletedAt: t1
                )
            ],
            userProfile: nil,
            sessions: nil,
            drinkLogs: nil,
            deletedSessionIds: nil,
            deletedDrinkLogIds: nil
        )
        SyncMerge.apply(snap, to: &state, localRole: .watch)
        #expect(state.drinkTypes[id]?.deletedAt == t1)
    }

    @Test func iphoneAppliesDeletedDrinkLogIds() {
        var state = LocalSyncState()
        let logId = UUID()
        state.drinkLogs[logId] = DrinkLogDTO(
            id: logId, loggedAt: t0, alcoholGrams: 1,
            drinkTypeId: UUID(), sessionId: UUID(), updatedAt: t0
        )
        let snap = SyncSnapshot(
            schemaVersion: 1,
            sentAt: t1,
            source: .watch,
            drinkTypes: nil,
            userProfile: nil,
            sessions: nil,
            drinkLogs: nil,
            deletedSessionIds: nil,
            deletedDrinkLogIds: [logId]
        )
        SyncMerge.apply(snap, to: &state, localRole: .iphone)
        #expect(state.drinkLogs[logId] == nil)
    }

    @Test func skipOlderUpdatedAtOnPeerOwnedRow() {
        var state = LocalSyncState()
        let id = UUID()
        state.drinkTypes[id] = DrinkTypeDTO(
            id: id, name: "Wine", abvPercent: 12, volumeMl: 150,
            isPreset: true, sortOrder: 1, updatedAt: t1, deletedAt: nil
        )
        let snap = SyncSnapshot(
            schemaVersion: 1,
            sentAt: t1,
            source: .iphone,
            drinkTypes: [
                DrinkTypeDTO(
                    id: id, name: "Old", abvPercent: 12, volumeMl: 150,
                    isPreset: true, sortOrder: 1, updatedAt: t0, deletedAt: nil
                )
            ],
            userProfile: nil,
            sessions: nil,
            drinkLogs: nil,
            deletedSessionIds: nil,
            deletedDrinkLogIds: nil
        )
        SyncMerge.apply(snap, to: &state, localRole: .watch)
        #expect(state.drinkTypes[id]?.name == "Wine")
    }
}
```

- [ ] **Step 2: Run — FAIL**

```bash
cd Packages/BeerCoasterCore && swift test --filter SyncMergeTests
```

- [ ] **Step 3: Implement LocalSyncState + SyncMerge.apply**

- [ ] **Step 4: Run — PASS**

- [ ] **Step 5: Commit**

```bash
git add Packages/BeerCoasterCore
git commit -m "$(cat <<'EOF'
Add role-based SyncMerge for snapshot application.

Cover watch/iphone ownership, tombstones, and deletedIds in unit tests.
EOF
)"
```

---

### Task 5: SyncApplicator (SwiftData bridge)

**Files:**
- Create: `Packages/BeerCoasterCore/Sources/BeerCoasterCore/Sync/SyncApplicator.swift`
- Create: `Packages/BeerCoasterCore/Tests/BeerCoasterCoreTests/SyncApplicatorTests.swift`

**Interfaces:**
- Produces:
  - `public enum SyncApplicator`
  - `static func loadState(from: ModelContext) throws -> LocalSyncState`
  - `static func save(_ state: LocalSyncState, to: ModelContext) throws`
  - `static func buildWatchSnapshot(from: ModelContext, deletedSessionIds: [UUID], deletedDrinkLogIds: [UUID], now: Date = .now) throws -> SyncSnapshot`
  - `static func buildIphoneSnapshot(from: ModelContext, now: Date = .now) throws -> SyncSnapshot`

- [ ] **Step 1: Failing test** — in-memory container: insert session+log; loadState; merge as iphone; save; fetch one log.

- [ ] **Step 2: Implement** — map `DrinkLog.session` by sessionId; include tombstoned types in iphone outbound snapshot.

- [ ] **Step 3: PASS + commit**

```bash
git add Packages/BeerCoasterCore
git commit -m "$(cat <<'EOF'
Bridge SyncMerge to SwiftData via SyncApplicator.

Load and save LocalSyncState and build role-specific outbound snapshots.
EOF
)"
```

---

### Task 6: SyncService (Watch + iPhone)

**Files:**
- Create: `BeerCoaster/Services/SyncService.swift`
- Create: `BeerCoaster Watch App/Services/SyncService.swift`
- Modify: `BeerCoaster/BeerCoasterApp.swift`, `BeerCoaster Watch App/BeerCoasterApp.swift`

**Interfaces:**
- `@MainActor final class SyncService: NSObject, WCSessionDelegate`
- `func start(context: ModelContext)`
- `func enqueueOutbound()`
- Always `transferFile` with JSON from `SyncPayloadCodec.encode`
- On receive file: decode → loadState → SyncMerge.apply → save
- Watch keeps pending `deletedSessionIds` / `deletedDrinkLogIds` until included in a built snapshot
- **Do not** import WatchConnectivity into `BeerCoasterCore`

- [ ] **Step 1: Implement both SyncServices**

- [ ] **Step 2: Wire into both App entries** (start after ModelContainer ready; hold service in App)

- [ ] **Step 3: Build**

```bash
xcodebuild -scheme BeerCoaster -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build
xcodebuild -scheme "BeerCoaster Watch App" \
  -destination 'platform=watchOS Simulator,name=Apple Watch Series 11 (46mm)' build
```

- [ ] **Step 4: Commit**

```bash
git add BeerCoaster "BeerCoaster Watch App"
git commit -m "$(cat <<'EOF'
Add WatchConnectivity SyncService on Watch and iPhone.

Transfer JSON snapshots with transferFile and apply via SyncMerge.
EOF
)"
```

---

### Task 7: Watch triggers + hide tombstones

**Files:**
- Modify: `BeerCoaster Watch App/Services/NightStore.swift`
- Modify: Tonight / drink queries to exclude `deletedAt != nil`
- Modify: `PresetSeeder` — seed only if no live (non-deleted) types

- [ ] **Step 1: Add `var onChange: (() -> Void)?` to NightStore; call after log/undo/end; record deleted ids on undo**

- [ ] **Step 2: App sets `onChange = { sync.enqueueOutbound() }`**

- [ ] **Step 3: Filter tombstones in Watch UI**

- [ ] **Step 4: Watch tests**

```bash
xcodebuild -scheme "BeerCoaster Watch App" \
  -destination 'platform=watchOS Simulator,name=Apple Watch Series 11 (46mm)' test
```

- [ ] **Step 5: Commit**

```bash
git add "BeerCoaster Watch App"
git commit -m "$(cat <<'EOF'
Enqueue Watch sync after night changes and hide deleted types.

Keep Tonight presets limited to non-tombstoned drink types.
EOF
)"
```

---

### Task 8: iPhone catalog CRUD + profile + tabs

**Files:**
- Create: `BeerCoaster/Views/DrinkTypesView.swift`
- Create: `BeerCoaster/Views/DrinkTypeEditView.swift`
- Create: `BeerCoaster/Views/ProfileEditView.swift`
- Modify: `BeerCoaster/ContentView.swift`
- Modify: `BeerCoaster/Views/StatsView.swift` — Sync now button

- [ ] **Step 1: TabView**

```swift
TabView {
    StatsView()
        .tabItem { Label("Stats", systemImage: "chart.bar") }
    DrinkTypesView()
        .tabItem { Label("Drinks", systemImage: "list.bullet") }
    ProfileEditView()
        .tabItem { Label("Profile", systemImage: "person") }
}
```

- [ ] **Step 2: CRUD + profile** — delete sets `deletedAt` + `updatedAt`; saves enqueue sync

- [ ] **Step 3: Build iPhone**

```bash
xcodebuild -scheme BeerCoaster -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build
```

- [ ] **Step 4: Commit**

```bash
git add BeerCoaster
git commit -m "$(cat <<'EOF'
Add iPhone drink-type CRUD and profile editor with sync hooks.

Tab navigation keeps Stats alongside catalog ownership on the phone.
EOF
)"
```

---

### Task 9: Final wiki + verification

**Files:**
- Modify: `wiki/platforms/iphone-app.md`, `wiki/platforms/watch-app.md`, `wiki/concepts/drink-type.md`, `wiki/systems/persistence.md`, `wiki/synthesis.md`, `wiki/overview.md`, `wiki/log.md`

- [ ] **Step 1: Mark WC sync + catalog CRUD as shipped; Stats can show Watch data when paired**

- [ ] **Step 2: Verify**

```bash
cd Packages/BeerCoasterCore && swift test
xcodebuild -scheme "BeerCoaster Watch App" \
  -destination 'platform=watchOS Simulator,name=Apple Watch Series 11 (46mm)' test
xcodebuild -scheme BeerCoaster -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build
```

- [ ] **Step 3: Commit**

```bash
git add wiki
git commit -m "$(cat <<'EOF'
Align wiki with shipped WatchConnectivity sync and catalog CRUD.
EOF
)"
```

---

## Spec coverage

| Spec item | Task |
|---|---|
| Bidirectional role ownership | 1, 4 |
| Snapshot DTOs + schemaVersion 1 | 3 |
| Soft-delete drink types | 2, 4, 7, 8 |
| deletedIds for sessions/logs | 4, 5, 7 |
| always transferFile | 6 |
| SyncMerge unit tests | 4 |
| iPhone catalog + profile | 8 |
| Watch triggers | 7 |
| Wiki ADRs | 1, 9 |

## Consistency

- Always-`transferFile` locked (resolves spec open question)
- `SyncMerge` / `SyncApplicator` / `SyncService` signatures aligned
- WatchConnectivity stays out of `BeerCoasterCore`

# BeerCoaster Rename Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Rename the product from BeerMate to BeerCoaster everywhere — bundle IDs, App Group, Swift package, Xcode targets/folders, all documentation, then GitHub repo and local directory.

**Architecture:** Achieve the approved “scaffold + migrate” end state by creating `BeerCoasterCore` and BeerCoaster-named app/project trees from the existing tree (`git mv` + identifier rewrite), removing all BeerMate paths once the new tree builds. No App Group data migration (clean reset). Automatic Signing keeps team `Z4JDQGR29E`; Apple recreates App IDs/profiles for new identifiers.

**Tech Stack:** SwiftUI, SwiftData, Swift Package Manager, Xcode project (`project.pbxproj`), WatchConnectivity, GitHub (`gh repo rename`)

**Spec:** `docs/superpowers/specs/2026-07-30-beercoaster-rename-design.md`

## Global Constraints

- Display name, module, and paths: **BeerCoaster** / **BeerCoasterCore** (never leave BeerMate in product code or living docs)
- iPhone bundle: `eu.tamascom.concepts.BeerCoaster`
- Watch bundle: `eu.tamascom.concepts.BeerCoaster.watchkitapp`
- App Group: `group.eu.tamascom.concepts.BeerCoaster`
- Development team: `Z4JDQGR29E`; `CODE_SIGN_STYLE = Automatic`
- No migration from old App Group store
- Ripgrep gate: zero `BeerMate` / `BeerMateCore` / old bundle / old App Group in text files **except** this plan and `docs/superpowers/specs/2026-07-30-beercoaster-rename-design.md` (From→To / decision records only)
- GitHub + local folder rename is **Task 7 only**, after Tasks 1–6 are green
- Do not push or rename the GitHub repo until Task 7

---

## File structure (end state)

| Path | Responsibility |
|---|---|
| `Packages/BeerCoasterCore/` | Shared models, math, sync, `SharedStore` (`appGroupId` new) |
| `BeerCoaster/` | iPhone app + entitlements + views |
| `BeerCoaster Watch App/` | Watch app + sync + night UI |
| `BeerCoaster Watch AppTests/` | Watch unit tests |
| `BeerCoaster Watch AppUITests/` | Watch UI tests |
| `BeerCoaster.xcodeproj/` | Project, schemes |
| `BeerCoaster Watch App.xctestplan` | Test plan |
| `wiki/`, `docs/`, `AGENTS.md`, `raw/` | All text rewritten to BeerCoaster |

---

### Task 1: BeerCoasterCore package

**Files:**
- Create: `Packages/BeerCoasterCore/` (full tree from `Packages/BeerMateCore/`)
- Delete after Task 3 wires the project: `Packages/BeerMateCore/` (may delete at end of Task 1 only if project temporarily broken — prefer delete in Task 3)
- Modify inside new package: `Package.swift`, `Sources/BeerCoasterCore/Persistence/SharedStore.swift`, `Tests/BeerCoasterCoreTests/SharedStoreMigrationTests.swift`, all `import` / `@testable import` lines

**Interfaces:**
- Consumes: existing `BeerMateCore` sources as copy source
- Produces: module `BeerCoasterCore`; `SharedStore.appGroupId == "group.eu.tamascom.concepts.BeerCoaster"`; SwiftData config name `"BeerCoaster"`; migration flag `"BeerCoaster.didMigrateToAppGroup"`

- [ ] **Step 1: Copy package tree and rename directories**

```bash
cd /Users/treffhetes/Projects/BeerMate
cp -R Packages/BeerMateCore Packages/BeerCoasterCore
cd Packages/BeerCoasterCore
mv Sources/BeerMateCore Sources/BeerCoasterCore
mv Tests/BeerMateCoreTests Tests/BeerCoasterCoreTests
```

- [ ] **Step 2: Update Package.swift**

Replace contents with:

```swift
// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "BeerCoasterCore",
    platforms: [
        .iOS(.v18),
        .watchOS(.v11),
        .macOS(.v14)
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

- [ ] **Step 3: Update SharedStore identifiers**

In `Packages/BeerCoasterCore/Sources/BeerCoasterCore/Persistence/SharedStore.swift`:

```swift
public static let appGroupId = "group.eu.tamascom.concepts.BeerCoaster"
```

Change the ModelConfiguration first argument from `"BeerMate"` to `"BeerCoaster"`.

Change migration flag from `"BeerMate.didMigrateToAppGroup"` to `"BeerCoaster.didMigrateToAppGroup"`.

- [ ] **Step 4: Rewrite package imports and migration tests**

```bash
cd Packages/BeerCoasterCore
# imports
rg -l 'BeerMateCore' | while read f; do
  sed -i '' 's/BeerMateCore/BeerCoasterCore/g' "$f"
done
```

In `Tests/BeerCoasterCoreTests/SharedStoreMigrationTests.swift`:
- Expect `SharedStore.appGroupId == "group.eu.tamascom.concepts.BeerCoaster"`
- Replace every `"BeerMate.didMigrateToAppGroup"` with `"BeerCoaster.didMigrateToAppGroup"`

- [ ] **Step 5: Run package tests**

```bash
cd Packages/BeerCoasterCore && swift test
```

Expected: all tests PASS (same count as former BeerMateCore, currently 39).

- [ ] **Step 6: Commit**

```bash
git add Packages/BeerCoasterCore
git commit -m "$(cat <<'EOF'
Add BeerCoasterCore package with new App Group identifiers.

EOF
)"
```

---

### Task 2: Rename app source trees and entry types

**Files:**
- Rename dirs: `BeerMate/` → `BeerCoaster/`, `BeerMate Watch App/` → `BeerCoaster Watch App/`, `BeerMate Watch AppTests/` → `BeerCoaster Watch AppTests/`, `BeerMate Watch AppUITests/` → `BeerCoaster Watch AppUITests/`
- Rename: `BeerCoaster/BeerMateApp.swift` → `BeerCoasterApp.swift`, `BeerCoaster Watch App/BeerMateApp.swift` → `BeerCoasterApp.swift`
- Rename: `BeerMate.entitlements` → `BeerCoaster.entitlements` (both targets)
- Rename UITest sources: `BeerMate_Watch_AppUITests*.swift` → `BeerCoaster_Watch_AppUITests*.swift`
- Modify: all Swift under those trees — `import BeerCoasterCore`; `@testable import BeerCoaster_Watch_App`; struct `BeerCoasterApp`
- Modify entitlements App Group string

**Interfaces:**
- Consumes: `BeerCoasterCore` module from Task 1
- Produces: on-disk source trees matching identity map; apps still not building until Task 3 updates `xcodeproj`

- [ ] **Step 1: git mv directories**

```bash
cd /Users/treffhetes/Projects/BeerMate
git mv "BeerMate" "BeerCoaster"
git mv "BeerMate Watch App" "BeerCoaster Watch App"
git mv "BeerMate Watch AppTests" "BeerCoaster Watch AppTests"
git mv "BeerMate Watch AppUITests" "BeerCoaster Watch AppUITests"
git mv "BeerMate Watch App.xctestplan" "BeerCoaster Watch App.xctestplan"
```

- [ ] **Step 2: Rename app entry + entitlements + UITest files**

```bash
git mv "BeerCoaster/BeerMateApp.swift" "BeerCoaster/BeerCoasterApp.swift"
git mv "BeerCoaster/BeerMate.entitlements" "BeerCoaster/BeerCoaster.entitlements"
git mv "BeerCoaster Watch App/BeerMateApp.swift" "BeerCoaster Watch App/BeerCoasterApp.swift"
git mv "BeerCoaster Watch App/BeerMate.entitlements" "BeerCoaster Watch App/BeerCoaster.entitlements"
git mv "BeerCoaster Watch AppUITests/BeerMate_Watch_AppUITests.swift" \
      "BeerCoaster Watch AppUITests/BeerCoaster_Watch_AppUITests.swift"
git mv "BeerCoaster Watch AppUITests/BeerMate_Watch_AppUITestsLaunchTests.swift" \
      "BeerCoaster Watch AppUITests/BeerCoaster_Watch_AppUITestsLaunchTests.swift"
```

- [ ] **Step 3: Update entitlements App Group**

Both `BeerCoaster/BeerCoaster.entitlements` and `BeerCoaster Watch App/BeerCoaster.entitlements`:

```xml
<string>group.eu.tamascom.concepts.BeerCoaster</string>
```

- [ ] **Step 4: Rewrite Swift symbols and imports in app trees**

```bash
# Module imports
rg -l 'BeerMateCore|BeerMateApp|BeerMate_Watch_App' \
  "BeerCoaster" "BeerCoaster Watch App" "BeerCoaster Watch AppTests" "BeerCoaster Watch AppUITests" \
| while read f; do
  sed -i '' \
    -e 's/BeerMateCore/BeerCoasterCore/g' \
    -e 's/BeerMateApp/BeerCoasterApp/g' \
    -e 's/BeerMate_Watch_App/BeerCoaster_Watch_App/g' \
    -e 's/BeerMate Watch App/BeerCoaster Watch App/g' \
    "$f"
done
```

Confirm `@main struct BeerCoasterApp` in both app entry files.

- [ ] **Step 5: Update test plan file contents**

In `BeerCoaster Watch App.xctestplan`, replace any `BeerMate` path/scheme/target strings with `BeerCoaster`.

- [ ] **Step 6: Commit**

```bash
git add -A
git commit -m "$(cat <<'EOF'
Rename app source trees and entry types to BeerCoaster.

EOF
)"
```

---

### Task 3: Xcode project, schemes, and identifiers

**Files:**
- Rename: `BeerMate.xcodeproj` → `BeerCoaster.xcodeproj`
- Rename schemes under `BeerCoaster.xcodeproj/xcshareddata/xcschemes/`
- Modify: `BeerCoaster.xcodeproj/project.pbxproj` (all paths, product names, bundle IDs, display names, entitlements paths, package ref `Packages/BeerCoasterCore`, product `BeerCoasterCore`)
- Delete: `Packages/BeerMateCore/` after project points at BeerCoasterCore

**Interfaces:**
- Consumes: Task 2 trees + Task 1 package
- Produces: openable `BeerCoaster.xcodeproj` with schemes `BeerCoaster` and `BeerCoaster Watch App`

- [ ] **Step 1: Rename project and schemes**

```bash
git mv BeerMate.xcodeproj BeerCoaster.xcodeproj
git mv "BeerCoaster.xcodeproj/xcshareddata/xcschemes/BeerMate.xcscheme" \
      "BeerCoaster.xcodeproj/xcshareddata/xcschemes/BeerCoaster.xcscheme"
git mv "BeerCoaster.xcodeproj/xcshareddata/xcschemes/BeerMate Watch App.xcscheme" \
      "BeerCoaster.xcodeproj/xcshareddata/xcschemes/BeerCoaster Watch App.xcscheme"
```

- [ ] **Step 2: Rewrite project.pbxproj identifiers**

Apply replacements in `BeerCoaster.xcodeproj/project.pbxproj` (order matters — longer tokens first):

```bash
PBX=BeerCoaster.xcodeproj/project.pbxproj
sed -i '' \
  -e 's/eu\.tamascom\.concepts\.BeerMate\.watchkitapp/eu.tamascom.concepts.BeerCoaster.watchkitapp/g' \
  -e 's/eu\.tamascom\.concepts\.BeerMate-Watch-AppUITests/eu.tamascom.concepts.BeerCoaster-Watch-AppUITests/g' \
  -e 's/eu\.tamascom\.concepts\.BeerMate-Watch-AppTests/eu.tamascom.concepts.BeerCoaster-Watch-AppTests/g' \
  -e 's/eu\.tamascom\.concepts\.BeerMate/eu.tamascom.concepts.BeerCoaster/g' \
  -e 's/Packages\/BeerMateCore/Packages\/BeerCoasterCore/g' \
  -e 's/BeerMateCore/BeerCoasterCore/g' \
  -e 's/BeerMate Watch App/BeerCoaster Watch App/g' \
  -e 's/BeerMate\.entitlements/BeerCoaster.entitlements/g' \
  -e 's/BeerMateApp/BeerCoasterApp/g' \
  -e 's/INFOPLIST_KEY_CFBundleDisplayName = BeerMate/INFOPLIST_KEY_CFBundleDisplayName = BeerCoaster/g' \
  -e 's/BeerMate/BeerCoaster/g' \
  "$PBX"
```

Verify by inspection:
- `PRODUCT_BUNDLE_IDENTIFIER = eu.tamascom.concepts.BeerCoaster;`
- Watch: `….BeerCoaster.watchkitapp`
- `INFOPLIST_KEY_WKCompanionAppBundleIdentifier = eu.tamascom.concepts.BeerCoaster;`
- `CODE_SIGN_ENTITLEMENTS` paths use `BeerCoaster/…` and `BeerCoaster Watch App/…`
- Package relativePath `Packages/BeerCoasterCore`
- `DEVELOPMENT_TEAM = Z4JDQGR29E` unchanged
- `CODE_SIGN_STYLE = Automatic` unchanged

- [ ] **Step 3: Rewrite scheme XML and test plan references**

```bash
sed -i '' 's/BeerMate/BeerCoaster/g' \
  "BeerCoaster.xcodeproj/xcshareddata/xcschemes/BeerCoaster.xcscheme" \
  "BeerCoaster.xcodeproj/xcshareddata/xcschemes/BeerCoaster Watch App.xcscheme" \
  "BeerCoaster Watch App.xctestplan"
```

- [ ] **Step 4: Remove old package**

```bash
git rm -r Packages/BeerMateCore
```

- [ ] **Step 5: Build iPhone + run Core tests still**

```bash
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
cd Packages/BeerCoasterCore && swift test
cd ../..
xcodebuild -scheme BeerCoaster \
  -destination 'platform=iOS Simulator,name=iPhone 17' \
  -quiet build
```

Expected: Core tests PASS; iPhone build Succeeded. If signing/App Group registration prompts fail, create App Group `group.eu.tamascom.concepts.BeerCoaster` and App IDs in the Apple Developer portal, attach the group to both App IDs, retry.

- [ ] **Step 6: Commit**

```bash
git add -A
git commit -m "$(cat <<'EOF'
Retarget Xcode project and schemes to BeerCoaster identifiers.

EOF
)"
```

---

### Task 4: Watch tests green + residual code sweep

**Files:**
- Modify: any remaining Swift/plist under app/test trees still mentioning BeerMate
- Possibly: `BeerCoaster Watch AppTests/*` `@testable import` module name

**Interfaces:**
- Consumes: Task 3 project
- Produces: Watch unit/UI tests passing under scheme `BeerCoaster Watch App`

- [ ] **Step 1: Grep code for leftovers (exclude docs for now)**

```bash
rg -n 'BeerMate|BeerMateCore|group\.eu\.tamascom\.concepts\.BeerMate' \
  --glob '!docs/**' --glob '!wiki/**' --glob '!raw/**' --glob '!AGENTS.md' \
  --glob '!**/*.png' --glob '!**/*.mp4' || true
```

Expected: no hits in code/project (fix any).

- [ ] **Step 2: Run Watch tests**

```bash
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
xcodebuild test \
  -scheme "BeerCoaster Watch App" \
  -destination 'platform=watchOS Simulator,name=Apple Watch Series 11 (46mm)' \
  -quiet
```

Expected: PASS (unit + UI tests). Fix compile/`@testable import` module name if needed (`BeerCoaster_Watch_App`).

- [ ] **Step 3: Commit if fixes were needed**

```bash
git add -A
git status
# only commit if there are changes:
git commit -m "$(cat <<'EOF'
Fix Watch test module imports after BeerCoaster rename.

EOF
)" || true
```

---

### Task 5: Documentation full rewrite + filename renames

**Files:**
- Rename:
  - `docs/superpowers/specs/2026-07-30-beermate-coaster-ad-video-prompt-design.md` → `docs/superpowers/specs/2026-07-30-beercoaster-ad-video-prompt-design.md`
  - `docs/superpowers/plans/2026-07-30-beermatecore-app-group-stats.md` → `docs/superpowers/plans/2026-07-30-beercoastercore-app-group-stats.md`
- Modify: all of `wiki/**`, `docs/superpowers/**` (except keep From→To tables in rename design + this plan), `AGENTS.md`, `raw/product-brief.md`, and any other text files
- Update inbound links to renamed doc paths

**Interfaces:**
- Consumes: identity map from design spec
- Produces: living + historical docs saying BeerCoaster; filenames without `beermate`

- [ ] **Step 1: Rename beermate-named doc files**

```bash
git mv docs/superpowers/specs/2026-07-30-beermate-coaster-ad-video-prompt-design.md \
      docs/superpowers/specs/2026-07-30-beercoaster-ad-video-prompt-design.md
git mv docs/superpowers/plans/2026-07-30-beermatecore-app-group-stats.md \
      docs/superpowers/plans/2026-07-30-beercoastercore-app-group-stats.md
```

- [ ] **Step 2: Bulk-replace text (docs/wiki/raw/AGENTS)**

```bash
# Longer tokens first. Skip the rename design + this plan files for blind replace;
# edit those by hand only if needed to keep From columns accurate.
for f in $(rg -l 'BeerMate|BeerMateCore|beermate' \
  wiki docs AGENTS.md raw \
  --glob '!docs/superpowers/specs/2026-07-30-beercoaster-rename-design.md' \
  --glob '!docs/superpowers/plans/2026-07-30-beercoaster-rename.md'); do
  sed -i '' \
    -e 's/eu\.tamascom\.concepts\.BeerMate\.watchkitapp/eu.tamascom.concepts.BeerCoaster.watchkitapp/g' \
    -e 's/group\.eu\.tamascom\.concepts\.BeerMate/group.eu.tamascom.concepts.BeerCoaster/g' \
    -e 's/eu\.tamascom\.concepts\.BeerMate/eu.tamascom.concepts.BeerCoaster/g' \
    -e 's/BeerMateCore/BeerCoasterCore/g' \
    -e 's/BeerMate Watch App/BeerCoaster Watch App/g' \
    -e 's/BeerMate/BeerCoaster/g' \
    -e 's/beermatecore/beercoastercore/g' \
    -e 's/beermate-coaster/beercoaster/g' \
    -e 's/beermate/beercoaster/g' \
    "$f"
done
```

Fix any broken links that still point at old filenames (`beermate-coaster-ad-video`, `beermatecore-app-group`).

- [ ] **Step 3: Hand-check rename design + this plan**

Ensure `2026-07-30-beercoaster-rename-design.md` and this plan still contain accurate **From** columns with BeerMate (allowed exception). Do not scrub those tables.

- [ ] **Step 4: Append wiki log entry**

Add to `wiki/log.md`:

```markdown
## [2026-07-30] lint | Product rename to BeerCoaster

- Renamed product, bundle IDs, App Group, package `BeerCoasterCore`, Xcode targets, and documentation
- App Group data not migrated (clean reset)
- Source: design `docs/superpowers/specs/2026-07-30-beercoaster-rename-design.md`
```

- [ ] **Step 5: Commit**

```bash
git add -A
git commit -m "$(cat <<'EOF'
Rewrite documentation and wiki for BeerCoaster rename.

EOF
)"
```

---

### Task 6: Final verification gate

**Files:** none required if green; fix-forward if not

- [ ] **Step 1: Core tests**

```bash
cd Packages/BeerCoasterCore && swift test
```

Expected: PASS

- [ ] **Step 2: Watch tests**

```bash
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
xcodebuild test \
  -scheme "BeerCoaster Watch App" \
  -destination 'platform=watchOS Simulator,name=Apple Watch Series 11 (46mm)' \
  -quiet
```

Expected: PASS

- [ ] **Step 3: iPhone build**

```bash
xcodebuild -scheme BeerCoaster \
  -destination 'platform=iOS Simulator,name=iPhone 17' \
  -quiet build
```

Expected: Succeeded

- [ ] **Step 4: Ripgrep gate**

```bash
rg -n 'BeerMate|BeerMateCore|group\.eu\.tamascom\.concepts\.BeerMate|eu\.tamascom\.concepts\.BeerMate' \
  --glob '!**/*.png' --glob '!**/*.mp4' \
  --glob '!docs/superpowers/specs/2026-07-30-beercoaster-rename-design.md' \
  --glob '!docs/superpowers/plans/2026-07-30-beercoaster-rename.md' \
  || true
```

Expected: **no matches**. If matches remain, fix and re-commit before Task 7.

- [ ] **Step 5: Spot-check identity**

```bash
rg -n 'PRODUCT_BUNDLE_IDENTIFIER|CFBundleDisplayName|WKCompanionAppBundleIdentifier|appGroupId|application-groups' \
  BeerCoaster.xcodeproj/project.pbxproj \
  Packages/BeerCoasterCore/Sources/BeerCoasterCore/Persistence/SharedStore.swift \
  BeerCoaster/BeerCoaster.entitlements \
  "BeerCoaster Watch App/BeerCoaster.entitlements"
```

Confirm all values match the design identity map.

- [ ] **Step 6: Commit any gate fixes; push `main` (still under BeerMate remote name)**

```bash
git status
git push origin HEAD
```

Do **not** rename the GitHub repo yet.

---

### Task 7: GitHub repo + local directory cutover

**Files:** none in-repo (remote + filesystem)

**Interfaces:**
- Consumes: green Task 6 on pushed `main`
- Produces: `https://github.com/amselgesang/BeerCoaster`, local path `~/Projects/BeerCoaster`

- [ ] **Step 1: Rename GitHub repository**

```bash
cd /Users/treffhetes/Projects/BeerMate
gh repo rename BeerCoaster --yes
gh repo view --json nameWithOwner,url
```

Expected: `amselgesang/BeerCoaster`

- [ ] **Step 2: Update git remote URL**

```bash
git remote set-url origin https://github.com/amselgesang/BeerCoaster.git
# or SSH: git@github.com:amselgesang/BeerCoaster.git
git remote -v
git fetch origin
git status
```

Expected: tracking `origin/main` without auth errors.

- [ ] **Step 3: Rename local project directory**

```bash
cd /Users/treffhetes/Projects
mv BeerMate BeerCoaster
cd BeerCoaster
pwd
git remote -v
```

- [ ] **Step 4: Tell the user to reopen the workspace**

Cursor/Xcode must open `/Users/treffhetes/Projects/BeerCoaster` (old path is gone).

---

## Spec coverage

| Spec item | Task |
|---|---|
| Full ID rename (bundle, App Group, package) | 1, 3 |
| Clean data reset (no migration) | 1 (new ids only) |
| Scaffold/migrate end state (new trees, remove old) | 2, 3 |
| App source + entitlements + entry types | 2 |
| Xcode project/schemes/test plan | 3 |
| Watch + iPhone verify | 4, 6 |
| Docs rewrite + filename renames | 5 |
| Ripgrep gate with design/plan exception | 5, 6 |
| Signing team + Automatic | 3 (preserve) |
| GitHub + local dir last | 7 |

## Consistency

- Bundle / App Group / module strings identical across SharedStore, entitlements, and pbxproj
- Watch companion bundle id = iPhone BeerCoaster id
- Package path `Packages/BeerCoasterCore` matches `Package.swift` name
- Doc filename renames updated in all inbound links in the same Task 5 commit

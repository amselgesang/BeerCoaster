# BeerCoaster rename — design

**Date:** 2026-07-30  
**Status:** Awaiting user review  
**Product:** rename BeerMate → BeerCoaster (full identity, code, docs, GitHub)

## Goals

- Public and technical name is **BeerCoaster** everywhere (code, Xcode, packages, wiki, historical specs/plans, product brief, GitHub, local project directory).
- Apple identifiers move to BeerCoaster equivalents; Automatic Signing recreates App IDs / profiles (certificates are not literally renamed).
- No App Group data migration — new App Group store starts empty (clean reset).
- After code/docs verify green, rename GitHub `amselgesang/BeerMate` → `amselgesang/BeerCoaster` and local `~/Projects/BeerMate` → `~/Projects/BeerCoaster`.

## Non-goals

- Migrating existing on-device SwiftData from `group.eu.tamascom.concepts.BeerMate`.
- Deleting old BeerMate App IDs / provisioning profiles from the Apple Developer account (optional cleanup later).
- Changing development team (`Z4JDQGR29E` stays).
- Rebranding binary media assets’ internal metadata beyond what text search requires (e.g. `.mp4` / `.png` remain as files; display name and docs carry the brand).

## Decisions (locked)

| Topic | Choice |
|---|---|
| Identifier strategy | **Full ID rename** (bundle IDs, App Group, package module) |
| Existing local data | **Clean reset** (no migration) |
| Documentation | **Rewrite everything** including historical specs/plans/log/ADRs and rename `*beermate*` filenames |
| Local dir + GitHub | Both become **BeerCoaster** |
| Execution approach | **Scaffold new Xcode project**, migrate sources, remove old BeerMate targets/folders |

## Identity map

| Kind | From | To |
|---|---|---|
| Display name | BeerMate | BeerCoaster |
| iPhone bundle ID | `eu.tamascom.concepts.BeerMate` | `eu.tamascom.concepts.BeerCoaster` |
| Watch bundle ID | `eu.tamascom.concepts.BeerMate.watchkitapp` | `eu.tamascom.concepts.BeerCoaster.watchkitapp` |
| Watch unit test bundle | `eu.tamascom.concepts.BeerMate-Watch-AppTests` | `eu.tamascom.concepts.BeerCoaster-Watch-AppTests` |
| Watch UI test bundle | `eu.tamascom.concepts.BeerMate-Watch-AppUITests` | `eu.tamascom.concepts.BeerCoaster-Watch-AppUITests` |
| App Group | `group.eu.tamascom.concepts.BeerMate` | `group.eu.tamascom.concepts.BeerCoaster` |
| Swift package / module | `BeerMateCore` | `BeerCoasterCore` |
| iPhone target / folder | `BeerMate/` | `BeerCoaster/` |
| Watch target / folder | `BeerMate Watch App/` | `BeerCoaster Watch App/` |
| Watch tests | `BeerMate Watch AppTests/`, `BeerMate Watch AppUITests/` | `BeerCoaster Watch AppTests/`, `BeerCoaster Watch AppUITests/` |
| Xcode project | `BeerMate.xcodeproj` | `BeerCoaster.xcodeproj` |
| Schemes / test plan | `BeerMate`, `BeerMate Watch App`, `BeerMate Watch App.xctestplan` | `BeerCoaster`, `BeerCoaster Watch App`, `BeerCoaster Watch App.xctestplan` |
| App entry types / entitlements files | `BeerMateApp`, `BeerMate.entitlements` | `BeerCoasterApp`, `BeerCoaster.entitlements` |
| GitHub | `amselgesang/BeerMate` | `amselgesang/BeerCoaster` |
| Local path | `~/Projects/BeerMate` | `~/Projects/BeerCoaster` |

Companion Watch → iPhone link: `INFOPLIST_KEY_WKCompanionAppBundleIdentifier` = `eu.tamascom.concepts.BeerCoaster`.

## Approach: new project scaffold + migrate

Prefer creating a clean multi-target **BeerCoaster** Xcode application (iPhone app embedding Watch app) with the new identifiers, then migrate code and assets from the existing tree, over an in-place mass-rename of `project.pbxproj` alone.

### Execution order

1. **Scaffold** new Xcode project/targets with Automatic Signing, team `Z4JDQGR29E`, new bundle IDs and App Group entitlements.
2. **Package:** add `Packages/BeerCoasterCore` by copying `BeerMateCore` and renaming module, paths, `appGroupId`, and all internal/docstring references.
3. **Migrate app sources** into `BeerCoaster/` and `BeerCoaster Watch App/` (plus Tests/UITests): rename app types, entitlements, imports → `BeerCoasterCore`; keep behavior unchanged.
4. **Port** schemes, test plan, `Design/` icons and other assets into the new project; ensure Watch is embedded in the iPhone target as today.
5. **Remove** obsolete `BeerMate*` folders, schemes, package path, and project once the new tree builds.
6. **Documentation:** replace every `BeerMate` / `BeerMateCore` / old id string in wiki, ADRs, specs, plans, `AGENTS.md`, `raw/`, and rename files whose names contain `beermate` (e.g. `2026-07-30-beermate-coaster-ad-video-prompt-design.md` → BeerCoaster-oriented filename; update inbound links).
7. **Verify** (see Verification).
8. **Cutover last:** push/merge as needed → `gh repo rename BeerCoaster` → rename local directory → update `git remote set-url`.

## Signing and Apple Developer portal

- Keep **CODE_SIGN_STYLE = Automatic** and **DEVELOPMENT_TEAM = Z4JDQGR29E**.
- Certificates are team-managed; they are not renamed. New App IDs and provisioning profiles are created for the new bundle identifiers.
- First successful device/simulator signed build should register (or prompt to register):
  - App ID `eu.tamascom.concepts.BeerCoaster`
  - App ID `eu.tamascom.concepts.BeerCoaster.watchkitapp`
  - App Group `group.eu.tamascom.concepts.BeerCoaster` enabled on both App IDs
- If Xcode cannot auto-create the App Group, create it once in the Apple Developer portal and attach it to both App IDs, then rebuild.
- Old BeerMate App IDs / profiles may remain unused; deleting them is out of scope.

## Documentation rewrite rules

- **Zero residual product name** in product code, Xcode configs, wiki, and other docs/plans: no `BeerMate`, `BeerMateCore`, `eu.tamascom.concepts.BeerMate`, or `group.eu.tamascom.concepts.BeerMate`. No “formerly BeerMate” blurbs elsewhere.
- **Exception:** this rename design spec (and its later implementation plan) may keep BeerMate **only** in From→To identity tables and decision records so the rename stays auditable. Ripgrep gate excludes those two paths (or treats From-column hits as allowed).
- Historical design/plan **filenames** that include `beermate` are renamed; content inside is rewritten to BeerCoaster / new identifiers.
- Wiki log entries are rewritten in place to the new name (full history rewrite, not a single rename note).

## Verification

Before GitHub/local folder rename:

1. `cd Packages/BeerCoasterCore && swift test`
2. Watch scheme tests (BeerCoaster Watch App) on watchOS Simulator
3. iPhone scheme build (BeerCoaster) on iOS Simulator
4. Repo-wide ripgrep gate: no matches for the old name/ids in text files, except this rename design (and its plan) From→To / decision records
5. Spot-check: display name on both targets is BeerCoaster; entitlements App Group matches new id; Watch companion bundle id points at iPhone BeerCoaster id

## GitHub and local directory cutover

Order is intentional so CI/bookmarks and Cursor workspace path move only after a known-good tree:

1. Land rename on `main` (merge or direct) and push while remote is still `BeerMate` **or** push then rename — either is fine as long as remote URL is updated after `gh repo rename`.
2. `gh repo rename BeerCoaster` (owner `amselgesang`).
3. `mv ~/Projects/BeerMate ~/Projects/BeerCoaster`
4. `git remote set-url origin` to the new HTTPS or SSH URL for `amselgesang/BeerCoaster`
5. Re-open the workspace from the new path in Cursor/Xcode

GitHub serves redirects from the old repo URL for a period; treat the new URL as canonical.

## Risks and mitigations

| Risk | Mitigation |
|---|---|
| Scaffold misses a target setting (embedding, test host, package ref) | Diff capability vs old project; full test/build gate; zero-hit name grep |
| App Group not created automatically | Manual portal create; document in plan checklist |
| Large doc rewrite breaks internal links | Rename files with link updates in the same change set; grep for old paths |
| Cursor/Xcode still pointed at old folder after `mv` | Explicit reopen instruction after cutover |

## Success criteria

- Running apps show **BeerCoaster**; bundle and App Group ids match the identity map.
- Package module is **BeerCoasterCore**; no BeerMateCore import remains.
- Docs and wiki are consistent with BeerCoaster naming; old filename paths updated.
- Tests and builds pass under the new schemes.
- GitHub repo and local project directory are both named **BeerCoaster**.

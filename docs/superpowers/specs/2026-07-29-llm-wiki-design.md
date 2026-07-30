# BeerCoaster LLM Wiki — Design Spec

Date: 2026-07-29  
Status: Approved for implementation planning  
Pattern: [Karpathy LLM Wiki](https://gist.githubusercontent.com/karpathy/442a6bf555914893e9891c11519de94f/raw/ac46de1ad27f92b28ac95459c782c07f6b8c964a/llm-wiki.md)

## Purpose

Build a **product and engineering knowledge base** for BeerCoaster: a persistent, LLM-maintained wiki that compounds decisions, concepts, and platform notes as the app is designed and built.

BeerCoaster itself is an easy-to-use Apple Watch + iPhone companion for tracking drinks during a night out and showing a **calculated alcohol-level estimate**. The wiki documents that product; it is not a personal drinking journal.

## Goals

- Give agents a durable, interlinked source of truth between chat sessions
- Seed enough depth that product/engineering questions can be answered from the wiki immediately
- Keep raw sources immutable and wiki pages agent-owned
- Encode ingest / query / lint workflows so maintenance stays consistent

## Non-goals

- Implementing Watch or iPhone app features as part of wiki setup
- Embedding-based RAG infrastructure (index.md is enough at this scale)
- Social features, multi-user accounts, Android, HealthKit medical claims, cloud accounts (out of product v1 framing)

## Product thesis (seed into synthesis)

BeerCoaster is a two-device drinking-night companion:

- **Watch** — one-tap (or few-tap) logging of bought/consumed drinks and a live **estimated** alcohol level; ergonomics first
- **iPhone** — manage drink types (alcohol %, size, optional photo) and time-based week/month consumption statistics

The alcohol level is an **estimate for personal awareness during a night**, not medical advice and not for legal use (e.g. driving decisions).

Current codebase: Watch-only Xcode scaffold (`Hello, world!`). iPhone target is planned in the product vision but not present in the project yet — the wiki must state that gap explicitly.

## Architecture

### Three layers

| Layer | Path | Ownership |
|---|---|---|
| Schema | `AGENTS.md` | Human + agent co-evolve; binding for wiki operations |
| Raw sources | `raw/` | Human-curated; **immutable** to the LLM |
| Wiki | `wiki/` | LLM writes and maintains; human reads |

### Directory layout

```
AGENTS.md
raw/
  product-brief.md
  assets/                 # optional clipped images later
wiki/
  overview.md
  synthesis.md
  index.md
  log.md
  concepts/
    session.md
    drink-type.md
    bac-estimate.md
    statistics.md
    disclaimer.md         # not medical / not for legal use
  platforms/
    watch-app.md
    iphone-app.md
  systems/
    alcohol-math.md
    sync.md
    persistence.md
  decisions/
    001-bac-as-estimate.md
    002-sync-watchconnectivity.md
  queries/                # filed Q&A answers; keep via .gitkeep until first query
```

### Organization approach

**Domain-first** (chosen over platform-first or doc-type-first):

- `concepts/` — domain entities and ideas
- `platforms/` — Watch / iPhone product surfaces
- `systems/` — cross-cutting technical concerns
- `decisions/` — short ADRs for explicit choices

## Core pages (deep seed)

### Concepts

| Page | Contents |
|---|---|
| `session.md` | A “night out”; start/end; drinks logged; running estimate |
| `drink-type.md` | Name, ABV %, volume, optional photo; managed on iPhone |
| `bac-estimate.md` | Widmark-style estimate; inputs; Watch display; links disclaimer |
| `statistics.md` | Week / month consumption views on iPhone |
| `disclaimer.md` | Not medical advice; not for legal use; shown near estimate UI |

### Platforms

| Page | Contents |
|---|---|
| `watch-app.md` | Fast drink log + live estimate; ergonomic UX |
| `iphone-app.md` | Drink catalog CRUD + photos + stats; note missing Xcode target |

### Systems

| Page | Contents |
|---|---|
| `alcohol-math.md` | Grams alcohol from volume × ABV; estimate formula; personalization open questions |
| `sync.md` | Watch ↔ iPhone; provisional WatchConnectivity + shared model |
| `persistence.md` | Local store assumptions; what syncs vs stays on-device |

### Decisions (ADRs)

| Page | Decision |
|---|---|
| `001-bac-as-estimate.md` | Use labeled estimate (Widmark-style) with strong non-medical/non-legal disclaimer |
| `002-sync-watchconnectivity.md` | Provisional: WatchConnectivity first; revisit when iPhone target exists |

### Hubs

- `overview.md` — what BeerCoaster is
- `synthesis.md` — current thesis, priorities, open questions, contradictions
- `index.md` — catalog of every page with one-line summary
- `log.md` — append-only activity timeline

## BAC / alcohol-level policy

- Treat displayed alcohol level as an **estimate**
- Document a simple Widmark-style model in `alcohol-math.md` / `bac-estimate.md`
- Always link or include disclaimer: not medical advice; not for legal use
- Personalization parameters (body weight, sex/r-factor, absorption timing) are **open questions**, not invented as settled product requirements

## Schema & workflows (`AGENTS.md`)

### Page format

- Markdown with optional YAML frontmatter: `title`, `type` (`concept|platform|system|decision|query|hub`), `updated`, `sources`
- Cross-links: **relative markdown links** only (e.g. `[BAC estimate](concepts/bac-estimate.md)`), so Cursor, GitHub, and Obsidian all resolve them; do not use `[[wikilinks]]`
- Unknowns as `> Open question:` callouts — do not invent facts to fill gaps
- Contradictions noted on affected pages and reflected in `synthesis.md`

### Ingest

1. Place source under `raw/` (never mutate after filing)
2. Agent reads source; optionally discusses takeaways with the human
3. Create/update wiki pages; refresh `index.md`; append `log.md`
4. Touch all affected concept/platform/system pages in one pass

### Query

1. Read `index.md` first, then drill into relevant pages
2. Answer with citations to wiki paths
3. File durable answers under `wiki/queries/` and link from `index.md`

### Lint (on request)

Check for: orphan pages, stale claims superseded by newer sources, missing pages for important mentioned concepts, broken links, open-question backlog, data gaps worth researching into `raw/`

### Log entry format

```
## [YYYY-MM-DD] ingest|query|lint|seed | Title
```

Parseable via: `grep "^## \[" wiki/log.md | tail -5`

## Seed rules for implementation

- Language: English
- Prefer concrete draft decisions over empty stubs; mark provisional decisions clearly
- Seed `concepts/disclaimer.md` and link it from all BAC-related pages and platform pages that show estimates
- Do not modify Watch app source as part of wiki setup
- Seed `raw/product-brief.md` from the user’s stated product description (immutable thereafter)
- Initial `log.md` entry documents the seed operation

## Success criteria

- `AGENTS.md`, `raw/`, and `wiki/` exist with the layout above
- Deep-seed pages are interlinked and listed in `index.md`
- An agent following `AGENTS.md` can ingest a new source or answer a product question without re-deriving the product from scratch
- BAC estimate policy and Watch/iPhone split are unambiguous in the wiki

## Implementation follow-up

After this spec is approved by the user in-repo, create an implementation plan (writing-plans skill) that scaffolds the files and deep-seeds content. Wiki setup does not include building app features.

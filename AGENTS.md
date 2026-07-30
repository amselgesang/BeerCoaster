# BeerCoaster Agent Guide (LLM Wiki Schema)

This repo uses an [LLM Wiki](https://gist.githubusercontent.com/karpathy/442a6bf555914893e9891c11519de94f/raw/ac46de1ad27f92b28ac95459c782c07f6b8c964a/llm-wiki.md) for product and engineering knowledge.

## Layers


| Layer       | Path                    | Rule                                                |
| ----------- | ----------------------- | --------------------------------------------------- |
| Schema      | `AGENTS.md` (this file) | Co-evolve with the human; binding for wiki ops      |
| Raw sources | `raw/`                  | Immutable — read only; never edit after filing      |
| Wiki        | `wiki/`                 | Agent-owned — create/update freely; keep consistent |


App source under `BeerCoaster Watch App/` is separate from the wiki. Do not change app code unless the human asks for an implementation task.

## Page conventions

- Markdown with YAML frontmatter:
  - `title` (string)
  - `type`: `concept` | `platform` | `system` | `decision` | `query` | `hub`
  - `updated`: `YYYY-MM-DD`
  - `sources`: list of `raw/` paths or empty
- Cross-links: **relative markdown links only** (e.g. `[BAC estimate](concepts/bac-estimate.md)` from a hub, or `[disclaimer](disclaimer.md)` from another concept). Do not use Obsidian-style double-bracket wikilinks.
- Unknowns: use `> Open question:` callouts. Do not invent settled product requirements.
- Contradictions: note on affected pages and update `wiki/synthesis.md`.
- Language: English.



## Domain layout

- `wiki/concepts/` — Session, DrinkType, BAC estimate, Statistics, Disclaimer
- `wiki/platforms/` — Watch app, iPhone app
- `wiki/systems/` — Alcohol math, Sync, Persistence
- `wiki/decisions/` — ADRs (`NNN-slug.md`)
- `wiki/queries/` — Filed answers from useful Q&A
- Hubs: `overview.md`, `synthesis.md`, `index.md`, `log.md`



## Workflow: Ingest

1. Place the source file under `raw/` (do not modify it afterward).
2. Read the source. Optionally discuss key takeaways with the human.
3. Create or update all affected wiki pages in one pass.
4. Refresh `wiki/index.md`.
5. Append a log entry to `wiki/log.md`.



## Workflow: Query

1. Read `wiki/index.md` first; then open relevant pages.
2. Answer with citations to wiki paths.
3. If the answer is durable, file it under `wiki/queries/`, link it from `wiki/index.md`, and append a log entry.



## Workflow: Lint

On request, check for:

- Orphan pages (no inbound links from index or other pages)
- Stale claims superseded by newer `raw/` sources
- Concepts mentioned but lacking a page
- Broken relative links
- Open-question backlog
- Gaps worth researching into `raw/`

Append a lint log entry summarizing findings.

## Log format

Append-only. Each entry starts with:

```
## [YYYY-MM-DD] ingest|query|lint|seed | Title
```

Useful: `grep "^## \[" wiki/log.md | tail -5`

## BAC / alcohol-level policy

- Displayed alcohol level is an **estimate**, not a medical measurement.
- Document Widmark-style math in `wiki/systems/alcohol-math.md` and `wiki/concepts/bac-estimate.md`.
- Always link `[Disclaimer](concepts/disclaimer.md)` from BAC-related pages and UIs that show estimates.
- Personalization (weight, sex/r-factor, absorption) stays as open questions until decided.


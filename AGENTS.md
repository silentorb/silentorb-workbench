# AGENTS Guide

## Workspace purpose

**silentorb-workbench** orchestrates development across Tome tooling and domain projects. Sibling repositories are **bind-mounted** from the host under [`.mnt/`](./.mnt/) by [`.devcontainer/docker-compose.yml`](./.devcontainer/docker-compose.yml) (not cloned at container start). Open this repo in VS Code / Cursor; the devcontainer uses it as the single workspace folder.

| Container path | Repository role |
| -------------- | --------------- |
| `.mnt/tome` | Domain-agnostic Tome packages (`tome-db`, `tome-flatfile`, `tome-sqlite`, `tome-server`, `tome-http`, `tome-editor`, `tome-static-site`) and tooling docs |
| `.mnt/marloth-story` | Marloth design corpus (`content/`, domain ontology, migrations, deploy) |
| `.mnt/silentorb-web` | Silent Orb corporate website (Tome static site; optional mount) |
| `.mnt/silentorb-agents` | Silent Orb agent skill library (optional mount; workbench only). Packages such as `silentorb-agents-publishing`, `silentorb-agents-planning`, and `silentorb-agents-workbench`; consumed via [`.agents/skills`](./.agents/skills/) symlinks into `.mnt/silentorb-agents/packages/…`. |
| `.mnt/translucence` | Translucence Bible-article corpus (`content/`; optional mount) |
| `.mnt/imp-ts` | Imp DAG transmission format (TypeScript; required by `tome` service) |
| `.mnt/imp-spec` | Standalone language-neutral Imp spec docs — graph IR, NodeLibrary catalogs, registry, typecheck, graph-resolve (optional; workbench only). Not imp-ts/packages/imp-core-types (TypeScript binding). Imp Translator and runtime specs live in `.mnt/imp-ts/docs/features/`. |
| `.mnt/imp-cypher` | Imp → Cypher translator (optional mount; workbench only) |
| `.mnt/imp-graph-view` | Imp ↔ React Flow converters + editable Precise graph canvas (optional mount; workbench only). Start at `.mnt/imp-graph-view/AGENTS.md`. |
| `.mnt/tome-neo4j` | Neo4j graph backend packages for Tome (optional mount; workbench only) |
| `.mnt/tome-postgres` | Postgres backend packages for Tome (optional mount; workbench only) |
| `.mnt/tome-rust-server` | Rust implementation of Tome’s data model + data handling (lock-step with TS Tome); also hosts `imp_mir`. Rust builds run in its own container (`tome-rust-server` service, profile `rust`) |
| `.mnt/mir` | Mir / Miro language-neutral sync-spec docs (optional mount; workbench only). Mir = Imp-configured multi-store sync fabric; Miro = text→database→pull app-memory profile. Start at `.mnt/mir/AGENTS.md`. |
| `/workspaces/silentorb-workbench` | Devcontainer, scripts, this guide |

**Prerequisite:** clone `tome` and `marloth-story` as siblings of this repo on the host (`../tome`, `../marloth-story`), or set `TOME_REPO` / `MARLOTH_REPO` when opening the devcontainer. Optionally clone `silentorb-web` (`../silentorb-web`, or `SILENTORB_WEB_REPO`), `silentorb-agents` (`../silentorb-agents`, or `SILENTORB_AGENTS_REPO`), `translucence` (`../translucence`, or `TRANSLUCENCE_REPO`), `imp-cypher` (`../imp-cypher`, or `IMP_CYPHER_REPO`), `imp-graph-view` (`../imp-graph-view`, or `IMP_GRAPH_VIEW_REPO`), `tome-neo4j` (`../tome-neo4j`, or `TOME_NEO4J_REPO`), `tome-postgres` (`../tome-postgres`, or `TOME_POSTGRES_REPO`), and `mir` (`../mir`, or `MIR_REPO`). Mount `imp-ts` (`../imp-ts`, or `IMP_REPO`) — required for the **`tome` Compose service** because tome’s Bun workspaces include `../imp-ts/packages/*` (`tome-query`). **Tome** owns package dependencies (`.mnt/tome/bun.lock`, `.mnt/tome/node_modules`). The workbench root orchestrates dev scripts and the devcontainer.

Scripts resolve mount paths via [`scripts/mnt-paths.sh`](./scripts/mnt-paths.sh).

## Agent skills

This workbench consumes Silent Orb agent packages from the
[`.mnt/silentorb-agents`](./.mnt/silentorb-agents) mount by symlinking their
skills under [`.agents/skills/`](./.agents/skills/) (no vendor/oras install for
local library development):

| Skill | Source |
| --- | --- |
| plan-commit | [`.mnt/silentorb-agents/packages/silentorb-agents-publishing`](./.mnt/silentorb-agents/packages/silentorb-agents-publishing/) → [`.agents/skills/plan-commit`](./.agents/skills/plan-commit) |
| plan-design | [`.mnt/silentorb-agents/packages/silentorb-agents-planning`](./.mnt/silentorb-agents/packages/silentorb-agents-planning/) → [`.agents/skills/plan-design`](./.agents/skills/plan-design) |
| workbench-env | [`.mnt/silentorb-agents/packages/silentorb-agents-workbench`](./.mnt/silentorb-agents/packages/silentorb-agents-workbench/) → [`.agents/skills/workbench-env`](./.agents/skills/workbench-env) |

Follow each package’s `AGENTS.md` for triggers and routing. The workbench package’s `AGENTS.md` also sets standing defaults for Compose + `.mnt/` and agent-doc routing when that package is installed.

Workbench-local skills (not in silentorb-agents):

| Skill | Path |
| --- | --- |
| plan-bump | [`.agents/skills/plan-bump/SKILL.md`](./.agents/skills/plan-bump/SKILL.md) |

Verify matrix for plan-commit: § **Plan verification / test commands** below.

For Marloth-specific writing goals, graph editing workflow, and design corpus conventions, read `.mnt/marloth-story/AGENTS.md` after cloning.

For Translucence (interconnected Bible articles and modular arguments), read `.mnt/translucence/AGENTS.md` after cloning.

For package-level Tome notes, read each package's `AGENTS.md` under `.mnt/tome/packages/`.

For Imp (universal DAG transmission format; successor to [imp-kotlin](https://github.com/silentorb/imp-kotlin), graph layer only):

| Task | Read |
| --- | --- |
| Language-neutral specs (graph IR, NodeLibrary catalogs, typecheck) | `.mnt/imp-spec/AGENTS.md` → package spec under `docs/packages/` |
| Imp Translators (SQL, React Flow) and runtime (execution) | `.mnt/imp-ts/docs/features/` |
| Imp → Cypher translator | `.mnt/imp-cypher/docs/features/cypher.md` (+ `.mnt/imp-cypher/AGENTS.md`) |
| Imp ↔ React Flow / Precise graph canvas | `.mnt/imp-graph-view/AGENTS.md` |
| TypeScript binding (implementation, tests, versioning) | `.mnt/imp-ts/AGENTS.md` + package `AGENTS.md` |

## Project context

- Open this repo in VS Code / Cursor (the devcontainer opens it automatically).
- Dev setup is **Docker Compose**: `workbench` (dev shell) + `tome` (editor dev servers). See [`.devcontainer/docker-compose.yml`](./.devcontainer/docker-compose.yml).
- **Silent Orb site:** `bash scripts/build-silentorb-web.sh` → `.mnt/silentorb-web/dist/`; serve with `bash scripts/serve-silentorb-web.sh` (port 8080). Content: `.mnt/silentorb-web/content/`.
- **Tome tooling** lives under `.mnt/tome/packages/`; `node_modules` lives at `.mnt/tome/node_modules` (Docker volume; gitignored in tome). Static site build output for Marloth: `.mnt/marloth-story/dist/web/`.
- **Design corpus** lives under `.mnt/marloth-story/content/` (git-tracked graph) with a local SQLite cache at `.mnt/marloth-story/data/tome.sqlite` (gitignored). Translucence is a second corpus at `.mnt/translucence/content/` (cache: `.mnt/translucence/data/tome.sqlite`).
- Set `TOME_CONTENT_PATH` to the content root when it is not discoverable by walking up from CWD — default: `.mnt/marloth-story/content` (not `content/data`). Override `TOME_CONTENT_PATH` / `TOME_DB_PATH` when opening the devcontainer to point the editor at another corpus (e.g. translucence). For an opt-in **multi-corpus** editor session, set `TOME_CORPORA` and a dedicated session `TOME_DB_PATH` — corpora may include marloth, translucence, and silentorb-web; see `.mnt/tome/docs/features/multi-corpus.md` (default remains Marloth-only). Opt-in **user/identity** corpus: `TOME_USER_CONTENT_PATH` (or `userCorpora` in server config) — separate flatfile root synced into the **same** session SQLite; see `.mnt/tome/docs/features/multi-user.md`.
- On devcontainer start, the **`tome` Compose service** builds from [`.mnt/tome/docker/Dockerfile.dev`](./.mnt/tome/docker/Dockerfile.dev), runs `bun install --frozen-lockfile` from `.mnt/tome/bun.lock` into a Docker volume at `.mnt/tome/node_modules`, then starts `editor:dev` with `TOME_CONTENT_PATH` set to marloth `content/` unless overridden. The workbench service only checks mounts ([`scripts/devcontainer-start.sh`](./scripts/devcontainer-start.sh)). **Rebuild the tome service image** after changing `.mnt/tome/docker/Dockerfile.dev` or `docker/install-runtime.sh`. Restart the tome service after changing `.mnt/tome/bun.lock` or package dependencies (dev installs at runtime — no image rebuild required for lockfile-only changes). The **release** image (`docker/Dockerfile.release`, published to GHCR) is separate — see `.mnt/tome/docs/features/container.md`.
- **Static site build** (test + build): `bash scripts/build-static-site.sh` runs tome-static-site tests and `web:build` via `.mnt/tome`.
- Run Tome package commands with `bash scripts/run-in-tome.sh …`, VS Code tasks, or from `.mnt/tome/` — not `bun run` at the workbench root.
- **imp-cypher:** optional mount; `bash scripts/run-in-imp-cypher.sh …` (requires sibling `.mnt/imp-ts`). Compile-only tests — no Neo4j.
- **imp-graph-view:** optional mount; `bash scripts/run-in-imp-graph-view.sh …` (requires sibling `.mnt/imp-ts`).
- **tome-neo4j:** optional mount; `bash scripts/run-in-tome-neo4j.sh …` (requires siblings `.mnt/tome`, `.mnt/imp-ts`, `.mnt/imp-cypher`). Local Neo4j Community via that repo’s `docker compose`; not started by default workbench `runServices`.
- **tome-postgres:** optional mount; `bash scripts/run-in-tome-postgres.sh …` (requires siblings `.mnt/tome`, `.mnt/imp-ts`). Local Postgres via that repo’s `docker compose`; not started by default workbench `runServices`.
- **tome-rust-server:** optional mount; `bash scripts/run-in-tome-rust-server.sh <cmd>` runs in the `tome-rust-server` Compose service (profile `rust`, image built from that repo’s `docker/Dockerfile.dev`; mounts `../imp-rs` read-only). TS↔Rust conformance: `bash scripts/tome-rust-conformance.sh` (`record` = TS `tome` image writes goldens into `tome-rust-server/golden/`; `check` = Rust compares).

## Terminology

| Term | Meaning |
| ---- | ------- |
| **Project feature** | A workspace capability documented in `.mnt/tome/docs/features/` (e.g. tome-db, tome-editor). Use this phrase when discussing tooling or agent specs—not graph nodes. |
| **Node** | Any entity in the design graph (SQLite `nodes` table). Replaces legacy *record* / *vertex* in docs and API. |
| **Relationship** | A link between two nodes with a **relationship type** and properties. Stored as one JSON file per edge under `content/data/relationships/` (archive under `content/archive/relationships/`); SQLite cache expands to directed projections. |
| **Relationship type** | Registry definition for a kind of relationship (ULID + two **relational roles** + traits + optional endpoints). Canonical term in agent prose. On disk the legacy filename/key is still `associations.json` / `associations` — see `.mnt/tome/docs/features/tome-db.md`. |
| **Relational role** | One half of a relationship type (primary term; **relationship role** synonym; short **role** in relationship context). Each type has two roles with global ULIDs (`roleIds`) and display labels (`roles`; legacy key `perspectives`). |
| **Association** | On-disk legacy naming only (`associations.json`, JSON key `associations`, content-model fields named `"association"` in `views.json` / `table-schemas.json`). Do not use for the concept in new code or agent prose. Also reserved for a possible future node-type pairing concept (not implemented). |
| **Page** | UI representation of a node in the editor (`NodePageView`, page title, sections, `getNodePageDetail`). Not the same as a raw export file. |
| **Feature** (unqualified) | A **design node** (story/game feature idea) in the Marloth corpus, unless context clearly means a project feature. |
| **Schema** | Git-tracked enums and optional legacy `relationshipRules` in `.mnt/marloth-story/content/model/schema.json`. Not SQLite DDL. Endpoint pairing for relationship types lives on `associations.json` `endpoints`. |
| **Type table** | Any node used as an `IS_A` target and/or declared in `table-schemas.json`—not a permanent import label. |
| **Extension** | Externally packaged library of Tome components, loaded at runtime from project config (project feature—not a design graph node). |
| **Extension component** | One integration unit within an extension (`kind` + `implementationId`). |

## Working conventions

- Make focused changes that address the requested task only.
- Avoid unrelated refactors unless they are required to complete the task safely.
- Prefer small, incremental edits that are easy to review.
- **Responsible prototyping — compatibility.** Still a prototype, but external consumers exist for **configuration** and **canonical flat-file data storage**. For those surfaces (content-model files, project/server config, documented container/env config that shapes how Tome loads config/data, and flat-file nodes/relationships/archive under `content/`), **default to dual-support**: add the new path, keep the legacy path working for a few versions, and register the legacy entry in `.mnt/tome/docs/features/compatibility.md`. Prefer the new path in new code and in workspace dependents. **Ask the user** only when dual-support would be costly, ambiguous, or create a long-lived fork — then present dual-support / hard-break / redesign. Package public APIs, HTTP/editor API shapes, TypeScript export names, and similar runtime/client contracts are **not** dual-supported at this stage — hard-break and migrate workspace dependents in the same change. Full rules and the living legacy registry: `.mnt/tome/docs/features/compatibility.md`.
- **Lock-step interfaces (workspace).** Workspace repos must stay mutually compatible at all times. Any interface change is applied to **every** dependent consumer in the same change so no repo is left on the old interface. When dual-support applies, it does **not** mean leaving internal corpora on the legacy path — migrate marloth / silentorb-web / translucence to the new path while external callers may still use the registered legacy path. The "Propagate tome breaking changes" bullet below is the concrete instance of this rule.
- **Propagate tome breaking changes to all dependent repos:** This workspace exists to develop interrelated repos in unison. When a change in `.mnt/tome/` breaks an upstream interface that dependents rely on — content-model schema or version bumps (e.g. `views.json`, `corpus.json`, `schema.json`, `associations.json`), package/API signatures, CLI flags, or build/output contracts — update **every dependent repo in the same change**, not just the one in front of you. Dependents are at least `.mnt/marloth-story/`, `.mnt/silentorb-web/`, and `.mnt/translucence/` (content corpora / static-site consumers), `.mnt/tome-rust-server/` (second implementation of Tome’s storage format, config files and web API — external interfaces stay lock-step; re-record its goldens with `bash scripts/tome-rust-conformance.sh` and port or flag every new difference), plus each repo’s **CI workflows** (see § Plan verification). Before considering the tome change complete, run full verify for tome and those dependents per the matrix below (`bash scripts/run-in-tome.sh run test`, `bash scripts/build-static-site.sh`, `bash scripts/build-silentorb-web.sh`, translucence `validate:workspace` when mounted). A tome breaking change is not done while a neighboring repo is left on the old interface.
- **CI is a dependent:** Treat GitHub Actions as a first-class consumer of package scripts, Dockerfiles, and deploy contracts. Tome release CI (`.mnt/tome/.github/workflows/container.yml`) runs the full weighted test suite in the release image; corpus repos have deploy workflows under `.github/workflows/`. Reason about workflows for every affected repo; when CI inputs change, check and update workflows (and related feature docs) in the same change if paths or commands drift. Local full verify must pass so CI is not the first place failures appear — do not defer confidence to a future Actions run.
- **Regression tests:** When fixing a bug in table views (database tables, relation tables, Properties section, composed/grouped table presentations, dynamic fields, or related API endpoints), add a regression test in the same change that would have failed before the fix. Seed test relationships using **relationship types** from `content/model/associations.json` (via `ContentStore` / `seedTestCompositeRelationships`) when the bug involves graph traversals — do not rely only on direct `db.upsertRelationship` with legacy unidirectional types. Do not close a bug fix without a test unless the user explicitly waives it.
- **UI tests (Tome React):** New or changed React UI in `.mnt/tome` (editor, interactive page blocks, extension components) should use **`bun:test` + `@testing-library/react` + happy-dom** — prefer essential, durable tests; see `.mnt/tome/AGENTS.md` § Robust UI testing and `.mnt/tome/docs/features/testing.md`.
- **Script language:** agentic scripts should use **TypeScript** (Bun) by default — place durable tooling under `.mnt/tome/packages/` with tests and a shell wrapper in `scripts/` when appropriate. **One-off temporary scripts** (exploratory, throwaway, not intended to be maintained) may still be written in Python.
- **Package versioning:** Run `bash scripts/bump-version.sh <package> <minor|patch> [--install]` from the workbench root (scans `.mnt/imp-ts` and `.mnt/tome` packages, refreshes both lockfiles with `--install`). Reconcile bump levels at **bump** time — not on plain **commit** — see [`.agents/skills/plan-bump/SKILL.md`](./.agents/skills/plan-bump/SKILL.md). Root `tome` version is the container/release version — bump workspace packages + root and create a local `v*` tag only on **bump** / **commit and bump** (`bash scripts/git-tag-version.sh tome`; no push); see `.mnt/tome/AGENTS.md` § Versioning and `.mnt/tome/docs/features/container.md`.

## Implementation expectations

- Read existing files before editing to preserve intent and style.
- Keep assumptions explicit in commit or PR notes when behavior is unclear.
- **Tests while iterating:** surgical / package-scoped checks are fine during development.
- **Plan / change completion:** treating work as done requires the full verify set in § Plan verification (affected repos + direct dependents, including CI considered). Plans enforce this via `silentorb-agents-publishing` (plan-commit, linked under `.agents/skills`) before `commit-await-approval`.
- Add self-documentation to files under `.mnt/tome/docs/`, `.mnt/marloth-story/docs/`, or `.mnt/translucence/docs/` when making agent-relevant updates.

## Plan verification / test commands

Full verify for a repo is that row’s command (not a surgical subset). **Verify set** = each plan-affected repo ∪ its **direct dependents** (dedupe; skip unmounted paths). Local full verify must cover what CI would run for that repo; agents do not push tags or rely on Actions as the first catcher.

| Repo | Full verify (from workbench root unless noted) | Direct dependents to also verify |
| --- | --- | --- |
| `.mnt/silentorb-agents` | `cd .mnt/silentorb-agents && DRY_RUN=1 bash pack/pack.sh` | none; **CI:** `.mnt/silentorb-agents/.github/workflows/ci.yml` (+ release on `v*` tags) |
| `.mnt/tome` | `bash scripts/run-in-tome.sh run test` (weighted full suite; includes typecheck — same entrypoint release CI runs in-container) | marloth-story, silentorb-web, translucence (if mounted), tome-rust-server (`bash scripts/tome-rust-conformance.sh` when storage/config/web API change); **CI:** `.mnt/tome/.github/workflows/container.yml` |
| `.mnt/tome-rust-server` | `bash scripts/run-in-tome-rust-server.sh bash scripts/check.sh` (fmt, clippy `-D warnings`, tests incl. golden conformance) | aura-engine when `crates/imp_mir` changes (aura-workbench); **CI:** `.mnt/tome-rust-server/.github/workflows/ci.yml` |
| `.mnt/imp-ts` | `cd .mnt/imp-ts && bun run test` | tome (and thus tome CI / corpora when tome verify runs) |
| `.mnt/imp-cypher` | `bash scripts/run-in-imp-cypher.sh run test` (skip if unmounted; needs sibling imp-ts) | none (light CI: `.mnt/imp-cypher/.github/workflows/ci.yml` — no Neo4j) |
| `.mnt/imp-graph-view` | `bash scripts/run-in-imp-graph-view.sh run test` (skip if unmounted; needs sibling imp-ts) | none |
| `.mnt/tome-neo4j` | `bash scripts/run-in-tome-neo4j.sh run test` (skip if unmounted; needs siblings tome, imp-ts, imp-cypher) | none (heavy Neo4j CI lives in that repo: `.mnt/tome-neo4j/.github/workflows/ci.yml`) |
| `.mnt/tome-postgres` | `bash scripts/run-in-tome-postgres.sh run test` (skip if unmounted; needs siblings tome, imp-ts) | none (heavy Postgres CI lives in that repo: `.mnt/tome-postgres/.github/workflows/ci.yml`) |
| `.mnt/marloth-story` | `bash scripts/build-static-site.sh` | **CI:** `.mnt/marloth-story/.github/workflows/deploy-static-site.yml` |
| `.mnt/silentorb-web` | `bash scripts/build-silentorb-web.sh` | **CI:** `.mnt/silentorb-web/.github/workflows/deploy-static-site.yml` |
| `.mnt/translucence` | `cd .mnt/translucence && bun run validate:workspace` | any translucence workflow if present |
| workbench root | no package suite (usually N/A) | none |

**CI column / CI rows:** “also verify” for CI means *reason about and update workflows when inputs drift* — not that the agent must trigger GitHub Actions. See Working conventions § CI is a dependent.

## Feature documentation

Authoritative design specs for **project features** live in `.mnt/tome/docs/features/` (one file per major workspace capability). They state requirements, design rationale, and behavior so agents need not re-analyze the repo for basics.

**Do not read all feature docs by default.** When your task matches a row, read only that file (and the package `AGENTS.md` if editing that package). Treat the feature doc as the source of truth over implementation when they disagree—update code or the doc explicitly.

For **design data** (what nodes mean, how they relate conceptually), read `.mnt/marloth-story/docs/ontology.md` or `.mnt/translucence/docs/ontology.md` **in addition to** schema-specific docs below (after cloning).

| If your task involves… | Read |
| ---------------------- | ---- |
| Design domain model, node types, relationships, traceability | `.mnt/marloth-story/docs/ontology.md` or `.mnt/translucence/docs/ontology.md` |
| SQLite property graph, `.mnt/marloth-story/data/tome.sqlite`, `.mnt/tome/packages/tome-db/` | `.mnt/tome/docs/features/tome-db.md` (+ ontology when interpreting data) |
| Sets (`set` trait, type tables, archive hub) | `.mnt/tome/docs/features/sets.md` |
| Ontology runtime (predicates + patterns; schema vs ontology wording) | `.mnt/tome/docs/features/ontology.md` |
| Web markdown editor, `.mnt/tome/packages/tome-editor/` | `.mnt/tome/docs/features/tome-editor.md` |
| Tome HTTP / editor API shape (use-case endpoints, no client fan-out transforms) | `.mnt/tome/docs/features/web-api-design.md` |
| Config-driven API host, `.mnt/tome/packages/tome-server/` | `.mnt/tome/docs/features/tome-server.md` |
| Opt-in API/SQL profiling (`TOME_PROFILING`, `/api/debug/profiling`) | `.mnt/tome/docs/features/tome-server.md` (§ Request / SQL profiling) + `.mnt/tome/docs/features/container.md` |
| Graph Explorer, LOD layers, anchor-scoped graph viz | `.mnt/tome/docs/features/graph-explorer.md` |
| Editing story/design content in the graph | `.mnt/marloth-story/docs/ontology.md` + `.mnt/tome/docs/features/tome-db.md` + `.mnt/marloth-story/AGENTS.md` |
| Table presentation: scope tabs, row groups, drag-and-drop reorder | `.mnt/tome/docs/features/table-presentation.md` |
| Dynamic properties, computed columns | `.mnt/tome/docs/features/dynamic-properties.md` + `.mnt/tome/docs/dynamic-properties/` |
| Table view tabs, `views.json` | `.mnt/tome/docs/features/views.md` |
| Type table columns, `table-schemas.json` | `.mnt/tome/docs/features/table-schemas.md` |
| Static website generation (Astro) | `.mnt/tome/docs/features/static-website.md` |
| Static website deploy (GitHub Actions → S3/CloudFront) | `.mnt/marloth-story/docs/features/static-website-deploy.md` |
| Extension system (runtime-loaded packages, page blocks) | `.mnt/tome/docs/features/extensions.md` |
| Imp → Tome SQL binder (nodes / path hops) | `.mnt/tome/docs/features/tome-imp-sql.md` |
| Imp data model / NodeLibrary catalogs (language-neutral) | `.mnt/imp-spec/AGENTS.md` → `docs/packages/` |
| Imp Translators and runtime (SQL, React Flow, execution) | `.mnt/imp-ts/docs/features/` |
| Imp → Cypher | `.mnt/imp-cypher/docs/features/cypher.md` |
| Imp → Cypher (Tome Neo4j binder) | `.mnt/tome-neo4j/packages/tome-imp-cypher/` |
| Imp → SQL (Tome Postgres binder) | `.mnt/tome-postgres/packages/tome-imp-postgres/` |
| Imp TypeScript binding | `.mnt/imp-ts/AGENTS.md` + package `AGENTS.md` |
| Imp-backed custom query table block | `.mnt/tome/docs/features/tome-query.md` |
| Relative event sequencing / timeline | `.mnt/tome/docs/features/tome-sequencing.md` |
| Sequencing constraint resolution | `.mnt/tome/docs/features/tome-sequencing-resolution.md` |
| Multi-corpus editor sessions | `.mnt/tome/docs/features/multi-corpus.md` |
| Multi-user (use cases, Account/authn/authz charter, user corpora + local flatfile identity / remote Neo4j + auth specialty store) | `.mnt/tome/docs/features/multi-user.md` |
| Imp sync wiring + dataStores (`tome-mir` fabric, `tome-db/sync-session` host) | `.mnt/tome/docs/features/tome-sync.md` |
| Node search (searchers / FTS) | `.mnt/tome/docs/features/search.md` |
| Graph store API (Base / Queryable, executeImp) | `.mnt/tome/docs/features/graph-store.md` |
| Tome dev / release containers (GHCR) | `.mnt/tome/docs/features/container.md` |
| Test tiers and weighted gating | `.mnt/tome/docs/features/testing.md` |
| Backwards compatibility, dual-support, legacy removal registry | `.mnt/tome/docs/features/compatibility.md` |

See also `.mnt/tome/docs/features/README.md` for the feature-doc template and how to add new features.

## Refactoring guides

Multi-session migration specs (agent-oriented). Start at the overview; do not read every session doc by default.

| If your task involves… | Read |
| --- | --- |
| Marloth → Tome decoupling (workspace config migration) | `.mnt/marloth-story/docs/refactoring/00-overview.md` |

## Future expansion

- Architecture overview
- Language/framework-specific coding conventions

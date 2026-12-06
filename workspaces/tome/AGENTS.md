# Tome workspace: Tome packages and the corpora and sites built on them

Extends the workbench root [`AGENTS.md`](../../AGENTS.md) (container, `scripts/run`, Bash-read rules, lock-step, commits). Paths below are relative to the workbench root.

**Start here for Tome features, terminology, or the design graph:** [`docs/agent-index.md`](../../docs/agent-index.md). It routes a task to the single doc to read and defines Core Tome / Doc Tome / Node / Relationship / Relational role / Page / etc. Language-neutral Core Tome contracts are in `../tome-spec`, and TS and Doc Tome docs in `../tome/docs/features/`. Don't read every doc by default.

## Repos

| Repo | Req. | Role |
| --- | --- | --- |
| `../tome` | yes | Domain-agnostic Tome packages. Owns `bun.lock` / `node_modules` and the feature docs |
| `../marloth-story` | yes | Marloth design corpus (`content/`, ontology, migrations, deploy). Writing goals: its `AGENTS.md` |
| `../imp-ts` | yes | Imp DAG format (TypeScript). Tome's Bun workspaces include `../imp-ts/packages/*` |
| `../translucence` | opt | Bible-article corpus (`content/`); see its `AGENTS.md` |
| `../silentorb-web` | opt | Silent Orb corporate site (Tome static site) |
| `../silentorb-agents` | opt | Agent skill library |
| `../tome-spec` | opt | Language-neutral **Core Tome** specs: model, interface reference, server architecture. Doc Tome (editor/docs layer) stays in `../tome/docs/features/`. Dev/agent guidance only; no build depends on it |
| `../imp-cypher` | opt | Imp → Cypher translator (compile-only tests, no Neo4j) |
| `../imp-graph-view` | opt | Imp ↔ React Flow converters + Precise graph canvas |
| `../tome-neo4j`, `../tome-postgres` | opt | Graph / SQL backends for Tome (their own `docker compose` sidecars) |
| `../tome-rust-server` | opt | Rust Tome implementation (lock-step with TS Tome); hosts `imp_mir` |
| `../imp-rs` | opt | Imp DAG format (Rust). Cargo path dependency of tome-rust-server |
| `../mir` | opt | Mir / Miro sync-spec docs |

## Running things

| Where | Role | How |
| --- | --- | --- |
| agent container | Bun scripts in place | `scripts/run agent <cmd>` |
| `tome` (inner) | Agents' editor (:5173) + API (:3847) dev servers on the live source, reachable only inside the agent container. Image is `../tome/docker/Dockerfile.dev`; `bun install` runs into the shared `silentorb-tome-node-modules` volume at start | `scripts/compose up -d tome`; multi-corpus via `TOME_CORPORA` |
| `silentorb-tome` (host) | The user's **local** Tome server for their own hands-on use (Marloth + Translucence + Silent Orb, host :5173 / :3847), run from published builds. Agents don't start, stop or restart it | user: `scripts/tome [status\|logs\|restart]`; agents: `scripts/tome-publish` |
| `tome-rust-server` (inner) | Rust toolchain (profile `rust`) | `scripts/run-in-tome-rust-server.sh <cmd>` |

- Tome commands go through `scripts/run-in-tome.sh <bun args>`, never `bun` at the workbench root. Other repos have their own runners: `scripts/run-in-{imp-cypher,imp-graph-view,tome-neo4j,tome-postgres}.sh`.
- CI pipelines locally: `scripts/ci-local.sh <tome|marloth-story|silentorb-web>` runs the same scripts as the repo's GitHub workflow, with the sibling working trees in place of GitHub / GHCR. It's the one local build for these pipelines and runs on the agent's nested Podman.
  - `tome`: `docker/build-release.sh` (image `ghcr.io/silentorb/tome:local`), then `docker/validate-release.sh` (offline full suite; heavy).
  - Sites build in the tome image: by default the local image is rebuilt first (no test suite); `--no-upstream` reuses it; `--published` uses the site's `Dockerfile` pin from GHCR.
  - Aliases: `scripts/build-static-site.sh` (Marloth → `../marloth-story/dist/web/`, served by `serve-static-site.sh` on :8787) and `scripts/build-silentorb-web.sh` (→ `../silentorb-web/dist/`, served by `serve-silentorb-web.sh` on :8080).
- Content caches: `scripts/{marloth,translucence,session}-content-sync.sh`.
- **Local vs dev Tome.** The local server never runs the live source. `scripts/tome-publish` copies the tome, imp-ts and imp-graph-view working trees into `.tome-local/builds/<id>/`, installs deps with `../tome/docker/bake-deps.sh` in the `Dockerfile.base` runtime image, and smoke-tests the API against Marloth (`/api/health` ready, `/api/extensions` 200; a dormant server, meaning its extensions failed to load, fails at once with the reasons). Only then does it move `.tome-local/current.json`, and the local container's supervisor (`docker/tome-local/supervise.sh`) switches to the build, falling back to the last good one if the build isn't healthy or is dormant. `scripts/tome-publish --check <build-dir>` smoke-tests a build without publishing it. Corpus files are live in both stacks.
- MCP for Claude Desktop: `scripts/tome-mcp` runs the `tome-mcp` stdio server (stdout is protocol only). From the host it uses the local server, starting it if needed; in the agent container it uses the `tome` dev service. Setup: `../tome/docs/features/tome-mcp.md`.
- Rebuild the tome image with `scripts/compose rebuild tome` after changing `../tome/docker/Dockerfile.dev` or `docker/install-runtime.sh`. Lockfile changes only need `scripts/compose restart tome`.
- Editor corpus: by default `tome` serves Marloth. You can override `TOME_CONTENT_PATH` / `TOME_DB_PATH` / `TOME_CORPORA` (container paths, `/opt/<repo>/…`) in `docker/.env` (template: `docker/.env.example`). Multi-corpus details: `../tome/docs/features/multi-corpus.md`. User corpora: `../tome/docs/features/multi-user.md`.

## Conventions

- **Compatibility (responsible prototyping).** Configuration and canonical flat-file data storage have external consumers. That covers content-model files, project/server config, documented container/env config, and `content/` nodes/relationships/archive.
  - **Default to dual-support** for those: add the new path, keep the legacy path working for a few versions, and register the legacy path in its layer's registry. Core Tome surfaces go in `../tome-spec/docs/interface/compatibility.md`, and Doc Tome / TS surfaces in `../tome/docs/features/compatibility.md`. Ask the user only when dual-support would be costly, ambiguous, or would create a long-lived fork.
  - Package APIs, HTTP/editor API shapes, and TS export names are **not** dual-supported. Hard-break them and migrate workspace dependents in the same change.
- **Lock-step.** Internal corpora move to the new path even while the legacy path stays registered for external callers.
- **Propagate tome breaking changes** (content-model schema/version bumps, package/API signatures, CLI flags, build/output contracts) to every dependent:
  - `../tome-spec`: update it for every **Core Tome** contract change (storage format, Core model-file fields, server config/env, Core HTTP routes)
  - `../marloth-story`, `../silentorb-web`, `../translucence`
  - `../tome-rust-server`: external interfaces stay lock-step. Re-record its goldens with `scripts/tome-rust-conformance.sh`, then port or flag each difference.
  - their CI workflows

  Run full verify for tome and those dependents before calling the change done.
- **CI.** Tome release CI (`../tome/.github/workflows/container.yml`) runs the full weighted suite.
- **Regression tests.** A table-view bug fix (tables, relation tables, Properties section, composed/grouped tables, dynamic fields, related endpoints) ships with a test that would have failed before the fix.
  - Seed relationships from **relationship types** in `content/model/associations.json` (`ContentStore` / `seedTestCompositeRelationships`), not just `db.upsertRelationship`.
  - Don't close a fix without a test unless the user waives it.
- **UI tests (Tome React):** use `bun:test` + `@testing-library/react` + happy-dom. See `../tome/AGENTS.md` § Robust UI testing.
- **Versioning.** `scripts/bump-version.sh <package> <minor|patch> [--install]` scans the imp-ts + tome packages, and `--install` refreshes both lockfiles.
  - Reconcile bump levels only on **bump** (the `plan-bump` skill), not on plain commit.
  - The root `tome` version is the release version. A local `v*` tag (`scripts/git-tag-version.sh tome`, never pushed by agents) is made only on **bump** / **commit and bump**. See `../tome/AGENTS.md` § Versioning.
- When making agent-relevant updates, document them in `../tome/docs/`, `../marloth-story/docs/`, or `../translucence/docs/`.
- Refactoring guide: `../marloth-story/docs/refactoring/00-overview.md` (Marloth → Tome decoupling).

## Plan verification

| Repo | Full verify | Also verify / CI |
| --- | --- | --- |
| `tome` | `scripts/run-in-tome.sh run test` (weighted full suite incl. typecheck; same entrypoint as release CI). When `docker/` or the release workflow changes: `scripts/ci-local.sh tome` instead (same suite, in the release image) | marloth-story, silentorb-web, translucence; tome-rust-server (`scripts/tome-rust-conformance.sh`) when storage/config/web API change |
| `tome-rust-server` | `scripts/run-in-tome-rust-server.sh bash scripts/check.sh` (fmt, clippy `-D warnings`, tests incl. goldens) | aura-engine if `crates/imp_mir` changed (aura workspace) |
| `imp-ts` | `scripts/run -C ../imp-ts agent bun run test` | tome |
| `imp-cypher` | `scripts/run-in-imp-cypher.sh run test` | — |
| `imp-graph-view` | `scripts/run-in-imp-graph-view.sh run test` | aura-editor / imp-lab when its API changes (aura workspace) |
| `tome-neo4j` | `scripts/run-in-tome-neo4j.sh run test` | heavy Neo4j CI lives in that repo |
| `tome-postgres` | `scripts/run-in-tome-postgres.sh run test` | heavy Postgres CI lives in that repo |
| `marloth-story` | `scripts/ci-local.sh marloth-story --no-upstream` after `scripts/ci-local.sh tome` | CI: `.github/workflows/deploy-static-site.yml` (tome's reusable workflow) |
| `silentorb-web` | `scripts/ci-local.sh silentorb-web --no-upstream` after `scripts/ci-local.sh tome` | CI: `.github/workflows/deploy-static-site.yml` (tome's reusable workflow) |
| `translucence` | `scripts/run -C ../translucence agent bun run validate:workspace` | its workflows, if any |

**Local Tome publish gate:** run `scripts/tome-publish` after full verification and before asking to commit whenever a change touches `../tome`, `../imp-ts` or `../imp-graph-view`, so the user's local server picks up the finished work. For a corpus data migration, publish right after verifying it, since the local server already sees the migrated files. Report the build id. A failed smoke test is a failed gate: fix it, don't skip it. If the published build needs a new runtime image, tell the user to run `scripts/tome restart`.
| `silentorb-agents` | see the root `AGENTS.md` | — |

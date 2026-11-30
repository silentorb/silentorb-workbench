# AGENTS Guide

**silentorb-workbench** orchestrates development across Tome tooling and the domain corpora. It owns `docker/` (the agent image and the inner Compose stack), `scripts/`, and these docs. Product guidance lives in each sibling repo's `AGENTS.md` / `docs/`, so prefer the nearest one.

**Start here for Tome features, terminology, or the design graph:** [`docs/agent-index.md`](docs/agent-index.md). It routes a task to the single doc to read and defines Core Tome / Doc Tome / Node / Relationship / Relational role / Page / etc. Language-neutral Core Tome contracts are in `../tome-spec`, and TS and Doc Tome docs in `../tome/docs/features/`. Don't read every doc by default.

## Repos

All are siblings of this workbench (`../<repo>` on the host, `/workspaces/<repo>` in the agent container). Scripts skip optional repos that aren't cloned.

| Repo | Req. | Role |
| --- | --- | --- |
| `../tome` | yes | Domain-agnostic Tome packages (`tome-db`, `tome-flatfile`, `tome-sqlite`, `tome-server`, `tome-http`, `tome-editor`, `tome-static-site`). Owns `bun.lock` / `node_modules` and the feature docs |
| `../marloth-story` | yes | Marloth design corpus (`content/`, ontology, migrations, deploy). Writing goals: its `AGENTS.md` |
| `../imp-ts` | yes | Imp DAG format (TypeScript). Tome's Bun workspaces include `../imp-ts/packages/*` |
| `../translucence` | opt | Bible-article corpus (`content/`); see its `AGENTS.md` |
| `../silentorb-web` | opt | Silent Orb corporate site (Tome static site) |
| `../silentorb-agents` | opt | Agent skill library: `.claude/skills` and `.agents/skills` link into it |
| `../imp-spec` | opt | Language-neutral Imp specs. Imp Translator/runtime specs are in `../imp-ts/docs/features/` |
| `../tome-spec` | opt | Language-neutral **Core Tome** specs: model, interface reference, server architecture. Doc Tome (editor/docs layer) stays in `../tome/docs/features/`. Dev/agent guidance only; no build depends on it |
| `../imp-cypher` | opt | Imp → Cypher translator (compile-only tests, no Neo4j) |
| `../imp-graph-view` | opt | Imp ↔ React Flow converters + Precise graph canvas |
| `../tome-neo4j`, `../tome-postgres` | opt | Graph / SQL backends for Tome (their own `docker compose` sidecars) |
| `../tome-rust-server` | opt | Rust Tome implementation (lock-step with TS Tome); hosts `imp_mir` |
| `../imp-rs` | opt | Imp DAG format (Rust). Cargo path dependency of tome-rust-server, mounted read-only into its inner service |
| `../mir` | opt | Mir / Miro sync-spec docs |

## Running things

The WSL host runs one container, the **agent container** (`scripts/agent`, rootless Podman, image `docker/agent/`). Claude Code, OpenCode, Bun and every workbench script run in it, with the siblings at `/workspaces/<repo>`. Its own rootless Podman (Podman-in-Podman, no `--privileged`) runs everything else from `docker/compose.yml` via docker-compose v2 on its API socket. `docker` in the agent is podman (podman-docker), so sibling scripts that call `docker` / `docker compose` / `docker buildx build` run nested too. Every script works from the host as well (it re-execs into the agent container, starting it if needed).

| Where | Role | How |
| --- | --- | --- |
| agent container | Claude Code, OpenCode, Bun 1.3.13, git, Podman; runs every Bun script in place | `scripts/agent up \| claude \| shell \| exec`, `scripts/run agent <cmd>` |
| `tome` (inner) | Editor (:5173) + API (:3847) dev servers. Image is `../tome/docker/Dockerfile.dev`; `bun install` runs into the shared `silentorb-tome-node-modules` volume at start | `scripts/compose up -d tome`, `scripts/tome.sh` (multi-corpus) |
| `tome-rust-server` (inner) | Rust toolchain (profile `rust`) | `scripts/run-in-tome-rust-server.sh <cmd>` |

Ports 3847, 3848, 5173, 8080 and 8787 go from the inner services through the agent container to the host's `127.0.0.1`. Inner containers default to `userns=keep-id`, so their uid 1000 is you and files they write to the repos stay yours.

- **Agent Bash reads must not prompt.** Reads under `~/dev` are already allowed, so a read only prompts when the command's paths can't be checked statically. Never `cd`, never put shell variables in paths (`D=/x; cat $D/f`), and don't use `$(...)` or loops in read commands. Don't use anything that runs another command (`xargs`, `find -exec`, `sh -c`, `env`, `timeout`), since those can't be checked as reads. Pipes are fine when every stage is a plain filter (`grep`, `sort`, `uniq`, `wc`, `head`). Use literal absolute paths, one plain read command per call (or the Read tool).
- Tome commands go through `scripts/run-in-tome.sh <bun args>`, never `bun` at the workbench root. Other repos have their own runners: `scripts/run-in-{imp-cypher,imp-graph-view,tome-neo4j,tome-postgres}.sh`.
- CI pipelines locally: `scripts/ci-local.sh <tome|marloth-story|silentorb-web>` runs the same scripts as the repo's GitHub workflow, with the sibling working trees in place of GitHub / GHCR. It's the one local build for these pipelines and runs on the agent's nested Podman.
  - `tome`: `docker/build-release.sh` (image `ghcr.io/silentorb/tome:local`), then `docker/validate-release.sh` (offline full suite; heavy).
  - Sites build in the tome image: by default the local image is rebuilt first (no test suite); `--no-upstream` reuses it; `--published` uses the site's `Dockerfile` pin from GHCR.
  - Aliases: `scripts/build-static-site.sh` (Marloth → `../marloth-story/dist/web/`, served by `serve-static-site.sh` on :8787) and `scripts/build-silentorb-web.sh` (→ `../silentorb-web/dist/`, served by `serve-silentorb-web.sh` on :8080).
- Content caches: `scripts/{marloth,translucence,session}-content-sync.sh`.
- Rebuild an image with `scripts/compose rebuild <svc>`. Do this after changing `../tome/docker/Dockerfile.dev` or `docker/install-runtime.sh`. Lockfile changes only need `scripts/compose restart tome`.
- Agent container: `scripts/agent build` then `scripts/agent recreate` after changing `docker/agent/`, and `recreate` after cloning a new sibling so it gets mounted (list: `REPOS` in `scripts/agent`). Volumes (Claude login, inner images, node_modules) survive. `--host-loopback` on `up`/`recreate` lets it reach host `127.0.0.1` services (e.g. Ollama for OpenCode) as `host.containers.internal`; it's off by default.
- Ask before running `down`, `scripts/agent recreate`/`stop`, or recreating services: an agent session (maybe this one) runs in the agent container.
- Editor corpus: by default `tome` serves Marloth. You can override `TOME_CONTENT_PATH` / `TOME_DB_PATH` / `TOME_CORPORA` (container paths) in `docker/.env` (template: `docker/.env.example`). Multi-corpus details: `../tome/docs/features/multi-corpus.md`. User corpora: `../tome/docs/features/multi-user.md`.

## Working conventions

- Make focused, incremental changes, and avoid unrelated refactors.
- **Compatibility (responsible prototyping).** Configuration and canonical flat-file data storage have external consumers. That covers content-model files, project/server config, documented container/env config, and `content/` nodes/relationships/archive.
  - **Default to dual-support** for those: add the new path, keep the legacy path working for a few versions, and register the legacy path in its layer's registry. Core Tome surfaces go in `../tome-spec/docs/interface/compatibility.md`, and Doc Tome / TS surfaces in `../tome/docs/features/compatibility.md`. Ask the user only when dual-support would be costly, ambiguous, or would create a long-lived fork.
  - Package APIs, HTTP/editor API shapes, and TS export names are **not** dual-supported. Hard-break them and migrate workspace dependents in the same change.
- **Lock-step interfaces.** Workspace repos must stay mutually compatible. Apply every interface change to **every** dependent in the same change. Internal corpora move to the new path even while the legacy path stays registered for external callers.
- **Propagate tome breaking changes** (content-model schema/version bumps, package/API signatures, CLI flags, build/output contracts) to every dependent:
  - `../tome-spec`: update it for every **Core Tome** contract change (storage format, Core model-file fields, server config/env, Core HTTP routes)
  - `../marloth-story`, `../silentorb-web`, `../translucence`
  - `../tome-rust-server`: external interfaces stay lock-step. Re-record its goldens with `scripts/tome-rust-conformance.sh`, then port or flag each difference.
  - their CI workflows

  Run full verify for tome and those dependents before calling the change done.
- **CI is a dependent.** GitHub Actions consumes package scripts, Dockerfiles and deploy contracts. Tome release CI (`../tome/.github/workflows/container.yml`) runs the full weighted suite. When CI inputs change, update the workflows in the same change. Local full verify must pass, so don't defer to Actions.
- **Regression tests.** A table-view bug fix (tables, relation tables, Properties section, composed/grouped tables, dynamic fields, related endpoints) ships with a test that would have failed before the fix.
  - Seed relationships from **relationship types** in `content/model/associations.json` (`ContentStore` / `seedTestCompositeRelationships`), not just `db.upsertRelationship`.
  - Don't close a fix without a test unless the user waives it.
- **UI tests (Tome React):** use `bun:test` + `@testing-library/react` + happy-dom. See `../tome/AGENTS.md` § Robust UI testing.
- **Script language:** use TypeScript (Bun) for durable agentic tooling, under `../tome/packages/` with tests, plus a `scripts/` wrapper. One-off throwaway scripts may be Python; run them in the agent container (`scripts/run agent python3 …`).
- **Versioning.** `scripts/bump-version.sh <package> <minor|patch> [--install]` scans the imp-ts + tome packages, and `--install` refreshes both lockfiles.
  - Reconcile bump levels only on **bump** (the `plan-bump` skill), not on plain commit.
  - The root `tome` version is the release version. A local `v*` tag (`scripts/git-tag-version.sh tome`, never pushed by agents) is made only on **bump** / **commit and bump**. See `../tome/AGENTS.md` § Versioning.
- When making agent-relevant updates, document them in `../tome/docs/`, `../marloth-story/docs/`, or `../translucence/docs/`.

## Plan verification

Iterating with scoped checks is fine. **Done** means a full verify of the **verify set**: each affected repo plus its direct dependents, with CI considered. The `plan-commit` skill enforces this before asking to commit. Run everything from the workbench root.

| Repo | Full verify | Also verify / CI |
| --- | --- | --- |
| `silentorb-agents` | `scripts/run -C ../silentorb-agents agent env DRY_RUN=1 bash pack/pack.sh` | CI: `.github/workflows/ci.yml` (+ release on `v*`) |
| `tome` | `scripts/run-in-tome.sh run test` (weighted full suite incl. typecheck; same entrypoint as release CI). When `docker/` or the release workflow changes: `scripts/ci-local.sh tome` instead (same suite, in the release image) | marloth-story, silentorb-web, translucence; tome-rust-server (`scripts/tome-rust-conformance.sh`) when storage/config/web API change |
| `tome-rust-server` | `scripts/run-in-tome-rust-server.sh bash scripts/check.sh` (fmt, clippy `-D warnings`, tests incl. goldens) | aura-engine if `crates/imp_mir` changed (aura-workbench) |
| `imp-ts` | `scripts/run -C ../imp-ts agent bun run test` | tome |
| `imp-cypher` | `scripts/run-in-imp-cypher.sh run test` | — |
| `imp-graph-view` | `scripts/run-in-imp-graph-view.sh run test` | — |
| `tome-neo4j` | `scripts/run-in-tome-neo4j.sh run test` | heavy Neo4j CI lives in that repo |
| `tome-postgres` | `scripts/run-in-tome-postgres.sh run test` | heavy Postgres CI lives in that repo |
| `marloth-story` | `scripts/ci-local.sh marloth-story --no-upstream` after `scripts/ci-local.sh tome` | CI: `.github/workflows/deploy-static-site.yml` (tome's reusable workflow) |
| `silentorb-web` | `scripts/ci-local.sh silentorb-web --no-upstream` after `scripts/ci-local.sh tome` | CI: `.github/workflows/deploy-static-site.yml` (tome's reusable workflow) |
| `translucence` | `scripts/run -C ../translucence agent bun run validate:workspace` | its workflows, if any |
| workbench | `scripts/compose config -q` when compose changes; `scripts/agent build` when `docker/agent/` changes | — |

"CI" means: reason about the workflows and update them when their inputs drift. Agents don't trigger Actions or push tags.

## Skills

`plan-commit`, `plan-design` and `workbench-env` are symlinks into `../silentorb-agents/packages/…`; see each package's `AGENTS.md`. `plan-bump` is workbench-local (`.claude/skills/plan-bump`). Refactoring guide: `../marloth-story/docs/refactoring/00-overview.md` (Marloth → Tome decoupling).

## Agent container

`scripts/agent claude` starts a Claude Code session in the agent container. Its login, settings and memory live in the `silentorb-claude-home` volume (`CLAUDE_CONFIG_DIR=/home/vscode/.claude`), apart from the host's `~/.claude`. The host `~/.gitconfig` is mounted read-only. There are no push credentials, so push with `scripts/push` from the host. For OpenCode with host Ollama, run `scripts/agent recreate --host-loopback` once, copy `docker/agent/opencode.example.json` to `~/.config/opencode/opencode.json`, then run `scripts/agent opencode`.

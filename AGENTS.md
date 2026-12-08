# AGENTS Guide

**silentorb-workbench** orchestrates development across all of the Silent Orb repos: Tome tooling and its corpora, Imp, Aura, the Marloth Rogue game, and CompuQuest. It owns `docker/` (the agent image and the inner Compose stack), `scripts/`, `workspaces/`, and these docs. Product guidance lives in each sibling repo's `AGENTS.md` / `docs/`, so prefer the nearest one.

This workbench is the superset of every workbench use case. Narrower setups are derived from it, not maintained beside it.

## Workspaces

A **workspace** is a focus area: a subset of the repos plus the rules, runners and verify matrix that go with them. Each one is `workspaces/<name>/AGENTS.md`, and workspaces may overlap. Sessions always run at the workbench root; load a workspace into the session with the **`/workspace <name>`** skill (`/workspace` alone lists them). To switch cleanly, `/clear` first, since loaded guidance can't be unloaded. Loading two workspaces for a task that spans them is fine.

| Workspace | Focus | Repos |
| --- | --- | --- |
| [`tome`](workspaces/tome/AGENTS.md) | Tome packages and the corpora / sites built on them | tome, marloth-story, translucence, silentorb-web, tome-spec, tome-rust-server, tome-neo4j, tome-postgres, imp-ts, imp-cypher, imp-graph-view, silentorb-agents |
| [`imp`](workspaces/imp/AGENTS.md) | The Imp DAG format: spec and implementations | imp-spec, imp-ts, imp-rs, imp-cypher, imp-graph-view |
| [`aura`](workspaces/aura/AGENTS.md) | Aura procedural music: engine, editor, Imp Lab host | aura-engine, aura-editor, imp-lab, imp-rs, imp-spec, imp-ts, imp-graph-view, tome-rust-server, mir |
| [`marloth-rogue`](workspaces/marloth-rogue/AGENTS.md) | Marloth Rogue: the Godot game and its generation / utility libraries | marloth-rogue-godot, margen, margen-godot, mythic-rs, mythic-godot |
| [`compuquest`](workspaces/compuquest/AGENTS.md) | CompuQuest: a Godot game ported from Marloth Rogue's code and the read-only Kotlin original's design | compuquest-godot, marloth-rogue-godot, compuquest-kotlin, mythic-rs, mythic-godot |

**Routing:** before editing a repo, load the workspace that lists it (for a repo in several, the one matching the task) unless it is already loaded. Workbench-only work (`docker/`, `scripts/`, these docs) needs no workspace.

## Repos

All are siblings of this workbench (`../<repo>` on the host, `/opt/<repo>` in the agent container and inner services). Scripts skip repos that aren't cloned.

| Repo | Workspaces | Role |
| --- | --- | --- |
| `../tome` | tome | Domain-agnostic Tome packages (`tome-db`, `tome-flatfile`, `tome-sqlite`, `tome-server`, `tome-http`, `tome-editor`, `tome-static-site`). Owns `bun.lock` / `node_modules` and the feature docs |
| `../marloth-story` | tome | Marloth design corpus (`content/`, ontology, migrations, deploy) |
| `../translucence` | tome | Bible-article corpus (`content/`) |
| `../silentorb-web` | tome | Silent Orb corporate site (Tome static site) |
| `../tome-spec` | tome | Language-neutral **Core Tome** specs |
| `../tome-rust-server` | tome, aura | Rust Tome implementation (lock-step with TS Tome); hosts `imp_mir`, which aura-engine path-depends on |
| `../tome-neo4j`, `../tome-postgres` | tome | Graph / SQL backends for Tome |
| `../imp-ts` | tome, imp, aura | Imp DAG format (TypeScript). Tome's Bun workspaces include `../imp-ts/packages/*` |
| `../imp-spec` | imp, aura | Language-neutral Imp specs |
| `../imp-rs` | imp, aura | Imp DAG format (Rust). Cargo path dependency of tome-rust-server and aura-engine |
| `../imp-cypher` | tome, imp | Imp → Cypher translator |
| `../imp-graph-view` | tome, imp, aura | Imp ↔ React Flow converters + Precise graph canvas |
| `../imp-lab` | aura | Domain-neutral desktop host for Imp graphs and Tome records, with the extension system; owns the `imp-lab` image |
| `../aura-engine` | aura | Procedural music engine (Rust); the Aura pack's extension libraries and `lab-pack/` data |
| `../aura-editor` | aura | Aura editor UI as Imp Lab extensions (TypeScript) and the pack configuration |
| `../mir` | aura | Mir / Miro sync-spec docs (reference) |
| `../marloth-rogue-godot` | marloth-rogue, compuquest | Marloth Rogue, the Godot game (Rust sim + GDExtension); owns the `marloth-godot` / `marloth-godot-windows` images |
| `../margen`, `../margen-godot` | marloth-rogue | World generation (Rust + C ABI) and its Godot GDExtension |
| `../mythic-rs` | marloth-rogue, compuquest | Mythic: engine-agnostic Rust game engine layer for 3D first-person ARPGs, growing to hold the core gameplay Marloth Rogue and CompuQuest share; `mythic_ffi` is its engine-neutral C ABI |
| `../mythic-godot` | marloth-rogue, compuquest | Mythic's Godot side: a C++ library of systems games compile into their GDExtension and compose, plus the playbook automation host |
| `../compuquest-godot` | compuquest | CompuQuest, the Godot game (ported from Marloth Rogue) |
| `../compuquest-kotlin` | compuquest | CompuQuest, the Kotlin original. Mounted **read-only** (reference) |
| `../silentorb-agents` | tome | Agent skill library: `.claude/skills` and `.agents/skills` link into it |

## Running things

The WSL host runs the **agent container** (managed by `scripts/container`, rootless Podman, image `docker/agent/`). Claude Code, Bun and every workbench script run in it, with the siblings at `/opt/<repo>` (read-write, except the `REPOS_RO` references) and the workbench at `/opt/silentorb-workbench`. Its own rootless Podman (Podman-in-Podman, no `--privileged`) runs everything else from `docker/compose.yml` via docker-compose v2 on its API socket. `docker` in the agent is podman (podman-docker), so sibling scripts that call `docker` / `docker compose` / `docker buildx build` run nested too. Every script works from the host as well (it re-execs into the agent container, starting it if needed).

The one exception is the **local Tome server** (`scripts/tome`, host-only), for the user's own hands-on use (such as writing). It's a second host container, `silentorb-tome`, beside the agent container rather than inside it, so agent work and agent container restarts don't touch it. It serves Marloth, Translucence and Silent Orb on the host's `127.0.0.1:5173` (API :3847) from a published build in `.tome-local/`, and it switches to each new build by itself. Agents publish builds with `scripts/tome-publish` (tome workspace: local Tome publish gate) and never run or stop that container.

`scripts/run [-C <dir>] <agent|service> <cmd...>` runs a command in the agent itself or in an inner service. It starts the service if it isn't running (it never recreates one) and maps `<dir>` (`-C` works like `git -C`) to `/opt/...`.

| Where | Role | Profile |
| --- | --- | --- |
| agent container | Claude Code, Bun 1.3.13, git, Podman; runs every Bun script in place | — |
| `tome` (inner) | Agents' Tome editor (:5173) + API (:3847) dev servers on the live source; reachable only inside the agent container | default |
| `tome-rust-server` (inner) | Rust toolchain for tome-rust-server (:3848) | `rust` |
| `engine` (inner) | Rust + ALSA: aura-engine, imp-rs. Base image of `imp-lab` / `editor-windows` | `aura` |
| `imp-lab` (inner) | Bun + WebKitGTK: Imp Lab (:1420), aura-editor, Aura pack assembly | `aura` |
| `editor-windows` (inner) | On-demand MSVC cross-compile of Imp Lab | `windows` |
| `marloth-godot`, `marloth-godot-windows` (inner) | Marloth Rogue: Godot + Rust (editor over WSLg/GPU), Windows cross-compile | `marloth-godot` |
| `mythic-rs` (inner) | Stable Rust for mythic-rs on its own (image owned by mythic-rs) | `mythic-rs` |

Naming a service (`scripts/run <svc>`, `scripts/compose up -d <svc>`) activates its profile. Ports 3848, 8080, 8787 and 1420 go from the inner services through the agent container to the host's `127.0.0.1`. Inner containers default to `userns=keep-id`, so their uid 1000 is you and files they write to the repos stay yours; the Marloth Godot and mythic-rs services run as root with `userns_mode: host`, where root is you. WSLg and the GPU (`/dev/dxg`) pass from the host through the agent container to `marloth-godot`. Workspace docs list the runners for their repos.

- **Agent Bash reads must not prompt.** Reads under `~/dev` are already allowed, so a read only prompts when the command's paths can't be checked statically. Never `cd`, never put shell variables in paths (`D=/x; cat $D/f`), and don't use `$(...)` or loops in read commands. Don't use anything that runs another command (`xargs`, `find -exec`, `sh -c`, `env`, `timeout`), since those can't be checked as reads. Pipes are fine when every stage is a plain filter (`grep`, `sort`, `uniq`, `wc`, `head`). Use literal absolute paths, one plain read command per call (or the Read tool).
- `scripts/compose ps | logs <svc> | config -q`; `scripts/compose rebuild <svc>` after changing a service's Dockerfile (or `docker/install-runtime.sh` for tome).
- Agent container: `scripts/container build` then `scripts/container recreate` after changing `docker/agent/`, and `recreate` after cloning a new sibling so it gets mounted (lists: `REPOS`, read-write, and `REPOS_RO`, read-only, in `scripts/container`) or after changing a host dir in `docker/.env` (`AURA_EDITOR_WIN_OUT`, `MARLOTH_WIN_OUT`, `UNREAL_MARLOTH_ROOT`). Volumes (Claude login, inner images, node_modules) survive.
- Ask before running `down`, `scripts/container recreate`/`stop`, or recreating services: agent sessions (maybe this one) run in the agent container. The agent settings' ask list enforces most of these.
- `docker/.env` (template `docker/.env.example`) holds local inner-stack overrides: sibling paths, Tome corpus env, Windows output dirs, the Unreal reference root.

## Working conventions

- Make focused, incremental changes, and avoid unrelated refactors.
- **Lock-step interfaces.** Sibling repos must stay mutually compatible. Apply every interface change to **every** dependent in the same change, across workspaces (an `imp-rs` change reaches tome-rust-server and aura-engine).
- **CI is a dependent.** GitHub Actions consumes package scripts, Dockerfiles and deploy contracts. When CI inputs change, update the workflows in the same change. Local full verify must pass, so don't defer to Actions.
- Workspace docs add rules for their repos (Tome's compatibility and lock-step rules, Aura's Windows build gate, Imp's spec/implementation sync). Follow every loaded workspace's rules for the repos a change touches.
- **Script language:** use TypeScript (Bun) for durable agentic tooling, under `../tome/packages/` with tests, plus a `scripts/` wrapper. One-off throwaway scripts may be Python; run them in the agent container (`scripts/run agent python3 …`).
- When making agent-relevant updates, document them in the owning repo's `docs/` (or the workspace doc when it's workbench-level).

## Plan verification

Iterating with scoped checks is fine. **Done** means a full verify of the **verify set**: each affected repo plus its direct dependents, with CI considered. The `plan-commit` skill enforces this before asking to commit. Run everything from the workbench root. Each workspace doc has the verify matrix for its repos; for a repo in several workspaces, the rows agree.

| Repo | Full verify | Also verify / CI |
| --- | --- | --- |
| workbench | `scripts/compose config -q` (plus `--profile aura --profile windows`) when compose changes; `scripts/container build` when `docker/agent/` changes; `scripts/tome-publish` when it, `scripts/lib/tome-local.sh` or `docker/tome-local/` change (the host-side `scripts/tome` needs the user to run it) | — |
| `silentorb-agents` | `scripts/run -C ../silentorb-agents agent env DRY_RUN=1 bash pack/pack.sh` | CI: `.github/workflows/ci.yml` (+ release on `v*`) |

"CI" means: reason about the workflows and update them when their inputs drift. Agents don't trigger Actions or push tags.

## Commits

Each affected repo gets its own commit. Don't commit until the user asks. `scripts/push` (host) pushes the repos; site repos only with `web`.

## Skills

`workspace` and `plan-bump` are workbench-local (`.claude/skills/`). `plan-commit`, `plan-design` and `workbench-env` are symlinks into `../silentorb-agents/packages/…`; see each package's `AGENTS.md`.

## Claude sessions

`scripts/agent [args...]` starts a Claude Code session in the agent container (starting the container if needed), passing every argument to `claude` (e.g. `--continue`, `--resume`), at `/opt/silentorb-workbench`. Sessions load [`.claude/agent-settings.json`](.claude/agent-settings.json) (`--settings`): every tool is allowed, and only a short ask list (container recreate/stop, compose down, podman volume/image removal and prune) still prompts. That file applies only to `scripts/agent` sessions, so host sessions at the workbench keep Claude's normal behaviour. `SILENTORB_AGENT_PERMISSIONS` (environment or `docker/.env`) picks `standard` (default, that file), `bypass` (`--dangerously-skip-permissions`, no checks) or `default` (Claude's own handling). Its login, settings and memory live in the `silentorb-claude-home` volume (`CLAUDE_CONFIG_DIR=/home/vscode/.claude`), apart from the host's `~/.claude`. The host `~/.gitconfig` is mounted read-only. There are no push credentials, so push with `scripts/push` from the host.

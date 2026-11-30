# silentorb-workbench

Development workbench for all Silent Orb repos: **Tome** and its corpora (**Marloth Story**, **Translucence**, **silentorb-web**), **Imp**, and **Aura**. One agent container runs everything; **workspaces** focus a session on a subset.

## Sibling repositories

Clone these next to this repo:

```
parent/
  silentorb-workbench/   # this repo
  tome/
  marloth-story/
  imp-ts/                # required by tome (Bun workspaces)
  silentorb-web/         # optional — corporate website
  silentorb-agents/      # optional — agent skill library
  translucence/          # optional — Bible-article corpus
  imp-spec/ tome-spec/ imp-cypher/ imp-graph-view/ tome-neo4j/ tome-postgres/ tome-rust-server/ imp-rs/ mir/   # optional
  aura-engine/ aura-editor/ imp-lab/   # optional — Aura
```

Inner-stack overrides go in `docker/.env` (see `docker/.env.example`).

## Usage

Host prerequisite: rootless Podman (WSL, with subuids for your user). The host runs one container, the **agent container**, and everything else is nested under it with Podman-in-Podman (no `--privileged`):

```bash
scripts/agent up        # build the image if missing (docker/agent/) and start it
scripts/agent claude    # Claude Code inside it (log in once; kept in a volume)
scripts/agent shell     # bash inside it
```

Inside, siblings are at `/opt/<repo>` and the session starts in `/opt/silentorb-workbench`. Bun, git and the scripts run in place. The inner Compose stack (`docker/compose.yml`) runs on the agent's own Podman:

- **tome**: the editor at http://127.0.0.1:5173 and the API at http://127.0.0.1:3847. `scripts/compose up -d tome` starts it. `bash scripts/tome.sh [-d]` starts it with Marloth + Translucence + Silent Orb.
- **tome-rust-server**: the Rust port, started on demand
- **engine**, **imp-lab**, **editor-windows**: Aura toolchains (Rust + ALSA, Imp Lab on :1420, Windows cross-compile), started on demand

Every script also works from the host, where it re-execs inside the agent container:

```bash
bash scripts/run-in-tome.sh run test        # full Tome suite (typecheck + tests)
bash scripts/ci-local.sh tome               # tome release image from sibling trees + offline full suite (heavy)
bash scripts/build-static-site.sh           # = ci-local.sh marloth-story: Marloth site -> ../marloth-story/dist/web/
bash scripts/serve-static-site.sh           # http://127.0.0.1:8787/
bash scripts/build-silentorb-web.sh         # = ci-local.sh silentorb-web: Silent Orb site
bash scripts/serve-silentorb-web.sh         # http://127.0.0.1:8080/
bash scripts/marloth-content-sync.sh        # rebuild ../marloth-story/data/tome.sqlite
bash scripts/translucence-content-sync.sh
bash scripts/run-in-tome-rust-server.sh bash scripts/check.sh
scripts/run [-C <dir>] agent|<service> <cmd...>
scripts/compose ps | logs <svc> | rebuild <svc>
scripts/agent status | build | recreate [--host-loopback] | stop
```

The VS Code tasks wrap the same scripts.

## Workspaces

`workspaces/<name>/AGENTS.md` scopes agent guidance to a focus area: `tome`, `imp`, `aura` (they overlap). Sessions start at the workbench root; in Claude Code, `/workspace <name>` loads one (`/workspace` lists them, `/clear` before switching). Aura scripts: `scripts/assemble-aura-pack.sh`, `scripts/run-imp-lab-windows-build.sh`.

**Multi-corpus (opt-in):** set `TOME_CORPORA` plus a dedicated session `TOME_DB_PATH` in `docker/.env`, then `scripts/compose up -d tome`. Examples are in `docker/.env.example`; full details are in `../tome/docs/features/multi-corpus.md`.

**OpenCode + host Ollama:** `scripts/agent recreate --host-loopback`, copy `docker/agent/opencode.example.json` to `~/.config/opencode/opencode.json`, then `scripts/agent opencode`.

See [`AGENTS.md`](./AGENTS.md) for agent and developer conventions.

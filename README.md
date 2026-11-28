# silentorb-workbench

Development workspace for **Marloth Story**, **Tome**, **silentorb-web**, and **Translucence**.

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
  imp-spec/ tome-spec/ imp-cypher/ imp-graph-view/ tome-neo4j/ tome-postgres/ tome-rust-server/ mir/   # optional
```

You can override sibling paths in `.devcontainer/.env` (see `.env.example`).

## Usage

Work from WSL: Claude Code in this directory, or Cursor via `silentorb-workbench.code-workspace`. Bun and Cargo run in Docker Compose services (`.devcontainer/docker-compose.yml`), and the scripts re-exec into them from the host:

- **tome**: the editor at http://127.0.0.1:5173 and the API at http://127.0.0.1:3847. `scripts/compose up -d tome` starts it. `bash scripts/tome.sh [-d]` starts it with Marloth + Translucence + Silent Orb.
- **tools**: an on-demand Bun toolbox used by the scripts below
- **tome-rust-server**: the Rust port, started on demand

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
scripts/compose ps | logs <svc> | rebuild <svc>
```

The VS Code tasks wrap the same scripts.

**Multi-corpus (opt-in):** set `TOME_CORPORA` plus a dedicated session `TOME_DB_PATH` in `.devcontainer/.env`, then `scripts/compose up -d tome`. Examples are in `.env.example`; full details are in `../tome/docs/features/multi-corpus.md`.

**Optional Dev Container:** "Reopen in Container" attaches to the `workbench` service (Bun + OpenCode). Inside it, siblings are at `/workspaces/<repo>`. `scripts/opencode.sh` (run from the host) starts the Ollama bridge and runs OpenCode there.

See [`AGENTS.md`](./AGENTS.md) for agent and developer conventions.

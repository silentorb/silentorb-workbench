# Imp workspace: the Imp DAG format, its spec and implementations

Extends the workbench root [`AGENTS.md`](../../AGENTS.md) (container, `scripts/run`, Bash-read rules, lock-step, commits). Paths below are relative to the workbench root. Follow each repo's own `AGENTS.md` when editing it.

## Repos

| Repo | Role |
| --- | --- |
| `../imp-spec` | Language-neutral Imp specs (data model, NodeLibrary catalogs: `docs/packages/`) |
| `../imp-ts` | TypeScript implementation; Translator/runtime specs in `docs/features/` |
| `../imp-rs` | Rust implementation |
| `../imp-cypher` | Imp → Cypher translator (compile-only tests, no Neo4j) |
| `../imp-graph-view` | Imp ↔ React Flow converters + Precise graph canvas |

Consumers outside this workspace: tome (Bun workspaces include `../imp-ts/packages/*`; tome workspace), tome-rust-server and aura-engine (Cargo path deps on `../imp-rs`), imp-lab and aura-editor (aura workspace).

## Cross-repo Imp changes

Functional Imp changes update **spec and implementations together** (`imp-spec` plus `imp-ts` and/or `imp-rs`). Watch for drift between docs, TypeScript, and Rust; reconcile in-scope divergence in the same task and call out any that remains. Imp must not point at its consumers (Tome, Aura) in docs or code.

## Running things

| Repo | Where | Example |
| --- | --- | --- |
| `imp-ts` | agent container (Bun) | `scripts/run -C ../imp-ts agent bun run test` |
| `imp-rs` | `engine` service (Rust, profile `aura`) | `scripts/run -C ../imp-rs engine cargo test` |
| `imp-cypher` | its runner | `scripts/run-in-imp-cypher.sh run test` |
| `imp-graph-view` | its runner | `scripts/run-in-imp-graph-view.sh run test` |

## Plan verification

| Repo | Full verify | Also verify |
| --- | --- | --- |
| `imp-spec` | see its `AGENTS.md` | the implementations it specifies |
| `imp-ts` | `scripts/run -C ../imp-ts agent bun run test` | tome (`scripts/run-in-tome.sh run test`) |
| `imp-rs` | `scripts/run -C ../imp-rs engine cargo test` and `cargo clippy -- -D warnings` (see its `AGENTS.md`) | tome-rust-server (`scripts/run-in-tome-rust-server.sh bash scripts/check.sh`), aura-engine (`scripts/run -C ../aura-engine engine cargo test`) |
| `imp-cypher` | `scripts/run-in-imp-cypher.sh run test` | — |
| `imp-graph-view` | `scripts/run-in-imp-graph-view.sh run test` | aura-editor / imp-lab when its API changes |

**Local Tome publish gate:** a change to `../imp-ts` or `../imp-graph-view` also runs `scripts/tome-publish` before asking to commit (tome workspace doc), since the local Tome server builds on both.

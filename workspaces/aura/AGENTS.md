# Aura workspace: procedural music engine, editor, and the Imp Lab host

Extends the workbench root [`AGENTS.md`](../../AGENTS.md) (container, `scripts/run`, Bash-read rules, lock-step, commits). Paths below are relative to the workbench root. Engine product code and editor UI code live in the sibling repos; follow the nearest repo's `AGENTS.md` and `docs/` when working in it.

Aura's editor UI is **aura-editor**: Imp Lab extensions (a UI library) plus the Aura pack configuration, run inside Imp Lab. Imp Lab stays domain-neutral, so audio-specific UI goes in aura-editor.

## Repos

| Repo | Role |
| --- | --- |
| `../aura-engine` | Procedural music engine (Rust); the Aura pack's extension libraries and `lab-pack/` data |
| `../aura-editor` | Aura editor UI as Imp Lab extensions (TypeScript) and the pack configuration |
| `../imp-lab` | Domain-neutral desktop host for Imp graphs and Tome records, with the extension system; owns the `imp-lab` image (`docker/Dockerfile`) |
| `../imp-rs`, `../imp-spec`, `../imp-ts` | Imp (Rust, specs, TypeScript); see the imp workspace for cross-repo Imp rules |
| `../imp-graph-view` | Imp ↔ React Flow converters |
| `../tome-rust-server` | Hosts the `imp_mir` crate (aura-engine path-deps it) |
| `../mir` | Mir / Miro sync-spec docs: reference material for Aura work |

## Running things

Aura services are in the workbench compose file under profile `aura` (`windows` for the cross-compile); naming a service starts it. Port 1420 (Imp Lab's Vite dev server) goes from `imp-lab` through the agent container to the host's `127.0.0.1`.

| Where | Owns | Example |
| --- | --- | --- |
| `engine` (inner) | Rust + ALSA: aura-engine build/clippy/tests | `scripts/run -C ../aura-engine engine cargo test` |
| `imp-lab` (inner) | Bun + WebKitGTK: Imp Lab, aura-editor, imp-graph-view, pack assembly. Derived from the engine image | `scripts/run -C ../aura-editor imp-lab bun run test` |
| `editor-windows` (inner) | On-demand (profile `windows`) MSVC cross-compile | `scripts/run-imp-lab-windows-build.sh` |

```bash
scripts/compose --profile aura build engine imp-lab   # engine first; imp-lab builds FROM it
scripts/compose rebuild <svc>       # after Dockerfile changes (build + recreate)
scripts/assemble-aura-pack.sh       # Aura pack -> .aura-pack/ (runs in imp-lab)
scripts/run -C ../imp-lab/apps/tauri imp-lab env IMP_LAB_EXTENSIONS=/opt/silentorb-workbench/.aura-pack/extensions.json bun run tauri dev
scripts/run-imp-lab-windows-build.sh  # imp-lab.exe + Aura pack -> AURA_EDITOR_WIN_OUT
scripts/run-imp-lab-windows-build.sh --layout builds  # hot-swap layout (below)
```

- `scripts/compose`, `scripts/run` and the Windows build script build the engine base image first when it's missing (`ensure_engine_image`).
- `AURA_EDITOR_WIN_OUT` in `docker/.env` is a host dir that `scripts/container` mounts at `/win-out` for Windows exports (`scripts/container recreate` after changing it). Exports to flaky `/mnt/*` mounts time out and fall back to `.win-out/`.
- Windows export layout: `AURA_EDITOR_WIN_LAYOUT` in `docker/.env`, or `--layout`. `single` (default) overwrites `imp-lab.exe` and the pack in place, which fails while Imp Lab runs there (Windows locks them). `builds` writes each build to `builds/<id>/`, points `current.json` at it and installs a launcher as `imp-lab.exe`; a running Imp Lab switches itself to the new build when idle, keeping open tabs and unsaved changes (imp-lab `docs/features/build-handoff.md`). Switching layouts needs Imp Lab closed once.
- Images: `docker/aura-engine/` (engine), `docker/aura-editor-windows/`, and imp-lab's own `docker/Dockerfile`. If the engine image picks up heavy deps that imp-lab doesn't need, extract a shared base image instead of deriving imp-lab from engine.

## Plan verification

| Repo | Full verify (via `scripts/run`) |
| --- | --- |
| `aura-engine` | `engine`: `cargo test` and `cargo clippy` |
| `aura-editor` | `imp-lab`: `bun run test` and `bun run build` (needs sibling imp-lab) |
| `imp-lab` | `engine` or `imp-lab`: `cargo test` and `cargo clippy -- -D warnings`. Desktop app (`imp-lab`): `cd apps/tauri && bun run test && bun run build`, `cargo test -p imp_lab`, `cargo check -p imp_lab`. If the extension contract changed, also verify aura-editor and the aura-engine pack crates |
| `imp-graph-view` | `imp-lab`: `bun run test` (needs sibling imp-ts) |
| `tome-rust-server` | see its `AGENTS.md`. If `imp_mir` changed, also run `cargo test` in aura-engine |
| `imp-rs`, `imp-spec`, `imp-ts` | see the imp workspace and each repo's `AGENTS.md` |
| `mir` | none (docs) |

**Local Tome publish gate:** a change to `../imp-ts` or `../imp-graph-view` also runs `scripts/tome-publish` before asking to commit (tome workspace doc), since the local Tome server builds on both.

**Windows editor build gate:** run `scripts/run-imp-lab-windows-build.sh` after full verification and before asking to commit when a change touches any of these:

- aura-editor
- Imp Lab's desktop app
- the Aura pack (aura-editor `pack/`, aura-engine `lab-pack/` and the pack crates, `scripts/assemble-aura-pack.sh`)
- the Windows build path (`docker/aura-editor-windows`, `scripts/*windows-build*.sh`, the `/win-out` mount in `scripts/container`)

The script exits non-zero and exports nothing when the pack fails to build (the aura-engine pack crates, their dlls, or the aura-editor UI library), so an exit of 0 means the exe and the pack were both written. Report the output path (in the `builds` layout, the build id `current.json` names) and confirm the build succeeded. A change to the build channel (imp-lab `imp_lab_launcher`, `builds.rs`, the handoff) runs the gate in both layouts.

## Cross-repo Rust agent docs

Some agent-doc rules apply equally to all the Rust repos here (`aura-engine`, `imp-rs`, `imp-lab`). Apply those across all of them in the same effort:

- Use durable links such as GitHub URLs, or mirrored wording where a reverse dependency would be wrong. For example, Imp must not point at Aura.
- Don't hardcode sibling checkout paths in product-repo docs.

## Naming

Repos use **kebab-case** (`aura-engine`). Rust crates use **snake_case** (`aura_scheduler`).

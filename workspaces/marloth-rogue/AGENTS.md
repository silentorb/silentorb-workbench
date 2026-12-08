# Marloth Rogue workspace: the Godot game and its generation and utility libraries

Extends the workbench root [`AGENTS.md`](../../AGENTS.md) (container, `scripts/run`, Bash-read rules, lock-step, commits). Paths below are relative to the workbench root. Game, generation and library guidance lives in each repo's own `AGENTS.md` and `docs/`; follow the nearest one when working in it. In particular, the game's `AGENTS.md` holds its conventions (the locked `docs/game/game-design.md`, bug regressions, error handling, LF line endings).

The Marloth design corpus (`../marloth-story`) belongs to the tome workspace; load both for a task that spans the corpus and the game.

## Repos

| Repo | Role |
| --- | --- |
| `../marloth-rogue-godot` | The game: Godot 4.6 project, Rust sim and GDExtension under `native/`, its two toolchain images (`docker/marloth-godot/`, `docker/marloth-godot-windows/`) and the scripts that run inside them |
| `../margen` | Engine-agnostic world generation (Rust `margen_*` crates) plus the `margen-ffi` C ABI; owns the `margen` dev image (`.devcontainer/`) |
| `../margen-godot` | GDExtension that turns margen datasets into Godot entities through the C ABI |
| `../mythic-rs` | Mythic: engine-agnostic Rust game engine layer for 3D first-person ARPGs; margen path-depends on it, and the game's extension build compiles its C ABI, `mythic_ffi` (`include/mythic.h`). It holds the game's simulation (formerly `marloth_sim`, now `mythic_sim` over the gameplay crates `mythic_world`, `mythic_characters`, `mythic_combat`, `mythic_ai`, …) and navigation (`mythic_nav`); more of the core gameplay is expected to follow, since CompuQuest shares it ([direction](../../../mythic-rs/docs/overview.md#direction)) |
| `../mythic-godot` | Mythic's Godot side: a C++ static library of systems (session and step exchange, bodies, physics services, input, navigation, splitscreen, HUD, view model, presentation) that the game's extension compiles in and `MarlothGlobal` composes, plus the playbook automation host (`mythic_automation`, a Cargo path dependency); follow its own `AGENTS.md` / `docs/` |

Cargo and CMake path dependencies are sibling-relative (`../mythic-rs`, `../mythic-godot`, `../margen`, `$MARGEN_GODOT_ROOT/godot-cpp`), and every container mounts the repos at `/opt/<repo>`, so they resolve the same everywhere. Lock-step: a mythic-rs API change reaches margen and the game; a `mythic_ffi` (`mythic.h`) change reaches mythic-godot and the game; a mythic-godot change reaches the game; a margen C ABI change reaches margen-godot and the game.

**Compose, don't extend.** For all code in this workspace: mythic-rs and mythic-godot are libraries of harmonious systems, not frameworks. Push integration to the surface (the game composes the systems and states its own frame and event meanings); avoid heavy abstractions that must be extended to drive core logic and flows; use interfaces sparingly, mainly for heterogeneous lists and fringe cases; prefer composition to overriding. See mythic-godot [docs/design.md](../../../mythic-godot/docs/design.md).

**Unreal reference (opt-in only).** The legacy Unreal project's `Source/` and `Plugins/` are mounted read-only in the agent container (not the inner services) at their host paths, by default `/mnt/e/dev/games/marloth/Source` and `/mnt/e/dev/games/marloth/Plugins` (`UNREAL_MARLOTH_ROOT` in `docker/.env`). Read them **only when the user's task is porting from Unreal**; never browse, search or cite them otherwise.

## Running things

The services are in the workbench compose file under profile `marloth-godot` (`mythic-rs` for mythic-rs's own image, `margen` for the optional margen image); naming a service starts it. They run as root in the agent's plain rootless namespace (`userns_mode: host`, unlike the workbench's keep-id default), so root is you and files they write to the repos stay yours.

| Where | Owns | Example |
| --- | --- | --- |
| `marloth-godot` (inner) | Godot 4.6 at `$GODOT_BIN` + Windows export templates, Rust/CMake, Mesa Dozen (Vulkan over `/dev/dxg`), WSLg, recastnavigation at `$RECAST_ROOT`: Linux natives, `cargo test`, playbooks, Windows export, the editor | `scripts/run -C ../marloth-rogue-godot/native marloth-godot cargo test` |
| `marloth-godot-windows` (inner) | cargo-xwin / clang-cl / Rust `windows-msvc`: margen + marloth Windows DLLs into `addons/*/bin/` | `scripts/marloth-rogue-build-windows` |
| `mythic-rs` (inner) | mythic-rs's own image: stable Rust, clippy, rustfmt | `scripts/run -C ../mythic-rs mythic-rs cargo test` |
| `margen` (inner, optional) | margen's own dev image | `scripts/run -C ../margen margen cargo test` |

```bash
scripts/marloth-rogue-functional-tests          # headless Godot playbooks (extra args → cargo test)
scripts/marloth-rogue-build-windows all         # natives once, then $MARLOTH_WIN_OUT/project and dist
scripts/marloth-rogue-build-windows dist        # marloth.exe + data → $MARLOTH_WIN_OUT/dist
scripts/marloth-rogue-build-windows project     # tree to open in Windows Godot → $MARLOTH_WIN_OUT/project
scripts/run marloth-godot bash -c '"$GODOT_BIN" --path /opt/marloth-rogue-godot --editor --rendering-driver vulkan --rendering-method forward_plus --single-window'   # editor over WSLg
scripts/compose rebuild marloth-godot           # after changing an image's Dockerfile
```

- Run the game's native builds and `cargo test` in `marloth-godot`: mythic-rs's `mythic_nav` needs `RECAST_ROOT`, which only the images provide. The sim's unit tests run in mythic-rs (`scripts/run -C ../mythic-rs mythic-rs cargo test`). The playbooks build the Linux natives only when they're missing, so after native changes rebuild them first (the game's `native/AGENTS.md`).
- `MARLOTH_WIN_OUT` (`docker/.env`, default `/mnt/e/dev/games/marloth-godot`, i.e. `E:\dev\games\marloth-godot`) is a host dir mounted at the same path in the agent and `marloth-godot`; when it's missing, outputs go to the game's `.win-out/`. Sessions may read it. `scripts/container recreate` after changing it or `UNREAL_MARLOTH_ROOT`.
- Godot's `.godot/` cache lives in the `marloth-godot-cache` volume, not on the host tree; the Windows cargo target dir is a volume too, apart from the Linux `target/`.
- **Offline policy:** tool and SDK downloads happen only in the image builds. Scripts never `curl`/`wget` tools at runtime; they fail and ask for an image rebuild instead (the game's `.cursor/rules/offline-container-downloads.mdc`).
- Don't spawn Windows Godot from the Linux containers.
- WSLg and `/dev/dxg` pass from the host through the agent container into `marloth-godot`.

## Plans

Every plan in this workspace has a **Testing** section: what is tested at which layer (unit, Godot playbook, manual), what is out of scope for automated tests, and a short regression run note. Doc-only and config-only plans still get a short one.

## Plan verification

| Repo | Full verify (via `scripts/run`) | Dependents |
| --- | --- | --- |
| `marloth-rogue-godot` | `marloth-godot`: `cargo test` in `native/`, then `scripts/marloth-rogue-functional-tests` | — |
| `margen` | `marloth-godot`: `cargo test` | margen-godot, marloth-rogue-godot |
| `margen-godot` | `marloth-godot`: `./scripts/build.sh` | marloth-rogue-godot |
| `mythic-rs` | `mythic-rs`: `cargo test` and `cargo clippy --all-targets` | margen, mythic-godot, marloth-rogue-godot (each verified in `marloth-godot`; changes to the gameplay crates, `mythic_nav` or `mythic_ffi` run the game's full verify and Windows build gate) |
| `mythic-godot` | `marloth-godot`: `cargo test` and `cargo clippy --all-targets` (its C++ builds only inside a game's extension) | marloth-rogue-godot (full verify, after a native rebuild, and the Windows build gate) |

None of these repos has CI workflows.

**Windows build gate:** after full verification and before asking to commit, run `scripts/marloth-rogue-build-windows all` so `$MARLOTH_WIN_OUT/project` and `dist` are current. Skip it only when a change can't affect runtime or Windows outputs (docs, rules or comments only), and say so in the plan.

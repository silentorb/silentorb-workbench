# CompuQuest workspace: the Godot game, ported from Marloth Rogue and the Kotlin original

Extends the workbench root [`AGENTS.md`](../../AGENTS.md) (container, `scripts/run`, Bash-read rules, lock-step, commits). Paths below are relative to the workbench root. Game guidance lives in each repo's own `AGENTS.md` and `docs/` once they exist; follow the nearest one when working in it.

CompuQuest is a satirical first-person, real-time RPG with simple graphics and a small, dense, hand-built world (the Kotlin repo's `docs/compuquest-design.md`). It has the same core gameplay as Marloth Rogue; the two games differ mainly in setting and content. That shared core is moving into `mythic-rs`, which is growing into a high-level engine layer for 3D first-person ARPGs ([direction](../../../mythic-rs/docs/overview.md#direction)).

## Repos

| Repo | Role |
| --- | --- |
| `../compuquest-godot` | CompuQuest, the Godot game: where all new work goes. Mounted read-write |
| `../marloth-rogue-godot` | **Code source.** Godot 4.6 project with a Rust sim and GDExtension under `native/`, its toolchain images, functional playbooks and conventions (its `AGENTS.md`, `docs/`). Port from it |
| `../compuquest-kotlin` | **Design and content source.** The original: a Godot 3.4.2 project (`godot/`) with game code in Kotlin through godot-kotlin-jvm 0.3.3 (`compuquest/src/`), design docs in `docs/`, source assets in `resources/`. Mounted **read-only** |
| `../mythic-rs` | **Shared core.** The ARPG engine layer both games build on; its feature contracts are in `docs/features/` (read those before porting a system). Editable here when CompuQuest work moves core gameplay into it |
| `../mythic-godot` | **Shared Godot layer.** A C++ library of Godot-side systems (session and step exchange, bodies, physics services, input, navigation, splitscreen, HUD, view model, presentation) plus the playbook automation host. CompuQuest's extension compiles it in and writes its own composition, using Marloth Rogue's `MarlothGlobal` as the reference; its contracts are in `docs/`. Editable here when CompuQuest work moves Godot plumbing into it |

**Porting sources.** Read `marloth-rogue-godot` for code, structure, tooling and tests, and `compuquest-kotlin` for CompuQuest's design, behaviour, scenes and assets. Marloth Rogue changes only as part of moving its core into `mythic-rs` (below); any other change it needs is marloth-rogue workspace work. The Kotlin repo can't be changed at all (read-only mount) and its toolchain isn't in any image, so never try to build or run it. Its Godot 3 scenes and resources need upgrading, and its Kotlin code rewriting, on the way in.

**Move the core, don't copy it.** Core gameplay that CompuQuest needs from Marloth Rogue goes into `mythic-rs` as genre-level crates, and both games then depend on it; CompuQuest keeps only its setting, content and game-specific glue. Godot-side plumbing (the session and step exchange, bodies, input, splitscreen, HUD, presentation, automation) already lives in `mythic-godot`; CompuQuest links it rather than porting Marloth's old glue, and moves any further shared Godot plumbing there. Copy Marloth code straight into CompuQuest only for what is genuinely game-specific: its composition (Marloth's `MarlothGlobal` is the model), scenes and content. Moving code out of Marloth Rogue changes that game too, so such plans load the marloth-rogue workspace and verify it. A mythic-rs API change reaches margen, mythic-godot, Marloth Rogue and (once it depends on it) CompuQuest in the same change; a mythic-godot change reaches both games.

**Compose, don't extend.** For all code in this workspace: mythic-rs and mythic-godot are libraries of harmonious systems, not frameworks. Push integration to the surface (the game composes the systems and states its own frame and event meanings); avoid heavy abstractions that must be extended to drive core logic and flows; use interfaces sparingly, mainly for heterogeneous lists and fringe cases; prefer composition to overriding. See mythic-godot [docs/design.md](../../../mythic-godot/docs/design.md).

## Running things

No service exists yet: `compuquest-godot` has no project. When it does, give it its own image owned by the repo, started from Marloth Rogue's (`docker/compuquest-godot/` from `marloth-rogue-godot/docker/marloth-godot/`, image `localhost/compuquest-godot:local`, plus a Windows cross-compile image if it ships Windows builds), and a `compuquest-godot` service under profile `compuquest` in `docker/compose.yml` following the `marloth-godot` service (WSLg and `/dev/dxg` for the editor, `userns_mode: host` while the image runs as root, a `.godot` cache volume, and the `mythic-rs` / `mythic-godot` mounts the game's extension build needs). Add workbench wrappers like the `marloth-rogue-*` scripts as they're needed. Don't run CompuQuest in the Marloth images; the games keep separate toolchains. Then fill in the runners and the verify matrix below.

Marloth Rogue's offline policy carries over: tool and SDK downloads happen only in image builds, never in scripts at runtime.

## Plans

Every plan in this workspace has a **Testing** section: what is tested at which layer (unit, Godot playbook, manual), what is out of scope for automated tests, and a short regression run note. Doc-only and config-only plans still get a short one. Porting plans also name what they port from (Marloth Rogue files, Kotlin files or design docs).

## Plan verification

| Repo | Full verify | Dependents |
| --- | --- | --- |
| `compuquest-godot` | To be defined with its image (likely `cargo test` in `native/` plus Godot playbooks, as in Marloth Rogue); until then, describe in the plan what was checked | — |
| `mythic-rs` | `mythic-rs`: `cargo test` and `cargo clippy --all-targets` (its own image) | margen, mythic-godot, marloth-rogue-godot, and compuquest-godot once it depends on it |
| `mythic-godot` | `marloth-godot`: `cargo test` and `cargo clippy --all-targets` (its C++ builds only inside a game's extension) | marloth-rogue-godot (as in the marloth-rogue workspace), and compuquest-godot once it depends on it |
| `marloth-rogue-godot` | When core moves out of it: as in the marloth-rogue workspace (`cargo test` in `native/`, the functional tests, the Windows build gate) | — |
| `compuquest-kotlin` | — (read-only) | — |

No CI workflows yet.

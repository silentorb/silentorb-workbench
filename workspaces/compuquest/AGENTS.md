# CompuQuest workspace: the Godot game, ported from Marloth Rogue and the Kotlin original

Extends the workbench root [`AGENTS.md`](../../AGENTS.md) (container, `scripts/run`, Bash-read rules, lock-step, commits). Paths below are relative to the workbench root. Game guidance lives in each repo's own `AGENTS.md` and `docs/` once they exist; follow the nearest one when working in it.

CompuQuest is a satirical first-person, real-time RPG with simple graphics and a small, dense, hand-built world (the Kotlin repo's `docs/compuquest-design.md`). Technically it is a game in the same mould as Marloth Rogue, and most of its code is ported from Marloth Rogue.

## Repos

| Repo | Role |
| --- | --- |
| `../compuquest-godot` | CompuQuest, the Godot game: where all new work goes. Mounted read-write |
| `../marloth-rogue-godot` | **Code source.** Godot 4.6 project with a Rust sim and GDExtension under `native/`, its toolchain images, functional playbooks and conventions (its `AGENTS.md`, `docs/`). Port from it |
| `../compuquest-kotlin` | **Design and content source.** The original: a Godot 3.4.2 project (`godot/`) with game code in Kotlin through godot-kotlin-jvm 0.3.3 (`compuquest/src/`), design docs in `docs/`, source assets in `resources/`. Mounted **read-only** |
| `../mythic-rs` | Engine-agnostic Rust game utilities that Marloth Rogue's sim path-depends on; CompuQuest may share it |

**Porting sources are read, not changed.** In this workspace, read `marloth-rogue-godot` for code, structure, tooling and tests, and `compuquest-kotlin` for CompuQuest's design, behaviour, scenes and assets. Copy what a port needs into `compuquest-godot` and adapt it there. Don't edit Marloth Rogue as part of CompuQuest work; a change it needs is marloth-rogue workspace work (load that workspace too). The Kotlin repo can't be changed at all (read-only mount) and its toolchain isn't in any image, so never try to build or run it. Its Godot 3 scenes and resources need upgrading, and its Kotlin code rewriting, on the way in.

**Shared code.** Where the same engine-agnostic code would otherwise be copied into both games, prefer moving it into `mythic-rs` and depending on it from both (propose it in the plan first). Once CompuQuest path-depends on mythic-rs, a mythic-rs API change reaches margen, Marloth Rogue and CompuQuest in the same change.

## Running things

No service exists yet: `compuquest-godot` has no project. When it does, give it its own image owned by the repo, started from Marloth Rogue's (`docker/compuquest-godot/` from `marloth-rogue-godot/docker/marloth-godot/`, image `localhost/compuquest-godot:local`, plus a Windows cross-compile image if it ships Windows builds), and a `compuquest-godot` service under profile `compuquest` in `docker/compose.yml` following the `marloth-godot` service (WSLg and `/dev/dxg` for the editor, `userns_mode: host` while the image runs as root, a `.godot` cache volume). Add workbench wrappers like the `marloth-rogue-*` scripts as they're needed. Don't run CompuQuest in the Marloth images; the games keep separate toolchains. Then fill in the runners and the verify matrix below.

Marloth Rogue's offline policy carries over: tool and SDK downloads happen only in image builds, never in scripts at runtime.

## Plans

Every plan in this workspace has a **Testing** section: what is tested at which layer (unit, Godot playbook, manual), what is out of scope for automated tests, and a short regression run note. Doc-only and config-only plans still get a short one. Porting plans also name what they port from (Marloth Rogue files, Kotlin files or design docs).

## Plan verification

| Repo | Full verify | Dependents |
| --- | --- | --- |
| `compuquest-godot` | To be defined with its image (likely `cargo test` in `native/` plus Godot playbooks, as in Marloth Rogue); until then, describe in the plan what was checked | — |
| `mythic-rs` | As in the marloth-rogue workspace | margen, marloth-rogue-godot, and compuquest-godot once it depends on it |
| `marloth-rogue-godot`, `compuquest-kotlin` | — (sources, not changed here) | — |

No CI workflows yet.

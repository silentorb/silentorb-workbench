# Source from other scripts: source "$(dirname "${BASH_SOURCE[0]}")/lib/paths.sh"
# Sibling repos live next to this workbench on the host (../<repo>) and at
# /opt/<repo> in the agent container (scripts/container) and its inner services, where every
# script runs. Sibling-relative paths (../imp-rs) resolve the same everywhere.
WORKBENCH_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
CONTAINER_ROOT=/opt

# True inside the agent container (set by docker/agent/Dockerfile).
in_agent_container() { [[ "${SILENTORB_AGENT:-}" == 1 ]]; }

if in_agent_container; then
  DEV_ROOT="${DEV_ROOT:-${CONTAINER_ROOT}}"
else
  DEV_ROOT="${DEV_ROOT:-$(cd "${WORKBENCH_ROOT}/.." && pwd)}"
fi
COMPOSE_PROJECT="${COMPOSE_PROJECT:-silentorb-workbench}"
COMPOSE_FILE="${WORKBENCH_ROOT}/docker/compose.yml"

TOME="${TOME:-${DEV_ROOT}/tome}"
MARLOTH="${MARLOTH:-${DEV_ROOT}/marloth-story}"
SILENTORB="${SILENTORB:-${DEV_ROOT}/silentorb-web}"
SILENTORB_AGENTS="${SILENTORB_AGENTS:-${DEV_ROOT}/silentorb-agents}"
TRANSLUCENCE="${TRANSLUCENCE:-${DEV_ROOT}/translucence}"
IMP_TS="${IMP_TS:-${DEV_ROOT}/imp-ts}"
IMP_SPEC="${IMP_SPEC:-${DEV_ROOT}/imp-spec}"
TOME_SPEC="${TOME_SPEC:-${DEV_ROOT}/tome-spec}"
IMP_RS="${IMP_RS:-${DEV_ROOT}/imp-rs}"
IMP_CYPHER="${IMP_CYPHER:-${DEV_ROOT}/imp-cypher}"
IMP_GRAPH_VIEW="${IMP_GRAPH_VIEW:-${DEV_ROOT}/imp-graph-view}"
TOME_NEO4J="${TOME_NEO4J:-${DEV_ROOT}/tome-neo4j}"
TOME_POSTGRES="${TOME_POSTGRES:-${DEV_ROOT}/tome-postgres}"
TOME_RUST_SERVER="${TOME_RUST_SERVER:-${DEV_ROOT}/tome-rust-server}"
MIR="${MIR:-${DEV_ROOT}/mir}"
AURA_ENGINE="${AURA_ENGINE:-${DEV_ROOT}/aura-engine}"
AURA_EDITOR="${AURA_EDITOR:-${DEV_ROOT}/aura-editor}"
IMP_LAB="${IMP_LAB:-${DEV_ROOT}/imp-lab}"
# Marloth Rogue (Godot game) and its libraries.
MARLOTH_ROGUE_GODOT="${MARLOTH_ROGUE_GODOT:-${DEV_ROOT}/marloth-rogue-godot}"
MARGEN="${MARGEN:-${DEV_ROOT}/margen}"
MARGEN_GODOT="${MARGEN_GODOT:-${DEV_ROOT}/margen-godot}"
MYTHIC_RS="${MYTHIC_RS:-${DEV_ROOT}/mythic-rs}"
MYTHIC_GODOT="${MYTHIC_GODOT:-${DEV_ROOT}/mythic-godot}"
# CompuQuest (Godot); the Kotlin original is mounted read-only.
COMPUQUEST_GODOT="${COMPUQUEST_GODOT:-${DEV_ROOT}/compuquest-godot}"
COMPUQUEST_KOTLIN="${COMPUQUEST_KOTLIN:-${DEV_ROOT}/compuquest-kotlin}"
# Base image of imp-lab and editor-windows (see docker/compose.yml, profile aura).
ENGINE_IMAGE=localhost/aura-engine-dev:local

# Host path -> agent-container path (~/dev/<repo>/x -> /opt/<repo>/x); prints
# nothing for paths outside DEV_ROOT.
to_container_path() {
  case "$1/" in
    "$DEV_ROOT"/*) local rel="${1#"$DEV_ROOT"}"; printf '%s\n' "${CONTAINER_ROOT}${rel%/}" ;;
  esac
}

# Every workbench script calls this first: on the host it re-execs the script inside
# the agent container (starting it if needed), keeping the caller's working directory.
#   in_agent "$0" "$@"
in_agent() {
  in_agent_container && return 0
  local self="$1"
  shift
  local workdir
  workdir="$(to_container_path "$PWD")"
  exec "${WORKBENCH_ROOT}/scripts/container" exec ${workdir:+-w "$workdir"} \
    bash "${CONTAINER_ROOT}/silentorb-workbench/scripts/$(basename "$self")" "$@"
}

# Agent only: build the aura engine image if it's missing, so imp-lab / editor-windows can
# build FROM it (the classic builder on the Podman API has no additional_contexts).
ensure_engine_image() {
  podman image exists "$ENGINE_IMAGE" && return 0
  echo "Building the aura engine base image ($ENGINE_IMAGE)..." >&2
  docker-compose -p "$COMPOSE_PROJECT" -f "$COMPOSE_FILE" --profile aura build engine
}

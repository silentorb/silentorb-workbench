# Source from other scripts: source "$(dirname "${BASH_SOURCE[0]}")/lib/paths.sh"
# Sibling repos live next to this workbench on the host (../<repo>) and at
# /workspaces/<repo> inside Compose containers.
WORKBENCH_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
if [[ -f /.dockerenv ]]; then
  DEV_ROOT="${DEV_ROOT:-/workspaces}"
else
  DEV_ROOT="${DEV_ROOT:-$(cd "${WORKBENCH_ROOT}/.." && pwd)}"
fi
CONTAINER_ROOT=/workspaces
COMPOSE_PROJECT="${COMPOSE_PROJECT:-silentorb-workbench_devcontainer}"
COMPOSE_FILE="${WORKBENCH_ROOT}/.devcontainer/docker-compose.yml"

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

# Bun-based scripts call this first: on the host they re-exec themselves inside the
# on-demand `tools` service (Bun 1.3.13), keeping the caller's working directory.
#   in_tools "$0" "$@"
in_tools() {
  [[ -f /.dockerenv ]] && return 0
  local self="$1"
  shift
  exec "${WORKBENCH_ROOT}/scripts/run" tools bash \
    "${CONTAINER_ROOT}/silentorb-workbench/scripts/$(basename "$self")" "$@"
}

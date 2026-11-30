#!/usr/bin/env bash
set -euo pipefail

# Start the Tome editor/API with Marloth + Translucence + Silent Orb (all read/write)
# via the inner Compose `tome` service (nested under the agent container). Any cwd,
# host or agent container.
#   scripts/tome.sh [-d]

# shellcheck source=lib/paths.sh
source "$(dirname "$0")/lib/paths.sh"
in_agent "$0" "$@"  # host: re-exec in the agent container

missing=0
for check in "$TOME/packages/tome-db" "$MARLOTH/content" "$TRANSLUCENCE/content" "$SILENTORB/content" "$IMP_TS"; do
  if [[ ! -e "$check" ]]; then
    echo "not found: $check" >&2
    missing=1
  fi
done
if [[ "$missing" -ne 0 ]]; then
  echo "Clone tome, marloth-story, translucence, silentorb-web and imp-ts next to this workbench." >&2
  exit 1
fi

DETACHED=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    -d) DETACHED=(-d); shift ;;
    -h | --help)
      echo "Usage: $0 [-d]  Start Tome with Marloth + Translucence + Silent Orb (read/write); -d detached." >&2
      exit 0
      ;;
    *) echo "Unknown option: $1 (try -h)" >&2; exit 1 ;;
  esac
done

echo "Starting Tome (Marloth + Translucence + Silent Orb, read/write)..."
echo "  Compose project → $COMPOSE_PROJECT"
echo "  Editor → http://127.0.0.1:5173"
echo "  API    → http://127.0.0.1:3847"
echo

exec env \
  TOME_CORPORA="marloth=${CONTAINER_ROOT}/marloth-story/content,translucence=${CONTAINER_ROOT}/translucence/content,silentorb-web=${CONTAINER_ROOT}/silentorb-web/content" \
  TOME_DB_PATH="${CONTAINER_ROOT}/tome/data/tome-session.sqlite" \
  "$WORKBENCH_ROOT/scripts/compose" up "${DETACHED[@]}" tome

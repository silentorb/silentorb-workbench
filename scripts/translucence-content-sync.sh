#!/usr/bin/env bash
set -euo pipefail

# shellcheck source=lib/paths.sh
source "$(dirname "$0")/lib/paths.sh"
in_tools "$0" "$@"  # host: re-exec in the `tools` service

if [[ ! -d "${TRANSLUCENCE}/content" ]]; then
  echo "translucence content not found at ${TRANSLUCENCE}/content" >&2
  exit 1
fi

export TOME_CONTENT_PATH="${TRANSLUCENCE}/content"
export TOME_DB_PATH="${TRANSLUCENCE}/data/tome.sqlite"

exec bash "${TOME}/scripts/content-sync.sh"

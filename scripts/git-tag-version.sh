#!/usr/bin/env bash
set -euo pipefail

# shellcheck source=lib/paths.sh
source "$(dirname "$0")/lib/paths.sh"
in_agent "$0" "$@"  # host: re-exec in the agent container

export IMP_TS TOME
exec bun "${WORKBENCH_ROOT}/scripts/git-tag-version.ts" "$@"

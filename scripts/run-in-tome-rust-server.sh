#!/usr/bin/env bash
set -euo pipefail

# Run a command in a one-off tome-rust-server dev container (inner Compose service,
# profile `rust`), in the tome-rust-server repo.
#   scripts/run-in-tome-rust-server.sh cargo test
#   scripts/run-in-tome-rust-server.sh bash scripts/check.sh
# shellcheck source=lib/paths.sh
source "$(dirname "$0")/lib/paths.sh"
in_agent "$0" "$@"  # host: re-exec in the agent container
exec "$WORKBENCH_ROOT/scripts/compose" --profile rust run --rm --no-deps -T tome-rust-server "$@"

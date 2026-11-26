#!/usr/bin/env bash
set -euo pipefail

# Run a command in the tome-rust-server dev container (Compose service, profile `rust`).
#   scripts/run-in-tome-rust-server.sh cargo test
#   scripts/run-in-tome-rust-server.sh bash scripts/check.sh
# Inside a devcontainer with tome-rust-server mounted, runs in place instead.
# shellcheck source=lib/paths.sh
source "$(dirname "$0")/lib/paths.sh"
if [[ -f /.dockerenv ]]; then
  cd "$TOME_RUST_SERVER"
  exec "$@"
fi
exec "$WORKBENCH_ROOT/scripts/compose" --profile rust run --rm --no-deps -T tome-rust-server "$@"

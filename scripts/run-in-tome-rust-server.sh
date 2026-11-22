#!/usr/bin/env bash
set -euo pipefail

# Run a command in the tome-rust-server dev container (Compose service, profile `rust`).
#   scripts/run-in-tome-rust-server.sh cargo test
#   scripts/run-in-tome-rust-server.sh bash scripts/check.sh
# Inside a devcontainer with tome-rust-server mounted, runs in place instead.
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
if [[ -f /.dockerenv ]]; then
  # shellcheck source=mnt-paths.sh
  source "$(dirname "$0")/mnt-paths.sh"
  cd "${TOME_RUST_SERVER:-${MNT}/tome-rust-server}"
  exec "$@"
fi
export TOME_RUST_SERVER_REPO="${TOME_RUST_SERVER_REPO:-$(cd "$ROOT/../tome-rust-server" && pwd)}"
export IMP_RS_REPO="${IMP_RS_REPO:-$(cd "$ROOT/../imp-rs" && pwd)}"
exec docker compose -p "${COMPOSE_PROJECT:-silentorb-workbench_devcontainer}" \
  -f "$ROOT/.devcontainer/docker-compose.yml" --profile rust run --rm --no-deps -T tome-rust-server "$@"

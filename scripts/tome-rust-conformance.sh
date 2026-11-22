#!/usr/bin/env bash
set -euo pipefail

# TS ↔ Rust Tome lock-step conformance.
#
#   scripts/tome-rust-conformance.sh record   # TS tome records goldens into tome-rust-server/golden/
#   scripts/tome-rust-conformance.sh check    # Rust conformance tests compare against goldens
#   scripts/tome-rust-conformance.sh          # record, then check
#
# `record` runs a one-off container of the Compose `tome` service (TS reference) with the
# tome-rust-server repo mounted, serving each fixture from a scratch copy. `check` runs the
# tome-rust-server dev container (cargo). Run from the WSL host; any cwd.
if [[ -f /.dockerenv ]]; then
  echo "Run scripts/tome-rust-conformance.sh from the WSL host, not inside a devcontainer." >&2
  exit 1
fi

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
COMPOSE_FILE="$ROOT/.devcontainer/docker-compose.yml"
PROJECT="${COMPOSE_PROJECT:-silentorb-workbench_devcontainer}"
MNT_CONTAINER="/workspaces/silentorb-workbench/.mnt"
export TOME_REPO="${TOME_REPO:-$(cd "$ROOT/../tome" && pwd)}"
export TOME_RUST_SERVER_REPO="${TOME_RUST_SERVER_REPO:-$(cd "$ROOT/../tome-rust-server" && pwd)}"
export IMP_RS_REPO="${IMP_RS_REPO:-$(cd "$ROOT/../imp-rs" && pwd)}"

compose() {
  docker compose -p "$PROJECT" -f "$COMPOSE_FILE" "$@"
}

record() {
  echo "[conformance] recording TS goldens (tome: $TOME_REPO)"
  compose run --rm --no-deps -T \
    -e TRS="$MNT_CONTAINER/tome-rust-server" \
    -e TOME="$MNT_CONTAINER/tome" \
    tome bash "$MNT_CONTAINER/tome-rust-server/scripts/conformance/record-in-tome.sh"
  git -C "$TOME_RUST_SERVER_REPO" status --short -- golden || true
}

check() {
  echo "[conformance] running Rust conformance tests"
  compose --profile rust run --rm --no-deps -T tome-rust-server \
    cargo test -p tome_http --test conformance
}

case "${1:-all}" in
  record) record ;;
  check) check ;;
  all) record; check ;;
  *) echo "usage: $0 [record|check|all]" >&2; exit 2 ;;
esac

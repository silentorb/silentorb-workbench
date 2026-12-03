#!/usr/bin/env bash
# Build Imp Lab for Windows via the on-demand editor-windows service.
# Writes to AURA_EDITOR_WIN_OUT (a host dir in docker/.env, mounted by scripts/container; see
# docker/.env.example), else .win-out/, in one of two layouts:
#   single  (default) imp-lab.exe plus the Aura pack, copied over the previous export. Fails
#           while Imp Lab runs there (Windows locks the exe and the pack dlls).
#   builds  each build in its own builds/<id>/ folder, current.json naming the newest, and a
#           launcher as imp-lab.exe. Works while Imp Lab runs; the running app switches to the
#           new build when idle (imp-lab docs/features/build-handoff.md).
# Layout: --layout single|builds, else AURA_EDITOR_WIN_LAYOUT in docker/.env, else single.
# Requires WebView2 on the Windows host (Edge).
# Runs in the agent container; from the host it re-execs itself there.
set -euo pipefail
# shellcheck source=lib/paths.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/paths.sh"
in_agent "$0" "$@"

usage() {
  echo "usage: $(basename "$0") [--layout single|builds]" >&2
  exit 2
}

layout=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --layout) [[ $# -ge 2 ]] || usage; layout="$2"; shift 2 ;;
    --layout=*) layout="${1#--layout=}"; shift ;;
    *) usage ;;
  esac
done
if [[ -z "$layout" ]]; then
  env_file="$WORKBENCH_ROOT/docker/.env"
  if [[ -f "$env_file" ]]; then
    layout="$(grep -E '^AURA_EDITOR_WIN_LAYOUT=' "$env_file" | tail -n1 | cut -d= -f2- || true)"
    layout="${layout%\"}"; layout="${layout#\"}"
  fi
fi
layout="${layout:-single}"
case "$layout" in
  single|builds) ;;
  *) echo "error: unknown layout '$layout' (single or builds)" >&2; exit 2 ;;
esac

mkdir -p "$WORKBENCH_ROOT/.win-out"
compose=(docker-compose -p "$COMPOSE_PROJECT" -f "$COMPOSE_FILE")

ensure_engine_image
echo "Building editor-windows image (cargo-xwin / MSVC + Bun)..."
"${compose[@]}" build editor-windows

echo "Running Imp Lab Windows cross-compile (layout: $layout)..."
"${compose[@]}" run --rm --no-deps -T -e "AURA_EDITOR_WIN_LAYOUT=$layout" editor-windows \
  bash /opt/silentorb-workbench/scripts/build-imp-lab-windows.sh

# Verifying a flaky host mount (e.g. /mnt/e) can hang; bound the check.
VERIFY_TIMEOUT_SECS="${AURA_EDITOR_WIN_VERIFY_TIMEOUT_SECS:-30}"
if [[ "$layout" == builds ]]; then
  verify=(bash -c 'cat /out/current.json && ls -l --full-time /out/imp-lab.exe /out/builds')
  verified="/out/current.json and /out/builds"
else
  verify=(ls -l --full-time /out/imp-lab.exe)
  verified="/out/imp-lab.exe"
fi
if ! timeout "$VERIFY_TIMEOUT_SECS" "${compose[@]}" run --rm --no-deps -T --entrypoint "${verify[0]}" \
  editor-windows "${verify[@]:1}"; then
  echo "warning: could not list $verified within ${VERIFY_TIMEOUT_SECS}s" >&2
  echo "warning: build may have written a fallback under the workbench .win-out" >&2
fi

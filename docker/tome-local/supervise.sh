#!/usr/bin/env bash
# Entrypoint of the local Tome container (scripts/tome). Runs the editor + API from the
# published build that /builds/current.json names, and switches to each newly published
# build by itself: stop the server, start the new build, wait until it's healthy. A build
# that doesn't come up healthy is abandoned and the last good one is restarted.
# Writes /builds/running.json (the build being served, plus the last failed one).
set -uo pipefail

BUILDS=/builds
POLL_SECS=5
HEALTH_TIMEOUT_SECS="${TOME_HEALTH_TIMEOUT_SECS:-300}"
API=http://127.0.0.1:3847

log() { echo "[tome-supervise] $*" >&2; }

current_build() {
  [[ -f "$BUILDS/current.json" ]] || return 0
  sed -n 's/^ *"build": *"\([^"]*\)".*/\1/p' "$BUILDS/current.json" | head -n1
}

child=""
serving=""
last_good=""
failed=""

write_running() {
  local tmp="$BUILDS/.running.json.tmp"
  printf '{\n  "build": "%s",\n  "since": "%s",\n  "failed": "%s"\n}\n' \
    "$serving" "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$failed" >"$tmp" && mv -f "$tmp" "$BUILDS/running.json"
}

stop_server() {
  [[ -n "$child" ]] || return 0
  kill -TERM -- "-$child" 2>/dev/null
  for _ in $(seq 1 20); do
    kill -0 "$child" 2>/dev/null || break
    sleep 0.5
  done
  kill -KILL -- "-$child" 2>/dev/null
  wait "$child" 2>/dev/null
  child=""
}

start_server() {
  local build="$1" root="$BUILDS/builds/$1/tome"
  if [[ ! -d "$root" ]]; then
    log "build $build is missing ($root)"
    return 1
  fi
  log "starting build $build"
  # Own process group, so stopping it takes the API, Vite and their children with it.
  (cd "$root" && NODE_PATH="$root/node_modules" exec setsid bun run editor:dev) &
  child=$!
}

healthy() {
  local deadline=$((SECONDS + HEALTH_TIMEOUT_SECS))
  while ((SECONDS < deadline)); do
    kill -0 "$child" 2>/dev/null || return 1
    local health
    health="$(curl -fsS -m 5 "$API/api/health" 2>/dev/null || true)"
    # Dormant: extensions failed to load; it won't become healthy by waiting.
    if [[ "$health" == *'"dormant"'* ]]; then
      log "build is dormant: ${health}"
      return 1
    fi
    if [[ "$health" == *'"ready":true'* ]] \
      && [[ "$(curl -s -m 30 -o /dev/null -w '%{http_code}' "$API/api/extensions")" == 200 ]]; then
      return 0
    fi
    sleep 2
  done
  return 1
}

# Serve a build; on failure fall back to the last good one.
switch_to() {
  local build="$1"
  stop_server
  if start_server "$build" && healthy; then
    serving="$build"
    last_good="$build"
    log "serving build $build"
    write_running
    return 0
  fi
  log "build $build did not become healthy (dormant, exited, or not ready within ${HEALTH_TIMEOUT_SECS}s)"
  failed="$build"
  stop_server
  if [[ -n "$last_good" && "$last_good" != "$build" ]] && start_server "$last_good" && healthy; then
    serving="$last_good"
    log "back on build $last_good"
  else
    serving=""
  fi
  write_running
}

trap 'stop_server; exit 0' TERM INT

while true; do
  want="$(current_build)"
  if [[ -z "$want" ]]; then
    log "no build published yet (run scripts/tome publish); waiting"
  elif [[ "$want" != "$serving" && "$want" != "$failed" ]]; then
    switch_to "$want"
  elif [[ -n "$serving" ]] && ! kill -0 "$child" 2>/dev/null; then
    log "server exited; restarting build $serving"
    child=""
    switch_to "$serving"
  fi
  sleep "$POLL_SECS" &
  wait $! 2>/dev/null
done

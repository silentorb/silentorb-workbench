# Shared by scripts/tome (host) and scripts/tome-publish (agent): the local Tome
# server's build folder, runtime image and their helpers. Source after paths.sh.
#
# .tome-local/                 (workbench, gitignored; /builds in the local container)
#   builds/<id>/{tome,imp-ts,imp-graph-view}   published builds, deps installed
#   current.json                  newest published build (written by tome-publish)
#   running.json                  build the local server runs (written by its supervisor)
TOME_LOCAL_DIR="${WORKBENCH_ROOT}/.tome-local"
TOME_RUNTIME_IMAGE=localhost/tome-base:local
TOME_RUNTIME_LABEL=silentorb.runtime-fingerprint
# Callers may replace this (scripts/tome adds --cgroup-manager=cgroupfs on the host).
PODMAN=("${PODMAN[@]:-podman}")

# Fingerprint of everything the runtime image is built from, in a tome tree.
tome_runtime_fingerprint() {
  local tome_root="$1"
  cat "${tome_root}/docker/Dockerfile.base" "${tome_root}/docker/install-runtime.sh" \
    | sha256sum | cut -c1-16
}

# Build the runtime image from a tome tree unless it already has this fingerprint.
#   tome_ensure_runtime_image <tome_root> <fingerprint>
tome_ensure_runtime_image() {
  local tome_root="$1" fingerprint="$2" current
  current="$("${PODMAN[@]}" image inspect --format "{{index .Labels \"${TOME_RUNTIME_LABEL}\"}}" \
    "$TOME_RUNTIME_IMAGE" 2>/dev/null || true)"
  [[ "$current" == "$fingerprint" ]] && return 0
  echo "Building the Tome runtime image ($TOME_RUNTIME_IMAGE)..." >&2
  "${PODMAN[@]}" build --label "${TOME_RUNTIME_LABEL}=${fingerprint}" -t "$TOME_RUNTIME_IMAGE" \
    -f "${tome_root}/docker/Dockerfile.base" "$tome_root" >&2
}

# Print a top-level string field of a small JSON file (no jq needed); nothing if absent.
tome_json_field() {
  local file="$1" key="$2"
  [[ -f "$file" ]] || return 0
  sed -n "s/^ *\"${key}\": *\"\([^\"]*\)\".*/\1/p" "$file" | head -n1
}

#!/usr/bin/env bash
# Run a repo's CI pipeline locally: the same scripts its GitHub workflow runs,
# with cross-repo dependencies taken from the sibling working trees instead of
# GitHub / GHCR. This is the one local build for these pipelines.
set -euo pipefail

# shellcheck source=lib/paths.sh
source "$(dirname "$0")/lib/paths.sh"
in_agent "$0" "$@"  # host: re-exec in the agent container

LOCAL_IMAGE="${TOME_LOCAL_IMAGE:-ghcr.io/silentorb/tome:local}"

usage() {
  cat <<EOF
Usage: ci-local.sh <pipeline> [--no-upstream | --published]

Pipelines:
  tome            Build the release image from ../tome, ../imp-ts and ../imp-graph-view
                  (docker/build-release.sh), then validate it offline: ensure-deps and
                  the full test suite (docker/validate-release.sh). Heavy.
  marloth-story   Build the site in a tome image (scripts/ci-build-static-site.sh).
  silentorb-web   Same, for silentorb-web.

Site options:
  (default)       Rebuild ${LOCAL_IMAGE} from the sibling trees first (no test
                  suite; source-only changes reuse the cached install), then build the site in it.
  --no-upstream   Reuse the existing ${LOCAL_IMAGE}.
  --published     Use the image pinned by the site's Dockerfile, pulled from GHCR (exact CI).

Runs in the agent container (docker = nested Podman), one step at a time; a failing
step stops the chain.
EOF
}

require_docker() {
  if ! command -v docker >/dev/null 2>&1; then
    echo "docker not found on PATH (podman-docker in the agent image)." >&2
    exit 1
  fi
}

build_tome_image() {
  IMAGE_TAG="${LOCAL_IMAGE}" bash "${TOME}/docker/build-release.sh"
}

run_site() {
  local repo_dir="$1"
  local mode="$2"
  case "${mode}" in
    "")
      build_tome_image
      TOME_IMAGE="${LOCAL_IMAGE}" bash "${repo_dir}/scripts/ci-build-static-site.sh"
      ;;
    --no-upstream)
      if ! docker image inspect "${LOCAL_IMAGE}" >/dev/null 2>&1; then
        echo "${LOCAL_IMAGE} not found; run: scripts/ci-local.sh tome" >&2
        exit 1
      fi
      TOME_IMAGE="${LOCAL_IMAGE}" bash "${repo_dir}/scripts/ci-build-static-site.sh"
      ;;
    --published)
      env -u TOME_IMAGE bash "${repo_dir}/scripts/ci-build-static-site.sh"
      ;;
    *)
      echo "Unknown option: ${mode}" >&2
      usage >&2
      exit 1
      ;;
  esac
}

pipeline="${1:-}"
mode="${2:-}"

case "${pipeline}" in
  -h | --help | "")
    usage
    [[ -n "${pipeline}" ]] || exit 1
    exit 0
    ;;
  tome)
    if [[ -n "${mode}" ]]; then
      echo "tome takes no options" >&2
      exit 1
    fi
    require_docker
    build_tome_image
    bash "${TOME}/docker/validate-release.sh" "${LOCAL_IMAGE}"
    ;;
  marloth-story)
    require_docker
    run_site "${MARLOTH}" "${mode}"
    ;;
  silentorb-web)
    require_docker
    run_site "${SILENTORB}" "${mode}"
    ;;
  *)
    echo "Unknown pipeline: ${pipeline}" >&2
    usage >&2
    exit 1
    ;;
esac

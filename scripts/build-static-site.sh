#!/usr/bin/env bash
# Alias: build the Marloth site the way CI does. See scripts/ci-local.sh.
exec "$(dirname "$0")/ci-local.sh" marloth-story "$@"

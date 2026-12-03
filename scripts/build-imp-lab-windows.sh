#!/usr/bin/env bash
# Cross-compile Imp Lab for Windows (MSVC) and copy the portable release exe plus the
# Aura pack (aura-editor configuration + UI library, aura-engine dlls and data)
# to /out. Frontend is built with Bun first; assets embed via tauri-build.
# AURA_EDITOR_WIN_LAYOUT picks the layout (see run-imp-lab-windows-build.sh):
#   single  /out/imp-lab.exe + pack, overwritten in place (default)
#   builds  /out/builds/<id>/ (exe + pack), /out/current.json naming it, and the
#           imp_lab_launcher as /out/imp-lab.exe
# Export I/O to flaky host mounts is time-bounded and falls back to the
# workbench .win-out when /out cannot be written promptly.
set -euo pipefail

OUT_DIR=/out
LAYOUT="${AURA_EDITOR_WIN_LAYOUT:-single}"
case "$LAYOUT" in
  single|builds) ;;
  *) echo "error: unknown AURA_EDITOR_WIN_LAYOUT '$LAYOUT' (single or builds)" >&2; exit 2 ;;
esac
# builds layout: builds kept besides the current one (a running build is kept regardless,
# since Windows refuses to delete it).
KEEP_PREVIOUS_BUILDS=1
LAUNCHER_NAME=imp-lab-launcher.exe
FALLBACK_OUT=/opt/silentorb-workbench/.win-out
TARGET=x86_64-pc-windows-msvc
EXE_NAME=imp-lab.exe
CARGO_EXE_NAME=imp-lab.exe
LAB_DIR=/opt/imp-lab
ENGINE_DIR=/opt/aura-engine
TAURI_APP="$LAB_DIR/apps/tauri"
EDITOR_DIR=/opt/aura-editor
# Aura pack: configuration from aura-editor; extension libraries and data from aura-engine.
PACK_CONFIG_SRC="$EDITOR_DIR/pack/extensions.json"
LAB_PACK_SRC="$ENGINE_DIR/lab-pack"
EDITOR_UI_NAME=aura_editor.js
CATALOG_DLL_NAME=aura_imp_lab_catalogs.dll
PLAYBACK_DLL_NAME=aura_imp_lab_playback.dll
# Bound flaky 9p/drvfs I/O so a wedged mount cannot hang the whole export.
COPY_TIMEOUT_SECS="${AURA_EDITOR_WIN_COPY_TIMEOUT_SECS:-20}"
IO_TIMEOUT_SECS="${AURA_EDITOR_WIN_IO_TIMEOUT_SECS:-5}"

io_ok() {
  timeout "$IO_TIMEOUT_SECS" "$@"
}

# Copy one file into dest_dir with a hard time bound. Returns 0 on success.
# Optional third arg overrides destination basename (for Cargo → export rename).
timed_cp_file() {
  local src="$1"
  local dest_dir="$2"
  local name="${3:-$(basename "$src")}"
  if ! timeout "$COPY_TIMEOUT_SECS" cp -f "$src" "$dest_dir/$name"; then
    return 1
  fi
  # Best-effort mtime refresh; ignore touch failures on odd mounts.
  io_ok touch "$dest_dir/$name" >/dev/null 2>&1 || true
  return 0
}

describe_file() {
  local path="$1"
  if ! io_ok stat -c '%y %s bytes' "$path" 2>/dev/null; then
    echo "(stat timed out or failed)"
  fi
}

export_lab_pack() {
  local dest_root="$1"

  if [[ ! -f "$PACK_CONFIG_SRC" ]]; then
    echo "warning: Aura pack config missing at $PACK_CONFIG_SRC (skipping extensions sidecar)" >&2
    return 0
  fi
  if [[ ! -f "$CATALOG_DLL_SRC" ]]; then
    echo "warning: Aura catalog dll missing at $CATALOG_DLL_SRC (skipping extensions sidecar)" >&2
    return 0
  fi

  if ! timed_cp_file "$PACK_CONFIG_SRC" "$dest_root"; then
    echo "warning: failed copying extensions.json to $dest_root" >&2
    return 1
  fi
  if ! io_ok mkdir -p "$dest_root/extensions" "$dest_root/catalogs"; then
    echo "warning: failed creating pack dirs under $dest_root" >&2
    return 1
  fi
  if ! timed_cp_file "$CATALOG_DLL_SRC" "$dest_root/extensions" "$CATALOG_DLL_NAME"; then
    echo "warning: failed copying $CATALOG_DLL_NAME to $dest_root/extensions" >&2
    return 1
  fi
  if [[ -n "$PLAYBACK_DLL_SRC" && -f "$PLAYBACK_DLL_SRC" ]]; then
    if ! timed_cp_file "$PLAYBACK_DLL_SRC" "$dest_root/extensions" "$PLAYBACK_DLL_NAME"; then
      echo "warning: failed copying $PLAYBACK_DLL_NAME to $dest_root/extensions" >&2
      return 1
    fi
  else
    echo "warning: Aura playback dll missing; Play menu will not load until rebuilt" >&2
  fi
  if [[ -f "$LAB_PACK_SRC/catalogs/instruments.json" ]]; then
    if ! timed_cp_file "$LAB_PACK_SRC/catalogs/instruments.json" "$dest_root/catalogs"; then
      echo "warning: failed copying instruments.json" >&2
      return 1
    fi
  fi
  if [[ -n "$EDITOR_UI_SRC" && -f "$EDITOR_UI_SRC" ]]; then
    if ! timed_cp_file "$EDITOR_UI_SRC" "$dest_root/extensions" "$EDITOR_UI_NAME"; then
      echo "warning: failed copying $EDITOR_UI_NAME to $dest_root/extensions" >&2
      return 1
    fi
  else
    echo "warning: aura-editor UI library missing; the notation editor will not load until rebuilt" >&2
  fi
  echo "Wrote Aura pack under $dest_root (extensions.json + catalogs/playback dlls + aura-editor UI)"
  return 0
}

# Sample Imp Lab project (a Tome data store of the Aura demos). Never overwrites an
# existing export: the user may have edited records in it.
export_demo_project() {
  local dest_root="$1"
  local src="$LAB_PACK_SRC/demo-project"
  local dest="$dest_root/demo-project"

  if [[ ! -f "$src/imp-project.json" ]]; then
    echo "warning: demo project missing at $src (skipping)" >&2
    return 0
  fi
  if io_ok test -e "$dest"; then
    echo "Kept existing $dest (delete it to re-export the demo project)"
    return 0
  fi
  if ! timeout "$COPY_TIMEOUT_SECS" cp -r "$src" "$dest"; then
    echo "warning: failed copying demo project to $dest" >&2
    return 1
  fi
  echo "Wrote demo project to $dest (File > Open Project..., pick imp-project.json)"
  return 0
}

export_exe() {
  local dest_root="$1"

  if ! io_ok test -d "$dest_root"; then
    echo "warning: cannot access $dest_root (I/O timeout or missing)" >&2
    return 1
  fi
  if ! io_ok test -w "$dest_root"; then
    echo "warning: $dest_root is not writable" >&2
    return 1
  fi

  if ! timed_cp_file "$SRC" "$dest_root" "$EXE_NAME"; then
    echo "warning: timed out or failed copying $EXE_NAME to $dest_root" >&2
    return 1
  fi
  echo "Wrote $dest_root/$EXE_NAME ($(describe_file "$dest_root/$EXE_NAME"))"
  export_lab_pack "$dest_root" || true
  export_demo_project "$dest_root" || true
  # Leftovers of the builds layout (a build still running there is locked; skip it).
  if io_ok test -e "$dest_root/current.json"; then
    timeout "$COPY_TIMEOUT_SECS" rm -rf "$dest_root/builds" "$dest_root/current.json" 2>/dev/null ||
      echo "warning: could not remove the builds layout under $dest_root (a build still running?)" >&2
  fi
  return 0
}

# builds layout: one folder per build, so nothing a running Imp Lab holds open is overwritten.
export_build() {
  local dest_root="$1"

  if ! io_ok test -d "$dest_root"; then
    echo "warning: cannot access $dest_root (I/O timeout or missing)" >&2
    return 1
  fi
  if ! io_ok test -w "$dest_root"; then
    echo "warning: $dest_root is not writable" >&2
    return 1
  fi

  local builds="$dest_root/builds"
  local id
  id="$(date -u +%Y%m%d-%H%M%S)"
  if io_ok test -e "$builds/$id"; then
    id="$id-$RANDOM"
  fi
  local partial="$builds/.$id.partial"
  if ! io_ok mkdir -p "$partial"; then
    echo "warning: cannot create $partial" >&2
    return 1
  fi
  # A half-written build is never published: write under a temporary name, then rename.
  if ! timed_cp_file "$SRC" "$partial" "$EXE_NAME" || ! export_lab_pack "$partial"; then
    echo "warning: failed writing build $id under $builds" >&2
    timeout "$COPY_TIMEOUT_SECS" rm -rf "$partial" 2>/dev/null || true
    return 1
  fi
  if ! io_ok mv "$partial" "$builds/$id"; then
    echo "warning: failed publishing build $id under $builds" >&2
    return 1
  fi
  if ! printf '{"version":1,"build":"%s"}\n' "$id" | io_ok tee "$dest_root/.current.json.tmp" >/dev/null ||
    ! io_ok mv -f "$dest_root/.current.json.tmp" "$dest_root/current.json"; then
    echo "warning: failed writing $dest_root/current.json" >&2
    return 1
  fi
  echo "Wrote build $id under $builds ($(describe_file "$builds/$id/$EXE_NAME")); current.json names it"

  install_launcher "$dest_root"
  prune_builds "$builds" "$id"
  # Leftovers of the single layout: the pack now lives inside each build.
  timeout "$COPY_TIMEOUT_SECS" rm -rf "$dest_root/extensions.json" "$dest_root/extensions" \
    "$dest_root/catalogs" 2>/dev/null || true
  export_demo_project "$dest_root" || true
  return 0
}

# The launcher as <root>/imp-lab.exe, only when it changed. It exits right after starting the
# current build, so it is rarely locked; the first switch from the single layout needs Imp Lab
# closed, because the old imp-lab.exe is the app itself.
install_launcher() {
  local dest_root="$1"
  if io_ok cmp -s "$LAUNCHER_SRC" "$dest_root/$EXE_NAME"; then
    return 0
  fi
  if timed_cp_file "$LAUNCHER_SRC" "$dest_root" "$EXE_NAME"; then
    echo "Wrote launcher $dest_root/$EXE_NAME (starts the build current.json names)"
  else
    echo "warning: could not install the launcher as $dest_root/$EXE_NAME (close Imp Lab once and rebuild)" >&2
  fi
}

# Delete old builds, keeping the current one and the newest KEEP_PREVIOUS_BUILDS before it.
# Build ids sort by time. A build that is still running can't be deleted on Windows; skip it.
prune_builds() {
  local builds="$1" current="$2" name kept=0
  local -a names=()
  mapfile -t names < <(io_ok ls -1A "$builds" 2>/dev/null | sort -r)
  for name in "${names[@]}"; do
    [[ -n "$name" && "$name" != "$current" ]] || continue
    if [[ "$name" != .* && "$name" < "$current" && "$kept" -lt "$KEEP_PREVIOUS_BUILDS" ]]; then
      kept=$((kept + 1))
      continue
    fi
    timeout "$COPY_TIMEOUT_SECS" rm -rf "${builds:?}/$name" 2>/dev/null ||
      echo "note: kept $builds/$name (in use)" >&2
  done
}

export_out() {
  if [[ "$LAYOUT" == builds ]]; then
    export_build "$1"
  else
    export_exe "$1"
  fi
}

if ! io_ok test -d "$OUT_DIR"; then
  echo "warning: $OUT_DIR is not mounted or not reachable within ${IO_TIMEOUT_SECS}s." >&2
  echo "warning: Set AURA_EDITOR_WIN_OUT in docker/.env, then scripts/container recreate; will try fallback $FALLBACK_OUT after build." >&2
  OUT_REACHABLE=0
else
  OUT_REACHABLE=1
fi

if [[ ! -d "$TAURI_APP" ]]; then
  echo "error: Imp Lab app not found: $TAURI_APP" >&2
  exit 1
fi

echo "Building Imp Lab frontend (Bun, TAURI_ENV_PLATFORM=windows)..."
cd "$TAURI_APP"
bun install
TAURI_ENV_PLATFORM=windows bun run build

cd "$LAB_DIR"

echo "Building imp_lab for $TARGET (release, custom-protocol)..."
# Nested bind mounts can leave mtimes/fingerprint stale; clean the package so this
# export always rebuilds Imp Lab host sources.
# custom-protocol is what `tauri build` enables so the WebView serves embedded
# frontendDist instead of build.devUrl (localhost:1420).
cargo clean -p imp_lab --release --target "$TARGET"
cargo xwin build -p imp_lab --release --target "$TARGET" --features custom-protocol

SRC="$LAB_DIR/target/${TARGET}/release/${CARGO_EXE_NAME}"
if [[ ! -f "$SRC" ]]; then
  echo "error: expected binary not found: $SRC" >&2
  exit 1
fi

CATALOG_DLL_SRC=""
PLAYBACK_DLL_SRC=""
if [[ ! -d "$ENGINE_DIR" ]]; then
  echo "warning: aura-engine not found at $ENGINE_DIR; skipping Aura pack dlls" >&2
else
  echo "Building aura_imp_lab_catalogs + aura_imp_lab_playback cdylibs for $TARGET (release)..."
  # A pack that fails to build is a failed export: never publish imp-lab.exe beside stale dlls.
  if ! (cd "$ENGINE_DIR" && cargo xwin build -p aura_imp_lab_catalogs -p aura_imp_lab_playback --release --target "$TARGET"); then
    echo "error: Aura Lab pack Windows build failed (aura-engine pack crates); nothing exported" >&2
    exit 1
  fi
  CATALOG_DLL_SRC="$ENGINE_DIR/target/${TARGET}/release/${CATALOG_DLL_NAME}"
  PLAYBACK_DLL_SRC="$ENGINE_DIR/target/${TARGET}/release/${PLAYBACK_DLL_NAME}"
  for dll in "$CATALOG_DLL_SRC" "$PLAYBACK_DLL_SRC"; do
    if [[ ! -f "$dll" ]]; then
      echo "error: expected dll not found: $dll; nothing exported" >&2
      exit 1
    fi
  done
fi

LAUNCHER_SRC=""
if [[ "$LAYOUT" == builds ]]; then
  echo "Building imp_lab_launcher for $TARGET (release)..."
  cargo xwin build -p imp_lab_launcher --release --target "$TARGET"
  LAUNCHER_SRC="$LAB_DIR/target/${TARGET}/release/${LAUNCHER_NAME}"
  if [[ ! -f "$LAUNCHER_SRC" ]]; then
    echo "error: expected launcher not found: $LAUNCHER_SRC; nothing exported" >&2
    exit 1
  fi
fi

EDITOR_UI_SRC=""
if [[ ! -d "$EDITOR_DIR" ]]; then
  echo "warning: aura-editor not found at $EDITOR_DIR; skipping the aura-editor UI library" >&2
else
  echo "Building the aura-editor UI library (Bun)..."
  if ! (cd "$EDITOR_DIR" && bun install && bun run build); then
    echo "error: aura-editor UI library build failed; nothing exported" >&2
    exit 1
  fi
  EDITOR_UI_SRC="$EDITOR_DIR/dist/$EDITOR_UI_NAME"
fi

EXPORT_OK=0
if [[ "$OUT_REACHABLE" -eq 1 ]]; then
  if export_out "$OUT_DIR"; then
    EXPORT_OK=1
  else
    echo "warning: primary export to $OUT_DIR failed; trying fallback $FALLBACK_OUT" >&2
  fi
fi

if [[ "$EXPORT_OK" -eq 0 ]]; then
  mkdir -p "$FALLBACK_OUT"
  if export_out "$FALLBACK_OUT"; then
    EXPORT_OK=1
    echo "warning: exported to fallback $FALLBACK_OUT because $OUT_DIR was unreachable or flaky." >&2
    echo "warning: fix AURA_EDITOR_WIN_OUT (or close handles locking that path) and re-run to publish there." >&2
  fi
fi

if [[ "$EXPORT_OK" -eq 0 ]]; then
  echo "warning: build succeeded but export failed." >&2
  echo "warning: binary remains at $LAB_DIR/$SRC" >&2
  exit 0
fi

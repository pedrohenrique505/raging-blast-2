#!/usr/bin/env bash
# Runs the recompiled game. Usage: scripts/run.sh [extra args]
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"

# Remove stale guest-memory shm objects leaked by earlier crashes.
for f in /dev/shm/xenia_memory_*; do
  [ -O "$f" ] || continue
  if ! fuser -s "$f" 2>/dev/null; then
    rm -f -- "$f" && echo "run.sh: removed stale $f" >&2
  fi
done

SDK_LIBS="$ROOT/tools/rexglue/linux-amd64/lib"
export LD_LIBRARY_PATH="$SDK_LIBS:${LD_LIBRARY_PATH:-}"
export REXGLUE_GPU_PLUGIN_DIR="${REXGLUE_GPU_PLUGIN_DIR:-$SDK_LIBS}"

GAME_DATA_ROOT="${GAME_DATA_ROOT:-$ROOT/game}"
RUN_LOG="${RUN_LOG:-$ROOT/build/run.log}"
mkdir -p "$(dirname "$RUN_LOG")"

exec "$ROOT/build/rb2/rb2" \
  --game_data_root "$GAME_DATA_ROOT" \
  --gpu_plugin xenos \
  --log_file "$RUN_LOG" \
  "$@"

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

# Audio & GPU/frame-pacing defaults (matching magical-mystery-recomp).
export SDL_AUDIO_DEVICE_SAMPLE_FRAMES="${SDL_AUDIO_DEVICE_SAMPLE_FRAMES:-256}"
export REX_VULKAN_ALLOW_PRESENT_MODE_IMMEDIATE="${REX_VULKAN_ALLOW_PRESENT_MODE_IMMEDIATE:-false}"
export REX_VULKAN_ALLOW_PRESENT_MODE_MAILBOX="${REX_VULKAN_ALLOW_PRESENT_MODE_MAILBOX:-false}"
export REX_VULKAN_ALLOW_PRESENT_MODE_FIFO_RELAXED="${REX_VULKAN_ALLOW_PRESENT_MODE_FIFO_RELAXED:-false}"
export REX_PRESENT_PACING="${REX_PRESENT_PACING:-true}"
export REX_RENDER_TARGET_PATH_VULKAN="${REX_RENDER_TARGET_PATH_VULKAN:-fbo}"
export REX_EXECUTE_UNCLIPPED_DRAW_VS_ON_CPU="${REX_EXECUTE_UNCLIPPED_DRAW_VS_ON_CPU:-true}"

# Enable keyboard gamepad emulation alongside any connected controller.
# Use --no-mnk_mode to disable; individual bindings can be overridden via REX_KEYBIND_* or CLI.
export REX_MNK_MODE="${REX_MNK_MODE:-true}"
export REX_KEYBIND_A="${REX_KEYBIND_A:-Return,J,Z}"
export REX_KEYBIND_B="${REX_KEYBIND_B:-Escape,Backspace,K,X}"
export REX_KEYBIND_X="${REX_KEYBIND_X:-U,C}"
export REX_KEYBIND_Y="${REX_KEYBIND_Y:-I,V}"
export REX_KEYBIND_LEFT_SHOULDER="${REX_KEYBIND_LEFT_SHOULDER:-Q}"
export REX_KEYBIND_RIGHT_SHOULDER="${REX_KEYBIND_RIGHT_SHOULDER:-E}"
export REX_KEYBIND_LEFT_TRIGGER="${REX_KEYBIND_LEFT_TRIGGER:-LeftShift}"
export REX_KEYBIND_RIGHT_TRIGGER="${REX_KEYBIND_RIGHT_TRIGGER:-RightShift,Space}"
export REX_KEYBIND_START="${REX_KEYBIND_START:-Return,P}"
export REX_KEYBIND_BACK="${REX_KEYBIND_BACK:-Tab}"
export REX_KEYBIND_DPAD_UP="${REX_KEYBIND_DPAD_UP:-Up,W}"
export REX_KEYBIND_DPAD_DOWN="${REX_KEYBIND_DPAD_DOWN:-Down,S}"
export REX_KEYBIND_DPAD_LEFT="${REX_KEYBIND_DPAD_LEFT:-Left,A}"
export REX_KEYBIND_DPAD_RIGHT="${REX_KEYBIND_DPAD_RIGHT:-Right,D}"
export REX_KEYBIND_LSTICK_UP="${REX_KEYBIND_LSTICK_UP:-Up,W}"
export REX_KEYBIND_LSTICK_DOWN="${REX_KEYBIND_LSTICK_DOWN:-Down,S}"
export REX_KEYBIND_LSTICK_LEFT="${REX_KEYBIND_LSTICK_LEFT:-Left,A}"
export REX_KEYBIND_LSTICK_RIGHT="${REX_KEYBIND_LSTICK_RIGHT:-Right,D}"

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

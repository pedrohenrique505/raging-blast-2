#!/usr/bin/env bash
# Runs codegen (when needed) and builds build/rb2/rb2 with -j2 (8 GB RAM safe).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

JOBS="${JOBS:-2}"
PCH="project/generated/default/rb2_pch.h"
PCH_PREV="build/rb2/rb2_pch.prev"
mkdir -p build/rb2

if [ -f "$PCH" ]; then
  cp -p "$PCH" "$PCH_PREV"
fi

if [ "${1:-}" = "--codegen" ] || [ ! -f project/generated/default/rb2_init.cpp ]; then
  tools/rexglue/linux-amd64/bin/rexglue codegen project/rb2_manifest.toml
fi

# Patch rb2_pch.h in place for GCC attribute placement, preserving mtime if unchanged
# so incremental `make` never rebuilds the PCH or unchanged rb2_recomp.*.o files.
python3 -c '
p = "project/generated/default/rb2_pch.h"
s = open(p).read()
old = """  __attribute__((alias("__imp__" #name)))                           \\
  __attribute__((weak, noinline)) extern "C" REX_FUNC(name);        \\"""
new = """  extern "C" __attribute__((weak, noinline, alias("__imp__" #name))) REX_FUNC(name); \\"""
if old in s:
    open(p, "w").write(s.replace(old, new, 1))
'

if [ -f "$PCH_PREV" ] && cmp -s "$PCH" "$PCH_PREV"; then
  touch -r "$PCH_PREV" "$PCH"
fi

exec nice -n 10 make -j"$JOBS"

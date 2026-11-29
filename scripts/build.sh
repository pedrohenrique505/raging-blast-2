#!/usr/bin/env bash
# Runs codegen (when needed) and builds build/rb2/rb2 with -j2 (8 GB RAM safe).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

JOBS="${JOBS:-2}"

if [ "${1:-}" = "--codegen" ] || [ ! -f project/generated/default/rb2_init.cpp ]; then
  tools/rexglue/linux-amd64/bin/rexglue codegen project/rb2_manifest.toml -f
fi

# Maintain a GCC-compatible copy of rb2_pch.h in build/rb2/rb2_pch_gcc.h, updating it
# ONLY if its contents actually changed so incremental `make` never rebuilds all 89 TUs.
mkdir -p build/rb2
python3 -c '
import os
src = "project/generated/default/rb2_pch.h"
dst = "build/rb2/rb2_pch_gcc.h"
s = open(src).read()
old = """  __attribute__((alias("__imp__" #name)))                           \\
  __attribute__((weak, noinline)) extern "C" REX_FUNC(name);        \\"""
new = """  extern "C" __attribute__((weak, noinline, alias("__imp__" #name))) REX_FUNC(name); \\"""
s = s.replace(old, new, 1)
if not os.path.exists(dst) or open(dst).read() != s:
    open(dst, "w").write(s)
'

exec nice -n 10 make -j"$JOBS"

#!/usr/bin/env bash
# Runs codegen (when needed) and builds build/rb2/rb2 with -j2 (8 GB RAM safe).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

JOBS="${JOBS:-2}"

if [ "${1:-}" = "--codegen" ] || [ ! -f project/generated/default/rb2_init.cpp ]; then
  tools/rexglue/linux-amd64/bin/rexglue codegen project/rb2_manifest.toml -f
fi

# Fix GCC attribute placement in generated rb2_pch.h (`extern "C"` must precede __attribute__).
python3 -c '
p = "project/generated/default/rb2_pch.h"
s = open(p).read()
old = """  __attribute__((alias("__imp__" #name)))                           \\
  __attribute__((weak, noinline)) extern "C" REX_FUNC(name);        \\"""
new = """  extern "C" __attribute__((weak, noinline, alias("__imp__" #name))) REX_FUNC(name); \\"""
if old in s:
    open(p, "w").write(s.replace(old, new, 1))
'

exec nice -n 10 make -j"$JOBS"

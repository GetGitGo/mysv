#!/usr/bin/env bash
set -euo pipefail
# Git Bash prepends /mingw64/bin; those DLLs make oss-cad-suite tools exit 127.
PATH="$(printf '%s' "$PATH" | tr ':' '\n' | grep -v '/mingw64/bin' | paste -sd ':')"
export PATH
if [[ $# -lt 1 || -z ${1:-} ]]; then
  echo "usage: $(basename "$0") <module>" >&2
  exit 1
fi
while [[ $1 == */ ]]; do
  set -- "${1%/}"
done
cd "$(dirname "$0")/$1"

slang "$1.sv" "${1}_tb.sv"
iverilog -g2012 -o "$1.vvp" "$1.sv" "${1}_tb.sv"
vvp "$1.vvp" "+VCD=${1}.vcd"

# 3. 打开波形
# gtkwave "${base}.vcd"
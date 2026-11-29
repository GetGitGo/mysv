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

slang "$1.sv"

# yosys -p "read_verilog -sv $1.sv; prep -top $1; techmap; opt; show -format svg -prefix ${1}_rtl"
# exit 1

# yosys -p "read_verilog -sv $1.sv; prep -top $1; show -format dot -prefix ${1}_rtl"

# yosys -p "read_verilog -sv $1.sv; hierarchy -top $1; proc; opt; techmap; opt; write_json $1.json"

# yosys -p "read_verilog -sv $1.sv; prep -top $1; techmap; opt; write_json ${1}_yosys.json"

# yosys -m slang -p "read_verilog -sv $1.sv; techmap; opt; prep -top $1; write_json ${1}_yosys.json"
yosys -m slang -p "read_verilog -sv $1.sv; prep -top $1; write_json ${1}_yosys.json"
netlistsvg "${1}_yosys.json" -o "$1.svg"
sed "s|<style>|<rect width=\"100%\" height=\"100%\" fill=\"#ffffff\" stroke=\"none\"/>&|" "$1.svg" > "$1.svg.tmp"
mv -f "$1.svg.tmp" "$1.svg"

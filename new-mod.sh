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
if [[ ! $1 =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]]; then
  echo "module name must be an identifier: $1" >&2
  exit 1
fi

root="$(cd "$(dirname "$0")" && pwd)"
dir="$root/$1"
file="$dir/$1.sv"
if [[ -e $file ]]; then
  echo "already exists: $file" >&2
  exit 1
fi
mkdir -p "$dir"
cat > "$file" << EOF
/*
requirements:

*/

module $1 (
    input  logic ,
    output logic 
);

    assign = ;

endmodule
EOF
echo "created $file"

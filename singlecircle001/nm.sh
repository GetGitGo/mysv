#!/usr/bin/env bash
set -euo pipefail
module=$1

touch ${module}.sv
touch ${module}_tb.sv
touch ${module}_tb_data.txt
#!/usr/bin/env bash
set -euo pipefail
if [[ $# -lt 1 || -z ${1:-} ]]; then
  echo "usage: $(basename "$0") <module>" >&2
  exit 1
fi
while [[ $1 == */ ]]; do
  set -- "${1%/}"
done
cd "$(dirname "$0")"
module=$1
if [[ ! $module =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]]; then
  echo "module name must be an identifier: $module" >&2
  exit 1
fi
if [[ -e $module/$module.sv ]]; then
  echo "already exists: $module/$module.sv" >&2
  exit 1
fi

mkdir -p "$module"

cat <<EOF > "$module/${module}.sv"
/*
*/

\`timescale 1ns / 1ps

module $module (
    input  logic [31:0] a,
    input  logic [31:0] b,
    output logic [31:0] y
);

    assign y = a;

endmodule : $module
EOF

cat <<EOF > "$module/${module}_tb.sv"
/* 测试平台 */

\`timescale 1ns / 1ps

module ${module}_tb;

    \`define NUM_TESTS 10

    logic [4:0] vector_num, errors;
    // {a, b, y_expected}
    //  32 32 32          => 96 bits
    logic [95:0] test_vectors[0:\`NUM_TESTS-1];

    logic [31:0] a;
    logic [31:0] b;
    logic [31:0] y;
    logic [31:0] y_expected;

    $module dut (
        .a(a),
        .b(b),
        .y(y)
    );

    initial begin
        errors = 0;
        vector_num = 0;
        \$readmemh("${module}_tb_data.txt", test_vectors);
        while (vector_num < \`NUM_TESTS) begin
            {a, b, y_expected} = test_vectors[vector_num];
            #1;
            if (y !== y_expected) begin
                \$display("Error: a=%h, b=%h, y=%h (%h expected)", a, b, y, y_expected);
                errors = errors + 1;
            end
            vector_num = vector_num + 1;
        end
        \$display("Test completed with %d errors", errors);
        \$finish;
    end

endmodule : ${module}_tb
EOF

cat <<EOF > "$module/${module}_tb_data.txt"
// {a}_{b}_{y_expected}   32 / 32 / 32
EOF

/* 图 7.4 符号扩展模块 */

`timescale 1ns / 1ps

module Extend (
    input  logic [11:0] Imm,
    output logic [31:0] ImmExt
);

  assign ImmExt = {{20{Imm[11]}}, Imm};

endmodule : Extend

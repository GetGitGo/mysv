/* 图 7.1 RISC-V 处理器 状态器件 指令内存*/

`timescale 1ns / 1ps

module InstructionMemory #(
    parameter DEPTH = 1024
) (
    input logic CLK,
    input logic [31:0] A,
    output logic [31:0] RD
);

  logic [31:0] mem[0:DEPTH-1] = '{default: '0};

  localparam AW = $clog2(DEPTH);

  assign RD = (A[AW+1:2] < DEPTH) ? mem[A[AW+1:2]] : '0;

endmodule : InstructionMemory

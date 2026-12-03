/* 图 7.1 RISC-V 处理器 状态器件 指令内存*/

`timescale 1ns / 1ps

module InstructionMemory (
    input logic CLK,
    input logic [31:0] A,
    output logic [31:0] RD
);

  logic [31:0] mem[0:1023] = '{default: '0};

  assign RD = mem[A[11:2]];

endmodule : InstructionMemory

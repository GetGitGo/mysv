/* 图 7.1 RISC-V 处理器 状态器件 程序计数器 */

`timescale 1ns / 1ps

module ProgramCounter (
    input logic clk,
    input logic [31:0] pc_in,
    output logic [31:0] pc_out
);

  always_ff @(posedge clk) pc_out <= pc_in;

endmodule

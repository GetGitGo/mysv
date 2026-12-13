/* 图 7.1 RISC-V 处理器 状态器件 程序计数器 */

`timescale 1ns / 1ps

module ProgramCounter (
    input logic CLK,
    input logic RESET,
    input logic [31:0] PCNext,
    output logic [31:0] PC = '0
);

  always_ff @(posedge CLK or posedge RESET) begin
    if (RESET) begin
      PC <= 32'b0;
    end else begin
      PC <= PCNext;
    end
  end

endmodule

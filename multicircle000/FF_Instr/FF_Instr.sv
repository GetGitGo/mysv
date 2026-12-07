/*
图 7.19 非体系结构寄存器 IR (锁存器 IR)
IRWrite,有效意味着 IR 应该加载新指令。
*/

`timescale 1ns / 1ps

module FF_Instr (
    input logic CLk,
    input logic IRWrite,
    input logic [31:0] in,
    output logic [31:0] out
);

  always_ff @(posedge CLk) begin
    if (IRWrite) begin
      out <= in;
    end
  end
endmodule : FF_Instr

/*
图 7.20 非体系结构寄存器 A (锁存器 A)
*/

`timescale 1ns / 1ps

module FF_A (
    input logic CLk,
    input logic [31:0] in,
    output logic [31:0] out
);

  always_ff @(posedge CLk) begin
    out <= in;
  end
endmodule : FF_A

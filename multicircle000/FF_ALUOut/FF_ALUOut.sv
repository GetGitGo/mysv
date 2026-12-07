/*
图 7.21 非体系结构寄存器 ALUOut 
*/

`timescale 1ns / 1ps

module FF_ALUOut (
    input logic CLk,
    input logic [31:0] in,
    output logic [31:0] out
);

  always_ff @(posedge CLk) begin
    out <= in;
  end
endmodule : FF_ALUOut

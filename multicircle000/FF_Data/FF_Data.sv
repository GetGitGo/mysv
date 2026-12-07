/*
图 7.22 非体系结构寄存器 Data
*/

`timescale 1ns / 1ps

module FF_Data (
    input logic CLk,
    input logic [31:0] in,
    output logic [31:0] out
);

  always_ff @(posedge CLk) begin
    out <= in;
  end
endmodule : FF_Data

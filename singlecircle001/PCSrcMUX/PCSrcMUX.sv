/* 图7.10 R-type指令的增强数据通路 */

`timescale 1ns / 1ps

module PCSrcMUX (
    input  logic [31:0] src_0,
    input  logic [31:0] src_1,
    input  logic [31:0] src_2,
    input  logic [ 1:0] PCSrc,
    output logic [31:0] out
);

  always_comb begin
    case (PCSrc)
      2'b00:   out = src_0;
      2'b01:   out = src_1;
      2'b10:   out = {src_2[31:1], 1'b0};
      default: out = 32'b0;
    endcase
  end

endmodule : PCSrcMUX

/* 图7.10 R-type指令的增强数据通路 */

`timescale 1ns / 1ps

module ResultSrcMUX (
    input  logic [ 2:0] ResultSrc,
    input  logic [31:0] src_0,
    input  logic [31:0] src_1,
    input  logic [31:0] src_2,
    input  logic [31:0] src_3,
    input  logic [31:0] src_4,
    output logic [31:0] out
);

  always_comb begin
    case (ResultSrc)
      3'b000:  out = src_0;
      3'b001:  out = src_1;
      3'b010:  out = src_2;
      3'b011:  out = src_3;
      3'b100:  out = src_4;
      default: out = 32'bxxx;
    endcase
  end
endmodule : ResultSrcMUX

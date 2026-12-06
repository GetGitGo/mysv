/* 图7.10 R-type指令的增强数据通路 */

`timescale 1ns / 1ps

module ResultSrcMUX (
    input  logic [ 1:0] ResultSrc,
    input  logic [31:0] src_0,
    input  logic [31:0] src_1,
    input  logic [31:0] src_2,
    input  logic [31:0] src_3,
    output logic [31:0] out
);

  always_comb begin
    case (ResultSrc)
      2'b00:   out = src_0;
      2'b01:   out = src_1;
      2'b10:   out = src_2;
      2'b11:   out = src_3;
      default: out = 32'b0;
    endcase
  end

endmodule : ResultSrcMUX

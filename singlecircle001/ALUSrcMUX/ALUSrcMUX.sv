/* 图7.10 R-type指令的增强数据通路 */

`timescale 1ns / 1ps

module ALUSrcMUX (
    input logic [31:0] src_0,
    input logic [31:0] src_1,
    input logic ALUSrc,
    output logic [31:0] out
);

  assign out = ALUSrc ? src_1 : src_0;

endmodule : ALUSrcMUX

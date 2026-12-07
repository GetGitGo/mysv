/* 图7.10 R-type指令的增强数据通路 */

`timescale 1ns / 1ps

module ALUSrcMuxA (
    input  logic [31:0] src_0,
    input  logic [31:0] src_1,
    input  logic [31:0] src_2,
    input  logic [ 1:0] ALUSrcA,
    output logic [31:0] out
);

  assign out = ALUSrcA == 2'b00 ? src_0 :
               ALUSrcA == 2'b01 ? src_1 :
               ALUSrcA == 2'b10 ? src_2 :
               src_0;

endmodule : ALUSrcMuxA

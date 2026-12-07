/* 图7.22 地址（Adr）多路选择器允许在执行 1W 指令期间重用内存单元.
*/

`timescale 1ns / 1ps

module AdrSrcMUX (
    input logic [31:0] src_0,
    input logic [31:0] src_1,
    input logic AdrSrc,
    output logic [31:0] out
);

  assign out = AdrSrc ? src_1 : src_0;

endmodule : AdrSrcMUX

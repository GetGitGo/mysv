/* 图 7.8 程序计数器的增量计算 */

`timescale 1ns / 1ps

module PCTarget (
    input  logic  [31:0] PC,
    input  signed [31:0] ImmExt,
    output logic  [31:0] PCTarget
);

  assign PCTarget = signed'(PC) + signed'(ImmExt);
endmodule : PCTarget

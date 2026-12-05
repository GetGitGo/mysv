/* 图 7.8 程序计数器的增量计算 */

`timescale 1ns / 1ps

module PCPlus4 (
    input  logic [31:0] PC,
    output logic [31:0] PCPlus4
);

    assign PCPlus4 = PC + 4;

endmodule

/* 图 7.1 RISC-V 处理器 状态器件 数据内存*/

`timescale 1ns / 1ps

module DataMemory #(
    parameter DEPTH = 1024
) (
    input logic CLK,
    input logic WE,
    input logic [31:0] A,
    input logic [31:0] WD,
    output logic [31:0] RD
);

  localparam AW = $clog2(DEPTH);

  logic [31:0] mem[0:DEPTH-1] = '{default: '0};
  assign RD = (A[AW+1:2] < DEPTH) ? mem[A[AW+1:2]] : '0;

  // 用 always 而非 always_ff：tb 要预装 mem，slang 不允许 always_ff 独占的数组被别处写
  always @(posedge CLK) begin
    if (WE && A[AW+1:2] < DEPTH) mem[A[AW+1:2]] <= WD;
  end

endmodule : DataMemory

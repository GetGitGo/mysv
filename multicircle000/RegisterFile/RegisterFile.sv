/* 图 7.1 RISC-V 处理器 状态器件 寄存器堆 */
/*
| 名称 | 编号 | 用途 |
|---|---|---|
| zero | x0 | 常数 0 |
| ra | x1 | 返回地址 |
| sp | x2 | 栈指针 |
| gp | x3 | 全局指针 |
| tp | x4 | 线程指针 |
| t0 ~ t2 | x5 ~ x7 | 临时寄存器 |
| s0/fp | x8 | 保存寄存器 / 帧指针 |
| s1 | x9 | 保存寄存器 |
| a0 ~ a1 | x10 ~ x11 | 函数参数 / 返回值 |
| a2 ~ a7 | x12 ~ x17 | 函数参数 |
| s2 ~ s11 | x18 ~ x27 | 保存寄存器 |
| t3 ~ t6 | x28 ~ x31 | 临时寄存器 |
*/

`timescale 1ns / 1ps

module RegisterFile (
    input logic CLK,
    input logic RESET,
    input logic WE3,
    input logic [4:0] A1,
    input logic [4:0] A2,
    input logic [4:0] A3,
    output logic [31:0] RD1,
    output logic [31:0] RD2,
    input logic [31:0] WD3
);

  logic [31:0] regs[32];

  assign RD1 = (A1 == 0) ? 0 : regs[A1];
  assign RD2 = (A2 == 0) ? 0 : regs[A2];

  integer i;
  always_ff @(posedge CLK or posedge RESET) begin
    if (RESET) begin
      for (i = 0; i < 32; i = i + 1) regs[i] <= 32'b0;
    end else begin
      if (WE3 && A3 != 0) regs[A3] <= WD3;
    end
  end

endmodule : RegisterFile

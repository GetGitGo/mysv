/* 图 7.1 RISC-V 处理器状态器件 寄存器堆 测试平台 */

`timescale 1ns / 1ps

module RegisterFile_tb;

  `define NUM_TESTS 47

  // {WE3, A1, A2, A3, WD3, RD1_expected, RD2_expected}
  //  1    5   5   5   32   32            32
  logic [5:0] vectornum, errors;
  logic [111:0] testvectors[0:`NUM_TESTS-1];
  logic CLK;
  logic WE3;
  logic [4:0] A1;
  logic [4:0] A2;
  logic [4:0] A3;
  logic [31:0] RD1;
  logic [31:0] RD2;
  logic [31:0] WD3;
  logic [31:0] RD1_expected;
  logic [31:0] RD2_expected;

  initial CLK = 0;
  always #5 CLK = ~CLK;

  RegisterFile dut (
      .CLK(CLK),
      .WE3(WE3),
      .A1 (A1),
      .A2 (A2),
      .A3 (A3),
      .RD1(RD1),
      .RD2(RD2),
      .WD3(WD3)
  );

  initial begin
    WE3 = 0;
    A1 = 0;
    A2 = 0;
    A3 = 0;
    WD3 = 0;
    vectornum = 0;
    errors = 0;
    $readmemh("RegisterFile_tb_data.txt", testvectors);
    $dumpfile("RegisterFile_tb.vcd");
    $dumpvars(0, dut);
  end

  // 上升沿过后施加激励。本拍的写要到下一拍上升沿才进入 regs。
  always @(posedge CLK) begin
    #1;
    {WE3, A1, A2, A3, WD3, RD1_expected, RD2_expected} = testvectors[vectornum];
  end

  always @(negedge CLK) begin
    if (RD1 !== RD1_expected || RD2 !== RD2_expected) begin
      $display("Error: WE3=%b A1=%0d A2=%0d A3=%0d WD3=%h", WE3, A1, A2, A3, WD3);
      $display("  RD1=%h (%h expected) RD2=%h (%h expected)", RD1, RD1_expected, RD2, RD2_expected);
      errors = errors + 1;
    end
    vectornum = vectornum + 1;
    if (vectornum === `NUM_TESTS) begin
      $display("%d tests completed with %d errors", vectornum, errors);
      $finish;
    end
  end
endmodule

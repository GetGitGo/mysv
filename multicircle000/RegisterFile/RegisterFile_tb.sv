/* 图 7.1 RISC-V 处理器状态器件 寄存器堆 测试平台 */

`timescale 1ns / 1ps

module RegisterFile_tb;

  `define NUM_TESTS 47

  // {we3, a1, a2, a3, wd3, rd1_expected, rd2_expected}
  //  1    5   5   5   32   32            32
  logic [5:0] vector_num, errors;
  logic [111:0] test_vectors[0:`NUM_TESTS-1];
  logic clk;
  logic we3;
  logic [4:0] a1;
  logic [4:0] a2;
  logic [4:0] a3;
  logic [31:0] rd1;
  logic [31:0] rd2;
  logic [31:0] wd3;
  logic [31:0] rd1_expected;
  logic [31:0] rd2_expected;

  initial clk = 0;
  always #5 clk = ~clk;

  RegisterFile dut (
      .CLK(clk),
      .WE3(we3),
      .A1 (a1),
      .A2 (a2),
      .A3 (a3),
      .RD1(rd1),
      .RD2(rd2),
      .WD3(wd3)
  );

  initial begin
    we3 = 0;
    a1 = 0;
    a2 = 0;
    a3 = 0;
    wd3 = 0;
    vector_num = 0;
    errors = 0;
    $readmemh("RegisterFile_tb_data.txt", test_vectors);
    $dumpfile("RegisterFile_tb.vcd");
    $dumpvars(0, dut);
  end

  // 上升沿过后施加激励。本拍的写要到下一拍上升沿才进入 regs。
  always @(posedge clk) begin
    #1;
    {we3, a1, a2, a3, wd3, rd1_expected, rd2_expected} = test_vectors[vector_num];
  end

  always @(negedge clk) begin
    if (rd1 !== rd1_expected || rd2 !== rd2_expected) begin
      $display("Error: we3=%b a1=%0d a2=%0d a3=%0d wd3=%h", we3, a1, a2, a3, wd3);
      $display("  rd1=%h (%h expected) rd2=%h (%h expected)", rd1, rd1_expected, rd2, rd2_expected);
      errors = errors + 1;
    end
    vector_num = vector_num + 1;
    if (vector_num === `NUM_TESTS) begin
      $display("%d tests completed with %d errors", vector_num, errors);
      $finish;
    end
  end
endmodule

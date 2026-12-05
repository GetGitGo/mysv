/* 图 7.1 RISC-V 处理器状态器件 程序计数器 测试平台 */

`timescale 1ns / 1ps

module ProgramCounter_tb;

  `define NUM_TESTS 10

  logic [4:0] vector_num, errors;
  // {pc_next, pc_expected}
  //  32       32          => 64 bits
  logic [63:0] test_vectors[0:`NUM_TESTS-1];
  logic clk;
  logic [31:0] pc_next;
  logic [31:0] pc;
  logic [31:0] pc_expected;

  initial clk = 0;
  always #5 clk = ~clk;

  // 1. 实例化被测计数器模块 (DUT)
  ProgramCounter dut (
      .CLK(clk),
      .PCNext(pc_next),
      .PC(pc)
  );

  initial begin
    clk = 0;
    pc_next = 0;
    vector_num = 0;
    errors = 0;
    $readmemh("ProgramCounter_tb_data.txt", test_vectors);
    $dumpfile("ProgramCounter_tb.vcd");
    $dumpvars(0, dut);
  end

  // apply test vectors on rising edge of clk
  always @(posedge clk) begin
    #1;
    {pc_next, pc_expected} = test_vectors[vector_num];
  end

  // check results on falling edge of clk
  always @(negedge clk) begin
    if (pc !== pc_expected) begin  // check result
      $display("Error: inputs = %b", {pc_next});
      $display(" outputs = %b (%b expected)", pc, pc_expected);
      errors = errors + 1;
    end
    vector_num = vector_num + 1;
    if (vector_num === `NUM_TESTS) begin
      $display("%d tests completed with %d errors", vector_num, errors);
      $finish;
    end
  end
endmodule

/* 图 7.1 RISC-V 处理器状态器件 程序计数器 测试平台 */

`timescale 1ns / 1ps

module ProgramCounter_tb;

  `define NUM_TESTS 10

  logic [4:0] vectornum, errors;
  logic [63:0] testvectors[0:`NUM_TESTS-1];
  logic CLK;
  logic [31:0] PCNext;
  logic [31:0] PC;
  logic [31:0] PC_expected;

  initial CLK = 0;
  always #5 CLK = ~CLK;

  // 1. 实例化被测计数器模块 (DUT)
  ProgramCounter dut (
      .CLK(CLK),
      .PCNext(PCNext),
      .PC(PC)
  );

  initial begin
    CLK = 0;
    PCNext = 0;
    vectornum = 0;
    errors = 0;
    $readmemh("ProgramCounter_tb_data.txt", testvectors);
    $dumpfile("ProgramCounter_tb.vcd");
    $dumpvars(0, dut);
  end

  // apply test vectors on rising edge of clk
  always @(posedge CLK) begin
    #1;
    {PCNext, PC_expected} = testvectors[vectornum];
  end

  // check results on falling edge of clk
  always @(negedge CLK) begin
    if (PC !== PC_expected) begin  // check result
      $display("Error: inputs = %b", {PCNext});
      $display(" outputs = %b (%b expected)", PC, PC_expected);
      errors = errors + 1;
    end
    vectornum = vectornum + 1;
    if (vectornum === `NUM_TESTS) begin
      $display("%d tests completed with %d errors", vectornum, errors);
      $finish;
    end
  end
endmodule

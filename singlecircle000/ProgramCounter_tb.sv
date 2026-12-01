/* 图 7.1 RISC-V 处理器状态器件 程序计数器 测试平台 */

`timescale 1ns / 1ps

module ProgramCounter_tb;

  `define NUM_TESTS 10

  logic [4:0] vectornum, errors;
  logic [63:0] testvectors[0:`NUM_TESTS-1];
  logic clk;
  logic [31:0] pc_in;
  logic [31:0] pc_out;
  logic [31:0] pc_out_expected;

  initial clk = 0;
  always #5 clk = ~clk;

  // 1. 实例化被测计数器模块 (DUT)
  ProgramCounter dut (
      .clk(clk),
      .pc_in(pc_in),
      .pc_out(pc_out)
  );

  initial begin
    clk = 0;
    pc_in = 0;
    vectornum = 0;
    errors = 0;
    $readmemh("ProgramCounter_tb_data.txt", testvectors);
    $dumpfile("ProgramCounter_tb.vcd");
    $dumpvars(0, dut);
  end

  // apply test vectors on rising edge of clk
  always @(posedge clk) begin
    #1;
    {pc_in, pc_out_expected} = testvectors[vectornum];
  end

  // check results on falling edge of clk
  always @(negedge clk) begin
    if (pc_out !== pc_out_expected) begin  // check result
      $display("Error: inputs = %b", {pc_in});
      $display(" outputs = %b (%b expected)", pc_out, pc_out_expected);
      errors = errors + 1;
    end
    vectornum = vectornum + 1;
    if (vectornum === `NUM_TESTS) begin
      $display("%d tests completed with %d errors", vectornum, errors);
      $finish;
    end
  end
endmodule

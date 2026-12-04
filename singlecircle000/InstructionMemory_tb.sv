/* 图 7.1 RISC-V 处理器状态器件 指令内存 测试平台 */

`timescale 1ns / 1ps

module InstructionMemory_tb;

  `define NUM_TESTS 10

  logic [4:0] vectornum, errors;
  logic [63:0] testvectors[0:`NUM_TESTS-1];
  logic CLK;
  logic [31:0] A;
  logic [31:0] RD;
  logic [31:0] RD_expected;

  initial CLK = 0;
  always #5 CLK = ~CLK;

  InstructionMemory #(
      .DEPTH(1024)
  ) dut (
      .CLK(CLK),
      .A  (A),
      .RD (RD)
  );

  initial begin
    CLK = 0;
    A = 0;
    vectornum = 0;
    errors = 0;
    $readmemh("InstructionMemory_mem.txt", dut.mem, 0, 9);
    $readmemh("InstructionMemory_tb_data.txt", testvectors);
    $dumpfile("InstructionMemory_tb.vcd");
    $dumpvars(0, dut);
  end

  // 上升沿过后施加地址。读是组合逻辑，本拍即可看到 RD。
  always @(posedge CLK) begin
    #1;
    {A, RD_expected} = testvectors[vectornum];
  end

  always @(negedge CLK) begin
    if (RD !== RD_expected) begin
      $display("Error: A=%h", A);
      $display("  RD=%h (%h expected)", RD, RD_expected);
      errors = errors + 1;
    end
    vectornum = vectornum + 1;
    if (vectornum === `NUM_TESTS) begin
      $display("%d tests completed with %d errors", vectornum, errors);
      $finish;
    end
  end
endmodule

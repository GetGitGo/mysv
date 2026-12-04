/* 图 7.1 RISC-V 处理器状态器件 数据内存 测试平台 */

`timescale 1ns / 1ps

module DataMemory_tb;

  `define NUM_TESTS 10

  logic [4:0] vectornum, errors;
  // {WE, A, WD, RD_expected}
  //  1   32  32  32   => 97 bits
  logic [96:0] testvectors[0:`NUM_TESTS-1];
  logic CLK;
  logic WE;
  logic [31:0] A;
  logic [31:0] WD;
  logic [31:0] RD;
  logic [31:0] RD_expected;

  initial CLK = 0;
  always #5 CLK = ~CLK;

  DataMemory #(
      .DEPTH(1024)
  ) dut (
      .CLK(CLK),
      .WE (WE),
      .A  (A),
      .WD (WD),
      .RD (RD)
  );

  initial begin
    CLK = 0;
    WE = 0;
    A = 0;
    WD = 0;
    vectornum = 0;
    errors = 0;
    $readmemh("DataMemory_mem.txt", dut.mem, 0, 9);
    $readmemh("DataMemory_tb_data.txt", testvectors);
    $dumpfile("DataMemory_tb.vcd");
    $dumpvars(0, dut);
  end

  // 上升沿过后施加地址。读是组合逻辑，本拍即可看到 RD。
  always @(posedge CLK) begin
    #1;
    {WE, A, WD, RD_expected} = testvectors[vectornum];
  end

  always @(negedge CLK) begin
    if (RD !== RD_expected) begin
      $display("Error: A=%h", A);
      $display("  WE=%b, WD=%h, RD=%h (%h expected)", WE, WD, RD, RD_expected);
      errors = errors + 1;
    end
    vectornum = vectornum + 1;
    if (vectornum === `NUM_TESTS) begin
      $display("%d tests completed with %d errors", vectornum, errors);
      $finish;
    end
  end
endmodule

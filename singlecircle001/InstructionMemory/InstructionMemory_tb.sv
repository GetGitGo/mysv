/* 图 7.1 RISC-V 处理器状态器件 指令内存 测试平台 */

`timescale 1ns / 1ps

module InstructionMemory_tb;

  `define NUM_TESTS 10

  logic [4:0] vector_num, errors;
  // {a, rd_expected}
  //  32 32          => 64 bits
  logic [63:0] test_vectors[0:`NUM_TESTS-1];
  logic clk;
  logic [31:0] a;
  logic [31:0] rd;
  logic [31:0] rd_expected;

  initial clk = 0;
  always #5 clk = ~clk;

  InstructionMemory #(
      .DEPTH(1024)
  ) dut (
      .CLK(clk),
      .A  (a),
      .RD (rd)
  );

  initial begin
    clk = 0;
    a = 0;
    vector_num = 0;
    errors = 0;
    $readmemh("InstructionMemory_mem.txt", dut.mem, 0, 9);
    $readmemh("InstructionMemory_tb_data.txt", test_vectors);
    $dumpfile("InstructionMemory_tb.vcd");
    $dumpvars(0, dut);
  end

  // 上升沿过后施加地址。读是组合逻辑，本拍即可看到 rd。
  always @(posedge clk) begin
    #1;
    {a, rd_expected} = test_vectors[vector_num];
  end

  always @(negedge clk) begin
    if (rd !== rd_expected) begin
      $display("Error: a=%h", a);
      $display("  rd=%h (%h expected)", rd, rd_expected);
      errors = errors + 1;
    end
    vector_num = vector_num + 1;
    if (vector_num === `NUM_TESTS) begin
      $display("%d tests completed with %d errors", vector_num, errors);
      $finish;
    end
  end
endmodule

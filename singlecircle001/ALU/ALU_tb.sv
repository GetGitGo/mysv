/* $5.2.4 ALU 模块 测试平台 */

`timescale 1ns / 1ps

module ALU_tb;

  `define NUM_TESTS 18

  logic [4:0] vector_num, errors;
  // {alu_control, a, b, alu_result_expected, flags_expected}
  //  3            32 32 32                   4                 => 103 bits
  // flags_expected = {carry, overflow, zero, negative}
  logic [102:0] test_vectors[0:`NUM_TESTS-1];
  logic [2:0] alu_control;
  logic [31:0] a;
  logic [31:0] b;
  logic [31:0] alu_result;
  logic [31:0] alu_result_expected;
  logic [3:0] flags_expected;
  logic [3:0] flags;

  ALU dut (
      .ALUControl(alu_control),
      .A(a),
      .B(b),
      .Carry(flags[3]),
      .Overflow(flags[2]),
      .Zero(flags[1]),
      .Negative(flags[0]),
      .ALUResult(alu_result)
  );

  initial begin
    errors = 0;
    vector_num = 0;
    $readmemh("ALU_tb_data.txt", test_vectors);
    while (vector_num < `NUM_TESTS) begin
      {alu_control, a, b, alu_result_expected, flags_expected} = test_vectors[vector_num];
      #1;
      if (alu_result !== alu_result_expected || flags !== flags_expected) begin
        $display("Error: alu_control=%b, a=%h, b=%h, alu_result=%h (%h expected), flags=%b (%b expected)",
                 alu_control, a, b, alu_result, alu_result_expected, flags, flags_expected);
        errors = errors + 1;
      end
      vector_num = vector_num + 1;
    end
    $display("Test completed with %d errors", errors);
    $finish;
  end
endmodule

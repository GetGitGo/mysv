/* 图 7.4 符号扩展模块 测试平台 */

`timescale 1ns / 1ps

module Extend_tb;

  `define NUM_TESTS 10

  logic [4:0] vector_num, errors;
  // {imm, imm_ext_expected}
  //  12   32                => 44 bits
  logic [43:0] test_vectors[0:`NUM_TESTS-1];
  logic [11:0] imm;
  logic [31:0] imm_ext;
  logic [31:0] imm_ext_expected;

  Extend dut (
      .Imm(imm),
      .ImmExt(imm_ext)
  );

  initial begin
    errors = 0;
    vector_num = 0;
    $readmemh("Extend_tb_data.txt", test_vectors);
    while (vector_num < `NUM_TESTS) begin
      {imm, imm_ext_expected} = test_vectors[vector_num];
      #1;
      if (imm_ext !== imm_ext_expected) begin
        $display("Error: imm=%h, imm_ext=%h (%h expected)", imm, imm_ext, imm_ext_expected);
        errors = errors + 1;
      end
      vector_num = vector_num + 1;
    end
    $display("Test completed with %d errors", errors);
    $finish;
  end
endmodule

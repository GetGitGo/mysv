/* 图 7.4 符号扩展模块 测试平台 */

`timescale 1ns / 1ps

module Extend_tb;

  `define NUM_TESTS 13

  logic [4:0] vector_num, errors;
  // {imm_src, imm, imm_ext_expected}
  //  4         28   32                 => 64 bits
  // imm_src 只用低 2 位，imm 只用低 25 位，高位补 0
  logic [63:0] test_vectors[0:`NUM_TESTS-1];
  logic [3:0] imm_src_pad;
  logic [27:0] imm_pad;
  logic [1:0] imm_src;
  logic [24:0] imm;
  logic [31:0] imm_ext;
  logic [31:0] imm_ext_expected;

  Extend dut (
      .ImmSrc(imm_src),
      .Imm(imm),
      .ImmExt(imm_ext)
  );

  initial begin
    errors = 0;
    vector_num = 0;
    $readmemh("Extend_tb_data.txt", test_vectors);
    while (vector_num < `NUM_TESTS) begin
      {imm_src_pad, imm_pad, imm_ext_expected} = test_vectors[vector_num];
      imm_src = imm_src_pad[1:0];
      imm = imm_pad[24:0];
      #1;
      if (imm_ext !== imm_ext_expected) begin
        $display("Error: imm_src=%b, imm=%h, imm_ext=%h (%h expected)", imm_src, imm, imm_ext,
                 imm_ext_expected);
        errors = errors + 1;
      end
      vector_num = vector_num + 1;
    end
    $display("Test completed with %d errors", errors);
    $finish;
  end
endmodule

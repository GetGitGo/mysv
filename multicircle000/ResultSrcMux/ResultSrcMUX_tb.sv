/* 图7.10 R-type指令的增强数据通路 测试代码 */

`timescale 1ns / 1ps

`define NUM_TESTS 10

module ResultSrcMUX_tb;

  logic [4:0] vector_num, errors;
  // {src_0, src_1, result_src, out_expected}
  //  32     32     4           32          => 100 bits
  // result_src 只用最低位，高位补 0
  logic [99:0] test_vectors[0:`NUM_TESTS-1];
  logic [31:0] src_0;
  logic [31:0] src_1;
  logic [3:0] result_src_pad;
  logic result_src;
  logic [31:0] out_actual;
  logic [31:0] out_expected;

  ResultSrcMUX dut (
      .src_0(src_0),
      .src_1(src_1),
      .ResultSrc(result_src),
      .out(out_actual)
  );

  initial begin
    errors = 0;
    vector_num = 0;
    $readmemh("ResultSrcMUX_tb_data.txt", test_vectors);
    while (vector_num < `NUM_TESTS) begin
      {src_0, src_1, result_src_pad, out_expected} = test_vectors[vector_num];
      result_src = result_src_pad[0];
      #1;
      if (out_actual !== out_expected) begin
        $display("Error: src_0=%h, src_1=%h, result_src=%b, out_actual=%h (%h expected)", src_0,
                 src_1, result_src, out_actual, out_expected);
        errors = errors + 1;
      end
      vector_num = vector_num + 1;
    end
    $display("Total errors: %d", errors);
    $finish;
  end
endmodule : ResultSrcMUX_tb

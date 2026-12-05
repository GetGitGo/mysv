/* 表 7.3 ALU 译码器 测试平台 */

`timescale 1ns / 1ps

module ALUDecoder_tb;

  `define NUM_TESTS 13

  logic [4:0] vector_num, errors;
  // {alu_op, func3, op5, func7, alu_control_expected}
  //  4        4      4    4      4                      => 20 bits
  // 各字段只用低位：alu_op 2 位，func3 3 位，op5、func7 各 1 位，结果 3 位
  logic [19:0] test_vectors[0:`NUM_TESTS-1];
  logic [3:0] alu_op_pad;
  logic [3:0] func3_pad;
  logic [3:0] op5_pad;
  logic [3:0] func7_pad;
  logic [3:0] alu_control_pad;
  logic [1:0] alu_op;
  logic [2:0] func3;
  logic op5;
  logic func7;
  logic [2:0] alu_control;
  logic [2:0] alu_control_expected;

  ALUDecoder dut (
      .ALUOp(alu_op),
      .func3(func3),
      .func7(func7),
      .op5(op5),
      .ALUControl(alu_control)
  );

  initial begin
    errors = 0;
    vector_num = 0;
    $readmemh("ALUDecoder_tb_data.txt", test_vectors);
    while (vector_num < `NUM_TESTS) begin
      {alu_op_pad, func3_pad, op5_pad, func7_pad, alu_control_pad} = test_vectors[vector_num];
      alu_op = alu_op_pad[1:0];
      func3 = func3_pad[2:0];
      op5 = op5_pad[0];
      func7 = func7_pad[0];
      alu_control_expected = alu_control_pad[2:0];
      #1;
      if (alu_control !== alu_control_expected) begin
        $display("Error: alu_op=%b, func3=%b, op5=%b, func7=%b, alu_control=%b (%b expected)",
                 alu_op, func3, op5, func7, alu_control, alu_control_expected);
        errors = errors + 1;
      end
      vector_num = vector_num + 1;
    end
    $display("Test completed with %d errors", errors);
    $finish;
  end

endmodule : ALUDecoder_tb

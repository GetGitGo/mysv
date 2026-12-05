/* 表 7.6 主译码器 测试平台 */

`timescale 1ns / 1ps

module MainDecoder_tb;

  `define NUM_TESTS 7

  logic [4:0] vector_num, errors;
  // {op, reg_write, imm_src, alu_src, mem_write, result_src, branch, alu_op, jump}
  //  8   4          4        4        4          4           4       4       4
  //     => 40 bits，各控制字段只用低位
  logic [39:0] test_vectors[0:`NUM_TESTS-1];
  logic [7:0] op_pad;
  logic [3:0] reg_write_pad, imm_src_pad, alu_src_pad, mem_write_pad;
  logic [3:0] result_src_pad, branch_pad, alu_op_pad, jump_pad;

  logic [6:0] op;
  logic reg_write;
  logic [1:0] imm_src;
  logic alu_src;
  logic mem_write;
  logic [1:0] result_src;
  logic branch;
  logic [1:0] alu_op;
  logic jump;

  logic reg_write_expected;
  logic [1:0] imm_src_expected;
  logic alu_src_expected;
  logic mem_write_expected;
  logic [1:0] result_src_expected;
  logic branch_expected;
  logic [1:0] alu_op_expected;
  logic jump_expected;

  MainDecoder dut (
      .Op(op),
      .RegWrite(reg_write),
      .ImmSrc(imm_src),
      .ALUSrc(alu_src),
      .MemWrite(mem_write),
      .ResultSrc(result_src),
      .Branch(branch),
      .ALUOp(alu_op),
      .Jump(jump)
  );

  initial begin
    errors = 0;
    vector_num = 0;
    $readmemh("MainDecoder_tb_data.txt", test_vectors);
    while (vector_num < `NUM_TESTS) begin
      {op_pad, reg_write_pad, imm_src_pad, alu_src_pad, mem_write_pad, result_src_pad, branch_pad,
       alu_op_pad, jump_pad} = test_vectors[vector_num];
      op = op_pad[6:0];
      reg_write_expected = reg_write_pad[0];
      imm_src_expected = imm_src_pad[1:0];
      alu_src_expected = alu_src_pad[0];
      mem_write_expected = mem_write_pad[0];
      result_src_expected = result_src_pad[1:0];
      branch_expected = branch_pad[0];
      alu_op_expected = alu_op_pad[1:0];
      jump_expected = jump_pad[0];
      #1;
      if (reg_write !== reg_write_expected || imm_src !== imm_src_expected ||
          alu_src !== alu_src_expected || mem_write !== mem_write_expected ||
          result_src !== result_src_expected || branch !== branch_expected ||
          alu_op !== alu_op_expected || jump !== jump_expected) begin
        $display("Error: op=%b", op);
        $display("  reg_write=%b (%b expected) imm_src=%b (%b expected)", reg_write,
                 reg_write_expected, imm_src, imm_src_expected);
        $display("  alu_src=%b (%b expected) mem_write=%b (%b expected)", alu_src, alu_src_expected,
                 mem_write, mem_write_expected);
        $display("  result_src=%b (%b expected) branch=%b (%b expected)", result_src,
                 result_src_expected, branch, branch_expected);
        $display("  alu_op=%b (%b expected) jump=%b (%b expected)", alu_op, alu_op_expected, jump,
                 jump_expected);
        errors = errors + 1;
      end
      vector_num = vector_num + 1;
    end
    $display("Test completed with %d errors", errors);
    $finish;
  end

endmodule : MainDecoder_tb

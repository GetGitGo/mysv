/* 图 7.13 控制单元 测试平台 */

`timescale 1ns / 1ps

module ControlUnit_tb;

  `define NUM_TESTS 12

  logic [4:0] vector_num, errors;
  // {zero, op, func3, func7, pc_src, result_src, mem_write, alu_src, imm_src, reg_write, alu_control}
  //  4     8   4      4       4       4           4          4        4        4          4
  //     => 48 bits，各字段只用低位
  logic [47:0] test_vectors[0:`NUM_TESTS-1];
  logic [3:0] zero_pad, func3_pad, func7_pad;
  logic [7:0] op_pad;
  logic [3:0] pc_src_pad, result_src_pad, mem_write_pad, alu_src_pad;
  logic [3:0] imm_src_pad, reg_write_pad, alu_control_pad;

  logic zero;
  logic [6:0] op;
  logic [2:0] func3;
  logic func7;
  logic pc_src;
  logic [1:0] result_src;
  logic mem_write;
  logic alu_src;
  logic [1:0] imm_src;
  logic reg_write;
  logic [3:0] alu_control;
  logic [2:0] data_extend_width;

  logic pc_src_expected;
  logic [1:0] result_src_expected;
  logic mem_write_expected;
  logic alu_src_expected;
  logic [1:0] imm_src_expected;
  logic reg_write_expected;
  logic [3:0] alu_control_expected;

  ControlUnit dut (
      .Zero(zero),
      .Op(op),
      .funct3(func3),
      .funct7_5(func7),
      .PCSrc(pc_src),
      .ResultSrc(result_src),
      .MemWrite(mem_write),
      .ALUSrc(alu_src),
      .ImmSrc(imm_src),
      .RegWrite(reg_write),
      .ALUControl(alu_control),
      .data_extend_width(data_extend_width)
  );

  initial begin
    errors = 0;
    vector_num = 0;
    $readmemh("ControlUnit_tb_data.txt", test_vectors);
    while (vector_num < `NUM_TESTS) begin
      {zero_pad, op_pad, func3_pad, func7_pad, pc_src_pad, result_src_pad, mem_write_pad, alu_src_pad,
       imm_src_pad, reg_write_pad, alu_control_pad} = test_vectors[vector_num];
      zero = zero_pad[0];
      op = op_pad[6:0];
      func3 = func3_pad[2:0];
      func7 = func7_pad[0];
      pc_src_expected = pc_src_pad[0];
      result_src_expected = result_src_pad[1:0];
      mem_write_expected = mem_write_pad[0];
      alu_src_expected = alu_src_pad[0];
      imm_src_expected = imm_src_pad[1:0];
      reg_write_expected = reg_write_pad[0];
      alu_control_expected = alu_control_pad;
      #1;
      if (pc_src !== pc_src_expected || result_src !== result_src_expected ||
          mem_write !== mem_write_expected || alu_src !== alu_src_expected ||
          imm_src !== imm_src_expected || reg_write !== reg_write_expected ||
          alu_control !== alu_control_expected) begin
        $display("Error: zero=%b op=%b func3=%b func7=%b", zero, op, func3, func7);
        $display("  pc_src=%b (%b expected) result_src=%b (%b expected)", pc_src, pc_src_expected,
                 result_src, result_src_expected);
        $display("  mem_write=%b (%b expected) alu_src=%b (%b expected)", mem_write,
                 mem_write_expected, alu_src, alu_src_expected);
        $display("  imm_src=%b (%b expected) reg_write=%b (%b expected) alu_control=%b (%b expected)",
                 imm_src, imm_src_expected, reg_write, reg_write_expected, alu_control,
                 alu_control_expected);
        errors = errors + 1;
      end
      vector_num = vector_num + 1;
    end
    $display("Test completed with %d errors", errors);
    $finish;
  end

endmodule : ControlUnit_tb

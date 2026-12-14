/* 图 7.15 单周期处理器 测试平台
   程序在 SingleCircleCPU_imem.txt，每条执行完后的 PC / 寄存器 / 数据存储器
   在 SingleCircleCPU_tb_data.txt。PC 在 ProgramCounter 里初值为 0。
*/

`timescale 1ns / 1ps

module SingleCircleCPU_tb;

  `define NUM_TESTS 153
  `define IMEM_WORDS 171

  logic clk;
  logic [7:0] vector_num, errors;
  // {pc, check_reg, rd, rd_data, check_mem, mem_word, mem_data}
  //  32  4          8   32       4          12        32
  //     => 124 bits。check_reg、check_mem、rd、mem_word 只用低位
  logic [123:0] test_vectors[0:`NUM_TESTS-1];
  logic [31:0] pc_pad, rd_data_pad, mem_data_pad;
  logic [7:0] rd_pad;
  logic [11:0] mem_word_pad;
  logic [3:0] check_reg_pad, check_mem_pad;

  logic [31:0] pc_expected, rd_data_expected, mem_data_expected;
  logic [4:0] rd;
  logic [11:0] mem_word;
  logic check_reg, check_mem;

  SingleCircleCPU dut (
      .CLK(clk)
  );

  string vcd_file;

  initial begin
    clk = 0;
    errors = 0;
    vector_num = 0;
    if (!$value$plusargs("VCD=%s", vcd_file)) vcd_file = "SingleCircleCPU.vcd";
    $dumpfile(vcd_file);
    $dumpvars(0, dut);
    $readmemh("SingleCircleCPU_imem.txt", dut.instructionMemory.mem, 0, `IMEM_WORDS - 1);
    $readmemh("SingleCircleCPU_tb_data.txt", test_vectors);
    while (vector_num < `NUM_TESTS) begin
      {pc_pad, check_reg_pad, rd_pad, rd_data_pad, check_mem_pad, mem_word_pad, mem_data_pad} =
          test_vectors[vector_num];
      pc_expected = pc_pad;
      check_reg = check_reg_pad[0];
      rd = rd_pad[4:0];
      rd_data_expected = rd_data_pad;
      check_mem = check_mem_pad[0];
      mem_word = mem_word_pad;
      mem_data_expected = mem_data_pad;
      #5 clk = 1;
      #1;
      if (dut.pc !== pc_expected) begin
        $display("Error: vector %0d pc=%h (%h expected)", vector_num, dut.pc, pc_expected);
        errors = errors + 1;
      end
      if (check_reg && dut.registerFile.regs[rd] !== rd_data_expected) begin
        $display("Error: vector %0d x%0d=%h (%h expected)", vector_num, rd, dut.registerFile.regs[rd],
                 rd_data_expected);
        errors = errors + 1;
      end
      if (check_mem && dut.dataMemory.mem[mem_word] !== mem_data_expected) begin
        $display("Error: vector %0d mem[%0d]=%h (%h expected)", vector_num, mem_word,
                 dut.dataMemory.mem[mem_word], mem_data_expected);
        errors = errors + 1;
      end
      #4 clk = 0;
      vector_num = vector_num + 1;
    end
    $display("Test completed with %d errors", errors);
    $finish;
  end

endmodule : SingleCircleCPU_tb

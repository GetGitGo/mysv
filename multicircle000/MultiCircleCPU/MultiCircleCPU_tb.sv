/* 多周期处理器测试平台
   程序：MultiCircleCPU_imem.txt（装入 Memory 前 4K 字指令区）
   期望：MultiCircleCPU_tb_data.txt（每条指令退休后的 PC / 寄存器 / 数据区）
   Memory：前 4K 字指令，后 8K 字数据；数据基址字节 0x4000（字索引 4096）
*/

`timescale 1ns / 1ps

module MultiCircleCPU_tb;

  `define NUM_TESTS 51
  `define IMEM_WORDS 60
  `define DMEM_BASE_WORD (1024 * 4)

  logic clk;
  logic reset;
  logic [7:0] vector_num, errors;
  // {pc, check_reg, rd, rd_data, check_mem, mem_word, mem_data}
  //  32  4          8   32       4          12        32  => 124
  logic [123:0] test_vectors[`NUM_TESTS];
  logic [31:0] pc_pad, rd_data_pad, mem_data_pad;
  logic [ 7:0] rd_pad;
  logic [11:0] mem_word_pad;
  logic [3:0] check_reg_pad, check_mem_pad;

  logic [31:0] pc_expected, rd_data_expected, mem_data_expected;
  logic [ 4:0] rd;
  logic [11:0] mem_word;
  logic check_reg, check_mem;

  MultiCircleCPU dut (
      .CLK  (clk),
      .RESET(reset)
  );

  string vcd_file;

  initial clk = 0;
  always #5 clk = ~clk;

  // 跑完一条指令：离开 Fetch，再回到 Fetch（#1 等 NBA，避免多吃一拍）
  task automatic run_one_instr;
    while (dut.controlUnit.mainFSM.state == 4'd0) @(posedge clk);
    while (1) begin
      @(posedge clk);
      #1;
      if (dut.controlUnit.mainFSM.state == 4'd0) break;
    end
  endtask

  initial begin
    reset = 1;
    errors = 0;
    vector_num = 0;
    if (!$value$plusargs("VCD=%s", vcd_file)) vcd_file = "MultiCircleCPU.vcd";
    $dumpfile(vcd_file);
    $dumpvars(0, dut);

    $readmemh("MultiCircleCPU_imem.txt", dut.memory.mem, 0, `IMEM_WORDS - 1);
    $readmemh("MultiCircleCPU_tb_data.txt", test_vectors);

    repeat (2) @(posedge clk);
    reset = 0;
    // 此时 state=Fetch、PC=0；run_one_instr 的首拍即取指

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

      run_one_instr();

      if (dut.pc !== pc_expected) begin
        $display("Error: vector %0d pc=%h (%h expected)", vector_num, dut.pc, pc_expected);
        errors = errors + 1;
      end
      if (check_reg && dut.registerFile.regs[rd] !== rd_data_expected) begin
        $display("Error: vector %0d x%0d=%h (%h expected)", vector_num, rd,
                 dut.registerFile.regs[rd], rd_data_expected);
        errors = errors + 1;
      end
      if (check_mem && dut.memory.mem[`DMEM_BASE_WORD+mem_word] !== mem_data_expected) begin
        $display("Error: vector %0d mem[%0d]=%h (%h expected)", vector_num,
                 `DMEM_BASE_WORD + mem_word, dut.memory.mem[`DMEM_BASE_WORD+mem_word],
                 mem_data_expected);
        errors = errors + 1;
      end
      vector_num = vector_num + 1;
    end
    $display("Test completed with %d errors", errors);
    $finish;
  end

endmodule : MultiCircleCPU_tb

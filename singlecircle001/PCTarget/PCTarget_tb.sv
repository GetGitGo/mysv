/* 图 7.8 程序计数器的增量计算 测试文件 */

`timescale 1ns / 1ps

module PCTarget_tb;

    `define NUM_TESTS 10

    logic [4:0] vector_num, errors;
    // {pc, imm_ext, pc_target_expected}
    //  32  32   32                  => 96 bits
    logic [95:0] test_vectors[0:`NUM_TESTS-1];

    logic [31:0] pc;
    logic signed [31:0] imm_ext;
    logic [31:0] pc_target;
    logic [31:0] pc_target_expected;

    PCTarget dut (
        .PC(pc),
        .ImmExt(imm_ext),
        .PCTarget(pc_target)
    );

    initial begin
        errors = 0;
        vector_num = 0;
        $readmemh("PCTarget_tb_data.txt", test_vectors);
        while (vector_num < `NUM_TESTS) begin
            {pc, imm_ext, pc_target_expected} = test_vectors[vector_num];
            #1;
            if (pc_target !== pc_target_expected) begin
                $display("Error: pc=%h, imm_ext=%h, pc_target=%h (%h expected)", pc, imm_ext, pc_target,
                         pc_target_expected);
                errors = errors + 1;
            end
            vector_num = vector_num + 1;
        end
        $display("Test completed with %d errors", errors);
        $finish;
    end

endmodule

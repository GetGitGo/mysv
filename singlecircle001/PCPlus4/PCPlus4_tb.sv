/* 图 7.8 程序计数器的增量计算 测试文件 */

`timescale 1ns / 1ps

module PCPlus4_tb;

    `define NUM_TESTS 10

    logic [4:0] vector_num, errors;
    // {pc, pc_plus_4_expected}
    //  32       32          => 64 bits
    logic [63:0] test_vectors[0:`NUM_TESTS-1];

    logic [31:0] pc;
    logic [31:0] pc_plus_4;
    logic [31:0] pc_plus_4_expected;

    PCPlus4 dut (
        .PC(pc),
        .PCPlus4(pc_plus_4)
    );

    initial begin
        errors = 0;
        vector_num = 0;
        $readmemh("PCPlus4_tb_data.txt", test_vectors);
        while (vector_num < `NUM_TESTS) begin
            {pc, pc_plus_4_expected} = test_vectors[vector_num];
            #1;
            if (pc_plus_4 !== pc_plus_4_expected) begin
                $display("Error: pc=%h, pc_plus_4=%h (%h expected)", pc, pc_plus_4,
                         pc_plus_4_expected);
                errors = errors + 1;
            end
            vector_num = vector_num + 1;
        end
        $display("Test completed with %d errors", errors);
        $finish;
    end

endmodule


/* 测试平台 */

`timescale 1ns / 1ps

module InstrDecoder_tb;

    `define NUM_TESTS 10

    logic [4:0] vector_num, errors;
    // {a, b, y_expected}
    //  32 32 32          => 96 bits
    logic [95:0] test_vectors[0:`NUM_TESTS-1];

    logic [31:0] a;
    logic [31:0] b;
    logic [31:0] y;
    logic [31:0] y_expected;

    InstrDecoder dut (
        .a(a),
        .b(b),
        .y(y)
    );

    initial begin
        errors = 0;
        vector_num = 0;
        $readmemh("InstrDecoder_tb_data.txt", test_vectors);
        while (vector_num < `NUM_TESTS) begin
            {a, b, y_expected} = test_vectors[vector_num];
            #1;
            if (y !== y_expected) begin
                $display("Error: a=%h, b=%h, y=%h (%h expected)", a, b, y, y_expected);
                errors = errors + 1;
            end
            vector_num = vector_num + 1;
        end
        $display("Test completed with %d errors", errors);
        $finish;
    end

endmodule : InstrDecoder_tb

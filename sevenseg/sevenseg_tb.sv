`timescale 1ns / 1ps

module sevenseg_tb;
    logic clk;

    logic [3:0] data;
    logic [6:0] segments;

    logic [6:0] segmentsexpected;
    logic [4:0] vectornum, errors;
    logic [10:0] testvectors[0:15];

    initial clk = 0;
    always #5 clk = ~clk;

    // 1. 实例化被测计数器模块 (DUT)
    sevenseg dut (
        .data(data),
        .segments(segments)
    );

    initial begin
        clk = 0;
        data = 0;
        vectornum = 0;
        errors = 0;
        $readmemb("sevenseg_tb_data.txt", testvectors);
        $dumpfile("sevenseg_tb.vcd");
        $dumpvars(0, dut);
    end

    // apply test vectors on rising edge of clk
    always @(posedge clk) begin
        #1;
        {data, segmentsexpected} = testvectors[vectornum];
    end

    // check results on falling edge of clk
    always @(negedge clk) begin
        if (segments !== segmentsexpected) begin  // check result
            $display("Error: inputs = %b", {data});
            $display(" outputs = %b (%b expected)", segments, segmentsexpected);
            errors = errors + 1;
        end
        vectornum = vectornum + 1;
        if (vectornum === 8'h10) begin
            $display("%d tests completed with %d errors", vectornum, errors);
            $finish;
        end
    end
endmodule

`timescale 1ns / 1ps

module sevenseg_tb;

    logic [3:0] data;
    logic [6:0] segments;

    // 1. 实例化被测计数器模块 (DUT)
    sevenseg dut (
        .data(data),
        .segments(segments)
    );

    // 3. 导出波形文件（供 GTKWave 或 VS Code Vaporview 查看）
    initial begin
        $dumpfile("sevenseg_tb.vcd");
        $dumpvars(0, sevenseg_tb);
    end

    // 4. 施加测试激励：先复位，再放开运行整整 30 个时钟周期
    initial begin
        // 终端实时打印数值变化
        $monitor("Time = %4t ns | data = %3d | segments = %3d", $time, data, segments);

        data = 4'h0;
        #20;
        assert (segments == 7'b111_1110)
        else $error("segments = %3d", segments);

        data = 4'h1;
        #20;
        assert (segments == 7'b011_0000)
        else $error("segments = %3d", segments);

        data = 4'h2;
        #20;
        assert (segments == 7'b110_1101)
        else $error("segments = %3d", segments);

        data = 4'h3;
        #20;
        assert (segments == 7'b111_1001)
        else $error("segments = %3d", segments);

        data = 4'h4;
        #20;
        assert (segments == 7'b011_0011)
        else $error("segments = %3d", segments);

        data = 4'h5;
        #20;
        assert (segments == 7'b101_1011)
        else $error("segments = %3d", segments);

        data = 4'h6;
        #20;
        assert (segments == 7'b101_1111)
        else $error("segments = %3d", segments);

        data = 4'h7;
        #20;
        assert (segments == 7'b111_0000)
        else $error("segments = %3d", segments);

        data = 4'h8;
        #20;
        assert (segments == 7'b111_1111)
        else $error("segments = %3d", segments);

        data = 4'h9;
        #20;
        assert (segments == 7'b111_0011)
        else $error("segments = %3d", segments);

        data = 4'hA;
        #20;
        assert (segments == 7'b111_0111)
        else $error("segments = %3d", segments);

        data = 4'hB;
        #20;
        assert (segments == 7'b001_1111)
        else $error("segments = %3d", segments);

        data = 4'hC;
        #20;
        assert (segments == 7'b100_1110)
        else $error("segments = %3d", segments);

        data = 4'hD;
        #20;
        assert (segments == 7'b011_1101)
        else $error("segments = %3d", segments);

        data = 4'hE;
        #20;
        assert (segments == 7'b100_1111)
        else $error("segments = %3d", segments);

        data = 4'hF;
        #20;
        assert (segments == 7'b100_0111)
        else $error("segments = %3d", segments);

        $display("=== 仿真结束，最终输出 segments = %3d ===", segments);
        $finish;
    end
endmodule

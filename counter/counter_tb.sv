`timescale 1ns / 1ps

module counter_tb;

  logic       clk;
  logic       rst;
  logic [6:0] count;

  // 1. 实例化被测计数器模块 (DUT)
  counter dut (
      .clk  (clk),
      .rst  (rst),
      .count(count)
  );

  // 2. 生成周期为 10ns 的时钟信号 (每 5ns 翻转一次)
  initial begin
    clk = 0;
    forever #5 clk = ~clk;
  end

  // 3. 导出波形文件（供 GTKWave 或 VS Code Vaporview 查看）
  initial begin
    $dumpfile("counter_tb.vcd");
    $dumpvars(0, counter_tb);
  end

  // 4. 施加测试激励：先复位，再放开运行整整 100 个时钟周期
  initial begin
    // 终端实时打印数值变化
    $monitor("Time = %4t ns | rst = %b | count = %3d", $time, rst, count);

    // 初始拉高复位信号，保持 2 个周期 (20ns)
    rst = 1;
    #20;

    // 在时钟下降沿释放复位（避免与上升沿产生竞争冲突）
    rst = 0;

    // 等待整整 100 个时钟周期 (100 * 10ns = 1000ns)
    repeat (100) @(posedge clk);

    // 稍微多留 2ns 让最后一个上升沿的 count <= count + 1 完成赋值并显示出来
    #2;
    $display("=== 仿真结束，最终计数值 count = %d ===", count);
    $finish;
  end

endmodule

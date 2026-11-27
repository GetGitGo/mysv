`timescale 1ns / 1ps

module divideby3FSM_tb;

  logic clk;
  logic reset;
  logic y;

  // 1. 实例化被测计数器模块 (DUT)
  divideby3FSM dut (
      .clk(clk),
      .reset(reset),
      .y(y)
  );

  // 2. 生成周期为 10ns 的时钟信号 (每 5ns 翻转一次)
  initial begin
    clk = 0;
    forever #5 clk = ~clk;
  end

  // 3. 导出波形文件（供 GTKWave 或 VS Code Vaporview 查看）
  initial begin
    $dumpfile("divideby3FSM_tb.vcd");
    $dumpvars(0, divideby3FSM_tb);
  end

  // 4. 施加测试激励：先复位，再放开运行整整 30 个时钟周期
  initial begin
    // 终端实时打印数值变化
    $monitor("Time = %4t ns | reset = %b | y = %3d", $time, reset, y);

    // 初始拉高复位信号，保持 2 个周期 (20ns)
    reset = 1;
    #20;

    // 在时钟下降沿释放复位（避免与上升沿产生竞争冲突）
    reset = 0;

    // 等待整整 30 个时钟周期 (30 * 10ns = 300ns)
    repeat (30) @(posedge clk);

    // 稍微多留 2ns 让最后一个上升沿的 y 完成赋值并显示出来
    #2;
    $display("=== 仿真结束，最终输出 y = %b ===", y);
    $finish;
  end

endmodule

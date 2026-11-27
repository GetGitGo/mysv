module counter (
    input  logic       clk,    // 时钟信号
    input  logic       rst,    // 同步高电平复位
    output logic [6:0] count   // 7 位计数器输出 (0 ~ 127)
);

    // 边沿触发时序逻辑（对应书里第 4 章标准的触发器写法）
    always_ff @(posedge clk) begin
        if (rst)
            count <= 7'd0;          // 复位时清零
        else
            count <= count + 7'd1;  // 每个时钟上升沿加 1
    end

endmodule

/*
requirements:
设计一个 32 位计数器，在每个时钟沿加 4, 或加载一个新的 32 位值 D，这取决于控制信号 Load。
当 Load = 1 时，加载新值 D。否则，它增加 4。 计数器具有复位和时钟输入，复位后，输出全为 0。
*/

module counter32 (
    input logic clk,
    input logic reset,
    input logic load,
    input logic [31:0] d,
    output logic [31:0] count
);

    always_ff @(posedge clk, posedge reset) begin
        if (reset) begin
            count <= 0;
        end else if (load) begin
            count <= d;
        end else begin
            count <= count + 4;
        end
    end
endmodule

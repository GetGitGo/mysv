/*
requirements:
移位寄存器包含时钟、串行输入 S_in、串行输出 S_out 和 N 位并行输出 Q_{N-1:0}。
在每个时钟上升沿，会从 S_in 移入新的一位，所有后续内容都向前移动，
移位寄存器的最后一位在 S_out 中。移位寄存器可以看作串行到并行转换器，
S_in 以串行（一次一位）的方式提供输入。在 N 个周期后，之前的 N 位输入可在 Q 处并行访问。
*/

module shiftreg #(
    parameter N = 8
) (
    input logic clk,
    input logic s_in,
    output logic s_out,
    output logic [N-1:0] q
);

    logic [N-1:0] shift_reg;

    always_ff @(posedge clk) begin
        shift_reg <= {shift_reg[N-2:0], s_in};
    end

    assign q = shift_reg;
    assign s_out = shift_reg[N-1];

endmodule

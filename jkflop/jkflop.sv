/*
**4.27** 为 JK 触发器编写一个 HDL 模块。触发器输入为 `clk`、`J` 和 `K`，输出为 `Q`。在时钟的上升沿，
如果 \(J=K=0\)，则 Q 保持其旧值。如果 \(J=1\)，将 Q 设置为 1；如果 \(K=1\) 则复位 Q；如果 \(J=K=1\)，则 Q 取反。
*/

module jkflop (
    input  logic clk,
    input  logic J,
    K,
    output logic Q
);

    always_ff @(posedge clk) begin
        if (J == 1 && K == 1) begin
            Q <= ~Q;
        end else if (J == 1) begin
            Q <= 1;
        end else if (K == 1) begin
            Q <= 0;
        end
    end
endmodule

/*
下一个状态和输出的表达式如下：

$$
S_1' = \bar{S}_1S_0 \qquad (3.4)
$$

$$
S_0' = \bar{S}_1\bar{S}_0
$$

$$
Y = \bar{S}_1\bar{S}_0 \qquad (3.5)
$$
*/

// S1 = ~S1 & S0
// S0 = ~S1 & ~S0
// Y = ~S1 & ~S0

module ex4_31 (
    input  logic clk,
    reset,
    output logic Y
);

    logic S1, S0;
    logic S1_next, S0_next;

    always_ff @(posedge clk, posedge reset) begin
        if (reset) begin
            S1 <= 0;
            S0 <= 0;
        end else begin
            S1 <= S1_next;
            S0 <= S0_next;
        end
    end

    always_comb begin
        S1_next = ~S1 & S0;
        S0_next = ~S1 & ~S0;
    end

    assign Y = ~S1 & ~S0;

endmodule

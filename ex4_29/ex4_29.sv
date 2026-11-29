/*
写出电路对应的下一个状态和输出表达式如下：
$$
S_1' = S_0\bar{A}_1A_0
$$

$$
S_0' = \bar{S}_1\bar{S}_0A_1A_0
$$

$$
\text{Unlock} = S_1
$$
*/

// S1 = S0 & ~A1 & A0
// S0 = ~S1 & ~S0 & A1 & A0
// Unlock = S1

module ex4_29 (
    input  logic clk,
    reset,
    A1,
    A0,
    output logic Unlock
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
        S1_next = S0 & ~A1 & A0;
        S0_next = ~S1 & ~S0 & A1 & A0;
    end

    assign Unlock = S1;

endmodule

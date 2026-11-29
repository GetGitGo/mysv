/*
requirements:
$$
S_1' = \bar{S}_1S_0B + S_1AB
$$

$$
S_0' = \bar{S}_1\bar{S}_0A
$$

$$
Q' = S_1AB
$$
*/

// S1 = ~S1 & S0 & B | S1 & A & B
// S0 = ~S1 & ~S0 & A
// Q = S1 & A & B

module ex4_33 (
    input  logic clk,
    reset,
    A,
    B,
    output logic Q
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
        S1_next = ~S1 & S0 & B | S1 & A & B;
        S0_next = ~S1 & ~S0 & A;
    end

    assign Q = S1 & A & B;
endmodule

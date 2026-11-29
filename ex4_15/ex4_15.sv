// (a) Y_a = AC + B'C
// (b) Y_b = A'
// (c) Y_c = A' + B'C' + B'D' + BD

module ex4_15 (
    input  logic A,
    B,
    C,
    D,
    output logic Y_a,
    Y_b,
    Y_c
);

    assign Y_a = A & C | ~B & C;
    assign Y_b = ~A;
    assign Y_c = ~A | ~B & ~C & ~D | ~B & D;

endmodule

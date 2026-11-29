/*
Y = ABC + D + (F + G)E
    = ABC + D + EF + EG
*/

module ex4_17 (
    input  logic A,
    B,
    C,
    D,
    E,
    F,
    G,
    output logic Y
);

    assign Y = A & B & C | D | (F | G) & E;

endmodule

module ex4_9 (
    input  logic a,
    b,
    c,
    output logic y
);

    mux8 m0 (
        {a, b, c};
        1'b0,1'b1,1'b0,1'b1,1'b1,1'b1,1'b0,1'b0,
        y);

endmodule

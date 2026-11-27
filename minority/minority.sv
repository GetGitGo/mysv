module minority (
    input  logic a,
    input  logic b,
    input  logic c,
    output logic y
);

    assign y = a + b + c < 2;
    // assign y = ~a & ~b | ~a & ~c | ~b & ~c;

endmodule

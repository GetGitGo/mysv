module gates (
    input  logic [3:0] a,
    b,
    output logic [3:0] yl,
    y2,
    y3,
    y4,
    y5
);
  /* five different two-input logic
gates acting on 4-bit busses */
  assign yl = a & b;  // AND
  assign y2 = a | b;  // OR
  assign y3 = a ^ b;  // XOR
  assign y4 = ~(a & b);  // NAND
  assign y5 = ~(a | b);  // NOR
endmodule

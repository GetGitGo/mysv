module mux4 (
    input  logic [3:0] dO,
    dl,
    d2,
    d3,
    input  logic [1:0] s,
    output logic [3:0] y
);
  logic [3:0] low, high;
  mux2 lowmux (
      d0,
      dl,
      s[0],
      low
  );
  mux2 highmux (
      d2,
      d3,
      s[0],
      high
  );
  mux2 finalmux (
      low,
      high,
      s[1],
      y
  );
endmodule

module mux2 (
    input  logic a,
    b,
    s,
    output logic y
);
  assign y = s ? b : a;
endmodule

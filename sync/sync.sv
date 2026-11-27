module sync (
    input  logic clk,
    input  logic d,
    output logic q
);
  logic nl;
  always_ff @(posedge clk) begin
    nl <= d;  // nonblocking
    q  <= nl;  // nonblocking
  end
endmodule

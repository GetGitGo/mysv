`timescale 1ns/1ns
module xiti4_3_tb;

logic [3:0] a;
logic y;

xiti4_3 dut(a, y);

initial begin
  a = 4'b0000;
  #10;
  a = 4'b0001;
  #10;
endmodule
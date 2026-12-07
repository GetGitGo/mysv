/*
*/

`timescale 1ns / 1ps

module InstrDecoder (
    input  logic [31:0] a,
    input  logic [31:0] b,
    output logic [31:0] y
);

    assign y = a;

endmodule : InstrDecoder

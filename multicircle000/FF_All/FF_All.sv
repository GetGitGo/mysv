/*
*/

`timescale 1ns / 1ps

module FF_All (
    input logic clk,
    input logic reset,
    input logic IRWrite,
    input logic [31:0] PC,
    input logic [31:0] ReadData,
    input logic [31:0] RD1,
    input logic [31:0] RD2,
    input logic [31:0] ALUResult,
    output logic [31:0] OldPC,
    output logic [31:0] Instr,
    output logic [31:0] Data,
    output logic [31:0] A,
    output logic [31:0] B,
    output logic [31:0] ALUOut
);

  always_ff @(posedge clk or posedge reset) begin
    if (reset) begin
      OldPC  <= 32'b0;
      Instr  <= 32'b0;
      Data   <= 32'b0;
      A      <= 32'b0;
      B      <= 32'b0;
      ALUOut <= 32'b0;
    end else begin
      if (IRWrite) begin
        OldPC <= PC;
        Instr <= ReadData;
      end
      Data   <= ReadData;
      A      <= RD1;
      B      <= RD2;
      ALUOut <= ALUResult;
    end
  end : FF_All
endmodule : FF_All

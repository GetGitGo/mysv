/*
图7.13 单周期处理器控制单元
*/

`timescale 1ns / 1ps

`include "../MainDecoder/MainDecoder.sv"
`include "../ALUDecoder/ALUDecoder.sv"

module ControlUnit (
    input logic Carry,
    input logic Overflow,
    input logic Zero,
    input logic Negative,
    input logic [6:0] Op,
    input logic [2:0] funct3,
    input logic funct7_5,
    output logic [1:0] PCSrc,
    output logic [2:0] ResultSrc,
    output logic MemWrite,
    output logic ALUSrc,
    output logic [2:0] ImmSrc,
    output logic RegWrite,
    output logic [3:0] ALUControl,
    output logic [2:0] data_extend_width
);

  logic [1:0] alu_op;
  logic branch;
  logic jump;

  MainDecoder mainDecoder (
      .Op(Op),
      .RegWrite(RegWrite),
      .ImmSrc(ImmSrc),
      .ALUSrc(ALUSrc),
      .MemWrite(MemWrite),
      .ResultSrc(ResultSrc),
      .Branch(branch),
      .ALUOp(alu_op),
      .Jump(jump)
  );

  ALUDecoder aluDecoder (
      .ALUOp(alu_op),
      .func3(funct3),
      .func7_5(funct7_5),
      .op5(Op[5]),
      .ALUControl(ALUControl)
  );

  always_comb begin
    case (funct3)
      3'b000:  // beq
      PCSrc = (Op == 7'b1100111) ? 2'b10 : {1'b0, (branch & Zero) | jump};
      3'b001:  // bne
      PCSrc = {1'b0, (branch & ~Zero) | jump};
      3'b100:  // blt
      PCSrc = {1'b0, (branch & (Negative ^ Overflow)) | jump};
      3'b101:  // bge
      PCSrc = {1'b0, (branch & ~(Negative ^ Overflow)) | jump};
      3'b110:  // bltu
      PCSrc = {1'b0, (branch & Carry) | jump};
      3'b111:  // bgeu
      PCSrc = {1'b0, (branch & ~Carry) | jump};
      default: PCSrc = jump;
    endcase
  end

  assign data_extend_width = funct3;

endmodule : ControlUnit

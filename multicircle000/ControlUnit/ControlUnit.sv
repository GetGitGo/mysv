/*
图7.13 单周期处理器控制单元
*/

`timescale 1ns / 1ps

`include "../MainDecoder/MainDecoder.sv"
`include "../ALUDecoder/ALUDecoder.sv"

module ControlUnit (
    input logic Zero,
    input logic [6:0] Op,
    input logic [2:0] funct3,
    input logic funct7_5,
    output logic PCSrc,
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

  assign PCSrc = (branch & Zero) | jump;
  assign data_extend_width = funct3;

endmodule : ControlUnit

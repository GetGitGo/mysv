/*
图7.13 单周期处理器控制单元
*/

`timescale 1ns / 1ps

`include "../MainFSM/MainFSM.sv"
`include "../ALUDecoder/ALUDecoder.sv"
`include "../InstrDecoder/InstrDecoder.sv"

module ControlUnit (
    input logic CLK,
    input logic RESET,
    input logic Zero,
    input logic [6:0] Op,
    input logic [2:0] funct3,
    input logic funct7_5,
    output logic PCWrite,
    output logic RegWrite,
    output logic MemWrite,
    output logic IRWrite,
    output logic [2:0] ResultSrc,
    output logic [1:0] ALUSrcB,
    output logic [1:0] ALUSrcA,
    output logic AdrSrc,
    output logic [3:0] ALUControl,
    output logic [2:0] ImmSrc
);

  logic Branch, PCUpdate;

  MainFSM mainFSM (
      .CLK(CLK),
      .RESET(RESET),
      .Op(Op),
      .Branch(Branch),
      .PCUpdate(PCUpdate),
      .RegWrite(RegWrite),
      .MemWrite(MemWrite),
      .IRWrite(IRWrite),
      .ResultSrc(ResultSrc),
      .ALUSrcB(ALUSrcB),
      .ALUSrcA(ALUSrcA),
      .AdrSrc(AdrSrc),
      .ALUOp(ALUOp)
  );

  ALUDecoder aluDecoder (
      .ALUOp(alu_op),
      .func3(funct3),
      .func7_5(funct7_5),
      .op5(Op[5]),
      .ALUControl(ALUControl)
  );

  InstrDecoder instrDecoder (
      .Op(Op),
      .ImmSrc(ImmSrc)
  );

  assign PCWrite = (Zero & Branch) | PCUpdate;
endmodule : ControlUnit

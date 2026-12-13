/*
图7.13 单周期处理器控制单元
*/

`timescale 1ns / 1ps

`include "../MainFSM/MainFSM.sv"
`include "../ALUDecoder/ALUDecoder.sv"
`include "../ImmSrcDecoder/ImmSrcDecoder.sv"

module ControlUnit (
    input logic CLK,
    input logic RESET,
    input logic Carry,
    input logic Overflow,
    input logic Zero,
    input logic Negative,
    input logic [6:0] Op,
    input logic [2:0] funct3,
    input logic funct7_5,
    output logic PCWrite,
    output logic RegWrite,
    output logic MemWrite,
    output logic IRWrite,
    output logic [1:0] ResultSrc,
    output logic [1:0] ALUSrcB,
    output logic [1:0] ALUSrcA,
    output logic AdrSrc,
    output logic [3:0] ALUControl,
    output logic [2:0] ImmSrc
);

  logic Branch, PCUpdate;
  logic [1:0] alu_op;

  MainFSM mainFSM (
      .CLK(CLK),
      .RESET(RESET),
      .op(Op),
      .Branch(Branch),
      .PCUpdate(PCUpdate),
      .RegWrite(RegWrite),
      .MemWrite(MemWrite),
      .IRWrite(IRWrite),
      .ResultSrc(ResultSrc),
      .ALUSrcB(ALUSrcB),
      .ALUSrcA(ALUSrcA),
      .AdrSrc(AdrSrc),
      .ALUOp(alu_op)
  );

  ALUDecoder aluDecoder (
      .ALUOp(alu_op),
      .func3(funct3),
      .func7_5(funct7_5),
      .op5(Op[5]),
      .ALUControl(ALUControl)
  );

  ImmSrcDecoder immSrcDecoder (
      .op(Op),
      .ImmSrc(ImmSrc)
  );

  // assign PCWrite = (Zero & Branch) | PCUpdate;
  always_comb begin
    case (funct3)
      3'b000:  // beq
      PCWrite = (Branch & Zero) | PCUpdate;
      3'b001:  // bne
      PCWrite = (Branch & ~Zero) | PCUpdate;
      3'b100:  // blt
      PCWrite = (Branch & (Negative ^ Overflow)) | PCUpdate;
      3'b101:  // bge
      PCWrite = (Branch & ~(Negative ^ Overflow)) | PCUpdate;
      3'b110:  // bltu
      PCWrite = (Branch & Carry) | PCUpdate;
      3'b111:  // bgeu
      PCWrite = (Branch & ~Carry) | PCUpdate;
      default: PCWrite = PCUpdate;
    endcase
  end
endmodule : ControlUnit

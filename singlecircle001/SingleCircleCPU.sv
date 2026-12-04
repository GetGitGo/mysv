`timescale 1ns / 1ps

module SingleCircleCPU (
    input logic CLK
);

  logic [31:0] pc;
  logic [31:0] pc_next;
  logic [31:0] instruction;
  logic [11:0] imm;
  logic [31:0] imm_ext;
  logic we3;
  logic [4:0] a1;
  logic [4:0] a2;
  logic [4:0] a3;
  logic [31:0] rd1;
  logic [31:0] rd2;
  logic [31:0] wd3;
  logic [2:0] alu_control;
  logic [31:0] a;
  logic [31:0] b;
  logic [31:0] alu_result;

  ProgramCounter programCounter (
      .CLK(CLK),
      .PCNext(pc_next),
      .PC(pc)
  );

  InstructionMemory instructionMemory (
      .CLK(CLK),
      .A  (pc),
      .RD (instruction)
  );

  Extend extend (
      .Imm(imm),
      .ImmExt(imm_ext)
  );

  RegisterFile registerFile (
      .CLK(CLK),
      .WE3(we3),
      .A1 (a1),
      .A2 (a2),
      .A3 (a3),
      .RD1(rd1),
      .RD2(rd2),
      .WD3(wd3)
  );

  ALU alu (
      .ALUControl(alu_control),
      .A(a),
      .B(b),
      .ALUResult(alu_result)
  );

  DataMemory dataMemory (
      .CLK(CLK),
      .WE (we3),
      .A  (alu_result),
      .WD (wd3),
      .RD (data_out)
  );
endmodule : SingleCircleCPU

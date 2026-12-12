/* $ 7.3 单周期处理器
**R-type**
| 31:25  | 24:20 | 19:15 | 14:12  | 11:7 | 6:0  |
| :---:  | :---: | :---: | :---:  |:---: |:---: |
| funct7 |  rs2  |  rs1  | funct3 |  rd  |  op  |
|  7 位  | 5 位  | 5 位  |  3 位  | 5 位 | 7 位 |

**I-type**
|  31:20  | 19:15 | 14:12  | 11:7 | 6:0  |
|  :---:  | :---: | :---:  |:---: |:---: |
| imm₁₁:₀ |  rs1  | funct3 |  rd  |  op  |
|  12 位  | 5 位  |  3 位  | 5 位 | 7 位 |

**S/B-type 指令格式**
|    位域    |   31:25    | 24:20 | 19:15 | 14:12  |   11:7    | 6:0  |
|   :---:    |   :---:    | :---: | :---: | :---:  |   :---:   |:---: |
| **S-type** |  imm₁₁:₅   |  rs2  |  rs1  | funct3 |  imm₄:₀   |  op  |
| **B-type** | imm₁₂,₁₀:₅ |  rs2  |  rs1  | funct3 | imm₄:₁,₁₁ |  op  |
|    位数    |    7 位    | 5 位  | 5 位  |  3 位  |   5 位    | 7 位 |

**U/J-type 指令格式**
|    位域    |        31:12        | 11:7 | 6:0  |
|   :---:    |        :---:        |:---: |:---: |
| **U-type** |      imm₃₁:₁₂       |  rd  |  op  |
| **J-type** | imm₂₀,₁₉:₁₂,₁₁,₁₀:₁ |  rd  |  op  |
|    位数    |        20 位        | 5 位 | 7 位 |

当前支持的指令：
lw, sw, add, sub, and, or, slt, beq, addi, andi, ori, slti, jal

RISCV32I 指令集:


*/

`timescale 1ns / 1ps

`include "../ProgramCounter/ProgramCounter.sv"
`include "../PCPlus4/PCPlus4.sv"
`include "../ControlUnit/ControlUnit.sv"
`include "../PCTarget/PCTarget.sv"
`include "../PCSrcMUX/PCSrcMUX.sv"
`include "../InstructionMemory/InstructionMemory.sv"
`include "../Extend/Extend.sv"
`include "../RegisterFile/RegisterFile.sv"
`include "../ALU/ALU.sv"
`include "../DataMemory/DataMemory.sv"
`include "../ResultSrcMUX/ResultSrcMUX.sv"
`include "../ALUSrcMUX/ALUSrcMUX.sv"

module SingleCircleCPU (
    input logic CLK
);

  logic [31:0] pc;
  logic [31:0] pc_next;
  logic [31:0] pc_plus_4;
  logic [31:0] pc_target;
  logic [31:0] instruction;
  logic [31:0] imm_ext;
  logic [2:0] imm_src;
  logic reg_write;
  logic alu_src;
  logic mem_write;
  logic [2:0] result_src;
  logic [1:0] pc_src;
  logic [3:0] alu_control;
  logic [31:0] alu_result;
  logic [31:0] alu_src_mux_out;
  logic [31:0] result_src_mux_out;
  logic [31:0] reg_1;
  logic [31:0] reg_2;
  logic [31:0] read_data;
  logic zero;
  logic carry;
  logic overflow;
  logic negative;
  logic [2:0] data_extend_width;

  PCSrcMUX pcSrcMUX (
      .src_0(pc_plus_4),
      .src_1(pc_target),
      .src_2(alu_result),
      .PCSrc(pc_src),
      .out  (pc_next)
  );

  ProgramCounter programCounter (
      .CLK(CLK),
      .PCNext(pc_next),
      .PC(pc)
  );

  PCPlus4 pcPlus4 (
      .PC(pc),
      .PCPlus4(pc_plus_4)
  );

  PCTarget pcTarget (
      .PC(pc),
      .ImmExt(imm_ext),
      .PCTarget(pc_target)
  );

  InstructionMemory instructionMemory (
      .CLK(CLK),
      .A  (pc),
      .RD (instruction)
  );

  Extend extend (
      .ImmSrc(imm_src),
      .Imm(instruction[31:7]),
      .ImmExt(imm_ext)
  );

  RegisterFile registerFile (
      .CLK(CLK),
      .WE3(reg_write),
      .A1 (instruction[19:15]),
      .A2 (instruction[24:20]),
      .A3 (instruction[11:7]),
      .RD1(reg_1),
      .RD2(reg_2),
      .WD3(result_src_mux_out)
  );

  ALUSrcMUX aluSrcMUX (
      .src_0(reg_2),
      .src_1(imm_ext),
      .ALUSrc(alu_src),
      .out(alu_src_mux_out)
  );

  ALU aluMod (
      .ALUControl(alu_control),
      .A(reg_1),
      .B(alu_src_mux_out),
      .Carry(carry),
      .Overflow(overflow),
      .Zero(zero),
      .Negative(negative),
      .ALUResult(alu_result)
  );

  DataMemory dataMemory (
      .CLK(CLK),
      .WE(mem_write),
      .extend_width(data_extend_width),
      .A(alu_result),
      .WD(reg_2),
      .RD(read_data)
  );

  ResultSrcMUX resultSrcMUX (
      .src_0(alu_result),
      .src_1(read_data),
      .src_2(pc_plus_4),
      .src_3(imm_ext),
      .src_4(pc_target),
      .ResultSrc(result_src),
      .out(result_src_mux_out)
  );

  ControlUnit ControlUnit (
      .Carry(carry),
      .Overflow(overflow),
      .Zero(zero),
      .Negative(negative),
      .Op(instruction[6:0]),
      .funct3(instruction[14:12]),
      .funct7_5(instruction[30]),
      .PCSrc(pc_src),
      .ResultSrc(result_src),
      .MemWrite(mem_write),
      .ALUSrc(alu_src),
      .ImmSrc(imm_src),
      .RegWrite(reg_write),
      .ALUControl(alu_control),
      .data_extend_width(data_extend_width)
  );

endmodule : SingleCircleCPU

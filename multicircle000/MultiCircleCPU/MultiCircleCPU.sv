/* $ 7.3 多周期处理器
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
lw, sw, add, sub, and, or, slt, beq/bne/blt/bge/bltu/bgeu,
addi, andi, ori, slti, lui, auipc, jal, jalr

RISCV32I 指令集:


*/

`timescale 1ns / 1ps

`include "../AdrSrcMux/AdrSrcMUX.sv"
`include "../ALU/ALU.sv"
`include "../ALUSrcMuxA/ALUSrcMuxA.sv"
`include "../ALUSrcMuxB/ALUSrcMuxB.sv"
`include "../ControlUnit/ControlUnit.sv"
`include "../Extend/Extend.sv"
`include "../FF_All/FF_All.sv"
`include "../Memory/Memory.sv"
`include "../ProgramCounter/ProgramCounter.sv"
`include "../RegisterFile/RegisterFile.sv"
`include "../ResultSrcMux/ResultSrcMUX.sv"

module MultiCircleCPU (
    input logic CLK,
    input logic RESET
);

  // ---- 控制 ----
  logic        pc_write;
  logic        reg_write;
  logic        mem_write;
  logic        ir_write;
  logic [ 1:0] result_src;
  logic [ 1:0] alu_src_b;
  logic [ 1:0] alu_src_a;
  logic        adr_src;
  logic [ 3:0] alu_control;
  logic [ 2:0] imm_src;
  logic        zero;
  logic        carry;
  logic        overflow;
  logic        negative;

  // ---- 数据通路 ----
  logic [31:0] pc;
  logic [31:0] pc_next;
  logic [31:0] adr;
  logic [31:0] read_data;
  logic [31:0] old_pc;
  logic [31:0] instr;
  logic [31:0] data;
  logic [31:0] rd1;
  logic [31:0] rd2;
  logic [31:0] a;
  logic [31:0] b;
  logic [31:0] alu_out;
  logic [31:0] imm_ext;
  logic [31:0] alu_src_a_out;
  logic [31:0] alu_src_b_out;
  logic [31:0] alu_result;
  logic [31:0] result;

  assign pc_next = pc_write ? result : pc;

  ProgramCounter programCounter (
      .CLK(CLK),
      .RESET(RESET),
      .PCNext(pc_next),
      .PC(pc)
  );

  AdrSrcMUX adrSrcMUX (
      .src_0 (pc),
      .src_1 (result),
      .AdrSrc(adr_src),
      .out   (adr)
  );

  // 取指 AdrSrc=0 时读整字；访存时按 funct3 扩展
  Memory memory (
      .CLK(CLK),
      .RESET(RESET),
      .WE(mem_write),
      .extend_width(adr_src ? instr[14:12] : 3'b010),
      .A(adr),
      .WD(b),
      .RD(read_data)
  );

  FF_All ff_all (
      .CLK(CLK),
      .RESET(RESET),
      .IRWrite(ir_write),
      .PC(pc),
      .ReadData(read_data),
      .RD1(rd1),
      .RD2(rd2),
      .ALUResult(alu_result),
      .OldPC(old_pc),
      .Instr(instr),
      .Data(data),
      .A(a),
      .B(b),
      .ALUOut(alu_out)
  );

  RegisterFile registerFile (
      .CLK(CLK),
      .RESET(RESET),
      .WE3(reg_write),
      .A1(instr[19:15]),
      .A2(instr[24:20]),
      .A3(instr[11:7]),
      .RD1(rd1),
      .RD2(rd2),
      .WD3(result)
  );

  Extend extend (
      .ImmSrc(imm_src),
      .Imm(instr[31:7]),
      .ImmExt(imm_ext)
  );

  ALUSrcMuxA aluSrcMuxA (
      .src_0  (pc),
      .src_1  (old_pc),
      .src_2  (a),
      .ALUSrcA(alu_src_a),
      .out    (alu_src_a_out)
  );

  ALUSrcMuxB aluSrcMuxB (
      .src_0  (b),
      .src_1  (imm_ext),
      .src_2  (32'd4),
      .ALUSrcB(alu_src_b),
      .out    (alu_src_b_out)
  );

  ALU alu (
      .ALUControl(alu_control),
      .A(alu_src_a_out),
      .B(alu_src_b_out),
      .Carry(carry),
      .Overflow(overflow),
      .Zero(zero),
      .Negative(negative),
      .ALUResult(alu_result)
  );

  ResultSrcMUX resultSrcMUX (
      .ResultSrc({1'b0, result_src}),
      .src_0(alu_out),
      .src_1(data),
      .src_2(alu_result),
      .src_3(imm_ext),
      .src_4(32'b0),
      .out(result)
  );

  ControlUnit controlUnit (
      .CLK(CLK),
      .RESET(RESET),
      .Carry(carry),
      .Overflow(overflow),
      .Zero(zero),
      .Negative(negative),
      .Op(instr[6:0]),
      .funct3(instr[14:12]),
      .funct7_5(instr[30]),
      .PCWrite(pc_write),
      .RegWrite(reg_write),
      .MemWrite(mem_write),
      .IRWrite(ir_write),
      .ResultSrc(result_src),
      .ALUSrcB(alu_src_b),
      .ALUSrcA(alu_src_a),
      .AdrSrc(adr_src),
      .ALUControl(alu_control),
      .ImmSrc(imm_src)
  );

endmodule : MultiCircleCPU

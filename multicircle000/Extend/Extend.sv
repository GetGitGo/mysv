/* 图 7.4 符号扩展模块 */
/*
**表 7.1　ImmSrc 编码**
| ImmSrc | ImmExt                                                             | 类型 | 说明              |
| :---:  | :---                                                               |:---: | :---             |
|   00   | `{{20{Instr[31]}}, Instr[31:20]}`                                  |  I   | 12 位有符号立即数 |
|   01   | `{{20{Instr[31]}}, Instr[31:25], Instr[11:7]}`                     |  S   | 12 位有符号立即数 |
|   10   | `{{20{Instr[31]}}, Instr[7], Instr[30:25], Instr[11:8], 1'b0}`     |  B   | 13 位有符号立即数 |


**表 7.5　ImmSrc 编码**
| 类型 | ImmSrc | ImmExt                                                             | 说明              |
|:---: | :---:  | :---                                                               | :---:             |
|  I   |   000   | `{{20{Instr[31]}}, Instr[31:20]}`                                  | 12 位有符号立即数 |
|  S   |   001   | `{{20{Instr[31]}}, Instr[31:25], Instr[11:7]}`                     | 12 位有符号立即数 |
|  B   |   010   | `{{20{Instr[31]}}, Instr[7], Instr[30:25], Instr[11:8], 1'b0}`     | 13 位有符号立即数 |
|  J   |   011   | `{{12{Instr[31]}}, Instr[19:12], Instr[20], Instr[30:21], `1'b0`}` | 21 位有符号立即数 |
|  U   |   100   | `{Instr[31:12], 12'b0}`                                            | 32 位有符号立即数 |
*/

`timescale 1ns / 1ps

`include "../Extend/ExtendDefs.svh"

module Extend (
    input  logic [ 2:0] ImmSrc,
    input  logic [24:0] Imm,
    output logic [31:0] ImmExt
);

  always_comb begin
    case (ImmSrc)
      `IMM_SRC_I: ImmExt = {{20{Imm[24]}}, Imm[24:13]};
      `IMM_SRC_S: ImmExt = {{20{Imm[24]}}, Imm[24:18], Imm[4:0]};
      `IMM_SRC_B: ImmExt = {{20{Imm[24]}}, Imm[0], Imm[23:18], Imm[4:1], 1'b0};
      `IMM_SRC_J: ImmExt = {{12{Imm[24]}}, Imm[12:5], Imm[13], Imm[23:14], 1'b0};
      `IMM_SRC_U: ImmExt = {Imm[24:5], 12'b0};
      default: ImmExt = 32'b0;
    endcase
  end

endmodule : Extend

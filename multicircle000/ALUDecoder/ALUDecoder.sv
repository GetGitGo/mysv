/*
**表 7.3　ALU 译码器真值表**

| ALUOp | funct3 | {op₅, funct7₅} |       ALUControl         |  指令  |
| :---: | :---:  |     :---:      |          :---:           | :---:  |
|  00   |   x    |       x        |        0000（加）        | lw、sw |
|  01   |   x    |       x        |        0001（减）        |  beq   |
|  10   |  000   |   00, 01, 10   |        0000（加）        |  add   |
|  10   |  000   |       11       |        0001（减）        |  sub   |
|  10   |  001   |       x        |       0100（左移）       |  sll   |
|  10   |  010   |       x        |  0101（signed小于置位）  |  slt   |
|  10   |  011   |       x        | 0110（unsigned小于置位） |  sltu  |
|  10   |  100   |       x        |        0111（异或）      |   xor  |
|  10   |  101   |       x0       |        1000（逻辑右移）  |   srli |
|  10   |  101   |       x1       |        1001（算术右移）  |   srai |
|  10   |  110   |       x        |        0011（或）        |   or   |
|  10   |  111   |       x        |        0010（与）        |  and   |
*/

`timescale 1ns / 1ps

`include "../ALU/ALUDefs.svh"

module ALUDecoder (
    input logic [1:0] ALUOp,
    input logic [2:0] func3,
    input logic func7_5,
    input logic op5,
    output logic [3:0] ALUControl
);

  always_comb begin
    case (ALUOp)
      2'b00:   ALUControl = `ALU_ADD;
      2'b01:   ALUControl = `ALU_SUB;
      2'b10: begin
        case (func3)
          3'b000: begin
            if ({op5, func7_5} == 2'b11) ALUControl = `ALU_SUB;
            else ALUControl = `ALU_ADD;
          end
          3'b001:  ALUControl = `ALU_SLL;
          3'b010:  ALUControl = `ALU_SLT;
          3'b011:  ALUControl = `ALU_SLTU;
          3'b100:  ALUControl = `ALU_XOR;
          3'b101: begin
            if (func7_5 == 1'b0) ALUControl = `ALU_SRL;
            else if (func7_5 == 1'b1) ALUControl = `ALU_SRA;
            else ALUControl = 4'bxxxx;
          end
          3'b110:  ALUControl = `ALU_OR;
          3'b111:  ALUControl = `ALU_AND;
          default: ALUControl = 4'bxxxx;
        endcase
      end
      default: ALUControl = 4'bxxxx;
    endcase
  end
endmodule : ALUDecoder

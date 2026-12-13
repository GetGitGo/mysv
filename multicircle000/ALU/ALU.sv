/* $5.2.4 ALU 模块 */
/*
| ALUControl₃:₀| 功能     |
|--------------|----------|
| 0000          | 加       |
| 0001          | 减       |
| 0010          | 与       |
| 0011          | 或       |
| 0100          | 左移     |
| 0101          | signed小于置位 |
| 0110          | unsigned小于置位 |
| 0111          | 异或       |
| 1000          | 逻辑右移       |
| 1001          | 算术右移       |
*/
/*
ALU flags:
| Index | Flag     | 说明       |
|-------|----------|------------|
| 1     | Carry    | 进位标志位 |
| 2     | Overflow | 溢出标志位 |
| 3     | Zero     | 零标志位   |
| 4     | Negative | 负标志位   |
*/

`timescale 1ns / 1ps

`include "../ALU/ALUDefs.svh"

module ALU (
    input logic [3:0] ALUControl,
    input logic [31:0] A,
    input logic [31:0] B,
    output logic Carry,
    output logic Overflow,
    output logic Zero,
    output logic Negative,
    output logic [31:0] ALUResult
);

  logic [32:0] sum_ext;
  logic [32:0] diff_ext;

  always_comb begin
    sum_ext  = {1'b0, A} + {1'b0, B};
    diff_ext = {1'b0, A} - {1'b0, B};
    case (ALUControl)
      `ALU_ADD: begin
        ALUResult = signed'(A) + signed'(B);
        Carry     = sum_ext[32];
        Overflow  = ~(A[31] ^ B[31]) & (A[31] ^ ALUResult[31]);
      end
      `ALU_SUB: begin
        ALUResult = signed'(A) - signed'(B);
        Carry     = diff_ext[32];
        Overflow  = (A[31] ^ B[31]) & (A[31] ^ ALUResult[31]);
      end
      `ALU_AND: begin
        ALUResult = A & B;
        Carry     = 1'b0;
        Overflow  = 1'b0;
      end
      `ALU_OR: begin
        ALUResult = A | B;
        Carry     = 1'b0;
        Overflow  = 1'b0;
      end
      `ALU_SLL: begin
        ALUResult = A << B[4:0];
        Carry     = 1'b0;
        Overflow  = 1'b0;
      end
      `ALU_SLT: begin
        ALUResult = (signed'(A) < signed'(B)) ? 1 : 0;
        Carry     = 1'b0;
        Overflow  = 1'b0;
      end
      `ALU_SLTU: begin
        ALUResult = (unsigned'(A) < unsigned'(B)) ? 1 : 0;
        Carry     = 1'b0;
        Overflow  = 1'b0;
      end
      `ALU_XOR: begin
        ALUResult = A ^ B;
        Carry     = 1'b0;
        Overflow  = 1'b0;
      end
      `ALU_SRL: begin
        ALUResult = A >> B[4:0];
        Carry     = 1'b0;
        Overflow  = 1'b0;
      end
      `ALU_SRA: begin
        ALUResult = signed'(A) >>> B[4:0];
        Carry     = 1'b0;
        Overflow  = 1'b0;
      end
      default: begin
        ALUResult = 32'b0;
        Carry     = 1'b0;
        Overflow  = 1'b0;
      end
    endcase
  end

  assign Zero     = (ALUResult == 0);
  assign Negative = ALUResult[31];
endmodule : ALU

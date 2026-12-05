/* $5.2.4 ALU 模块 */
/*
| ALUControl₂:₀（即 ALUControl[2:0]） | 功能 |
|---|---|
| 000 | 加 |
| 001 | 减 |
| 010 | 与 |
| 011 | 或 |
| 101 | 小于置位 |
*/
/*
ALU flags:
| Index | Flag | 说明 |
|---|---|
| 1 | Carry |进位标志位 |
| 2 | Overflow |溢出标志位 |
| 3 | Zero |零标志位 |
| 4 | Negative |负标志位 |
*/

`timescale 1ns / 1ps

module ALU (
    input logic [2:0] ALUControl,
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
      3'b000: begin
        ALUResult = signed'(A) + signed'(B);
        Carry     = sum_ext[32];
        Overflow  = ~(A[31] ^ B[31]) & (A[31] ^ ALUResult[31]);
      end
      3'b001: begin
        ALUResult = signed'(A) - signed'(B);
        Carry     = diff_ext[32];
        Overflow  = (A[31] ^ B[31]) & (A[31] ^ ALUResult[31]);
      end
      3'b010: begin
        ALUResult = A & B;
        Carry     = 1'b0;
        Overflow  = 1'b0;
      end
      3'b011: begin
        ALUResult = A | B;
        Carry     = 1'b0;
        Overflow  = 1'b0;
      end
      3'b101: begin
        ALUResult = (signed'(A) < signed'(B)) ? 1 : 0;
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

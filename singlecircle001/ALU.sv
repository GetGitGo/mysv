/* $5.2.4 ALU 模块 */
/*
| ALUControl₂:₀（即 ALUControl[2:0]） | 功能 |
|---|---|
| 000 | 加 |
| 001 | 减 |
| 010 | 与 |
| 011 | 或 |
*/

`timescale 1ns / 1ps

module ALU (
    input  logic [ 2:0] ALUControl,
    input  logic [31:0] A,
    input  logic [31:0] B,
    output logic [31:0] ALUResult
);

  always_comb begin
    case (ALUControl)
      3'b000:  ALUResult = A + B;
      3'b001:  ALUResult = A - B;
      3'b010:  ALUResult = A & B;
      3'b011:  ALUResult = A | B;
      default: ALUResult = '0;
    endcase
  end

endmodule : ALU

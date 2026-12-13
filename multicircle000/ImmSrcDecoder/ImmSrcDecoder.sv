/*
*/

`timescale 1ns / 1ps
`include "../Extend/ExtendDefs.svh"

module ImmSrcDecoder (
    input  logic [6:0] op,
    output logic [2:0] ImmSrc
);

  always_comb begin
    case (op)
      7'b0010111: ImmSrc = `IMM_SRC_U;  // auipc
      7'b0110111: ImmSrc = `IMM_SRC_U;  // lui
      7'b0000011: ImmSrc = `IMM_SRC_I;  // lw / lb / lh / lbu / lhu
      7'b0100011: ImmSrc = `IMM_SRC_S;  // sw / sb / sh
      7'b0110011: ImmSrc = `IMM_SRC_I;  // R-type
      7'b1100011: ImmSrc = `IMM_SRC_B;  // branch
      7'b1100111: ImmSrc = `IMM_SRC_I;  // jalr
      7'b0010011: ImmSrc = `IMM_SRC_I;  // I-type ALU
      7'b1101111: ImmSrc = `IMM_SRC_J;  // jal
      default:    ImmSrc = `IMM_SRC_I;
    endcase
  end

endmodule : ImmSrcDecoder

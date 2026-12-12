/*
*/

`timescale 1ns / 1ps

module InstrDecoder (
    input  logic [6:0] op,
    output logic [2:0] ImmSrc
);

  always_comb begin
    case (op)
      7'b0010111: ImmSrc = 3'b100;  // auipc
      7'b0110111: ImmSrc = 3'b100;  // lui
      7'b0000011: ImmSrc = 3'b000;  // lw / lb / lh / lbu / lhu
      7'b0100011: ImmSrc = 3'b001;  // sw / sb / sh
      7'b0110011: ImmSrc = 3'bxxx;  // R-type
      7'b1100011: ImmSrc = 3'b010;  // branch
      7'b1100111: ImmSrc = 3'b000;  // jalr
      7'b0010011: ImmSrc = 3'b000;  // I-type ALU
      7'b1101111: ImmSrc = 3'b011;  // jal
      default:    ImmSrc = 3'bxxx;
    endcase
  end

endmodule : InstrDecoder

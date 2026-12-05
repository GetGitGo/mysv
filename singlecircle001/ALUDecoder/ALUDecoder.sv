/*
**表 7.3　ALU 译码器真值表**

| ALUOp | func3 | {op₅, func7₅} | ALUControl      | 指令   |
| :---: | :---: |     :---:     |      :---:      | :---:  |
|  00   |   x   |       x       |    000（加）    | lw、sw |
|  01   |   x   |       x       |    001（减）    |  beq   |
|  10   |  000  |  00, 01, 10   |    000（加）    |  add   |
|  10   |  000  |      11       |    001（减）    |  sub   |
|  10   |  010  |       x       | 101（小于置位） |  slt   |
|  10   |  110  |       x       |    011（或）    |   or   |
|  10   |  111  |       x       |    010（与）    |  and   |
*/

`timescale 1ns / 1ps

module ALUDecoder (
    input logic [1:0] ALUOp,
    input logic [2:0] func3,
    input logic func7_5,
    input logic op5,
    output logic [2:0] ALUControl
);

  always_comb begin
    case (ALUOp)
      2'b00: ALUControl = 3'b000;
      2'b01: ALUControl = 3'b001;
      2'b10: begin
        case (func3)
          3'b000: begin
            if ({op5, func7_5} == 2'b11) ALUControl = 3'b001;
            else ALUControl = 3'b000;
          end
          3'b010:  ALUControl = 3'b101;
          3'b110:  ALUControl = 3'b011;
          3'b111:  ALUControl = 3'b010;
          default: ALUControl = 3'bxxx;
        endcase
      end
      2'b11: ALUControl = 3'bxxx;
    endcase
  end
endmodule : ALUDecoder

/*
**表 7.2　主译码器真值表**

|  指令  |   Op    | RegWrite | ImmSrc | ALUSrc | MemWrite | ResultSrc | Branch | ALUOp |
| :---:  |  :---:  |  :---:   | :---:  | :---:  |  :---:   |   :---:   | :---:  | :---: |
|   lw   | 0000011 |    1     |   00   |   1    |    0     |     1     |   0    |  00   |
|   sw   | 0100011 |    0     |   01   |   1    |    1     |     x     |   0    |  00   |
| R-type | 0110011 |    1     |   xx   |   0    |    0     |     0     |   0    |  10   |
|  beq   | 1100011 |    0     |   10   |   0    |    0     |     x     |   1    |  01   |

**表 7.4　为支持 addi 增强的主译码器真值表**

|  指令  |   Op    | RegWrite | ImmSrc | ALUSrc | MemWrite | ResultSrc | Branch | ALUOp |
| :---:  |  :---:  |  :---:   | :---:  | :---:  |  :---:   |   :---:   | :---:  | :---: |
|   lw   | 0000011 |    1     |   00   |   1    |    0     |     1     |   0    |  00   |
|   sw   | 0100011 |    0     |   01   |   1    |    1     |     x     |   0    |  00   |
| R-type | 0110011 |    1     |   xx   |   0    |    0     |     0     |   0    |  10   |
|  beq   | 1100011 |    0     |   10   |   0    |    0     |     x     |   1    |  01   |
|  addi  | 0010011 |    1     |   00   |   1    |    0     |     0     |   0    |  10   |

**表 7.6　为支持 jal 增强的主译码器真值表**

|    指令    |   Op    | RegWrite | ImmSrc | ALUSrc | MemWrite | ResultSrc | Branch | ALUOp | Jump |
|   :---:    |  :---:  |  :---:   | :---:  | :---:  |  :---:   |   :---:   | :---:  | :---: |:---: |
|     lw     | 0000011 |    1     |   00   |   1    |    0     |    01     |   0    |  00   |  0   |
|     sw     | 0100011 |    0     |   01   |   1    |    1     |    xx     |   0    |  00   |  0   |
|   R-type   | 0110011 |    1     |   xx   |   0    |    0     |    00     |   0    |  10   |  0   |
|    beq     | 1100011 |    0     |   10   |   0    |    0     |    xx     |   1    |  01   |  0   |
| I-type ALU | 0010011 |    1     |   00   |   1    |    0     |    00     |   0    |  10   |  0   |
|    jal     | 1101111 |    1     |   11   |   x    |    0     |    10     |   0    |  xx   |  1   |

R-type：add、sub、and、or 和slt
I-type：addi、andi、ori、slti

001123b3 //  6 slt x7, x2, x1
*/

`timescale 1ns / 1ps

module MainDecoder (
    input logic [6:0] Op,
    output logic RegWrite,
    output logic [1:0] ImmSrc,
    output logic ALUSrc,
    output logic MemWrite,
    output logic [1:0] ResultSrc,
    output logic Branch,
    output logic [1:0] ALUOp,
    output logic Jump
);

  always_comb begin
    case (Op)
      7'b0000011: begin
        RegWrite = 1;
        ImmSrc = 2'b00;
        ALUSrc = 1;
        MemWrite = 0;
        ResultSrc = 2'b01;
        Branch = 0;
        ALUOp = 2'b00;
        Jump = 0;
      end
      7'b0100011: begin
        RegWrite = 0;
        ImmSrc = 2'b01;
        ALUSrc = 1;
        MemWrite = 1;
        ResultSrc = 0;
        Branch = 0;
        ALUOp = 2'b00;
        Jump = 0;
      end
      7'b0110011: begin
        RegWrite = 1;
        ImmSrc = 2'bxx;
        ALUSrc = 0;
        MemWrite = 0;
        ResultSrc = 0;
        Branch = 0;
        ALUOp = 2'b10;
        Jump = 0;
      end
      7'b1100011: begin
        RegWrite = 0;
        ImmSrc = 2'b10;
        ALUSrc = 0;
        MemWrite = 0;
        ResultSrc = 0;
        Branch = 1;
        ALUOp = 2'b01;
        Jump = 0;
      end
      7'b0010011: begin
        RegWrite = 1;
        ImmSrc = 2'b00;
        ALUSrc = 1;
        MemWrite = 0;
        ResultSrc = 0;
        Branch = 0;
        ALUOp = 2'b10;
        Jump = 0;
      end
      7'b1101111: begin
        RegWrite = 1;
        ImmSrc = 2'b11;
        ALUSrc = 0;
        MemWrite = 0;
        ResultSrc = 2'b10;
        Branch = 0;
        ALUOp = 2'bxx;
        Jump = 1;
      end
      default: begin
        RegWrite = 0;
        ImmSrc = 2'bxx;
        ALUSrc = 0;
        MemWrite = 0;
        ResultSrc = 0;
        Branch = 0;
        ALUOp = 2'bxx;
        Jump = 0;
      end
    endcase
  end
endmodule : MainDecoder

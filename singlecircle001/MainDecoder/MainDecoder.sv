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

|   输出    |     说明                                                                                        |
|   :---:   |    :---:                                                                                        |
| RegWrite  |  RegiterFile.WE3 指令是否写寄存器                                                               |
|  ImmSrc   |  Extend.ImmExt 立即数扩展方式:  000, I-type; 001, S-type; 010, B-type; 011, J-type; 100, U-type |
|  ALUSrc   |  ALUSrcMUX.ALUSrc 源操作数选择: 0, 寄存器; 1, 立即数                                            |
| MemWrite  |  DataMemory.MemWrite 指令是否写内存                                                             |
| ResultSrc |  ResultSrcMUX.ResultSrc 结果来源 00, ALU结果; 01, 内存读取结果经DataWidth转换后的输出; 10, PC+4 |
|  Branch   |  BranchMUX.Branch 指令是否分支 0, 不分支; 1, 分支                                               |
|   ALUOp   |  ALUDecoder.ALUOp ALU操作 000, 加; 001, 减; 010, 与; 011, 或; 100, 左移; 101, 小于置位          |
|   Jump    |  JumpMUX.Jump 指令是否跳转 0, 不跳转; 1, 跳转                                                   |
*/

`timescale 1ns / 1ps

module MainDecoder (
    input logic [6:0] Op,
    output logic RegWrite,
    output logic [2:0] ImmSrc,
    output logic ALUSrc,
    output logic MemWrite,
    output logic [2:0] ResultSrc,
    output logic Branch,
    output logic [1:0] ALUOp,
    output logic Jump
);

  always_comb begin
    case (Op)
      7'b0010111: begin
        RegWrite = 1;
        ImmSrc = 3'b100;
        ALUSrc = 0;
        MemWrite = 0;
        ResultSrc = 3'b100;
        Branch = 0;
        ALUOp = 2'b00;
        Jump = 0;
      end
      7'b0110111: begin
        RegWrite = 1;
        ImmSrc = 3'b100;
        ALUSrc = 0;
        MemWrite = 0;
        ResultSrc = 3'b011;
        Branch = 0;
        ALUOp = 2'b00;
        Jump = 0;
      end
      7'b0000011: begin
        RegWrite = 1;
        ImmSrc = 3'b000;
        ALUSrc = 1;
        MemWrite = 0;
        ResultSrc = 3'b001;
        Branch = 0;
        ALUOp = 2'b00;
        Jump = 0;
      end
      7'b0100011: begin
        RegWrite = 0;
        ImmSrc = 3'b001;
        ALUSrc = 1;
        MemWrite = 1;
        ResultSrc = 3'b000;
        Branch = 0;
        ALUOp = 2'b00;
        Jump = 0;
      end
      7'b0110011: begin
        RegWrite = 1;
        ImmSrc = 3'bxxx;
        ALUSrc = 0;
        MemWrite = 0;
        ResultSrc = 3'b000;
        Branch = 0;
        ALUOp = 2'b10;
        Jump = 0;
      end
      7'b1100011: begin
        RegWrite = 0;
        ImmSrc = 3'b010;
        ALUSrc = 0;
        MemWrite = 0;
        ResultSrc = 3'b000;
        Branch = 1;
        ALUOp = 2'b01;
        Jump = 0;
      end
      7'b1100111: begin
        RegWrite = 1;
        ImmSrc = 3'b000;
        ALUSrc = 1;
        MemWrite = 0;
        ResultSrc = 3'b010;
        Branch = 0;
        ALUOp = 2'b00;
        Jump = 1;
      end
      7'b0010011: begin
        RegWrite = 1;
        ImmSrc = 3'b000;
        ALUSrc = 1;
        MemWrite = 0;
        ResultSrc = 3'b000;
        Branch = 0;
        ALUOp = 2'b10;
        Jump = 0;
      end
      7'b1101111: begin
        RegWrite = 1;
        ImmSrc = 3'b011;
        ALUSrc = 0;
        MemWrite = 0;
        ResultSrc = 3'b010;
        Branch = 0;
        ALUOp = 2'bxx;
        Jump = 1;
      end
      default: begin
        RegWrite = 0;
        ImmSrc = 3'bxxx;
        ALUSrc = 0;
        MemWrite = 0;
        ResultSrc = 3'bxxx;
        Branch = 0;
        ALUOp = 2'bxx;
        Jump = 0;
      end
    endcase
  end
endmodule : MainDecoder

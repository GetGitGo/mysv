/* 图 7.1 RISC-V 处理器 状态器件 数据内存*/

`timescale 1ns / 1ps

module Memory #(
    parameter int DEPTH = 1024 * (4 + 8)  // 4k - instruction memory, 8k - data memory
) (
    input logic CLK,
    input logic RESET,
    input logic WE,
    input logic [2:0] extend_width,
    input logic [31:0] A,
    input logic [31:0] WD,
    output logic [31:0] RD
);

  localparam int AW = $clog2(DEPTH);

  logic [3:0][7:0] byte_data;
  logic [1:0][15:0] halfword_data;
  logic [7:0] selected_byte;
  logic [15:0] selected_half;

  logic [3:0][7:0] word_bytes;
  logic [1:0][15:0] word_halfwords;

  logic [31:0] mem[DEPTH];
  logic [31:0] read_data;

  assign read_data = (A[AW+1:2] < DEPTH) ? mem[A[AW+1:2]] : '0;

  always_comb begin
    byte_data = read_data;
    halfword_data = read_data;
    selected_byte = byte_data[A[1:0]];
    selected_half = halfword_data[A[1]];
    case (extend_width)
      3'b000:  RD = {{24{selected_byte[7]}}, selected_byte};
      3'b001:  RD = {{16{selected_half[15]}}, selected_half};
      3'b100:  RD = selected_byte;
      3'b101:  RD = selected_half;
      default: RD = read_data;
    endcase
  end

  always_comb begin
    word_bytes = mem[A[AW+1:2]];
    word_bytes[A[1:0]] = WD[7:0];
    word_halfwords = mem[A[AW+1:2]];
    word_halfwords[A[1]] = WD[15:0];
  end

  always @(posedge CLK) begin
    if (WE) begin
      case (extend_width)
        3'b000:  mem[A[AW+1:2]] <= word_bytes;
        3'b001:  mem[A[AW+1:2]] <= word_halfwords;
        default: mem[A[AW+1:2]] <= WD[31:0];
      endcase
    end
  end
endmodule : Memory

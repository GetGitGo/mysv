/*
DataWidth 模块，输入 2位width 信号(来自 ControlUnit，由 funct3 得出)，输入 alu_result[1:0] 信号，
输入 read_data 信号，输出 经选出的byte，halfword或者word.
`DataWidth` 放在数据存储器和结果多路选择器之间，`ResultSrc` 为 `01` 时写回的是它的输出，
不再是原始的 `read_data`。 输出仍是 32 位。`lb`、`lh` 选出的字节或半字要符号扩展后再送给寄存器堆。
宽度只用 `funct3[1:0]`：`00` 字节，`01` 半字，`10` 字。RISC-V 是小端，字节由 `alu_result[1:0]` 选择，
半字由 `alu_result[1]` 选择。
`funct3[2]` 先不用。它是 `lbu`、`lhu` 的零扩展位，当前这两条还不做。
*/

`timescale 1ns / 1ps

module DataWidth (
    input  logic [ 2:0] extend_width,
    input  logic [ 1:0] alu_result_10,
    input  logic [31:0] read_data,
    output logic [31:0] read_data_post_width
);

  logic [3:0][7:0] byte_data;
  logic [1:0][15:0] halfword_data;
  logic [7:0] selected_byte;
  logic [15:0] selected_half;

  always_comb begin
    byte_data = read_data;
    halfword_data = read_data;
    selected_byte = byte_data[alu_result_10];
    selected_half = halfword_data[alu_result_10[1]];
    case (extend_width)
      3'b000: read_data_post_width = {{24{selected_byte[7]}}, selected_byte};
      3'b001: read_data_post_width = {{16{selected_half[15]}}, selected_half};
      3'b010: read_data_post_width = read_data;
      3'b100: read_data_post_width = selected_byte;
      3'b101: read_data_post_width = selected_half;
    endcase
  end

endmodule : DataWidth

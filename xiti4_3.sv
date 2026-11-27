// 4.3 编写一个HDL模块，计算四输入XOR函数。输入为a3：o, 输出为y。

module xiti4_3(input logic [3:0] a,
              output logic y);

assign y = a[0] ^ a[1] ^ a[2] ^ a[3];

endmodule

module xiti4_3_tb;

logic [3:0] a;
logic y;

xiti4_3 dut(a, y);

initial begin
  a = 4'b0000;
  #10;
  a = 4'b0001;
  #10;
endmodule
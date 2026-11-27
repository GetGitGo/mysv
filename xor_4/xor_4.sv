// 4.3 编写一个HDL模块，计算四输入XOR函数。输入为a3：o, 输出为y。

module xiti4_3 (
    input logic [3:0] a,
    output logic y
);

    // assign y = a[0] ^ a[1] ^ a[2] ^ a[3];
    assign y = ^a;

endmodule

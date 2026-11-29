/*
2.2　设计电路，根据输入月份确定是否有 31 天。** 月份用 4 位输入 \(A_{3\sim0}\) 表示，
     如输入 `0001` 表示 1 月，输入 `1100` 表示 12 月。当输入月份有 31 天时，
     电路输出 Y 为高电平。写出最小化表达式，使用最少数量的门画出电路图。（提示：记住使用无关项。）
*/

module ex4_23 (
    input logic [3:0] A,
    output logic Y
);

    // always_comb begin
    //     case (A)
    //         4'd1, 4'd3, 4'd5, 4'd7, 4'd8, 4'd10, 4'd12: Y = 1;
    //         default: Y = 0;
    //     endcase
    // end

    always_comb begin
        case (A)
            4'd1, 4'd3, 4'd5, 4'd7, 4'd8, 4'd10, 4'd12: Y = 1;
            4'd2, 4'd4, 4'd6, 4'd9, 4'd11:             Y = 0;
            default:                                    Y = 'x; // 0, 13, 14, 15
        endcase
    end

    // assign Y = A[3] ^ A[0];

endmodule

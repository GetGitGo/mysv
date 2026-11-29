module decoder2_4 (
    input  logic [1:0] a,
    output logic [3:0] y
);

    // assign y = (a == 2'b00) ? 4'b0001 :
    //            (a == 2'b01) ? 4'b0010 :
    //            (a == 2'b10) ? 4'b0100 :
    //            (a == 2'b11) ? 4'b1000 : 4'b0000;

    assign y = 4'b0001 << a;

    // always_comb begin
    //     case (a)
    //         2'b00:   y = 4'b0001;
    //         2'b01:   y = 4'b0010;
    //         2'b10:   y = 4'b0100;
    //         2'b11:   y = 4'b1000;
    //         default: y = 4'b0000;
    //     endcase
    // end

    // always_comb begin
    //     y[0] = ~a[1] & ~a[0];
    //     y[1] = ~a[1] & a[0];
    //     y[2] = a[1] & ~a[0];
    //     y[3] = a[1] & a[0];
    // end

endmodule

/*
requirements:
a ALU with 8-bit inputs and outputs, and a control signal to select the operation.
unsigned adder, unsigned subtractor, comparator( eq, neq, lt, lte, gt, gte), and logic operations( and, or, xor, not).
with flags for carry(borrow), zero.
control signal is 4 bits:
0000: unsigned add
0001: unsigned subtract
0010: bit AND
0011: bit OR
0100: bit XOR
0101: bit NOT
0110: compare equal
0111: compare not equal
1000: compare less than
1001: compare less than or equal to
1010: compare greater than
1011: compare greater than or equal to
1100: logic and
1101: logic or
1110: logic xor
1111: logic not
*/

module myALU001 #(
    parameter N = 8
) (
    input logic [N-1:0] a,
    b,
    input logic [3:0] control,
    output logic [N-1:0] y,
    output logic eq,
    neq,
    lt,
    lte,
    gt,
    gte,
    Carry,
    Zero
);

    parameter ADD = 4'b0000;
    parameter SUBTRACT = 4'b0001;
    parameter BIT_AND = 4'b0010;
    parameter BIT_OR = 4'b0011;
    parameter BIT_XOR = 4'b0100;
    parameter BIT_NOT = 4'b0101;
    parameter COMPARE_EQUAL = 4'b0110;
    parameter COMPARE_NOT_EQUAL = 4'b0111;
    parameter COMPARE_LESS_THAN = 4'b1000;
    parameter COMPARE_LESS_THAN_OR_EQUAL_TO = 4'b1001;
    parameter COMPARE_GREATER_THAN = 4'b1010;
    parameter COMPARE_GREATER_THAN_OR_EQUAL_TO = 4'b1011;
    parameter LOGIC_AND = 4'b1100;
    parameter LOGIC_OR = 4'b1101;
    parameter LOGIC_XOR = 4'b1110;
    parameter LOGIC_NOT = 4'b1111;

    logic [N:0] sum;

    always_comb begin
        sum = 0;
        case (control)
            ADD: begin
                sum = {1'b0, a} + {1'b0, b};
                y   = sum[N-1:0];
            end
            SUBTRACT: begin
                sum = {1'b0, a} - {1'b0, b};
                y   = sum[N-1:0];
            end
            BIT_AND: y = a & b;
            BIT_OR: y = a | b;
            BIT_XOR: y = a ^ b;
            BIT_NOT: y = ~a;
            LOGIC_AND: y = a && b;
            LOGIC_OR: y = a || b;
            LOGIC_XOR: y = (|a) ^ (|b);
            LOGIC_NOT: y = !(|a);
            default: begin
                y   = 0;
                sum = 0;
            end
        endcase
    end

    assign eq = a == b;
    assign neq = a != b;
    assign lt = a < b;
    assign lte = a <= b;
    assign gt = a > b;
    assign gte = a >= b;
    assign Carry = sum[N];
    assign Zero = y == 0;

endmodule

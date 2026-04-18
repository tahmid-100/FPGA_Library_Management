// ============================================================
//  ripple_adder_6.v
//  6-bit Ripple-Carry Adder / Subtractor
//
//  When sub=0 : result = A + B        (addition)
//  When sub=1 : result = A - B        (2's complement: A + ~B + 1)
//
//  Uses 6 full_adder instances - no built-in +/- operators.
// ============================================================
module ripple_adder_6 (
    input  wire [5:0] a,
    input  wire [5:0] b,
    input  wire       sub,      // 0=add, 1=subtract
    output wire [5:0] result,
    output wire       cout,     // carry-out / borrow indicator
    output wire       negative  // 1 when result is negative (borrow)
);
    // When subtracting, invert B and set initial carry = 1  (2's complement)
    wire [5:0] b_xor;
    assign b_xor[0] = b[0] ^ sub;
    assign b_xor[1] = b[1] ^ sub;
    assign b_xor[2] = b[2] ^ sub;
    assign b_xor[3] = b[3] ^ sub;
    assign b_xor[4] = b[4] ^ sub;
    assign b_xor[5] = b[5] ^ sub;

    wire c0, c1, c2, c3, c4;

    full_adder FA0 (.a(a[0]), .b(b_xor[0]), .cin(sub),  .sum(result[0]), .cout(c0));
    full_adder FA1 (.a(a[1]), .b(b_xor[1]), .cin(c0),   .sum(result[1]), .cout(c1));
    full_adder FA2 (.a(a[2]), .b(b_xor[2]), .cin(c1),   .sum(result[2]), .cout(c2));
    full_adder FA3 (.a(a[3]), .b(b_xor[3]), .cin(c2),   .sum(result[3]), .cout(c3));
    full_adder FA4 (.a(a[4]), .b(b_xor[4]), .cin(c3),   .sum(result[4]), .cout(c4));
    full_adder FA5 (.a(a[5]), .b(b_xor[5]), .cin(c4),   .sum(result[5]), .cout(cout));

    // For subtraction: negative when no carry-out (borrow occurred)
    assign negative = sub & ~cout;
endmodule

// ============================================================
//  half_adder.v
//  Basic half adder: sum = A XOR B,  carry = A AND B
// ============================================================
module half_adder (
    input  wire a,
    input  wire b,
    output wire sum,
    output wire carry
);
    assign sum   = a ^ b;
    assign carry = a & b;
endmodule

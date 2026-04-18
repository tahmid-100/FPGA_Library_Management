// ============================================================
//  shift_add_mult.v  (FIXED)
//  8-bit x 4-bit Shift-and-Add Multiplier
//  Uses structural ripple-carry adders -- no * operator.
//  Single genvar 'i' scope fixed (no duplicate declarations).
// ============================================================
module shift_add_mult (
    input  wire [7:0]  multiplicand,
    input  wire [3:0]  multiplier,
    output wire [11:0] product
);

    // Partial products (12-bit each)
    wire [11:0] p0, p1, p2, p3;
    assign p0 = multiplier[0] ? {4'b0000,  multiplicand          } : 12'd0;
    assign p1 = multiplier[1] ? {3'b000,   multiplicand,   1'b0  } : 12'd0;
    assign p2 = multiplier[2] ? {2'b00,    multiplicand,   2'b00 } : 12'd0;
    assign p3 = multiplier[3] ? {1'b0,     multiplicand,   3'b000} : 12'd0;

    // ---- Stage 1: p0 + p1 = sum_a (13 bits) ----
    wire [12:0] carry_a;
    wire [12:0] sum_a;

    assign carry_a[0] = p0[0] & p1[0];
    assign sum_a[0]   = p0[0] ^ p1[0];

    genvar i;
    generate
        for (i = 1; i < 12; i = i + 1) begin : stage_a
            assign sum_a[i]   = p0[i]  ^ p1[i]  ^ carry_a[i-1];
            assign carry_a[i] = (p0[i]  & p1[i])  |
                                (p0[i]  & carry_a[i-1]) |
                                (p1[i]  & carry_a[i-1]);
        end
    endgenerate
    assign sum_a[12] = carry_a[11];

    // ---- Stage 2: p2 + p3 = sum_b (13 bits) ----
    wire [12:0] carry_b;
    wire [12:0] sum_b;

    assign carry_b[0] = p2[0] & p3[0];
    assign sum_b[0]   = p2[0] ^ p3[0];

    generate
        for (i = 1; i < 12; i = i + 1) begin : stage_b
            assign sum_b[i]   = p2[i]  ^ p3[i]  ^ carry_b[i-1];
            assign carry_b[i] = (p2[i]  & p3[i])  |
                                (p2[i]  & carry_b[i-1]) |
                                (p3[i]  & carry_b[i-1]);
        end
    endgenerate
    assign sum_b[12] = carry_b[11];

    // ---- Stage 3: sum_a + sum_b = product (13 bits, keep lower 12) ----
    wire [12:0] carry_c;
    wire [12:0] sum_c;

    assign carry_c[0] = sum_a[0] & sum_b[0];
    assign sum_c[0]   = sum_a[0] ^ sum_b[0];

    generate
        for (i = 1; i < 13; i = i + 1) begin : stage_c
            assign sum_c[i]   = sum_a[i]  ^ sum_b[i]  ^ carry_c[i-1];
            assign carry_c[i] = (sum_a[i]  & sum_b[i])  |
                                (sum_a[i]  & carry_c[i-1]) |
                                (sum_b[i]  & carry_c[i-1]);
        end
    endgenerate

    assign product = sum_c[11:0];

endmodule

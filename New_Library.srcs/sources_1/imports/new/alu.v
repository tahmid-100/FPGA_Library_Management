// ============================================================
//  alu.v  (FIXED)
//  Combinational ALU for the library system.
//  No built-in +/-/* operators outside submodule calls.
// ============================================================
`include "library_defs.vh"

module alu (
    input  wire [4:0]  borrow_day,
    input  wire [1:0]  loan_period,
    input  wire [4:0]  curr_day,
    input  wire        borrowed,

    output wire [5:0]  remaining,
    output wire        overdue_flag,
    output wire [5:0]  overdue_days,
    output wire [11:0] fine,

    output wire [3:0]  disp_tens,
    output wire [3:0]  disp_units,
    output wire [3:0]  fine_disp_tens,
    output wire [3:0]  fine_disp_units
);

    // Decode loan period to actual days
    reg [5:0] loan_days;
    always @(*) begin
        case (loan_period)
            `LOAN_7DAYS:  loan_days = 6'd7;
            `LOAN_14DAYS: loan_days = 6'd14;
            `LOAN_21DAYS: loan_days = 6'd21;
            `LOAN_28DAYS: loan_days = 6'd28;
            default:      loan_days = 6'd7;
        endcase
    end

    // Step 1: due_day = borrow_day + loan_days
    wire [5:0] due_day;
    wire       due_cout;
    ripple_adder_6 ADD_DUE (
        .a       ({1'b0, borrow_day}),
        .b       (loan_days),
        .sub     (1'b0),
        .result  (due_day),
        .cout    (due_cout),
        .negative()
    );

    // Step 2: remaining = due_day - curr_day
    wire [5:0] remain_raw;
    wire       remain_neg;
    ripple_adder_6 SUB_REM (
        .a        (due_day),
        .b        ({1'b0, curr_day}),
        .sub      (1'b1),
        .result   (remain_raw),
        .cout     (),
        .negative (remain_neg)
    );

    // Step 3: overdue magnitude = negate remain_raw
    wire [5:0] ov_raw;
    wire       ov_cout;
    ripple_adder_6 NEG_REM (
        .a        (6'd0),
        .b        (remain_raw),
        .sub      (1'b1),
        .result   (ov_raw),
        .cout     (ov_cout),
        .negative ()
    );

    assign overdue_flag = borrowed & remain_neg;
    // Gate outputs with 'borrowed' - when book is NOT borrowed, show 0
    assign remaining    = ~borrowed    ? 6'd0  :
                          overdue_flag ? 6'd0  : remain_raw;
    assign overdue_days = overdue_flag ? ov_raw : 6'd0;

    // Step 4: fine = overdue_days * CHARGE_PER_DAY (=1)
    // multiplier is a 4-bit constant 1
    shift_add_mult MULT_FINE (
        .multiplicand ({2'b00, overdue_days}),
        .multiplier   (4'd1),
        .product      (fine)
    );

    // BCD conversion for display
    wire [3:0] rem_tens, rem_units;
    wire [3:0] fine_tens, fine_units;

    bcd_convert #(.WIDTH(6)) BCD_REM  (.bin(remaining),   .tens(rem_tens),  .units(rem_units));
    bcd_convert #(.WIDTH(6)) BCD_FINE (.bin(fine[5:0]),    .tens(fine_tens), .units(fine_units));

    assign disp_tens       = rem_tens;
    assign disp_units      = rem_units;
    assign fine_disp_tens  = fine_tens;
    assign fine_disp_units = fine_units;

endmodule


// ============================================================
//  bcd_convert  (up to 6-bit input)
// ============================================================
module bcd_convert #(parameter WIDTH = 6) (
    input  wire [WIDTH-1:0] bin,
    output reg  [3:0]       tens,
    output reg  [3:0]       units
);
    integer v;
    always @(*) begin
        v     = bin;
        tens  = 4'd0;
        units = 4'd0;
        if (v >= 30) begin tens = 4'd3; v = v - 30; end
        else if (v >= 20) begin tens = 4'd2; v = v - 20; end
        else if (v >= 10) begin tens = 4'd1; v = v - 10; end
        units = v[3:0];
    end
endmodule

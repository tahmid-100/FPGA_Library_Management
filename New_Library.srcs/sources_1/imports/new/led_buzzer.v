// ============================================================
//  led_buzzer.v
//  Global alert LEDs and buzzer.
//
//  Green  LED - no warnings, no overdues
//  Yellow LED - at least one book has 1-2 days remaining
//  Red    LED - at least one book is overdue
//  Buzzer     - sounds when any book is overdue
//
//  Error LEDs (extra):
//  LED[3] - book already borrowed (flash)
//  LED[4] - user at borrow limit
//  LED[5] - wrong user on return
// ============================================================
module led_buzzer (
    input  wire clk,
    input  wire rst,
    input  wire any_warning,
    input  wire any_overdue,
    input  wire err_already_borrowed,
    input  wire err_limit_reached,
    input  wire err_wrong_user,

    output wire led_green,
    output wire led_yellow,
    output wire led_red,
    output wire buzzer,
    output wire led_err_borrowed,
    output wire led_err_limit,
    output wire led_err_wrong_user
);
    assign led_green  = ~any_warning & ~any_overdue;
    assign led_yellow =  any_warning & ~any_overdue;
    assign led_red    =  any_overdue;
    assign buzzer     =  any_overdue;

    // Error LEDs are latched for 1 second (~100M cycles) so user can see them
    // For simplicity, hold for ~0.5 s = 50_000_000 cycles
    reg [25:0] err_cnt0, err_cnt1, err_cnt2;
    reg        err_latch0, err_latch1, err_latch2;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            err_latch0 <= 0; err_cnt0 <= 0;
            err_latch1 <= 0; err_cnt1 <= 0;
            err_latch2 <= 0; err_cnt2 <= 0;
        end else begin
            // Error 0
            if (err_already_borrowed) begin err_latch0 <= 1; err_cnt0 <= 0; end
            else if (err_latch0) begin
                if (err_cnt0 == 26'd49_999_999) err_latch0 <= 0;
                else err_cnt0 <= err_cnt0 + 1;
            end
            // Error 1
            if (err_limit_reached) begin err_latch1 <= 1; err_cnt1 <= 0; end
            else if (err_latch1) begin
                if (err_cnt1 == 26'd49_999_999) err_latch1 <= 0;
                else err_cnt1 <= err_cnt1 + 1;
            end
            // Error 2
            if (err_wrong_user) begin err_latch2 <= 1; err_cnt2 <= 0; end
            else if (err_latch2) begin
                if (err_cnt2 == 26'd49_999_999) err_latch2 <= 0;
                else err_cnt2 <= err_cnt2 + 1;
            end
        end
    end

    assign led_err_borrowed  = err_latch0;
    assign led_err_limit     = err_latch1;
    assign led_err_wrong_user= err_latch2;

endmodule

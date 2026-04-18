// ============================================================
//  library_top.v  (FIXED)
//  Top-level -- Digital Library Due Date Reminder System
//  Multi-User Version for Digilent Basys 3 (Xilinx Artix-7)
//
//  SW[2:0]  -- book select  (0-7)
//  SW[4:3]  -- user select  (0-3)
//  SW[6:5]  -- loan period  (00=7d, 01=14d, 10=21d, 11=28d)
//  SW[7]    -- display mode (0=remaining days, 1=fine)
//  BTNL     -- borrow
//  BTNR     -- return
//  BTNU     -- test day
//  BTNC     -- reset
//  LD0      -- GREEN  (no alert)
//  LD1      -- YELLOW (warning)
//  LD2      -- RED    (overdue)
//  LD3-5    -- error LEDs
//  JA[0]    -- buzzer
// ============================================================
`include "library_defs.vh"

module library_top (
    input  wire        clk,
    input  wire        btnC,
    input  wire        btnL,
    input  wire        btnR,
    input  wire        btnU,
    input  wire [7:0]  sw,
    output wire [3:0]  an,
    output wire [6:0]  seg,
    output wire [5:0]  led,
    output wire        ja_buzzer
);

    wire        rst   = btnC;
    wire        tick;

    wire [2:0]  sw_book   = sw[2:0];
    wire [1:0]  sw_user   = sw[4:3];
    wire [1:0]  sw_period = sw[6:5];
    wire        sw_disp   = sw[7];

    // ---- Clock divider ----
    clk_divider CLK_DIV (.clk(clk), .rst(rst), .tick(tick));

    // ---- Debouncers ----
    wire borrow_db, return_db, day_db;
    debouncer DB_B (.clk(clk), .rst(rst), .btn_in(btnL), .btn_out(borrow_db));
    debouncer DB_R (.clk(clk), .rst(rst), .btn_in(btnR), .btn_out(return_db));
    debouncer DB_D (.clk(clk), .rst(rst), .btn_in(btnU), .btn_out(day_db));

    // ---- Edge detectors ----
    wire borrow_pulse, return_pulse, day_pulse;
    edge_detector ED_B (.clk(clk), .rst(rst), .in(borrow_db), .pulse(borrow_pulse));
    edge_detector ED_R (.clk(clk), .rst(rst), .in(return_db), .pulse(return_pulse));
    edge_detector ED_D (.clk(clk), .rst(rst), .in(day_db),    .pulse(day_pulse));

    // ---- Book memory wires ----
    wire [2:0]  mem_addr;
    wire        mem_we_borrowed, mem_we_user, mem_we_period, mem_we_day;
    wire        mem_borrowed_in;
    wire [1:0]  mem_user_in, mem_period_in;
    wire [4:0]  mem_day_in;
    wire        mem_borrowed_out;
    wire [1:0]  mem_user_out, mem_period_out;
    wire [4:0]  mem_day_out;
    wire [7:0]  all_borrowed;
    wire [15:0] all_users, all_periods;
    wire [39:0] all_days;
    wire [2:0]  count_u0, count_u1, count_u2, count_u3;

    book_memory BMEM (
        .clk(clk), .rst(rst),
        .addr(mem_addr),
        .we_borrowed(mem_we_borrowed), .we_user(mem_we_user),
        .we_period(mem_we_period),     .we_day(mem_we_day),
        .borrowed_in(mem_borrowed_in), .user_in(mem_user_in),
        .period_in(mem_period_in),     .day_in(mem_day_in),
        .borrowed_out(mem_borrowed_out), .user_out(mem_user_out),
        .period_out(mem_period_out),     .day_out(mem_day_out),
        .all_borrowed(all_borrowed),   .all_users(all_users),
        .all_periods(all_periods),     .all_days(all_days),
        .count_user0(count_u0), .count_user1(count_u1),
        .count_user2(count_u2), .count_user3(count_u3)
    );

    // ---- ALU wires ----
    wire [4:0]  alu_borrow_day;
    wire [1:0]  alu_loan_period;
    wire        alu_borrowed;
    wire [5:0]  alu_remaining, alu_overdue_days;
    wire        alu_overdue_flag;
    wire [11:0] alu_fine;
    wire [3:0]  alu_disp_tens, alu_disp_units;
    wire [3:0]  alu_fine_disp_tens, alu_fine_disp_units;
    wire [4:0]  curr_day;

    alu ALU_INST (
        .borrow_day  (alu_borrow_day),
        .loan_period (alu_loan_period),
        .curr_day    (curr_day),
        .borrowed    (alu_borrowed),
        .remaining   (alu_remaining),
        .overdue_flag(alu_overdue_flag),
        .overdue_days(alu_overdue_days),
        .fine        (alu_fine),
        .disp_tens   (alu_disp_tens),
        .disp_units  (alu_disp_units),
        .fine_disp_tens  (alu_fine_disp_tens),
        .fine_disp_units (alu_fine_disp_units)
    );

    // ---- FSM wires ----
    wire [3:0]  disp_tens, disp_units;
    wire [1:0]  disp_user;
    wire        any_warning, any_overdue;
    wire        err_ab, err_lim, err_wu;

    control_fsm FSM (
        .clk(clk), .rst(rst),
        .borrow_pulse(borrow_pulse), .return_pulse(return_pulse),
        .day_pulse(day_pulse),
        .sw_book(sw_book), .sw_user(sw_user),
        .sw_period(sw_period), .sw_disp_mode(sw_disp),
        .curr_day(curr_day),
        .mem_addr(mem_addr),
        .mem_we_borrowed(mem_we_borrowed), .mem_we_user(mem_we_user),
        .mem_we_period(mem_we_period),     .mem_we_day(mem_we_day),
        .mem_borrowed_in(mem_borrowed_in), .mem_user_in(mem_user_in),
        .mem_period_in(mem_period_in),     .mem_day_in(mem_day_in),
        .mem_borrowed_out(mem_borrowed_out), .mem_user_out(mem_user_out),
        .mem_period_out(mem_period_out),   .mem_day_out(mem_day_out),
        .all_borrowed(all_borrowed), .all_users(all_users),
        .all_periods(all_periods),   .all_days(all_days),
        .count_user0(count_u0), .count_user1(count_u1),
        .count_user2(count_u2), .count_user3(count_u3),
        .alu_borrow_day(alu_borrow_day), .alu_loan_period(alu_loan_period),
        .alu_borrowed(alu_borrowed),
        .alu_remaining(alu_remaining), .alu_overdue_flag(alu_overdue_flag),
        .alu_overdue_days(alu_overdue_days), .alu_fine(alu_fine),
        .alu_disp_tens(alu_disp_tens), .alu_disp_units(alu_disp_units),
        .alu_fine_disp_tens(alu_fine_disp_tens),
        .alu_fine_disp_units(alu_fine_disp_units),
        .disp_tens(disp_tens), .disp_units(disp_units), .disp_user(disp_user),
        .any_warning(any_warning), .any_overdue(any_overdue),
        .err_already_borrowed(err_ab), .err_limit_reached(err_lim),
        .err_wrong_user(err_wu)
    );

    // ---- Display driver ----
    display_driver DISP (
        .clk(clk), .rst(rst), .tick(tick),
        .disp_tens(disp_tens), .disp_units(disp_units),
        .sw_book(sw_book), .disp_user(disp_user),
        .an(an), .seg(seg)
    );

    // ---- LED / Buzzer ----
    wire led_green, led_yellow, led_red;
    wire led_err0, led_err1, led_err2;
    wire buzzer_out;

    led_buzzer ALERTS (
        .clk(clk), .rst(rst),
        .any_warning(any_warning), .any_overdue(any_overdue),
        .err_already_borrowed(err_ab),
        .err_limit_reached(err_lim),
        .err_wrong_user(err_wu),
        .led_green(led_green), .led_yellow(led_yellow), .led_red(led_red),
        .buzzer(buzzer_out),
        .led_err_borrowed(led_err0),
        .led_err_limit(led_err1),
        .led_err_wrong_user(led_err2)
    );

    assign led[0] = led_green;
    assign led[1] = led_yellow;
    assign led[2] = led_red;
    assign led[3] = led_err0;
    assign led[4] = led_err1;
    assign led[5] = led_err2;
    assign ja_buzzer = buzzer_out;

endmodule

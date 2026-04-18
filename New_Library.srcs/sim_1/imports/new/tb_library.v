// ============================================================
//  tb_library.v
//  Testbench - Multi-User Digital Library System
//
//  Test sequences:
//   1. User 0 borrows Book 0 (7-day loan)
//   2. User 1 borrows Book 1 (14-day loan)
//   3. User 0 borrows Book 2 (7-day loan)
//   4. User 0 borrows Book 3 (21-day loan)      -> limit reached (user 0 has 3)
//   5. User 1 tries to return Book 0             -> wrong user error
//   6. User 0 returns Book 0
//   7. Advance 8 days  -> Book 0 gone, Book 1 warning, Book 2 overdue
//   8. Check fine on Book 2
//   9. User 0 borrows Book 4 (now allowed again)
// ============================================================
`timescale 1ns / 1ps
`include "library_defs.vh"

module tb_library;

    // Clock and reset
    reg         clk;
    reg         btnC, btnL, btnR, btnU;
    reg  [7:0]  sw;
    wire [3:0]  an;
    wire [6:0]  seg;
    wire [5:0]  led;
    wire        buzzer;

    // DUT
    library_top DUT (
        .clk(clk),
        .btnC(btnC), .btnL(btnL), .btnR(btnR), .btnU(btnU),
        .sw(sw),
        .an(an), .seg(seg),
        .led(led),
        .ja_buzzer(buzzer)
    );

    // 100 MHz clock
    always #5 clk = ~clk;

    // Helper: press a button for 5 clock cycles then release
    task press_btn;
        input [1:0] btn; // 0=borrow, 1=return, 2=day
        begin
            @(posedge clk); #1;
            case (btn)
                2'd0: btnL = 1;
                2'd1: btnR = 1;
                2'd2: btnU = 1;
            endcase
            repeat(5) @(posedge clk);
            #1;
            btnL = 0; btnR = 0; btnU = 0;
            // Wait for debounce + edge detect
            repeat(2_000_100) @(posedge clk);
        end
    endtask

    // Helper: configure switches then borrow
    task borrow_book;
        input [2:0] book;
        input [1:0] user;
        input [1:0] period;
        begin
            sw[2:0] = book;
            sw[4:3] = user;
            sw[6:5] = period;
            @(posedge clk); #1;
            press_btn(2'd0); // borrow
        end
    endtask

    // Helper: return a book
    task return_book;
        input [2:0] book;
        input [1:0] user;
        begin
            sw[2:0] = book;
            sw[4:3] = user;
            @(posedge clk); #1;
            press_btn(2'd1); // return
        end
    endtask

    // Helper: advance N days
    task advance_days;
        input integer n;
        integer d;
        begin
            for (d = 0; d < n; d = d + 1)
                press_btn(2'd2);
        end
    endtask

    // Monitor task
    task show_status;
        input [2:0] book;
        input [1:0] user;
        begin
            sw[2:0] = book;
            sw[4:3] = user;
            sw[7]   = 0;  // show remaining
            @(posedge clk); #1;
            $display("[t=%0t] Book%0d User%0d | LED=%b | AN=%b SEG=%b | buzzer=%b",
                     $time, book, user, led, an, seg, buzzer);
            sw[7] = 1;    // show fine
            @(posedge clk); #1;
            $display("                 FINE mode | AN=%b SEG=%b", an, seg);
        end
    endtask

    initial begin
        $dumpfile("tb_library.vcd");
        $dumpvars(0, tb_library);

        // Initialise
        clk  = 0;
        btnC = 1; btnL = 0; btnR = 0; btnU = 0;
        sw   = 8'b0;
        repeat(20) @(posedge clk);
        btnC = 0;
        repeat(10) @(posedge clk);

        $display("=== TEST 1: User 0 borrows Book 0 (7-day) ===");
        borrow_book(3'd0, 2'd0, `LOAN_7DAYS);
        show_status(3'd0, 2'd0);

        $display("=== TEST 2: User 1 borrows Book 1 (14-day) ===");
        borrow_book(3'd1, 2'd1, `LOAN_14DAYS);
        show_status(3'd1, 2'd1);

        $display("=== TEST 3: User 0 borrows Book 2 (7-day) ===");
        borrow_book(3'd2, 2'd0, `LOAN_7DAYS);
        show_status(3'd2, 2'd0);

        $display("=== TEST 4: User 0 borrows Book 3 - should FAIL (limit) ===");
        borrow_book(3'd3, 2'd0, `LOAN_21DAYS);
        // LED[4] should light up
        $display("  LED[4] (limit error) = %b (expect 1)", led[4]);

        $display("=== TEST 5: User 1 tries to return Book 0 - wrong user ===");
        return_book(3'd0, 2'd1);
        $display("  LED[5] (wrong user) = %b (expect 1)", led[5]);

        $display("=== TEST 6: User 0 returns Book 0 - should succeed ===");
        return_book(3'd0, 2'd0);
        show_status(3'd0, 2'd0);

        $display("=== TEST 7: Advance 8 days ===");
        advance_days(8);
        // Book 1 (14-day, borrowed day 0) -> 6 days left: no alert
        // Book 2 (7-day,  borrowed day 0) -> overdue by 1 day
        show_status(3'd1, 2'd1);
        show_status(3'd2, 2'd0);
        $display("  LED[2] (overdue red) = %b (expect 1)", led[2]);
        $display("  Buzzer = %b (expect 1)", buzzer);

        $display("=== TEST 8: Show fine for Book 2 ===");
        sw[2:0] = 3'd2; sw[4:3] = 2'd0; sw[7] = 1;
        @(posedge clk); #1;
        $display("  Fine display: AN=%b SEG=%b", an, seg);

        $display("=== TEST 9: User 0 borrows Book 4 (now has only 1 book) ===");
        borrow_book(3'd4, 2'd0, `LOAN_14DAYS);
        show_status(3'd4, 2'd0);

        $display("=== ALL TESTS DONE ===");
        #100;
        $finish;
    end

endmodule

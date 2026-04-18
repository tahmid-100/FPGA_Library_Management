// ============================================================
//  debouncer.v
//  Samples button input at ~1 kHz and stabilises after 20 ms.
//  Output: stable level after debouncing.
// ============================================================
module debouncer (
    input  wire clk,      // 100 MHz
    input  wire rst,
    input  wire btn_in,
    output reg  btn_out
);
    // Counter for ~20 ms at 100 MHz  = 2_000_000 cycles
    reg [20:0] cnt;
    reg        sync0, sync1;

    // Two-flop synchroniser
    always @(posedge clk or posedge rst) begin
        if (rst) begin sync0 <= 0; sync1 <= 0; end
        else     begin sync0 <= btn_in; sync1 <= sync0; end
    end

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            cnt     <= 0;
            btn_out <= 0;
        end else if (sync1 != btn_out) begin
            cnt <= cnt + 1;
            if (cnt == 21'd1_999_999) begin
                btn_out <= sync1;
                cnt     <= 0;
            end
        end else begin
            cnt <= 0;
        end
    end
endmodule

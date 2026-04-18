// ============================================================
//  clk_divider.v
//  Generates a ~1 kHz tick from 100 MHz master clock.
//  Used for display multiplexing and debounce timing.
// ============================================================
module clk_divider (
    input  wire clk,
    input  wire rst,
    output reg  tick   // single-cycle pulse at ~1 kHz
);
    // 100 MHz / 1 kHz = 100_000 cycles
    reg [16:0] cnt;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            cnt  <= 0;
            tick <= 0;
        end else if (cnt == 17'd99_999) begin
            cnt  <= 0;
            tick <= 1'b1;
        end else begin
            cnt  <= cnt + 1;
            tick <= 1'b0;
        end
    end
endmodule

// ============================================================
//  display_driver.v
//  Multiplexed 7-segment display driver for Basys 3.
//  Drives 4 digits: [USER][BOOK][TENS][UNITS]
//
//  Digit layout on Basys 3 (left->right: AN3 AN2 AN1 AN0):
//    AN3: user ID (0-3)
//    AN2: book index (0-7)
//    AN1: value tens digit
//    AN0: value units digit
// ============================================================
module display_driver (
    input  wire        clk,
    input  wire        rst,
    input  wire        tick,       // ~1 kHz multiplex tick

    input  wire [3:0]  disp_tens,
    input  wire [3:0]  disp_units,
    input  wire [2:0]  sw_book,
    input  wire [1:0]  disp_user,  // user who owns selected book

    output reg  [3:0]  an,         // active-low anodes
    output reg  [6:0]  seg         // active-low segments (abcdefg)
);

    reg [1:0] digit_sel;

    // Advance digit selection on each tick
    always @(posedge clk or posedge rst) begin
        if (rst) digit_sel <= 0;
        else if (tick) digit_sel <= digit_sel + 1;
    end

    // 7-segment decoder (common anode - active low)
    function [6:0] seg7;
        input [3:0] d;
        begin
            case (d)
                4'd0: seg7 = 7'b100_0000;  // 0
                4'd1: seg7 = 7'b111_1001;  // 1
                4'd2: seg7 = 7'b010_0100;  // 2
                4'd3: seg7 = 7'b011_0000;  // 3
                4'd4: seg7 = 7'b001_1001;  // 4
                4'd5: seg7 = 7'b001_0010;  // 5
                4'd6: seg7 = 7'b000_0010;  // 6
                4'd7: seg7 = 7'b111_1000;  // 7
                4'd8: seg7 = 7'b000_0000;  // 8
                4'd9: seg7 = 7'b001_0000;  // 9
                default: seg7 = 7'b111_1111; // blank
            endcase
        end
    endfunction

    always @(*) begin
        case (digit_sel)
            2'd3: begin // AN3 - user ID
                an  = 4'b0111;
                seg = seg7({2'b00, disp_user});
            end
            2'd2: begin // AN2 - book index
                an  = 4'b1011;
                seg = seg7({1'b0, sw_book});
            end
            2'd1: begin // AN1 - tens
                an  = 4'b1101;
                seg = seg7(disp_tens);
            end
            2'd0: begin // AN0 - units
                an  = 4'b1110;
                seg = seg7(disp_units);
            end
            default: begin
                an  = 4'b1111;
                seg = 7'b111_1111;
            end
        endcase
    end

endmodule

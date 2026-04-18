// ============================================================
//  edge_detector.v
//  Produces a single-cycle pulse on rising edge of 'in'.
// ============================================================
module edge_detector (
    input  wire clk,
    input  wire rst,
    input  wire in,
    output wire pulse
);
    reg prev;
    always @(posedge clk or posedge rst)
        if (rst) prev <= 0;
        else     prev <= in;

    assign pulse = in & ~prev;
endmodule

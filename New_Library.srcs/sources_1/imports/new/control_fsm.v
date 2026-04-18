// ============================================================
//  control_fsm.v  (FIXED)
//  Main FSM -- Multi-User Library System
// ============================================================
`include "library_defs.vh"

module control_fsm (
    input  wire        clk,
    input  wire        rst,

    input  wire        borrow_pulse,
    input  wire        return_pulse,
    input  wire        day_pulse,

    input  wire [2:0]  sw_book,
    input  wire [1:0]  sw_user,
    input  wire [1:0]  sw_period,
    input  wire        sw_disp_mode,

    output reg  [4:0]  curr_day,

    output wire [2:0]  mem_addr,
    output reg         mem_we_borrowed,
    output reg         mem_we_user,
    output reg         mem_we_period,
    output reg         mem_we_day,
    output reg         mem_borrowed_in,
    output reg  [1:0]  mem_user_in,
    output reg  [1:0]  mem_period_in,
    output reg  [4:0]  mem_day_in,

    input  wire        mem_borrowed_out,
    input  wire [1:0]  mem_user_out,
    input  wire [1:0]  mem_period_out,
    input  wire [4:0]  mem_day_out,
    input  wire [7:0]  all_borrowed,
    input  wire [15:0] all_users,
    input  wire [15:0] all_periods,
    input  wire [39:0] all_days,
    input  wire [2:0]  count_user0,
    input  wire [2:0]  count_user1,
    input  wire [2:0]  count_user2,
    input  wire [2:0]  count_user3,

    output wire [4:0]  alu_borrow_day,
    output wire [1:0]  alu_loan_period,
    output wire        alu_borrowed,
    input  wire [5:0]  alu_remaining,
    input  wire        alu_overdue_flag,
    input  wire [5:0]  alu_overdue_days,
    input  wire [11:0] alu_fine,
    input  wire [3:0]  alu_disp_tens,
    input  wire [3:0]  alu_disp_units,
    input  wire [3:0]  alu_fine_disp_tens,
    input  wire [3:0]  alu_fine_disp_units,

    output reg  [3:0]  disp_tens,
    output reg  [3:0]  disp_units,
    output reg  [1:0]  disp_user,

    output reg         any_warning,
    output reg         any_overdue,

    output reg         err_already_borrowed,
    output reg         err_limit_reached,
    output reg         err_wrong_user
);

    assign mem_addr        = sw_book;
    assign alu_borrow_day  = mem_day_out;
    assign alu_loan_period = mem_period_out;
    assign alu_borrowed    = mem_borrowed_out;

    reg [2:0] state;

    reg [2:0] curr_user_count;
    always @(*) begin
        case (sw_user)
            2'd0: curr_user_count = count_user0;
            2'd1: curr_user_count = count_user1;
            2'd2: curr_user_count = count_user2;
            2'd3: curr_user_count = count_user3;
            default: curr_user_count = 3'd0;
        endcase
    end

    // Global alert scan -- no automatic variables, plain module-scope regs
    reg [5:0] scan_ld;
    reg [5:0] scan_bd;
    reg [6:0] scan_due;
    reg [6:0] scan_rem;
    integer   j;

    always @(*) begin
        any_warning = 1'b0;
        any_overdue = 1'b0;
        scan_ld  = 6'd0;
        scan_bd  = 6'd0;
        scan_due = 7'd0;
        scan_rem = 7'd0;
        for (j = 0; j < 8; j = j + 1) begin
            if (all_borrowed[j]) begin
                case (all_periods[2*j +: 2])
                    2'b00: scan_ld = 6'd7;
                    2'b01: scan_ld = 6'd14;
                    2'b10: scan_ld = 6'd21;
                    2'b11: scan_ld = 6'd28;
                    default: scan_ld = 6'd7;
                endcase
                scan_bd  = {1'b0, all_days[5*j +: 5]};
                scan_due = {1'b0, scan_bd} + {1'b0, scan_ld};
                scan_rem = scan_due - {2'b00, curr_day};
                if (scan_rem[6])           any_overdue = 1'b1;
                else if (scan_rem <= 7'd2) any_warning = 1'b1;
            end
        end
    end

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state                <= `S_IDLE;
            curr_day             <= 5'd0;
            mem_we_borrowed      <= 1'b0;
            mem_we_user          <= 1'b0;
            mem_we_period        <= 1'b0;
            mem_we_day           <= 1'b0;
            mem_borrowed_in      <= 1'b0;
            mem_user_in          <= 2'd0;
            mem_period_in        <= 2'd0;
            mem_day_in           <= 5'd0;
            err_already_borrowed <= 1'b0;
            err_limit_reached    <= 1'b0;
            err_wrong_user       <= 1'b0;
            disp_tens            <= 4'd0;
            disp_units           <= 4'd0;
            disp_user            <= 2'd0;
        end else begin
            mem_we_borrowed      <= 1'b0;
            mem_we_user          <= 1'b0;
            mem_we_period        <= 1'b0;
            mem_we_day           <= 1'b0;
            err_already_borrowed <= 1'b0;
            err_limit_reached    <= 1'b0;
            err_wrong_user       <= 1'b0;

            if (sw_disp_mode == 1'b0) begin
                disp_tens  <= alu_disp_tens;
                disp_units <= alu_disp_units;
            end else begin
                disp_tens  <= alu_fine_disp_tens;
                disp_units <= alu_fine_disp_units;
            end
            disp_user <= mem_user_out;

            case (state)
                `S_IDLE: begin
                    if      (borrow_pulse) state <= `S_BORROW;
                    else if (return_pulse) state <= `S_RETURN;
                    else if (day_pulse)    state <= `S_TEST_DAY;
                end

                `S_BORROW: begin
                    if (mem_borrowed_out) begin
                        err_already_borrowed <= 1'b1;
                    end else if (curr_user_count >= 3'd3) begin
                        err_limit_reached <= 1'b1;
                    end else begin
                        mem_we_borrowed  <= 1'b1;
                        mem_we_user      <= 1'b1;
                        mem_we_period    <= 1'b1;
                        mem_we_day       <= 1'b1;
                        mem_borrowed_in  <= 1'b1;
                        mem_user_in      <= sw_user;
                        mem_period_in    <= sw_period;
                        mem_day_in       <= curr_day;
                    end
                    state <= `S_IDLE;
                end

                `S_RETURN: begin
                    if (mem_borrowed_out && (mem_user_out != sw_user)) begin
                        err_wrong_user <= 1'b1;
                    end else if (mem_borrowed_out) begin
                        mem_we_borrowed <= 1'b1;
                        mem_borrowed_in <= 1'b0;
                    end
                    state <= `S_IDLE;
                end

                `S_TEST_DAY: begin
                    if (curr_day < 5'd31)
                        curr_day <= curr_day + 5'd1;
                    state <= `S_IDLE;
                end

                default: state <= `S_IDLE;
            endcase
        end
    end

endmodule

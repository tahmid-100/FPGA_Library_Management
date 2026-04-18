// ============================================================
//  library_defs.vh  -  Shared parameters for the Digital
//                      Library Due Date Reminder System
//  Multi-user version
// ============================================================
`ifndef LIBRARY_DEFS_VH
`define LIBRARY_DEFS_VH

`define MAX_BOOKS        8      // 8 book slots
`define MAX_USERS        4      // 4 simultaneous users (IDs 0-3)
`define MAX_DAYS         31     // Global day counter cap
`define CHARGE_PER_DAY   1      // Fine per overdue day (1 unit)
`define BORROW_LIMIT     3      // Max books per user

// Loan period encodings (2-bit)
`define LOAN_7DAYS       2'b00
`define LOAN_14DAYS      2'b01
`define LOAN_21DAYS      2'b10
`define LOAN_28DAYS      2'b11

// FSM State encodings
`define S_IDLE           3'd0
`define S_BORROW         3'd1
`define S_RETURN         3'd2
`define S_TEST_DAY       3'd3
`define S_ALERT          3'd4

`endif

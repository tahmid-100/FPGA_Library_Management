# Digital Library Due Date Reminder System

A robust FPGA-based library management solution designed for the **Digilent Basys 3 (Xilinx Artix-7)**. This system provides a hardware-accelerated way to track book loans, calculate due dates, manage user limits, and issue alerts for overdue items.

## 🌟 Key Features

*   **Multi-User Support**: Tracks up to 4 independent users simultaneously.
*   **Book Inventory**: Manages a catalog of 8 individual book slots.
*   **Flexible Loan Periods**: Users can select from four loan durations (7, 14, 21, or 28 days).
*   **Dynamic Alert System**:
    *   **Green**: No pending alerts.
    *   **Yellow**: Warning (due date approaching).
    *   **Red**: Overdue (fine accumulation active).
*   **Real-time Fine Calculation**: Integrated ALU calculates daily fines for overdue books.
*   **Error Prevention**: Prevents double-borrowing, exceeding user limits (3 books max), or returning a book borrowed by another user.
*   **Audible Feedback**: Onboard buzzer support for alerts.

## 🎮 I/O Mapping (Basys 3)

### Switches
| Switch | Function | Description |
| :--- | :--- | :--- |
| `SW[2:0]` | **Book Select** | Selects book slot (0-7) |
| `SW[4:3]` | **User Select** | Selects user ID (0-3) |
| `SW[6:5]` | **Loan Period** | `00=7d`, `01=14d`, `10=21d`, `11=28d` |
| `SW[7]` | **Display Mode** | `0`: Remaining Days, `1`: Current Fine |

### Buttons
| Button | Function | Description |
| :--- | :--- | :--- |
| `BTNL` | **Borrow** | Issues the selected book to the selected user |
| `BTNR` | **Return** | Returns the selected book |
| `BTNU` | **Test Day** | Increments the global system day counter (simulates time) |
| `BTNC` | **Reset** | Resets the entire system state |

### LEDs
| LED | Color | Meaning |
| :--- | :--- | :--- |
| `LD0` | Green | Safe / No Overdue Books |
| `LD1` | Yellow | Warning (Due soon) |
| `LD2` | Red | Overdue Book Detected |
| `LD3` | Error | Book already borrowed |
| `LD4` | Error | User loan limit reached (Max 3) |
| `LD5` | Error | Wrong user (Attempting to return another's book) |

### 7-Segment Display
*   **Left Digit**: Current User ID.
*   **Second Digit**: Selected Book ID.
*   **Right Two Digits**: Remaining Days OR Fine Amount (Toggle via `SW[7]`).

## 🛠️ Module Architecture

- **`library_top.v`**: The main integration point connecting all peripherals and logic.
- **`control_fsm.v`**: The central brain of the system, managing borrow/return transitions and day-to-day logic.
- **`alu.v`**: Handles mathematical operations for date arithmetic and fine accumulation.
- **`book_memory.v`**: Internal registers storing the state of each book (borrower, date, status).
- **`display_driver.v`**: Manages the multiplexed 7-segment display output.
- **`led_buzzer.v`**: Controls the visual and audible alert interfaces.
- **`clk_divider.v` / `debouncer.v` / `edge_detector.v`**: Essential utilities for stable hardware interaction.

## 🚀 Getting Started

1.  Open the project in **Xilinx Vivado**.
2.  Add all `.v` and `.vh` files from the `srcs` directory.
3.  Assign the constraints file (targeting Basys 3 pinout).
4.  Synthesize, Implement, and Generate Bitstream.
5.  Program your Basys 3 board and start managing your digital library!

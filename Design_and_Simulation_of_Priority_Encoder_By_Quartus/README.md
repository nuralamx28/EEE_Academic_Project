# Design and Simulation of a Priority Encoder for LED Control (Quartus)

A 3-input **priority encoder** designed and simulated in **Quartus II**. Three push buttons (Green, Black, Red) are encoded by priority into a 2-bit code that selects which LED turns on. If no button is pressed, the Yellow LED turns on. The design is implemented two ways: as a **gate-level block diagram** and in **Verilog**.

![Simulation waveform](images/simulation_waveform.png)

## Course Info

| | |
|---|---|
| University | Ahsanullah University of Science and Technology (AUST), Dept. of EEE |
| Course | EEE 2104: Digital Electronics-1 Lab |
| Level | 2nd Year, 1st Semester (Section D, Group 03) |
| Session | Spring 24 (as stated in the report) |
| Type | Lab assignment: logic design and simulation |
| Tool | Quartus II 64-Bit 13.0.1 Web Edition |

## Problem

Design a priority encoder for a system with three push buttons. The highest-priority pressed button decides the output:

| Priority | Button | Output code |
|---|---|---|
| Highest | Green | `10` |
| Medium | Black | `01` |
| Lowest | Red | `00` |
| None pressed | (Yellow LED) | `11` |

## Truth Table

Inputs: `G` (Green), `B` (Black), `R` (Red). Outputs: `LED[1:0]` (the code) and `NO_INPUT` (high only when nothing is pressed). In the block diagram and report these three outputs are labeled LED1, LED2 and LED3.

| G | B | R | LED[1:0] | NO_INPUT | Active LED |
|---|---|---|---|---|---|
| 0 | 0 | 0 | 11 | 1 | Yellow (no button) |
| 0 | 0 | 1 | 00 | 0 | Red |
| 0 | 1 | 0 | 01 | 0 | Black |
| 0 | 1 | 1 | 01 | 0 | Black |
| 1 | 0 | 0 | 10 | 0 | Green |
| 1 | 0 | 1 | 10 | 0 | Green |
| 1 | 1 | 0 | 10 | 0 | Green |
| 1 | 1 | 1 | 10 | 0 | Green |

## Logic Expressions (from K-maps)

```
LED[1]   = G + B'R'
LED[0]   = G'R' + G'B
NO_INPUT = G'B'R'
```

## Implementation 1: Block Diagram

Gate-level design (`GreenRedBlack.bdf`) with NOT, AND and OR gates built straight from the expressions above.

![Block diagram](images/block_diagram_bdf.png)

## Implementation 2: Verilog

[`verilog/priority_encoder.v`](verilog/priority_encoder.v) uses a `casez` statement, so the highest-priority input wins and the other bits are "don't care":

```verilog
module priority_encoder (G, B, R, LED, NO_INPUT);
    input G;
    input B;
    input R;
    output reg [1:0] LED;
    output reg NO_INPUT;

always @(*)

    begin
    casez ({G, B, R})
        3'b1??: LED = 2'b10;
        3'b01?: LED = 2'b01;
        3'b001: LED = 2'b00;
        default: LED = 2'b11;
    endcase

    NO_INPUT = (G == 0 && B == 0 && R == 0);
end

endmodule
```

## Simulation

The input stimulus ([`simulation/Waveform1.vwf`](simulation/Waveform1.vwf)) counts through all 8 combinations of `{G, B, R}` (0 to 7), one every 10 ns, over 80 ns. `G` is the most significant bit.

![Simulation waveform](images/simulation_waveform.png)

**Result:** the waveform matches the truth table for all 8 input combinations.

- `0` (000): all outputs high, so Yellow
- `1` (001): code 00, so Red
- `2`, `3` (01x): code 01, so Black
- `4` to `7` (1xx): code 10, so Green, whatever `B` and `R` are

## Compilation Results

Compiled for **Cyclone IV GX, EP4CGX15BF14C6** (Quartus II 13.0.1). The design is purely combinational.

| Resource | Usage |
|---|---|
| Total logic elements | 3 / 14,400 (< 1%) |
| Registers | 0 |
| Pins | 6 / 81 (3 inputs + 3 outputs) |
| Memory bits, PLLs, multipliers | 0 |
| Propagation delay (all corners) | about 4.0 ns (best) to 8.7 ns (worst) |

Pin locations were assigned automatically by the fitter. No physical board pins were assigned.

## How to Run

1. Open Quartus II and create a project with `priority_encoder` as the top-level entity.
2. Add `verilog/priority_encoder.v`.
3. Compile (**Processing → Start Compilation**).
4. Open `simulation/Waveform1.vwf`, then run the functional simulation (**Simulation → Run Functional Simulation**).

## Future Work

- Implement on an FPGA board: assign pins to real push buttons and LEDs.
- Add button debouncing for use with physical switches.
- Generalize to an N-input priority encoder.

## Team

- Jannatul Ferdus Ovy
- Nur Alam
- Ihsanuzzaman Yeash
- Sourav Chandra Das
- Adil Ahnaf

## Folder Structure

```
Design_and_Simulation_of_Priority_Encoder_By_Quartus/
├── README.md
├── verilog/        Verilog source
├── simulation/     waveform stimulus file
└── images/         block diagram and simulation waveform
```

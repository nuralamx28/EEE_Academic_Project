# Op-Amp Based Adjustable Multiple Signal Generator (OrCAD PSpice)

A signal generator built **only from op-amps, resistors and capacitors** that produces a **square wave, a triangular wave and an approximately sinusoidal wave** at **3 kHz**. The design is drawn in **OrCAD Capture** and simulated in **PSpice**.

![PSpice waveforms](images/02_pspice_waveforms.png)

## Overview

| | |
|---|---|
| University | Ahsanullah University of Science and Technology (AUST), Dept. of EEE |
| Course | Electronics II Lab (OEL), 2nd Year 2nd Semester |
| Tools | OrCAD Capture, PSpice A/D |
| Op-amp | TL072 (dual op-amp) |
| Supply | ±12 V |
| Target frequency | 3 kHz (equal to the group number, Group 3) |
| Design file | [`design/op_amp_signal_generator.dsn`](design/op_amp_signal_generator.dsn) (OrCAD Capture) |
| Report | [`report/Op_Amp_Signal_Generator_Report.pdf`](report/Op_Amp_Signal_Generator_Report.pdf) |

## Circuit

![OrCAD schematic](images/01_orcad_schematic.png)

The circuit is three stages in cascade, each driven by the one before:

| Stage | Circuit | Output |
|---|---|---|
| 1. Square wave | TL072 (U4A) with a timing network `R1 = 16.66 kΩ`, `C2 = 0.01 µF` on the inverting input and positive feedback through the divider `R2 = 100 kΩ`, `R3 = 86 kΩ` | Square wave (green) |
| 2. Triangular wave | TL072 integrator: input resistor `R4 = 10 kΩ`, feedback `C1 = 0.01 µF` with `R5 = 100 kΩ` in parallel | Triangular wave (red) |
| 3. Sine shaper | Three-section RC low-pass ladder (`R6, R7, R8 = 1 kΩ`; `C3, C4, C5 = 0.01 µF`) followed by a voltage follower (U6A) | Approximate sine wave (purple) |

The integrator turns the square wave into a triangle, and the RC ladder rounds the triangle into a near-sine by filtering out its harmonics.

### Frequency

Stage 1 is a relaxation (Schmitt-trigger style) oscillator. With the feedback fraction `β = R3 / (R2 + R3) = 0.462`, its period is

```
T = 2 · R1 · C2 · ln((1 + β) / (1 − β)) ≈ 333 µs   →   f ≈ 3.0 kHz
```

## Simulation Results

Waveform colours in the PSpice plot: green = square wave `V(U4A:OUT)`, red = triangular wave `V(R6:1)`, purple = sine wave `V(U6A:-)`.

Frequency checked from two cursor readings on the square wave:

```
T1 = 288.672 µs,  T2 = 625.878 µs
f = 1 / (T2 − T1) = 1 / 337.206 µs = 2965.6 Hz ≈ 3 kHz
```

The square and triangular waves are close to ideal. The sine wave shows some distortion, because the RC ladder only approximates a sinusoid. A better-tuned ladder, or a diode wave shaper, could improve its purity.

## How to Open

- `design/op_amp_signal_generator.dsn` opens in **OrCAD Capture** (a PSpice-capable edition). GitHub cannot preview it.
- The screenshots above show the schematic and the simulation result without needing OrCAD.

## Folder Structure

```
Op-Amp-Based_Adjustable_Multiple_Signal_By_OrCAD_PSpice/
├── README.md
├── design/    OrCAD Capture design file
├── images/    schematic and PSpice waveform screenshots
└── report/    project report (PDF)
```

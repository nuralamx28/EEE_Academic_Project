# DC Motor Speed Control Using 555 Timer-Based PWM

Speed control of a 12 V DC motor using a PWM signal from an **NE555 timer** (astable mode) and an **IRF540N MOSFET chopper**. The duty cycle is varied with a potentiometer, and the results from hardware are validated against a **Proteus simulation** and the theoretical duty-cycle equation.

![Hardware setup](hardware/breadboard_setup.jpg)

## Course Info

| | |
|---|---|
| University | Ahsanullah University of Science and Technology (AUST), Dept. of EEE |
| Course | EEE 3212: Electrical and Electronics Instrumentation Lab |
| Session | Fall 2025 |
| Type | Hardware project with Proteus simulation |
| Report | [`report/DC_Motor_Speed_Control_Report.pdf`](report/DC_Motor_Speed_Control_Report.pdf) |

## Problem and Idea

Controlling motor speed with a series resistor is simple, but a lot of energy is wasted as heat in the resistor. With PWM, a MOSFET works as a fast switch, so the motor gets a controllable **average voltage** with much less resistive loss:

```
Vavg ≈ Vin × D          D = Ton / (Ton + Toff)
```

Signal chain:

```
12 V DC adapter -> NE555 (PWM) -> IRF540N MOSFET -> 12 V DC motor
                      ^
         Potentiometer R2 sets the duty cycle
```

## Circuit

![Circuit diagram](circuit/01_final_circuit_diagram.jpg)

| Part | Value / Rating | Role |
|---|---|---|
| NE555 | astable mode | PWM generator |
| R1 | 10 kΩ (measured 10.92 kΩ) | Timing resistor |
| R2 | 100 kΩ potentiometer | Duty-cycle control |
| D1 | 1N4007 | Across R2, separates charge/discharge paths |
| C1 | 0.01 µF | Timing capacitor |
| C2 | 0.01 µF | Control voltage pin filtering |
| R3 | 100 Ω | MOSFET gate resistor |
| R4 | 10 kΩ | Gate pull-down |
| Q1 | IRF540N | Power switch |
| D2 | 1N4007 | Freewheeling diode across motor |
| Motor | 12 V, 1.2 A (RS555 DC motor) | Load |
| Supply | 12 V DC adapter | Power |

### How it works

1. The 555 generates a rectangular wave at pin 3.
2. With D1 across R2, charging is set mainly by R1 and discharging mainly by R2, so the duty cycle is approximately **D = R1 / (R1 + R2)**.
3. The PWM drives the MOSFET gate. When HIGH, the motor is powered; when LOW, D2 carries the motor's inductive current.
4. Increasing R2 lowers the duty cycle, the average motor voltage, and the speed.

## Design Modifications from the Proposal

1. **AC section replaced by a 12 V DC adapter.** The proposal had a transformer, bridge rectifier and filter. Since the goal was PWM speed control rather than AC-DC conversion, a regulated adapter was used. This also avoided working with 220 V mains on a breadboard.
2. **Diode D1 added across R2.** Without it, the speed dropped abruptly when R2 went into the 2 to 4 kΩ range instead of changing gradually. The standard 555 duty-cycle equation D = (R1 + R2)/(R1 + 2R2) is limited to 50% to 100% and changes very quickly near R2 → 0. D1 decouples the charge and discharge paths, giving a smooth and monotonic speed response over the whole range.

## Results

Measured with an oscilloscope (PWM at pin 3), a multimeter (voltage and current) and a tachometer (RPM). Raw tables are in [`data/`](data/).

| R2 (kΩ) | Duty (hardware) | Duty (Proteus) | Duty (theory) | Motor V | Motor I | RPM | Voltage transfer ratio |
|---|---|---|---|---|---|---|---|
| 0.0031 | 97.99% | 98.60% | 99.97% | 11.66 V | 250.5 mA | 4155 | 98.15% |
| 10 | 56.48% | 55.51% | 52.19% | 5.89 V | 215.0 mA | 2155 | 49.08% |
| 25 | 29.62% | 33.19% | 30.40% | 2.83 V | 194.5 mA | 1119 | 23.47% |
| 50 | 19.27% | 20.04% | 17.92% | 2.03 V | 171.0 mA | 630 | 16.79% |
| 75 | 12.55% | 14.26% | 12.70% | 1.28 V | 164.4 mA | 387.5 | 10.58% |
| 101.2 | 10.45% | 11.05% | 9.74% | 0.77 V | 151.3 mA | 192 | 6.36% |

Voltage transfer ratio = Vm / Vin × 100%.

**Key observations**

- Speed falls from **4155 RPM to 192 RPM** as the duty cycle drops from about 98% to about 10%.
- Measured duty cycle follows D = R1 / (R1 + R2). The biggest gap is at 10 kΩ (56.48% measured vs 52.19% theoretical), likely from component tolerance, diode behavior and measurement error.
- Hardware and Proteus agree closely across the whole range.
- Motor current falls slowly (250.5 to 151.3 mA) while voltage falls sharply, so low-duty operation is less effective. At 101.2 kΩ the motor runs near stalling speed.

### Graphs

| | |
|---|---|
| ![Speed vs duty](graphs/01_duty_cycle_vs_motor_speed.png) | ![Measured vs theoretical](graphs/02_duty_cycle_measured_vs_theoretical.png) |
| ![R2 vs voltage](graphs/03_r2_vs_motor_voltage.png) | ![Transfer ratio](graphs/04_duty_cycle_vs_voltage_transfer_ratio.png) |

![Hardware vs simulation](graphs/05_hardware_vs_simulation_duty_cycle.png)

All graphs together: [`graphs/06_all_graphs_combined.png`](graphs/06_all_graphs_combined.png)

## Proteus Simulation

![Proteus circuit](simulation/proteus_circuit.jpg)

The circuit was simulated in **Proteus** for the same R2 values as the hardware test. To run it, open [`simulation/proteus_project/DC_Motor_PWM_Proteus.pdsprj`](simulation/proteus_project/DC_Motor_PWM_Proteus.pdsprj) in Proteus 8 and change R2.

- Simulated PWM timing: [`data/proteus_simulation_data_sheet.pdf`](data/proteus_simulation_data_sheet.pdf)
- Simulated waveforms: [`simulation/waveforms/`](simulation/waveforms/)

| R2 = 0.0031 kΩ | R2 = 10 kΩ | R2 = 25 kΩ |
|---|---|---|
| ![](simulation/waveforms/01_R2_0.0031k.png) | ![](simulation/waveforms/02_R2_10k.png) | ![](simulation/waveforms/03_R2_25k.png) |

| R2 = 50 kΩ | R2 = 75 kΩ | R2 = 101.2 kΩ |
|---|---|---|
| ![](simulation/waveforms/04_R2_50k.png) | ![](simulation/waveforms/05_R2_75k.png) | ![](simulation/waveforms/06_R2_101.2k.png) |

## Hardware Oscilloscope Captures

PWM waveform at NE555 pin 3 for each R2 setting. The HIGH time shrinks and the LOW time grows as R2 increases.

| R2 = 0.0031 kΩ | R2 = 10 kΩ | R2 = 25 kΩ |
|---|---|---|
| ![](hardware/oscilloscope/01_R2_0.0031k.jpg) | ![](hardware/oscilloscope/02_R2_10k.jpg) | ![](hardware/oscilloscope/03_R2_25k.jpg) |

| R2 = 50 kΩ | R2 = 75 kΩ | R2 = 101.2 kΩ |
|---|---|---|
| ![](hardware/oscilloscope/04_R2_50k.jpg) | ![](hardware/oscilloscope/05_R2_75k.jpg) | ![](hardware/oscilloscope/06_R2_101.2k.jpg) |

## Formulas Used

```
T = Ton + Toff              Frequency = 1 / T
D (measured)    = Ton / T × 100%
D (theoretical) ≈ R1 / (R1 + R2) × 100%
Pin  = Vin × Im             Pout = Vm × Im
Voltage transfer ratio = Vm / Vin × 100%
```

## Project Cost

| Item | Cost (BDT) |
|---|---|
| 12 V DC adapter | 290 |
| RS555 DC motor | 300 |
| Breadboard | 120 |
| Power MOSFET | 50 |
| Potentiometer 100 kΩ | 30 |
| NE555 timer IC | 20 |
| Resistors | 20 |
| Connecting wires | 20 |
| Diodes | 10 |
| Capacitors | 10 |
| Others | 100 |
| **Total** | **970** |

## Limitations and Future Work

- At very low duty cycle the motor nearly stalls, which sets the minimum usable speed.
- Open-loop control: speed changes with load. A feedback loop (tachometer or back-EMF) with a PID controller would fix this.
- Possible extensions: reversible drive with an H-bridge, microcontroller-based PWM, and the original AC-to-DC supply stage.

## Folder Structure

```
DC_Motor_Speed_Control_Using_555_Timer_Based_PWM/
├── README.md
├── circuit/        final circuit diagram
├── hardware/       breadboard photo and oscilloscope captures
├── simulation/     Proteus project file, circuit and waveforms
├── graphs/         result graphs
├── data/           experimental data sheets and results.csv
└── report/         project report (PDF)
```

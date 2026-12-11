# RLC Circuit Response (MATLAB App)

A **MATLAB App Designer** application that simulates the transient response of a second-order **series RLC circuit**. The user enters R, L and C, picks a source and initial conditions, and the app solves the circuit, plots the current and the R, L, C voltages, and reports the resonant frequency, damping factor, Q factor and damping condition.

![RLC Response Studio](images/01_rlc_response_studio_app.png)

## Overview

| | |
|---|---|
| University | Ahsanullah University of Science and Technology (AUST), Dept. of EEE |
| Type | Course project (MATLAB) |
| Tool | MATLAB App Designer (app saved in R2018a format) |
| App (corrected, runnable) | [`src/RLC_RESPONSE_STUDIO.m`](src/RLC_RESPONSE_STUDIO.m) |
| App (original submission) | [`app/RLC_RESPONSE_STUDIO_original.mlapp`](app/RLC_RESPONSE_STUDIO_original.mlapp) |
| Report | [`report/RLC_Circuit_Response_Report.pdf`](report/RLC_Circuit_Response_Report.pdf) |

## Features of the App (RLC Response Studio)

- Inputs: resistance (Ω), inductance (H), capacitance (F)
- Source: Step, Sine or DC, with amplitude and frequency
- Initial conditions and simulation start/end time
- Plots: current vs time, and voltages across R, L and C
- Outputs: resonant frequency, damping factor, Q factor, damping condition

The app solves the circuit ODE numerically with MATLAB's `ode45`. It computes:

```
fr   = 1 / (2π √(LC))
ζ    = (R / 2) · √(C / L)        (series RLC)
Q    = 1 / (2ζ)
```

The condition is **underdamped** for ζ < 1, **critically damped** for ζ = 1, and **overdamped** for ζ > 1.

## Theory (from the report)

| Case | Condition | Response |
|---|---|---|
| Underdamped | ζ < 1 | oscillatory, decaying as `e^(−ζωn·t)` |
| Critically damped | ζ = 1 | fastest response without oscillation |
| Overdamped | ζ > 1 | non-oscillatory, slower decay |

The report shows series and parallel RLC circuits and the underdamped, critically damped and overdamped current responses for each. For example, series R = 0.4 Ω, L = 0.2 H, C = 0.2 F is underdamped, and series R = 5 Ω, L = 1 H, C = 1 F is overdamped. The report's plots are in the PDF.

## Results of the Corrected App

Screenshots of the corrected app (5 V step source, zero initial conditions):

| Case | R | L | C | Result |
|---|---|---|---|---|
| A | 10 Ω | 0.1 H | 0.0001 F | Underdamped, ζ = 0.1581, Q = 3.16, fr = 50.33 Hz, peak current about 0.13 A |
| B | 0.4 Ω | 0.2 H | 0.2 F | Underdamped, ζ = 0.2, Q = 2.5, fr = 0.80 Hz, peak current about 3.8 A |
| C | 2 Ω | 1 H | 1 F | Critically damped, ζ = 1, Q = 0.5, peak current about 1.84 A |
| D | 5 Ω | 1 H | 1 F | Overdamped, ζ = 2.5, Q = 0.2, peak current about 0.9 A |

| | |
|---|---|
| ![Case A](images/02_case1_underdamped_R10.png) | ![Case B](images/03_case2_underdamped_R0.4.png) |
| ![Case C](images/04_case3_critically_damped.png) | ![Case D](images/05_case4_overdamped.png) |

## Corrections to the Original App

The original `.mlapp` had a state-variable mix-up and a few weaknesses. They are corrected in `src/RLC_RESPONSE_STUDIO.m`:

| Problem in the original | Correction |
|---|---|
| The ODE state is `[q; i]` (capacitor charge, loop current) but was labeled and plotted as `[i; vC]`, so the "Current" plot showed the charge and `vC` showed the current | `i` is now taken from the current state, and `vC = q / C` |
| Initial condition `x0 = [i0; vC0/L]` did not match the state variables | `x0 = [C*vC0; i0]` |
| `vR` and `vL` were computed from the wrong quantities | `vR = R*i`, `vL = Vs - vR - vC` (KVL) |
| `ode45` default tolerances are far too loose for the tiny charge values, giving inaccurate curves | Tight `RelTol` / `AbsTol` and a fixed 2000-point time grid |
| No input checks (L = 0, C = 0, end time before start time would give errors or `Inf`) | Input validation with a clear message |
| Q factor was undefined for R = 0 | Q is `Inf` for a lossless circuit |
| `DC` source returned a scalar instead of a vector | `A*ones(size(t))` |
| Special characters in the code (Ω and italic letters in a title) showed up garbled depending on the file encoding | The code is now plain ASCII, and the Ω in the label is built with `char(937)` |

The corrected app was run in MATLAB for the four cases above. The peak currents and the damping outputs match the analytic series RLC step-response solutions.

The first part of the report shows an earlier version of the app (series/parallel selector, "RLC CIRCUIT RESPONSE" title). The last two pages of the report show the final Studio version.

## How to Run

Corrected version (recommended): put `src/RLC_RESPONSE_STUDIO.m` in the MATLAB path and run

```matlab
RLC_RESPONSE_STUDIO
```

Enter R, L, C and press **Simulate**. Default values: R = 10 Ω, L = 0.1 H, C = 0.0001 F, 5 V step, 0 to 0.05 s.

Original version: `app/RLC_RESPONSE_STUDIO_original.mlapp` opens in MATLAB App Designer. To get the corrections inside App Designer, replace the body of `SimulateButtonPushed` with the one in `src/RLC_RESPONSE_STUDIO.m`.

## Folder Structure

```
RLC_Circuit_Response_By_MATLAB/
├── README.md
├── app/      original App Designer file
├── src/      corrected, runnable app code
├── images/   app screenshots
└── report/   project report (PDF)
```

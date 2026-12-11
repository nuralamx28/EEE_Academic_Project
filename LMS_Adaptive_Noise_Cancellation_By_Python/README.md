# LMS Adaptive Noise Cancellation (Python)

Python implementation of an **LMS (Least Mean Square) adaptive noise canceller**, built to reproduce and critically analyse a published DSP research paper. A noisy sinusoid is cleaned by an adaptive FIR filter, and the output SNR is compared with the paper for six different step sizes (µ).

![Output SNR vs step size](results/04_output_snr_vs_mu.png)

## Overview

| | |
|---|---|
| University | Ahsanullah University of Science and Technology (AUST), Dept. of EEE |
| Course | EEE 3218 Digital Signal Processing Lab (OEL), Fall'25, Section D, Group 38 |
| Language | Python (NumPy, Matplotlib, `adaptfilt`) |
| Source | [`src/lms_adaptive_filter.py`](src/lms_adaptive_filter.py) |
| Report | [`report/LMS_Adaptive_Noise_Cancellation_Report.pdf`](report/LMS_Adaptive_Noise_Cancellation_Report.pdf) (full OEL report) |

**Reproduced paper:** N. Prasad, D. Prakash and S. Dixit, *"Implementation of Optimized Adaptive LMS Noise Cancellation System to Enhance Signal to Noise Ratio"*, ICAAIC 2023, DOI [10.1109/ICAAIC56838.2023.10140548](https://doi.org/10.1109/ICAAIC56838.2023.10140548). Case study: Sec. IV, Table 2 of the paper.

## Method

The primary signal is `d(n) = s(n) + v(n)`, where `s(n)` is the desired sinusoid and `v(n)` is noise. An M-tap LMS filter estimates the noise from a reference input `X(n)`, and the error `e(n)` is the noise-cancelled output:

```
y(n)   = Wᵀ(n) X(n)
e(n)   = d(n) − y(n)
W(n+1) = W(n) + µ e(n) X(n)
```

| Parameter | Value |
|---|---|
| Filter order M | 16 |
| Samples N | 200 (185 weight updates) |
| Desired signal | sine, 750 Hz |
| Sampling frequency | 5000 Hz (assumed, not stated in the paper) |
| Input SNR | 1.6306 dB (set by scaling the noise) |
| Random seed | 42 |
| Step sizes µ | 1, 0.5, 0.05, 0.005, 0.0005, 0.00005 |

Output SNR is measured on the 185 samples returned by `adaptfilt.lms()`, using the residual `s(n) − e(n)`.

## Results

Output SNR (dB), from the project report:

| Case | µ | Paper | This implementation |
|---|---|---|---|
| 1 | 1 | 0.0000 | −1547.4890 |
| 2 | 0.5 | 0.0071 | −826.9061 |
| 3 | 0.05 | 2.0155 | 2.3052 |
| 4 | 0.005 | −4.0776 | **3.6552** |
| 5 | 0.0005 | −22.3150 | 1.8812 |
| 6 | 0.00005 | −42.2459 | 1.6561 |

- At **µ = 0.05** the result (2.31 dB) is close to the paper (2.02 dB).
- In this implementation the **best step size is µ = 0.005** (3.66 dB), while the paper reports µ = 0.05.
- For µ = 1 and 0.5 the filter **diverges** (a very large negative SNR). For very small µ the filter adapts too slowly to gain anything over the input SNR.

The full six-case trend could not be reproduced exactly. The paper does not give its signal and noise generation procedure, so the experiment uses these assumptions:

- the desired signal is a 750 Hz sine and the noise is Gaussian
- the reference input is a scaled copy of the added noise (correlation 1), which is simpler than a real two-sensor setup
- the sampling frequency is 5000 Hz
- the paper's weight-update equation is ambiguous, so the standard multi-tap LMS form is used

The paper also has an internal inconsistency: the Case 3 text mentions a frequency of 20 while Table 2 lists 750.

## Plots

| | |
|---|---|
| ![](results/01_desired_and_noisy_signal.png) | ![](results/02_lms_output_mu_0.05.png) |
| Desired vs noisy signal | LMS output for µ = 0.05 |
| ![](results/03_squared_error_mu_0.05.png) | ![](results/04_output_snr_vs_mu.png) |
| Squared error for µ = 0.05 | Output SNR vs µ: paper vs this work |

## How to Run

```bash
pip install -r requirements.txt
python src/lms_adaptive_filter.py
```

The script prints the SNR table and opens four Matplotlib figures. `adaptfilt` is an older package, so on a recent Python you may need `pip install adaptfilt --no-build-isolation` or an older Python version.

## Folder Structure

```
LMS_Adaptive_Noise_Cancellation_By_Python/
├── README.md
├── requirements.txt
├── src/       Python source code
├── report/    full OEL report (PDF)
└── results/   plots
```

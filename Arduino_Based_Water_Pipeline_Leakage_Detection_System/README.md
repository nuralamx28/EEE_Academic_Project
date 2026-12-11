# Arduino-Based Water Pipeline Leakage Detection System

A low-cost system that detects water leakage in a pipeline by comparing the flow measured by two flow sensors (inlet and outlet) using an Arduino Uno. Results are shown live on an LCD and with LED indicators.

![Normal operation](images/04_normal_ok.jpg)

## Course Info

| | |
|---|---|
| University | Ahsanullah University of Science and Technology (AUST) |
| Course | EEE 3110: Microcontroller and Microprocessor Lab |
| Project type | Open Ended Lab |
| Session | Spring 2025 (3rd Year, 1st Semester) |
| Presentation | [`presentation/Project_Presentation.pdf`](presentation/Project_Presentation.pdf) (12 slides) |

Note: the title slide says "Pressure Sensor", but the working procedure, components and cost slides (and the built hardware) use **water flow sensors**. This README follows the hardware.

## Problem

Pipeline leakage wastes a lot of water, and finding leaks manually is slow and unreliable. This project automates leak detection with cheap, easily available parts, for about 1,700 BDT in total.

## How It Works

1. Two water flow sensors are placed at the **inlet** and the **outlet** of the pipe.
2. Each sensor produces pulses in proportion to the flow. The Arduino counts them using **hardware interrupts**.
3. Every second, the pulse counts of both sensors are compared:

```
difference = | Sensor1 - Sensor2 |

difference <= 5 pulses  ->  Normal   (LCD shows "OK",   green LED ON)
difference >  5 pulses  ->  Leakage  (LCD shows "LEAK", red LED blinks)
```

If water escapes between the two sensors, the outlet flow no longer matches the inlet flow, and the system raises the alert.

### Flowchart

```
Start
  -> Initialize LCD and pins
  -> Read sensor pulses (1 second)
  -> Compare S1 and S2
       -> difference <= threshold : show "OK",   green LED ON
       -> difference >  threshold : show "LEAK", red LED blinks
  -> Repeat
```

## Hardware Components

| Component | Qty | Cost (Tk) |
|---|---|---|
| Arduino Uno | 1 | 370 |
| Water flow sensor | 2 | 600 |
| 16x2 LCD with I2C module | 1 | 250 |
| Battery | 1 | 350 |
| Pipe | 1 | 100 |
| LEDs (red and green) + resistors | 2 | 20 |
| Jumper wires, breadboard | - | - |
| **Total (itemized)** | | **1,690** (about 1,700) |

## Pin Connections

| Arduino Pin | Connected To |
|---|---|
| D2 | Flow sensor 1 signal (inlet) |
| D3 | Flow sensor 2 signal (outlet) |
| D8 | Green LED (normal) |
| D9 | Red LED (leak) |
| A4 (SDA), A5 (SCL) | LCD I2C module (address `0x27`) |
| 5V, GND | Sensors, LCD, LEDs |

## Software

- Language: Arduino C/C++
- IDE: Arduino IDE
- Library: [LiquidCrystal_I2C](https://github.com/johnrickman/LiquidCrystal_I2C) (install from Library Manager)

### How to Run

1. Wire the circuit as in the pin table above.
2. Open `code/water_leak_detection/water_leak_detection.ino` in Arduino IDE.
3. Install the **LiquidCrystal_I2C** library.
4. Select **Arduino Uno** and the correct port, then click **Upload**.
5. Run water through the pipe and watch the LCD.

If the LCD stays blank, your I2C address may differ from `0x27`. Check it with an I2C scanner sketch.

## Results

| Condition | Display | Indicator |
|---|---|---|
| Normal flow (S1 = 32, S2 = 33) | `OK` | Green LED ON |
| Leakage (S1 = 374, S2 = 481) | `LEAK` | Red LED blinking |

| Normal | Leak detected |
|---|---|
| ![OK](images/04_normal_ok.jpg) | ![LEAK](images/05_leak_detected.jpg) |

**Test summary (from the project report):**

- Each sensor and the LED indicators were tested individually (unit testing).
- Leakage detection accuracy: about **95%**
- Response time: about **1 second**
- LCD display stable during operation

## Project Photos

| Full setup | Flow sensor and battery | Pipe outlet |
|---|---|---|
| ![Setup](images/01_full_setup_idle.jpg) | ![Sensor](images/02_flow_sensor_and_battery.jpg) | ![Outlet](images/03_pipe_outlet.jpg) |

## Limitations

- Sensors need careful calibration for reliable readings.
- Small or slow leaks are hard to detect because the flow difference stays within the threshold.
- Temperature and pipe condition can affect readings.
- Wired setup limits the range for large pipeline networks.
- Noise or flow fluctuations can cause false alarms.

## Future Improvements

- IoT integration for remote monitoring from a mobile or web app
- Wireless sensor network for long pipelines
- AI/ML based predictive leak detection
- Automatic valve control to stop the flow when a leak is found
- GPS tagging to locate the leak

## Folder Structure

```
Arduino_Based_Water_Pipeline_Leakage_Detection_System/
├── README.md
├── code/
│   └── water_leak_detection/
│       └── water_leak_detection.ino
├── images/
└── presentation/   project slides (PDF)
```

## License

Shared for educational and portfolio purposes.

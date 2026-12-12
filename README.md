# Magneto-Resistive Based Alert System (ESP32)

A low-cost **wearable magnetic-field alert device** for people with pacemakers and ICDs. An **ESP32** reads a **QMC5883L** magnetometer (AMR-type sensor), compares the field strength against safety thresholds, and warns the user with a **buzzer**. The readings and the status are also streamed over **Bluetooth** to a phone app.

![Hardware setup](images/01_hardware_setup.png)

## Overview

| | |
|---|---|
| University | Ahsanullah University of Science and Technology (AUST), Dept. of EEE |
| Type | Biomedical / embedded systems project |
| Microcontroller | ESP32 development board |
| Sensor | QMC5883L 3-axis magnetometer (I2C) |
| Alert | Active buzzer (GPIO 25) |
| Wireless | Bluetooth Serial (device name `ESP32_Magnet`), phone app made with MIT App Inventor |
| Power | Power bank (USB) |
| Code | [`code/magnetic_field_alert/magnetic_field_alert.ino`](code/magnetic_field_alert/magnetic_field_alert.ino) |

## Why This Project

Pacemakers and implantable cardioverter-defibrillators (ICDs) can be disturbed by strong magnetic fields. A pacemaker can switch into "magnet mode" and stop sensing normally, and an ICD can have its shock therapy inhibited. Common sources are MRI machines, induction stoves and industrial motors or transformers. Laboratory gaussmeters are bulky and expensive, so the goal is a cheap device that can be carried or worn and warns the user before the field becomes dangerous.

An earlier version used an Arduino Nano. The ESP32 replaces it for its 32-bit dual-core processor at up to 240 MHz, built-in Wi-Fi and Bluetooth, and lower power options.

## How It Works

![Block diagram](images/02_block_diagram.png)

1. The **QMC5883L** measures the magnetic field along the X, Y and Z axes and sends it to the ESP32 over **I2C**.
2. At start-up the ESP32 averages 100 readings (about 5 seconds) and stores them as an **offset**. This removes the background field, mainly the Earth's field, so later readings show the change from the start-up condition.
3. In every loop the offset is subtracted from each axis and the resultant field is computed:

```
B = sqrt(x² + y² + z²)
```

4. `B` is compared with two thresholds and the status is set.
5. The ESP32 sounds the buzzer according to the status, and sends `B,STATUS` over Bluetooth (and over the USB serial port at 115200 baud) once per loop.

## Alert Levels (as implemented in the code)

| Status | Condition on `B` (sensor counts) | Buzzer |
|---|---|---|
| SAFE | `B < 1500` | Off |
| UNSAFE | `1500 ≤ B < 3200` | One 300 ms beep, 100 ms pause |
| DANGER | `B ≥ 3200` | 15 fast beeps (50 ms on, 10 ms off) |

The thresholds in the code are in **raw sensor counts after offset removal**, not calibrated µT values. A reading is sent about once a second, because the loop ends with a 1000 ms delay.

## Android App

The phone app (made with MIT App Inventor, screen name `Screen1`) connects to `ESP32_Magnet` over Bluetooth with the **Connect Bluetooth** button, then shows the connection state, the field value `B` and the status. The **Disconnect** button ends the link. Three readings from the working prototype:

| SAFE | UNSAFE | DANGER |
|---|---|---|
| ![SAFE](images/03_app_safe.jpg) | ![UNSAFE](images/04_app_unsafe.jpg) | ![DANGER](images/05_app_danger.jpg) |
| `B = 991` (below 1500) | `B = 2254` (1500 to 3200) | `B = 9878` (above 3200) |

The status text on the third screen is spelled "DENGER" in the app itself.

## Hardware

| Pin | Connection |
|---|---|
| GPIO 21 (SDA), GPIO 22 (SCL) | QMC5883L I2C (the ESP32 default I2C pins used by `Wire.begin()`) |
| GPIO 25 | Buzzer |
| 3V3 / GND | QMC5883L supply |
| USB | Power from a power bank |

Components, from the project slides:

| No. | Component | Qty | Unit cost (BDT) | Total (BDT) |
|---|---|---|---|---|
| 1 | ESP32 | 1 | 370 | 370 |
| 2 | QMC5883L | 1 | 350 | 350 |
| 3 | Magnet (for testing) | 1 | 65 | 65 |
| 4 | Buzzer | 1 | 15 | 15 |
| 5 | Veroboard | 1 | 50 | 50 |
| 6 | Power supply (power bank) | 1 | 500 | 750 |
| | **Total (as shown in the slides)** | | | **1600** |

The slides give the project objective as a production cost of about 1700 BDT. The power-supply row in the slide table shows a unit cost of 500 but a total of 750, so the table total should be checked before relying on it.

## Libraries and Setup

- **Board:** ESP32 (install the ESP32 board package in the Arduino IDE)
- **Libraries:** `QMC5883LCompass` (install from the Library Manager), and `BluetoothSerial` (included with the ESP32 core)
- Open `magnetic_field_alert.ino`, select the ESP32 board and port, and upload.
- **Important:** keep the sensor away from magnets while the device starts up, because the first 5 seconds set the zero reference.
- Pair the phone with `ESP32_Magnet`, then open the app (or any Bluetooth serial terminal) to see lines like `1234.56,SAFE`.

## Implemented vs. Proposed

The slides describe the complete concept. The code and the photographed hardware implement a subset of it:

| Feature | Status |
|---|---|
| QMC5883L reading, calibration offset, field magnitude | Implemented |
| Three alert levels with buzzer | Implemented |
| Bluetooth data to an Android app (shows `B` and status) | Implemented |
| OLED display in µT | Proposed (not in the code or the photo) |
| Green / yellow / red LED indicators | Proposed (not in the code or the photo) |
| Interrupt-driven alerts, µT calibration, cloud dashboard, GPS tagging, SMD PCB smartwatch form | Future work |

## Future Scope

- IoT data streaming to a cloud dashboard for doctors
- Mobile app with history logging and GPS tagging of danger zones
- A custom SMD PCB in a smartwatch form factor
- Machine learning to recognise the type of interference source

## Folder Structure

```
Magneto_Resistive_Based_Alert_System_By_ESP32/
├── README.md
├── code/magnetic_field_alert/    Arduino (ESP32) sketch
└── images/                       hardware setup, block diagram and app screenshots
```

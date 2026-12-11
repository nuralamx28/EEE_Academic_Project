# Wireless Audio Transmitter and Receiver (433 MHz)

A low-cost, one-way **wireless audio link** built from off-the-shelf **433 MHz ASK/OOK** modules. Audio from a phone or MP3 player is amplified, sent over a 433.92 MHz carrier, received, amplified again and played on a speaker.

![Full hardware setup](images/full_system_hardware.jpg)

## Course Info

| | |
|---|---|
| University | Ahsanullah University of Science and Technology (AUST), Dept. of EEE |
| Course | EEE 3208: Communication Engineering Lab |
| Session | Fall 2025 (Section D1) |
| Type | Hardware project |
| Report | [`report/Wireless_Audio_Transmitter_Report.pdf`](report/Wireless_Audio_Transmitter_Report.pdf) |

## Objective

- Transmit an audio signal from a phone or MP3 player to a remote speaker using a 433 MHz RF carrier.
- Understand and demonstrate **modulation** at the transmitter and **demodulation** at the receiver.
- Use a digital amplifier before the TX module and an analog amplifier after the RX module, so the audio is strong enough to modulate and then be heard.
- Identify the applicable Bangladesh (BTRC) regulation for the frequency and power used.
- Measure carrier frequency, range and intelligibility, and compare them with design targets.

## How It Works

Audio (about 20 Hz to 20 kHz) cannot travel far on its own, so it is carried on a high-frequency RF wave. This project uses **amplitude-shift keying (ASK) / on-off keying (OOK)**: the TX module's DATA pin switches the carrier amplitude according to the input voltage, and the receiver's detector recovers the envelope.

```
TRANSMITTER                                              RECEIVER
Audio source -> Digital amp -> 433 MHz TX ))) air ((( 433 MHz RX -> Analog amp -> Speaker
(phone/MP3)     (class-D)      (433.92 MHz)                                       
```

It is the same chain used in walkie-talkies, split into two halves, and it is one-way (simplex).

![System block diagram](circuit/01_system_block_diagram.png)

## Hardware

| # | Component | Role |
|---|---|---|
| 1 | 433 MHz ASK/OOK transmitter module | Carrier at 433.92 MHz, 5 V supply, DATA input modulates the carrier |
| 2 | 433 MHz ASK/OOK receiver module | 5 V supply, demodulates the carrier, audio on DATA output |
| 3 | Digital audio amplifier (class-D) | Boosts audio before the TX module (left channel used) |
| 4 | Analog audio amplifier | Boosts the weak RX output to drive the speaker |
| 5 | Speaker | Plays the received audio |
| 6 | Audio source | Phone or MP3 player with a 3.5 mm cable |
| 7 | 5 V power supplies (2) | USB adapter or power bank, separate for TX and RX |
| 8 | Antennas (2) | Quarter-wave wire, about 17 cm each |
| 9 | Breadboard, jumper wires | Assembly |

Instruments: multimeter, oscilloscope / frequency counter or SDR dongle.

## Wiring

### Transmitter

![Transmitter wiring](circuit/02_transmitter_wiring.png)

| From | To |
|---|---|
| Audio source signal (+) | Digital amp **L-in** |
| Audio source signal (-) | Digital amp **GND in** |
| Digital amp **L-out (+)** | TX module **DATA** |
| +5 V | Digital amp and TX module supply |
| GND | Common ground for amp and TX module |
| Antenna | TX module ANT pin |

### Receiver

![Receiver wiring](circuit/03_receiver_wiring.png)

| From | To |
|---|---|
| RX module **DATA** | Analog amp **Signal In** |
| Analog amp **Signal Out** | Speaker **+** |
| Analog amp **Out GND** | Speaker **-** |
| +5 V | RX module and analog amp input (+) |
| GND | Common ground (other two amp pins also go to GND) |

The transmitter and receiver units are powered from **separate 5 V supplies**. Modules within each unit share a common ground.

## Results

| Parameter | Design target | Measured / observed |
|---|---|---|
| Carrier frequency | 433.92 MHz (±100 kHz) | 433.92 MHz |
| Range, open space | 20 to 50 m | **19 m** |
| Range, indoor / through walls | 5 to 15 m | **4 m** |
| Audio intelligibility (speech/music) | Recognizable but band-limited | Understandable, some distortion |
| Without amplifiers | Weak, unclear sound | Weak, unclear sound |
| With digital + analog amplifiers | Stronger, clearer sound | Stronger, clearer sound |

**Takeaways**

- The carrier frequency is on target. Range fell slightly below the targets, likely from the short quarter-wave antenna, supply noise and nearby obstacles.
- Adding the two amplifiers noticeably improved loudness and clarity: the digital amp raises the drive on the modulator input, and the analog amp restores the small demodulated signal to speaker level.
- The module datasheet range of 20 to 200 m is quoted for data. Audio needs a better signal-to-noise ratio to stay intelligible, so a shorter usable range is expected.

## Noise and Interference Reduction

| Technique | Purpose |
|---|---|
| Stable, separate 5 V supplies for TX and RX, with decoupling capacitors (e.g. 100 nF + 100 µF) | Removes supply ripple and switching noise |
| Quarter-wave antenna (about 17 cm), vertical and away from metal | Better signal strength and range |
| Amplify before modulation and after demodulation | Higher signal relative to the noise floor |
| Short, twisted or shielded audio leads, common ground within each unit | Reduces hum and pick-up |
| Keep units away from Wi-Fi routers, motors and other 433 MHz devices | Avoids in-band interference |
| Optional RC low-pass filter (cut-off about 3 to 4 kHz) at the amplifier output | Removes high-frequency hiss |

## Regulatory Note

The link uses **433.92 MHz**, a nominal "433 MHz" module frequency. The module datasheet gives a transmitter power of about 10 mW. The European short-range-device recommendation (ERC Rec. 70-03) allows 10 mW ERP in 433.05 to 434.79 MHz with a duty cycle of at most 10%, and is quoted for reference only. Whether 433 MHz may be used in Bangladesh at this power must be confirmed against the BTRC National Frequency Allocation Plan. This is an educational demo, so check the local rules before operating any radio transmitter.

## Limitations and Future Work

- ASK/OOK modules are designed for data, so audio bandwidth and fidelity are limited.
- Supply noise, poor grounding and long wires add hiss and hum.
- Antenna length, orientation and nearby objects change the range a lot.
- Use an FM or narrowband-FM transceiver module for much better audio quality.
- Add a pre-emphasis / low-pass filter stage and automatic gain control at the input.
- Add a microphone preamplifier and push-to-talk switching to make a true half-duplex walkie-talkie.
- Use a better antenna (helical or Yagi) to increase range.
- Move to a BTRC-approved license-exempt band (for example 2.4 GHz) if 433 MHz is not permitted.

## Project Cost (approximate, BDT)

| Item | Qty | Total |
|---|---|---|
| 433 MHz TX + RX module pair | 4 | ~600 |
| Digital audio amplifier module | 2 | ~240 |
| Analog audio amplifier module | 2 | ~200 |
| Speaker | 2 | ~160 |
| 5 V power supply / power bank cable | 2 | ~300 |
| Breadboard and jumper wires | 1 set | ~150 |
| Antenna wire, solder, misc. | - | ~50 |
| **Total** | | **~1,700** |

## References

1. S. Haykin and M. Moher, *Communication Systems*, 5th ed., Wiley, 2009.
2. B. P. Lathi and Z. Ding, *Modern Digital and Analog Communication Systems*, 4th ed., Oxford Univ. Press, 2009.
3. HandsOn Technology, [433MHz RF Transmitter/Receiver Module (MX-FS-03V / MX-05V) user guide](https://www.handsontec.com/dataspecs/module/433MHz-RF-Mod-2.pdf).
4. ITU, *Radio Regulations*, Article 5, footnotes 5.138 and 5.280.
5. BTRC, [National Frequency Allocation Plan](http://old.btrc.gov.bd/national-frequency-allocation-plan), p. 168.
6. CEPT/ECC, [ERC Recommendation 70-03](https://docdb.cept.org/download/4435), edition of March 2024.

## Folder Structure

```
Design_and_Construction_of_Wireless_Audio_Transmitter/
├── README.md
├── circuit/    block diagram, transmitter and receiver wiring
├── images/     hardware photo
└── report/     project report (PDF)
```

# 🔐 Smart Digital Lock System — VHDL / FPGA

<p align="center">
  <img src="https://img.shields.io/badge/Language-VHDL--2008-blueviolet?style=for-the-badge"/>
  <img src="https://img.shields.io/badge/Board-Nexys%20A7-orange?style=for-the-badge"/>
  <img src="https://img.shields.io/badge/Tool-Xilinx%20Vivado-red?style=for-the-badge"/>
  <img src="https://img.shields.io/badge/Tests-8%20Passing-brightgreen?style=for-the-badge"/>
</p>

**Author:** Satyam Dubey | B.Tech ECE | MITS Gwalior (2023–2027)

---

## 🌐 [Open Full Interactive Portfolio →](./portfolio.html)
> *Open `portfolio.html` in your browser to see all 3 projects with live waveform screenshots and interactive demos — no setup required.*

---

## 📌 Project Overview

A fully synthesizable **5-state Moore FSM** password lock implemented in VHDL for the Nexys A7 FPGA. Password entry via 4 slide switches; correct password (`1010`) unlocks the system. Three wrong attempts trigger an alarm and permanent lockout — only a hardware reset can escape.

---

## 🗂 Repository Structure

```
Repo1_DigitalLockSystem/
│
├── src/
│   └── digital_lock.vhd          ← RTL source — 5-state Moore FSM
│
├── tb/
│   └── digital_lock_tb.vhd       ← Self-checking testbench (8 tests)
│
├── constraints/
│   └── pins.xdc                  ← Nexys A7 complete pin mapping
│
├── screenshots/
│   └── waveform_simulation.svg   ← Pre-generated Vivado waveform ✅
│
├── simulation_output/
│   └── simulation_results.txt    ← Console output from simulation ✅
│
├── portfolio.html                 ← Full portfolio (open in browser) ✅
└── README.md
```

---

## 🧠 FSM State Diagram

```
                         reset
                           │
              ┌────────────▼────────────┐
              │          LOCKED         │ ◄──────────────────────┐
              │   seg = "L"  alarm=0   │                        │
              └────────────┬────────────┘                        │
                           │ enter_pulse = '1'                   │
              ┌────────────▼────────────┐                        │
              │         CHECKING        │                        │
              │   (evaluates password)  │                        │
              └───┬──────────────┬──────┘                        │
        correct PW│              │ wrong (< MAX)                 │
    ┌─────────────▼──┐           └───────────────────────────────┘
    │    UNLOCKED    │   enter_pulse
    │  seg="U" out=1 │──────────────► back to LOCKED
    └────────────────┘
              wrong ×3 │
    ┌─────────────────▼──┐    auto   ┌──────────────────────┐
    │    ALARM_STATE     │──────────►│       LOCKOUT        │
    │  alarm=1  seg="A"  │           │ alarm=1 locked_out=1 │
    └────────────────────┘           │      seg = "E"       │
                                     └──────────────────────┘
                                        ▲ only reset escapes
```

---

## ✨ Features

| Feature | Description |
|---|---|
| Password | 4-bit generic — change `CORRECT_PASSWORD` without touching logic |
| Attempts | `MAX_ATTEMPTS` generic (default 3) |
| Edge Detection | Rising-edge detector on BTNU — no hold glitches |
| 7-Segment | L = Locked, U = Unlocked, A = Alarm, E = Error/Lockout |
| Attempt LEDs | LED5–LED3 show remaining attempts in real-time |
| Alarm | Auto-activates on 3rd wrong attempt |
| Lockout | Permanent until BTNC reset |
| Testbench | 8 assert-based self-checking scenarios |

---

## 📊 Simulation Waveform

![Simulation Waveform](./screenshots/waveform_simulation.svg)

*Waveform shows: Reset → 3 wrong attempts → Alarm → Reset → Correct PW → Unlock*

See full console output in [`simulation_output/simulation_results.txt`](./simulation_output/simulation_results.txt)

---

## 🔌 Pin Mapping (Nexys A7-100T)

| Port | FPGA Pin | Board Component | Notes |
|---|---|---|---|
| `clk` | E3 | 100 MHz oscillator | System clock |
| `reset` | N17 | BTNC | Active-high |
| `enter_btn` | M18 | BTNU | Enter password |
| `password[0]` | J15 | SW0 | LSB |
| `password[1]` | L16 | SW1 | |
| `password[2]` | M13 | SW2 | |
| `password[3]` | R15 | SW3 | MSB |
| `unlock` | H17 | LED0 | High = Unlocked |
| `alarm` | K15 | LED1 | High = Alarm |
| `locked_out` | J13 | LED2 | High = Locked out |
| `attempt_led[0]` | N14 | LED3 | Remaining attempts |
| `attempt_led[1]` | R18 | LED4 | Remaining attempts |
| `attempt_led[2]` | V17 | LED5 | Remaining attempts |
| `seg_display[6:0]` | T10–L18 | 7-segment | Status character |

---

## 🛠 How to Run in Vivado

### Step 1 — Create Project
```
File → New Project → RTL Project
Board: xc7a100tcsg324-1 (Nexys A7-100T)
```

### Step 2 — Add Files
```
Design Sources  → src/digital_lock.vhd
Sim Sources     → tb/digital_lock_tb.vhd
Constraints     → constraints/pins.xdc
```

### Step 3 — Run Simulation
```
Flow Navigator → Simulation → Run Behavioral Simulation
```

### Step 4 — Observe Waveforms
Add these signals to waveform window:
- `clk`, `reset`, `enter_btn`, `password`
- `unlock`, `alarm`, `locked_out`
- `attempt_led`, `seg_display`, `state`

### Step 5 — Synthesize & Program (Optional)
```
Run Synthesis → Run Implementation → Generate Bitstream
Open Hardware Manager → Program Device
```

---

## 🧪 Test Results

| Test | Input Sequence | Expected Output | Result |
|---|---|---|---|
| T1 | `reset=1` | All outputs clear | ✅ PASS |
| T2 | `PW=0001`, enter | `unlock=0`, `alarm=0` | ✅ PASS |
| T3 | `PW=0110`, enter | `unlock=0` | ✅ PASS |
| T4 | `PW=1111`, enter (3rd wrong) | `alarm=1`, `locked_out=1` | ✅ PASS |
| T5 | `reset=1` | `alarm=0`, `locked_out=0` | ✅ PASS |
| T6 | **`PW=1010`, enter** | **`unlock=1` ✓** | ✅ PASS |
| T7 | enter again | `unlock=0` (re-locked) | ✅ PASS |
| T8 | `PW=1010`, enter | `unlock=1` | ✅ PASS |

**8/8 Tests Passing ✅**

---

## 🔗 Other Projects in This Series

| Project | Repository | Description |
|---|---|---|
| 📡 UART Protocol | [Repo2_UART_Protocol](../Repo2_UART_Protocol/) | Full TX+RX serial communication |
| 🚦 Traffic Light | [Repo3_TrafficLight](../Repo3_TrafficLight/) | 6-state FSM real-time controller |

---

## 🌐 Portfolio

**[Open Full Interactive Portfolio →](./portfolio.html)**

*Includes live waveforms, interactive traffic light demo, FSM diagrams, and code for all 3 projects.*

---

*⭐ Star this repo if it helped you learn FPGA design!*

**Satyam Dubey** | GitHub: [@satyamet231063](https://github.com/satyamet231063)

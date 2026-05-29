# DDD DIGITAL PACEMAKER CONTROLLER

## RTL Design and Verification Documentation

---

# 1. Introduction

A pacemaker is an electronic medical device used to regulate abnormal heart rhythms.
This project implements a simplified **DDD Mode Digital Pacemaker Controller** using Verilog HDL.

The controller monitors both:

* Atrial activity
* Ventricular activity

and generates pacing pulses whenever natural heartbeats are absent or delayed.

The design is implemented using:

* FSM (Finite State Machine)
* Timing counters
* Synchronization logic
* Refractory filtering
* **MATLAB-to-Verilog ECG Co-simulation**

---

# 2. Objective

The objective of this project is to design and simulate a:

✅ DDD mode digital pacemaker
✅ Real-time heartbeat monitoring system
✅ Automatic pacing controller
✅ Noise-tolerant pacing architecture
✅ **Hardware-Software co-simulation using synthetic MATLAB ECG generation**

---

# 3. DDD Pacemaker Overview

DDD stands for:

| Letter | Meaning             |
| ------ | ------------------- |
| D      | Dual chamber paced  |
| D      | Dual chamber sensed |
| D      | Dual response       |

The system can:

* Sense atrial and ventricular signals
* Pace atrium and ventricle
* Maintain AV synchronization

---

# 4. Functional Description

The pacemaker performs the following operations:

1. Monitor heart activity
2. Detect missing heartbeats
3. Generate atrial pacing pulse
4. Generate ventricular pacing pulse
5. Maintain AV delay timing
6. Ignore false/noisy signals during refractory period

---

# 5. System Architecture

The complete system contains the following modules:

```text
+----------------------+
|   Timebase Generator |
+----------------------+
            |
            v
+----------------------+
| Input Conditioning   |
|  - Synchronizer      |
|  - Refractory Filter |
+----------------------+
            |
            v
+----------------------+
| FSM Controller       |
+----------------------+
            |
            v
+----------------------+
| Timing Counters      |
+----------------------+
            |
            v
+----------------------+
| Pulse Generators     |
+----------------------+
```

## Project Directory Structure

```text
PACE_MAKER/
├── IMAGES/
│   ├── (Place your Vivado waveform screenshots here)
├── MATLAB/
│   ├── ecg_preprocess.m     # Synthetic ECG signal generator
│   └── ecg_stimulus.txt     # Generated binary test vectors
├── SOURCES/
│   ├── DESIGN_SOURCES/
│   │   ├── fsm_controller.v
│   │   ├── input_conditioning.v
│   │   ├── pacemaker_top.v
│   │   ├── pulse_generator.v
│   │   ├── timebase_gen.v
│   │   └── timers.v
│   └── SIMULATION_SOURCES/
│       ├── tb_pacemaker.v
│       └── tb_pacemaker_ecg.v   # MATLAB co-simulation testbench
├── schematic.pdf
└── README.md
```

---

# 6. Design Parameters

| Parameter         | Value   | Description                        |
| ----------------- | ------- | ---------------------------------- |
| Lower Rate Limit  | 1000 ms | Minimum heart period               |
| AV Delay          | 150 ms  | Delay between atrium and ventricle |
| Refractory Period | 250 ms  | Ignore noise signals               |
| Pulse Width       | 1 ms    | Pacing pulse duration              |

---

# 7. Inputs and Outputs

## Inputs

| Signal      | Description             |
| ----------- | ----------------------- |
| clk         | System clock (50 MHz)   |
| rst_n       | Active low reset        |
| a_sense_raw | Atrial sense input      |
| v_sense_raw | Ventricular sense input |

---

## Outputs

| Signal        | Description              |
| ------------- | ------------------------ |
| a_pace        | Atrial pacing pulse      |
| v_pace        | Ventricular pacing pulse |
| blanking_ctrl | Refractory control       |

---

# 8. MATLAB to Verilog Co-Simulation

A major feature of this project is the ability to test the RTL design against complex, realistic heartbeat sequences generated via MATLAB.

### Step 1: MATLAB Generation
Run `MATLAB/ecg_preprocess.m`. This script generates a 12-second synthetic ECG sequence designed to specifically target 4 edge cases of the pacemaker FSM. The script performs peak detection (P-waves and R-waves) and exports a binary sequence to `ecg_stimulus.txt`.

The 4 generated scenarios are:
1. **0s to 3s (Normal):** Healthy 60 BPM rhythm.
2. **3s to 6s (Bradycardia):** Complete flatline.
3. **6s to 9s (AV Block):** Atrium beats naturally, Ventricle misses.
4. **9s to 12s (Noise Test):** High amplitude glitch injected during the refractory period.

### Step 2: Vivado Simulation
Load `tb_pacemaker_ecg.v` as the top simulation module in Vivado. The testbench automatically reads `ecg_stimulus.txt` using `$fscanf`, applying the binary vectors to the `a_sense_raw` and `v_sense_raw` inputs perfectly synchronized to the simulation timebase.

*Note: The timebase inside Vivado uses a sped-up tick (200ns) to simulate 1ms. Run the Vivado simulation for `2400us` (2.4ms) to observe the entire 12-second test sequence.*

---

# 9. Test Cases & Verification Results

| Test Case | Scenario | Expected RTL Response | Verification Status |
| :--- | :--- | :--- | :--- |
| **TC_001** | Normal Heartbeat | No pacing generated | ✅ Passed |
| **TC_002** | Bradycardia (No natural beats) | `a_pace` and `v_pace` trigger automatically via LRL & AV delay | ✅ Passed |
| **TC_003** | AV Block (Missing Ventricular beat) | No `a_pace`, but standalone `v_pace` generated after AV delay | ✅ Passed |
| **TC_004** | Noise/Glitch during refractory | Noise ignored, no false pacing generated | ✅ Passed |

---

# 10. FSM Flow Diagram

```text
START
  |
  v
IDLE
  |
  +---- a_sense ----> AV_DELAY
  |
  +---- timeout ----> A_PACE
                          |
                          v
                     AV_DELAY
                          |
          +---------------+---------------+
          |                               |
      v_sense                         timeout
          |                               |
          v                               v
    REFRACTORY                       V_PACE
          |                               |
          +---------------+---------------+
                          |
                          v
                    REFRACTORY
                          |
                          v
                        IDLE
```

---

# 11. Applications

* Implantable cardiac pacemakers
* Medical monitoring systems
* Biomedical FPGA research
* Digital healthcare systems

---

# 12. Conclusion

A complete DDD mode digital pacemaker controller was successfully designed and verified using Verilog HDL. By integrating MATLAB preprocessing, the RTL was robustly tested against real-world biological edge cases such as Bradycardia, AV Blocks, and sensor noise glitches. 

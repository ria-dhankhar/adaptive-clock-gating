# Adaptive Clock Gating Controller
> RTL implementation of a runtime-adaptive clock gating system with quantified power savings across three modes — built from scratch in Verilog and verified through Vivado power estimation.

---

## What This Project Does

Clock distribution accounts for **30–40% of total chip power** in any digital design. Most chips use *static* clock gating — thresholds hardcoded at design time that never change. This project builds something different: a controller that **monitors real activity patterns at runtime** and adapts its gating thresholds dynamically per module.

The result is a clean, synthesizable, three-way power comparison that quantifies exactly how much adaptive gating saves over static gating and always-on operation.

---

## Power Results

| Mode | Description | Total Power | Dynamic Power | Saving |
|------|-------------|-------------|---------------|--------|
| Always On | No gating, all modules clocked every cycle | 3.343 W | 3.263 W | baseline |
| Static Gating | Fixed threshold, manually set | 2.123 W | 2.047 W | **36.5% less** |
| Adaptive Gating | Runtime-adaptive threshold per module | 1.677 W | 1.603 W | **49.8% less** |

> Adaptive gating saves **13% more power than static gating** — the controller learned which modules were busy and adjusted its thresholds automatically.

---

## System Architecture

```
┌─────────────────────────────────────────────────────┐
│                  Adaptive Gating Controller          │
│   threshold adapts per module based on wakeup count  │
└───────────────────┬─────────────────────────────────┘
                    │ alu_en / shift_en / mult_en
┌───────────────────▼─────────────────────────────────┐
│                   Activity Monitor                   │
│        idle cycle counter per module                 │
└───────────────────┬─────────────────────────────────┘
                    │ alu_active / shift_active / mult_active
┌───────────────────▼─────────────────────────────────┐
│                 Multi-Module Datapath                │
│   ┌─────────┐  ┌─────────┐  ┌────────────┐          │
│   │   ALU   │  │ Shifter │  │ Multiplier │          │
│   └─────────┘  └─────────┘  └────────────┘          │
└─────────────────────────────────────────────────────┘
```

---

## File Structure

```
adaptive_clock_gating/
│
├── rtl/
│   ├── alu.v                  — 8-bit ALU (add/sub/AND/OR) with clock enable
│   ├── shifter.v              — 8-bit barrel shifter with clock enable
│   ├── multiplier.v           — 8x8 multiplier with clock enable
│   ├── activity_monitor.v     — idle cycle counter per module
│   ├── gating_controller.v    — adaptive threshold logic (the novel part)
│   └── datapath.v             — top-level: wires all modules together
│
├── tb/
│   ├── tb_alu.v               — ALU testbench
│   ├── tb_shifter.v           — Shifter testbench
│   ├── tb_multiplier.v        — Multiplier testbench
│   └── tb_datapath.v          — Full system testbench (all 3 modes)
│
├── results/
│   └── power_comparison.png   — bar chart of three-way power comparison
│
├── docs/
│   └── waveforms.png          — annotated simulation waveforms
│
└── README.md
```

---

## Modules Explained

### `alu.v`
A simple 8-bit ALU supporting add, subtract, AND, OR. Has a `clk_en` port — when driven low by the controller, the output register freezes and draws no dynamic power. Reports `active` high when inputs are nonzero.

### `shifter.v`
An 8-bit barrel shifter with configurable direction and shift amount. Same `clk_en` + `active` interface as the ALU.

### `multiplier.v`
An 8×8 multiplier with a 16-bit output (to avoid overflow). Most power-hungry of the three units — highest savings when gated. Same interface pattern.

### `activity_monitor.v`
One idle counter per module. Each counter increments every cycle the module is inactive and resets to zero the moment activity is detected. These counts feed directly into the controller.

### `gating_controller.v` ← the novel contribution
- If `idle_count >= threshold` → gate the module (`en = 0`)
- If `active` signal arrives → wake immediately (`en = 1`)
- **Adaptive threshold:** tracks how often each module wakes up. Frequently-used modules get a lower threshold (gate sooner, save more). Rarely-used modules get a higher threshold (avoid unnecessary wakeup latency).

This threshold adaptation is what separates this from every static clock gating implementation.

### `datapath.v`
Top-level wrapper. Instantiates all five modules and wires them together. The only ports exposed to the outside world are data inputs/outputs and monitoring signals.

---

## How the Adaptive Threshold Works

```
wakeup_count > 16  →  threshold = 4   (very busy — gate quickly)
wakeup_count > 8   →  threshold = 8   (medium activity — default)
wakeup_count ≤ 8   →  threshold = 16  (rarely used — be patient)
```

A static controller would fix threshold = 8 forever. This controller observes runtime behavior and adjusts. In the simulation, `alu_threshold` was observed dropping from `0x08` to `0x04` automatically as the ALU accumulated wakeup events — without any designer intervention.

---

## Simulation Results

Five-phase testbench (`tb_datapath.v`) demonstrates:

1. **All active** — all three enables HIGH, all modules computing
2. **Only ALU active** — controller independently gates shifter and multiplier after their idle counters cross threshold
3. **All idle** — full chip gated, maximum power saving, idle counters climbing
4. **Selective wakeup** — multiplier wakes alone, others stay gated
5. **All active again** — thresholds have adapted based on observed workload

---

## Tools Used

| Tool | Purpose |
|------|---------|
| Vivado ML Standard (free) | RTL simulation + power estimation |
| Verilog (SystemVerilog subset) | RTL design language |
| Vivado Power Report | Three-mode power comparison |

---

## How to Simulate

1. Open Vivado → Create RTL Project → add all files from `rtl/` as design sources
2. Add files from `tb/` as simulation sources
3. Right click `tb_datapath` → Set as Top
4. Flow Navigator → Run Simulation → Run Behavioral Simulation
5. Zoom to fit (Ctrl+Shift+F) to see all five phases

---

## Key Insight

The waveform tells the story clearly: during idle phases, `result` signals are flat lines even as inputs change. Flat lines mean no switching. No switching means no dynamic power. The adaptive controller decides *when* those flat lines start — and it gets smarter about that decision over time.

---

## Author

Built as an RTL design project exploring adaptive power management techniques in digital chips — the same class of problem that power architects at Apple, Qualcomm, and ARM work on daily.

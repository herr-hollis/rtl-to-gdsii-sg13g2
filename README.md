# RTL-to-GDSII on IHP SG13G2

A self-directed study of the complete open-source digital IC design flow, from device-level schematic simulation to Verilog RTL, logic synthesis, place-and-route and a signed-off GDSII layout, on the **IHP SG13G2 130 nm SiGe BiCMOS** open process design kit (PDK).

The repository follows one question through each abstraction level: *how does a Boolean function become a physical arrangement of transistors, metal and vias on silicon?*

| Level | Design | Tool | Result |
|---|---|---|---|
| Transistor | Static CMOS gate, Vout = NOT(A + B·(C + D)) | xschem + ngspice | Transient waveform verified |
| RTL | 4-bit registered ripple-carry adder | Icarus Verilog + GTKWave | Functional simulation verified |
| Physical | Same adder, synthesised and routed | LibreLane (Yosys, OpenROAD, KLayout) | GDSII layout |
| Shuttle-ready | Adder and 2:1 mux wrapped for Tiny Tapeout (IHP) | Tiny Tapeout CI, cocotb | Companion repositories (see below) |

### Headline results (4-bit registered adder, SG13G2, 40 MHz target)

| Metric | Value |
|---|---|
| Die size | 87.96 × 106.68 µm (≈ 9 383 µm²) |
| Standard cells | 101 cells, 1 682 µm² (14 flip-flops, 86 other logic cells, 1 buffer) |
| Core utilisation | 29.2 % |
| Worst setup slack | +18.65 ns (slow corner, 1.08 V, 125 °C) at 25 ns period |
| Worst hold slack | +0.22 ns (fast corner, 1.32 V, −40 °C) |
| Estimated maximum clock | ≈ 157 MHz (from worst setup path, slow corner) |
| Total power | 61.6 µW (typical corner, flow's default activity) |
| Slew, cap and fanout violations | 0 at all three corners |

Full tables are in [section 5.1](#51-implementation-results).

---

## 1. Layout result

2D layout of `adder_4b` after place-and-route (KLayout, SG13G2 technology). The I/O pins are placed on the die boundary according to `pin_order.cfg`; the standard-cell rows, Metal1 power rails and routed signal nets are visible in the core.

![2D layout of the 4-bit adder in KLayout](images/klayout_adder_2d_layout.png)

3D view of the same layout, showing the metal stack (Metal1 to Metal5, TopMetal1 and TopMetal2). The two wide, raised stripes are the top-metal power straps (VDD and VSS) that distribute power over the standard-cell array.

![3D view of the layout showing the metal stack](images/klayout_adder_3d_view.png)

Zoomed into a few standard cells, with only the front-end layers and the first metal shown (Activ, GatPoly, NWell, pSD, Cont, Metal1 and Via1). The cells sit in horizontal rows that share Metal1 power rails (VDD and VSS) running along the row boundaries. Within each cell, the dotted green regions are the transistors' active areas (source/drain diffusions), the red stripes crossing them are the polysilicon gates, and the small squares are contacts and vias to the Metal1 wiring. The flip-flops of the design use the library cell `sg13g2_dfrbpq_1` (D flip-flop with reset).

![Zoomed view of standard cells: active areas, polysilicon gates, contacts and Metal1](images/klayout_adder_zoom_cells.png)

---

## 2. Process technology

IHP SG13G2 is an open 130 nm SiGe BiCMOS process: a CMOS platform with integrated high-speed SiGe heterojunction bipolar transistors (HBTs). This work uses only the digital CMOS part of the process.

- **Devices:** `sg13_lv_nmos` and `sg13_lv_pmos` (1.2 V low-voltage MOSFETs, minimum drawn length L = 0.13 µm)
- **Supply:** VDD = 1.2 V
- **Back-end:** 5 thin metal layers (Metal1 to Metal5) and 2 thick top-metal layers (TopMetal1, TopMetal2)
- **Standard-cell library:** `sg13g2_stdcell`

---

## 3. Transistor-level design: static CMOS Boolean gate

File: `boolean_function.sch` (xschem), `simulation/boolean_function.spice` (extracted netlist)

### Function

```
Vout = NOT( A + B·(C + D) )
```

This is an AND-OR-INVERT (AOI) structure implemented as a single complex static CMOS gate with 8 transistors (4 NMOS, 4 PMOS, W = 0.15 µm, L = 0.13 µm).

### Schematic

![xschem schematic of the AOI CMOS gate with its ngspice testbench](images/xschem_boolean_gate_schematic.png)

*xschem schematic of the gate (right) with its ngspice testbench (left): VDD = 1.2 V, pulse sources V2 to V5 on inputs B, A, C and D, and a `.control` block running a 16 µs transient and plotting Vout against the four inputs.*

Transistor mapping (all devices W = 0.15 µm, L = 0.13 µm):

| Network | Devices | Topology |
|---|---|---|
| Pull-up (PMOS) | M4 (A), M1 (B), M2 (C), M3 (D) | M4 in series with [M1 in parallel with (M2 in series with M3)] |
| Pull-down (NMOS) | M5 (A), M6 (B), M7 (C), M8 (D) | M5 in parallel with [M6 in series with (M7 in parallel with M8)] |

### Operating principle

Static CMOS uses two complementary networks driving a common output node:

- **Pull-down network (NMOS):** conducts when the function inside the inversion is true. Series transistors implement AND, parallel transistors implement OR. Here: A in parallel with [B in series with (C in parallel with D)].
- **Pull-up network (PMOS):** the topological dual of the pull-down network (series becomes parallel and vice versa). It conducts when the pull-down network is off.

At any steady state exactly one network conducts, so the gate draws no static current from the supply (apart from leakage). Dynamic power is dissipated only while the output node charges or discharges, P ≈ α·C·V²·f.

### Verification

Transient simulation in ngspice (`tran 10n 16u`) with pulse sources on inputs A to D. The periods double from input to input (A: 2 µs, B: 4 µs, C: 8 µs, D: 16 µs), so the four inputs step through all 16 combinations in a binary-counting pattern within the 16 µs window. The output was checked against the truth table of the expression above.

![ngspice transient waveform of the gate](images/ngspice_boolean_gate_waveform.png)

*ngspice transient simulation. The inputs are offset vertically for readability (A + 2 V, B + 4 V, C + 6 V, D + 8 V); Vout is shown at its true level. Vout switches rail to rail (0 to 1.2 V) with sharp edges.*

Vout is high only when A = 0 and either B = 0 or C = D = 0. Representative checks against the waveform:

| Time window | A | B | C | D | Expected Vout | Observed |
|---|---|---|---|---|---|---|
| 0 to 1 µs | 1 | 1 | 1 | 1 | 0 | 0 |
| 3 to 4 µs | 0 | 0 | 1 | 1 | 1 | 1 |
| 5 to 6 µs | 0 | 1 | 0 | 1 | 0 (B and D conduct) | 0 |
| 7 to 8 µs | 0 | 0 | 0 | 1 | 1 | 1 |
| 9 to 10 µs | 0 | 1 | 1 | 0 | 0 (B and C conduct) | 0 |
| 13 to 14 µs | 0 | 1 | 0 | 0 | 1 (C + D false) | 1 |
| 14 to 15 µs | 1 | 0 | 0 | 0 | 0 (A conducts) | 0 |

The window with B = 1 and C = D = 0 (13 to 14 µs) is the one that distinguishes the (C + D) term from a plain OR of the inputs.

During debugging, the first runs showed Vout peaking near 0.95 V with a slow rise. The extracted netlist showed that the gates of M1 and M4 sat on unnamed nets (`net3`, `net4`) instead of B and A, so the pull-up path was only weakly conducting through leakage. After attaching the net labels to the gate wires, the netlist showed `XM1 ... B` and `XM4 ... A`, and Vout reached the full 1.2 V rail. During debugging, the netlist was inspected directly (`grep ^XM`) to confirm that every gate terminal was connected to the intended named net; a schematic can look correct while labels that merely sit near a wire do not create an electrical connection.

---

## 4. RTL design: 4-bit registered adder

File: `adder_4b.v`, testbench `adder_4b_tb.v`, waveform `adder_4b_tb.vcd`

A 4-bit binary adder with carry-in and carry-out, with registered inputs and outputs (synchronous design).

| Port | Direction | Width | Description |
|---|---|---|---|
| `clk` | in | 1 | Clock |
| `rst` | in | 1 | Synchronous reset, active high |
| `a_in` | in | 4 | Operand A |
| `b_in` | in | 4 | Operand B |
| `cin_in` | in | 1 | Carry-in |
| `sum_out` | out | 4 | Sum, S = (A + B + Cin) mod 16 |
| `cout_out` | out | 1 | Carry-out |

Arithmetic: `{cout, sum} = a + b + cin`. Because inputs and outputs are both registered, the design has **two register stages** (9 input flip-flops and 5 output flip-flops). In the testbench the operands are applied on a rising clock edge and the sum appears one clock period (10 ns) later, as shown in the waveform below. Registering the I/O also gives synthesis and static timing analysis clean, well-defined timing paths (register to register) rather than combinational input-to-output paths.

### Simulation

```bash
iverilog -o adder_4b adder_4b.v adder_4b_tb.v
vvp adder_4b          # runs the testbench, writes adder_4b_tb.vcd
gtkwave adder_4b_tb.vcd
```

![GTKWave waveform of the 4-bit adder testbench](images/gtkwave_adder_4b_waveform.png)

*GTKWave view of the testbench (10 ns clock period; values shown in decimal). Reset is held for the first 15 ns, so `sum_out` is unknown (`XXX`) only before the first clock edge and 0 afterwards.*

| Operands (A + B + Cin) | Expected | Sum | Cout |
|---|---|---|---|
| 1 + 2 + 0 | 3 | 3 | 0 |
| 5 + 3 + 0 | 8 | 8 | 0 |
| 15 + 1 + 0 | 16 | 0 | 1 |
| 10 + 5 + 1 | 16 | 0 | 1 |
| 6 + 6 + 0 | 12 | 12 | 0 |
| 7 + 9 + 1 | 17 | 1 | 1 |

All six vectors, including the three that overflow 4 bits and set the carry-out, match the expected sums.

---

## 5. Physical design flow (RTL to GDSII)

Directory: `Lab_adder_librelane/`

![RTL-to-GDSII flow](images/rtl_to_gdsii_flow.png)

[LibreLane](https://github.com/librelane/librelane) (the successor of OpenLane) orchestrates the open-source flow:

1. **Synthesis** (Yosys): maps RTL to the SG13G2 standard-cell library
2. **Floorplanning** (OpenROAD): die and core definition, power grid
3. **I/O placement**: pins ordered by `pin_order.cfg`
4. **Placement and clock-tree synthesis** (OpenROAD)
5. **Routing** (OpenROAD, global and detailed)
6. **Sign-off checks**: design-rule check (DRC), layout-versus-schematic (LVS), antenna and XOR checks
7. **GDSII export** (KLayout / Magic)

### Configuration (`config.json`)

```json
{
  "DESIGN_NAME": "adder_4b",
  "VERILOG_FILES": ["dir::adder_4b.v"],
  "CLOCK_PERIOD": 25,
  "CLOCK_PORT": "clk",
  "IO_PIN_ORDER_CFG": "dir::pin_order.cfg",
  "DIE_AREA": [0, 0, 100, 100],
  "CORE_AREA": [10, 10, 90, 90],
  "ERROR_ON_XOR_ERROR": false,
  "FP_CORE_UTIL": 20
}
```

| Parameter | Value | Meaning |
|---|---|---|
| `CLOCK_PERIOD` | 25 ns | Target clock of 40 MHz |
| `FP_CORE_UTIL` | 20 % | Requested core utilisation; with the default relative sizing the flow derives the die from the synthesised area |
| `DIE_AREA` | 100 × 100 µm (requested) | Not honoured here: the realised die is 87.96 × 106.68 µm (see 5.1) |
| `CORE_AREA` | 10, 10, 90, 90 µm (requested) | Not honoured here: the realised core is 76.32 × 75.60 µm |

`DIE_AREA` and `CORE_AREA` only take effect when the floorplan sizing mode is set to absolute (`FP_SIZING`); with `FP_CORE_UTIL` set and the default relative mode, the flow sizes the die itself. Reported metrics below are the realised values.

### Run

```bash
cd Lab_adder_librelane
librelane --pdk ihp-sg13g2 config.json
```

Results (reports, netlists, GDSII) are written to `runs/RUN_<timestamp>/`. The final layout is in `final/gds/` (Magic stream-out) and `final/klayout_gds/adder_4b.klayout.gds` (KLayout stream-out, used in the figures above). Metrics are in `final/metrics.csv` and `final/metrics.json`. The `runs/` directory is excluded from version control because it is large and fully reproducible from the configuration.

### 5.1 Implementation results

All values are taken from `final/metrics.csv` of run `RUN_2026-12-10_07-36-12`.

**Area and utilisation**

| Metric | Value |
|---|---|
| Die bounding box | 0 to 87.955 µm (x), 0 to 106.675 µm (y): ≈ 9 383 µm² |
| Core bounding box | x 5.76 to 82.08 µm, y 15.12 to 90.72 µm: 76.32 × 75.60 µm ≈ 5 770 µm² |
| Standard-cell instances | 101 |
| Standard-cell area | 1 681.95 µm² |
| Total instances | 495 (the remaining 394 are physical-only cells, inferred to be well taps and fillers) |
| Macros, pad cells, cover cells | 0 |
| Core utilisation (standard cells) | 29.15 % |

The achieved utilisation is higher than the requested 20 %: the flow derives the die from the area of the synthesised netlist, and later steps such as tap insertion and resizing add area.

**Cell composition**

| Class | Count | Area (µm²) | Share of standard-cell area |
|---|---|---|---|
| Sequential (flip-flops) | 14 | 685.84 | 40.8 % |
| Buffers | 1 | 7.26 | 0.4 % |
| Other combinational and clock cells | 86 | 988.85 | 58.8 % |
| **Total** | **101** | **1 681.95** | **100 %** |

The 14 flip-flops correspond to the registered I/O of the design: 9 input registers (A[3:0], B[3:0], Cin) and 5 output registers (Sum[3:0], Cout). The 86 remaining cells implement the combinational adder and the surrounding logic.

**Static timing (clock period 25 ns = 40 MHz)**

Multi-corner static timing analysis over three process, voltage and temperature (PVT) corners. Slack is the margin before a violation, so positive is passing.

| Corner | VDD | Temp | Setup WS (ns) | Hold WS (ns) | Worst skew, setup / hold (ns) |
|---|---|---|---|---|---|
| Fast | 1.32 V | −40 °C | +19.30 | +0.22 | 0.256 / −0.282 |
| Typical | 1.20 V | 25 °C | +19.06 | +0.44 | 0.259 / −0.295 |
| Slow | 1.08 V | 125 °C | +18.65 | +0.85 | 0.264 / −0.317 |
| **Worst case** | | | **+18.65** | **+0.22** | |

Total negative slack (TNS) is 0.0 ns for both setup and hold at every corner, so there are no timing violations.

A first-order estimate of the maximum clock frequency follows from the worst setup path in the slow corner: T_min ≈ 25 − 18.65 = 6.35 ns, so f_max ≈ 1 / 6.35 ns ≈ **157 MHz**, about 3.9 times the 40 MHz target. This ignores I/O delays and clock uncertainty, so it is an upper bound on a first-order basis rather than a sign-off figure.

**Power (reported by the flow, typical corner, default switching activity)**

| Component | Power | Share |
|---|---|---|
| Internal (cell internal, mostly flip-flops and clock) | 52.84 µW | 85.8 % |
| Switching (net capacitance) | 8.48 µW | 13.8 % |
| Leakage | 0.27 µW | 0.4 % |
| **Total** | **61.59 µW** | **100 %** |

These figures use the flow's default activity assumptions, not the activity of the testbench, so they indicate magnitude rather than a measured power.

**Electrical design-rule checks**

| Check | Fast | Typical | Slow |
|---|---|---|---|
| Max slew violations | 0 | 0 | 0 |
| Max capacitance violations | 0 | 0 | 0 |
| Max fanout violations | 0 | 0 | 0 |
| Synthesis check errors | 0 (all corners) | | |

**Discussion**

- Setup timing has a large margin (about 18.6 ns of a 25 ns period): the design is limited by the chosen clock, not by its logic depth. A 4-bit ripple-carry adder between registers is a short path.
- Hold slack is positive at all corners and smallest at the fast corner (+0.22 ns), as expected, because hold violations are worst when cells are fastest.
- Power is dominated by internal power (85.8 %), consistent with a design whose cells are mostly clocked flip-flops; leakage is negligible (0.27 µW) at these temperatures and supply voltage.
- Flip-flops take about 41 % of the standard-cell area even though the logic is small, which is typical for a narrow datapath with registered I/O.

---

## 6. Companion Tiny Tapeout repositories

The same designs were also packaged for the IHP shuttle of [Tiny Tapeout](https://tinytapeout.com), using its continuous-integration pipeline (cocotb functional test, documentation check, GDS hardening).

| Repository | Design | Notes |
|---|---|---|
| [`ttihp-verilog-adder4b`](https://github.com/herr-hollis/ttihp-verilog-adder4b) | 4-bit registered adder | A on `ui[3:0]`, B on `ui[7:4]`, Cin on `uio[0]`; Sum on `uo[3:0]`, Cout on `uo[4]` |
| [`ttihp-wokwi-mux2to1`](https://github.com/herr-hollis/ttihp-wokwi-mux2to1) | 2-to-1 multiplexer | Y = A·S̄ + B·S; built from 1 inverter, 2 AND gates and 1 OR gate |

### 6.1 Tiny Tapeout flow results (4-bit adder)

All jobs of the `gds` workflow pass for the adder repository: the GDS hardening, the Tiny Tapeout precheck, the gate-level test and the layout viewer build. The `test` (cocotb functional test) and `docs` (documentation check) workflows pass as well.

![GitHub Actions: gds, docs and test all passing](images/tinytapeout_actions_green.png)

The hardening summary below comes from the Tiny Tapeout flow, which uses its own configuration for a 1x1 tile and therefore differs slightly from the LibreLane run in section 5 (99 against 101 standard cells).

![Tiny Tapeout gds summary: routing stats, cell usage, precheck and gate-level test](images/tinytapeout_gds_summary.png)

| Metric | Value |
|---|---|
| Tile utilisation | 5.351 % |
| Total wire length | 2 159 µm |
| Logic cells (excluding fill and tap cells) | 99 |
| Fill and decap cells | 2 245 |
| Precheck | 10 of 10 checks passed (including SG13CMOS5L DRC) |
| Gate-level test | 1 of 1 passed |

Cell usage by category:

| Category | Cells | Count |
|---|---|---|
| Flip-flops | `dfrbpq` (D flip-flop with reset) | 14 |
| Delay cells | `dlygate4sd3` | 18 |
| NOR family | `xnor2`, `nor2`, `nor3`, `nor4` | 17 |
| Buffers | `buf` | 16 |
| AND | `and2` | 11 |
| Complex gates | `o21ai`, `a21oi`, `a21o`, `a221oi` | 8 |
| NAND | `nand2`, `nand4`, `nand3` | 7 |
| OR family | `or3`, `xor2`, `or2` | 5 |
| Inverters | `inv` | 3 |
| **Total (logic)** | | **99** |

The 14 flip-flops match the 9 input and 5 output registers of the design. The delay cells are the standard library cells normally used for hold-time fixing; the library groups XNOR and XOR gates under the NOR and OR rows respectively. The precheck covers the KLayout DRC for the SG13CMOS5L technology, pin and boundary checks, layer and cell-name checks and a Verilog syntax check. The gate-level test re-runs the functional test on the synthesised, placed-and-routed netlist, which confirms that the implemented hardware behaves like the RTL.

#### Full-tile layout

The Tiny Tapeout flow places the design inside a fixed 1x1 tile. The 2D render below shows the entire tile: the logic of the adder occupies only a compact cluster in the upper-right corner, which is consistent with the low tile utilisation of 5.35 %. The rest of the tile is filled with decoupling-capacitor and filler cells (2 245 in total) and the power-distribution stripes, which are inserted automatically. The signal pins are the short stubs along the top edge.

![2D render of the complete Tiny Tapeout tile](images/tinytapeout_tile_2d_render.png)

The same layout in the interactive 3D viewer produced by the `viewer` job. Layers can be switched on and off from the panel (NWell, Activ, GatPoly, Cont, Metal1 to Metal4, TopVia1 and TopMetal1 are listed); the vertical blue stripes are the power straps, and the blue wiring in the upper-right corner is the routed signal network of the adder.

![3D viewer of the layout, showing the adder in the upper-right corner](images/tinytapeout_3d_viewer.png)

### 6.2 Tiny Tapeout flow results (2-to-1 multiplexer)

The multiplexer, Y = A·S̄ + B·S, was drawn as a gate-level schematic and hardened through the same Tiny Tapeout (IHP) flow. The `gds` and `viewer` jobs both complete successfully.

| Metric | Value |
|---|---|
| Logic cells (excluding fill and tap cells) | 8 |
| `and2` | 2 |
| `inv` | 1 |
| `or2` | 1 |
| `buf` | 4 |
| Fill and decap cells | 2 334 |
| Tile utilisation | 0.762 % |
| Total wire length | 259 µm |
| Linter | clean |

The logic content (two AND gates, one inverter and one OR gate) is the minimal AND-OR realisation of the multiplexer equation. At 0.762 %, the design occupies a very small fraction of the 1x1 tile, which is consistent with a function of only a few gates.

![gds job summary for the 2-to-1 multiplexer](images/tinytapeout_mux_gds_summary.png)

The 2D render of the whole tile shows the same arrangement as the adder: the pins are along the top edge, the functional cells are a small cluster in the upper-right corner, and the remainder of the tile is decap and filler cells.

![2D render of the multiplexer tile](images/tinytapeout_mux_2d_render.png)

![3D viewer of the multiplexer tile](images/tinytapeout_mux_3d_viewer.png)

---

## 7. Repository layout

```
.
├── adder_4b.v                  RTL of the 4-bit registered adder
├── adder_4b_tb.v               Self-contained testbench
├── adder_4b_tb.vcd             Simulation waveform
├── tt_um_adder_4b.v            Tiny Tapeout top-level wrapper
├── boolean_function.sch        xschem schematic of the CMOS gate
├── config.json                 LibreLane configuration
├── simulation/                 ngspice netlist and raw results
├── Lab_adder_librelane/        Complete LibreLane project (RTL, config, pin order)
└── images/                     Layout figures used in this README
```

---

## 8. Toolchain and reproducibility

All tools run inside the [IIC-OSIC-TOOLS](https://github.com/iic-jku/IIC-OSIC-TOOLS) Docker image (Ubuntu), accessed through WSL2 on Windows.

| Task | Tool |
|---|---|
| Schematic capture | xschem |
| Circuit simulation | ngspice |
| RTL simulation | Icarus Verilog, GTKWave |
| Synthesis | Yosys |
| Place and route | OpenROAD (via LibreLane) |
| Layout viewer, DRC | KLayout |
| PDK | IHP-Open-PDK (SG13G2) |

---

## 9. Key observations

- A schematic that looks connected is not necessarily connected: labels must be attached to the net they name, and the extracted netlist is the source of truth.
- Registering the inputs and outputs of a combinational block adds register stages (and a cycle of latency) in exchange for well-defined timing paths, which simplifies synthesis and timing closure.
- At about 29 % utilisation a small design routes without congestion, but most of the core is unused; utilisation is the first knob to tune when optimising area. Absolute `DIE_AREA` and `CORE_AREA` values are ignored unless the floorplan sizing mode is absolute.
- Small typographical errors in configuration keys (for example a space instead of an underscore) fail silently or with unrelated error messages, so it is worth validating configuration files first.

---

## 10. References

- IHP Open-PDK, SG13G2: <https://github.com/IHP-GmbH/IHP-Open-PDK>
- LibreLane: <https://github.com/librelane/librelane>
- IIC-OSIC-TOOLS: <https://github.com/iic-jku/IIC-OSIC-TOOLS>
- Tiny Tapeout: <https://tinytapeout.com>
- N. Weste and D. Harris, *CMOS VLSI Design: A Circuits and Systems Perspective*, Pearson.
- J. M. Rabaey, A. Chandrakasan and B. Nikolić, *Digital Integrated Circuits: A Design Perspective*, Pearson.

---

## Author

**Hollis Francis**, MPhil Physics, Universiti Teknologi Malaysia (UTM)

GitHub: [@herr-hollis](https://github.com/herr-hollis)

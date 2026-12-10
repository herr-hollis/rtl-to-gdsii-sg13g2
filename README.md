# RTL-to-GDSII on IHP SG13G2

A self-directed study of the complete open-source digital IC design flow, from device-level schematic simulation to Verilog RTL, logic synthesis, place-and-route and a signed-off GDSII layout, on the **IHP SG13G2 130 nm SiGe BiCMOS** open process design kit (PDK).

The repository follows one question through each abstraction level: *how does a Boolean function become a physical arrangement of transistors, metal and vias on silicon?*

| Level | Design | Tool | Result |
|---|---|---|---|
| Transistor | Static CMOS gate, Vout = NOT(A + B·(C + D)) | xschem + ngspice | Transient waveform verified |
| RTL | 4-bit registered ripple-carry adder | Icarus Verilog + GTKWave | Functional simulation verified |
| Physical | Same adder, synthesised and routed | LibreLane (Yosys, OpenROAD, KLayout) | GDSII layout |
| Shuttle-ready | Adder and 2:1 mux wrapped for Tiny Tapeout (IHP) | Tiny Tapeout CI, cocotb | Companion repositories (see below) |

---

## 1. Layout result

2D layout of `adder_4b` after place-and-route (KLayout, SG13G2 technology). The I/O pins are placed on the die boundary according to `pin_order.cfg`; the standard-cell rows, Metal1 power rails and routed signal nets are visible in the core.

![2D layout of the 4-bit adder in KLayout](images/klayout_adder_2d_layout.png)

3D view of the same layout, showing the metal stack (Metal1 to Metal5, TopMetal1 and TopMetal2). The two wide, raised stripes are the top-metal power straps (VDD and VSS) that distribute power over the standard-cell array.

![3D view of the layout showing the metal stack](images/klayout_adder_3d_view.png)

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

### Operating principle

Static CMOS uses two complementary networks driving a common output node:

- **Pull-down network (NMOS):** conducts when the function inside the inversion is true. Series transistors implement AND, parallel transistors implement OR. Here: A in parallel with [B in series with (C in parallel with D)].
- **Pull-up network (PMOS):** the topological dual of the pull-down network (series becomes parallel and vice versa). It conducts when the pull-down network is off.

At any steady state exactly one network conducts, so the gate draws no static current from the supply (apart from leakage). Dynamic power is dissipated only while the output node charges or discharges, P ≈ α·C·V²·f.

### Verification

Transient simulation in ngspice with pulse sources on inputs A to D covering all 16 input combinations. The output was checked against the truth table of the expression above. During debugging, the netlist was inspected directly (`grep ^XM`) to confirm that every gate terminal was connected to the intended named net; a schematic can look correct while labels that merely sit near a wire do not create an electrical connection.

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

Arithmetic: `{cout, sum} = a + b + cin`. Because inputs and outputs are both registered, the result appears **about two clock cycles** after the operands change. Registering the I/O also gives synthesis and static timing analysis clean, well-defined timing paths (register to register) rather than combinational input-to-output paths.

### Simulation

```bash
iverilog -o adder_4b adder_4b.v adder_4b_tb.v
vvp adder_4b          # runs the testbench, writes adder_4b_tb.vcd
gtkwave adder_4b_tb.vcd
```

---

## 5. Physical design flow (RTL to GDSII)

Directory: `Lab_adder_librelane/`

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
| `DIE_AREA` | 100 × 100 µm | Total die outline |
| `CORE_AREA` | 80 × 80 µm | Placement region, 10 µm margin for I/O and power ring |
| `FP_CORE_UTIL` | 20 % | Low utilisation to leave routing resources for a small design |

### Run

```bash
cd Lab_adder_librelane
librelane --pdk ihp-sg13g2 config.json
```

Results (reports, netlists, GDSII) are written to `runs/RUN_<timestamp>/`. The final layout is `final/gds/adder_4b.gds` (opened as `adder_4b.klayout.gds` in the figures above). The `runs/` directory is excluded from version control because it is large and fully reproducible from the configuration.

---

## 6. Companion Tiny Tapeout repositories

The same designs were also packaged for the IHP shuttle of [Tiny Tapeout](https://tinytapeout.com), using its continuous-integration pipeline (cocotb functional test, documentation check, GDS hardening).

| Repository | Design | Notes |
|---|---|---|
| [`ttihp-verilog-adder4b`](https://github.com/herr-hollis/ttihp-verilog-adder4b) | 4-bit registered adder | A on `ui[3:0]`, B on `ui[7:4]`, Cin on `uio[0]`; Sum on `uo[3:0]`, Cout on `uo[4]` |
| [`ttihp-wokwi-mux2to1`](https://github.com/herr-hollis/ttihp-wokwi-mux2to1) | 2-to-1 multiplexer | Y = A·S̄ + B·S; built from 1 inverter, 2 AND gates and 1 OR gate |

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
- Registering the inputs and outputs of a combinational block trades two cycles of latency for well-defined timing paths, which simplifies synthesis and timing closure.
- At 20 % utilisation a small design routes without congestion, but most of the die area is unused; utilisation and die size are the first knobs to tune when optimising area.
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

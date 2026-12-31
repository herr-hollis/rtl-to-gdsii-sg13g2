<!---

This file is used to generate your project datasheet. Please fill in the information below and delete any unused
sections.

You can also include images in this folder and reference them in the markdown. Each image must be less than
512 kb in size, and the combined size of all images must be less than 1 MB.
-->

## How it works

A 4-bit registered (synchronous) binary adder with carry-in and carry-out. On every rising clock edge the inputs are added and the result is stored in output registers, so the sum appears about 2 clock cycles after the inputs change.

- A[3:0] = `ui[3:0]`
- B[3:0] = `ui[7:4]`
- Carry-in = `uio[0]`
- Sum[3:0] = `uo[3:0]`
- Carry-out = `uo[4]`

Reset (`rst_n`) is active low and clears the registers.

## How to test

1. Apply a clock and pull `rst_n` low for a few cycles, then release it.
2. Set A on `ui[3:0]`, B on `ui[7:4]` and carry-in on `uio[0]`.
3. Wait 2 clock cycles.
4. Read the sum on `uo[3:0]` and carry-out on `uo[4]`.

Example: A = 5, B = 3, Cin = 0 gives Sum = 8, Cout = 0.
Example: A = 15, B = 1, Cin = 0 gives Sum = 0, Cout = 1.

## External hardware

None.

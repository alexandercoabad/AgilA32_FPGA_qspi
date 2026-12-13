# AgilA32 QSPI Pmod FPGA test

FPGA test of the AgilA32 RV32I core together with the AgilA32 QSPI engine on the Tiny Tapeout FPGA breakout (iCE40UP5K) and the Tiny Tapeout QSPI Pmod
(two PSRAM chips). It is a companion to the main AgilA32 repository (github.com/alexandercoabad/AgilA32_PIO) and to the 7-segment core demo
(github.com/alexandercoabad/AgilA32_FPGA_core), which already ran on the board. It is not the ASIC design: the whole chip does not fit this FPGA.

The core writes and reads back 8 bytes on each PSRAM and shows PASS (P A S S) or FAIL (F and the failing chip) on the demoboard's 7-segment display.
Details, build and load steps: [HARDWARE_QSPI.md](HARDWARE_QSPI.md).



https://github.com/user-attachments/assets/5d0653eb-1a3a-43cc-bc1a-ef39b8b9e575



**Status:** simulated and place-and-routed (4,292 of 5,280 logic cells, about 16 MHz maximum clock); not yet run on the QSPI Pmod.
The simulation uses a hand-written PSRAM model, not a vendor model.

Files: `src/` (design), `test/` (cocotb test and a self-checking Icarus Verilog bench), `tools/` (program builder), `info.yaml`, `.github/workflows/` (`fpga` builds the bitstream; `test` runs the simulation).

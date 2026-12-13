 ![](../../workflows/docs/badge.svg) ![](../../workflows/test/badge.svg) ![](../../workflows/fpga/badge.svg)

# AgilA32 QSPI Pmod FPGA test

FPGA test of the AgilA32 RV32I core together with the AgilA32 QSPI engine on the Tiny Tapeout FPGA breakout (iCE40UP5K) and the Tiny Tapeout QSPI Pmod
(two PSRAM chips). It is a companion to the main AgilA32 repository (github.com/alexandercoabad/AgilA32_PIO) and to the 7-segment core demo
(github.com/alexandercoabad/AgilA32_FPGA_core), which already ran on the board. It is not the ASIC design: the whole chip does not fit this FPGA.

The core writes and reads back 8 bytes on each PSRAM and shows PASS (P A S S) or FAIL (F and the failing chip) on the demoboard's 7-segment display.
Details, build and load steps: [HARDWARE_QSPI.md](HARDWARE_QSPI.md).





https://github.com/user-attachments/assets/8472c4ef-e602-469e-8c5d-3d6590079031





**Status:** simulated and place-and-routed (4,292 of 5,280 logic cells, about 16 MHz maximum clock); ran on the QSPI Pmod as shown in the video above. Both PSRAM chips passed an 8-byte write and read-back at 12 MHz. Not tested: the Pmod's flash chip, and the fail display on hardware (checked in simulation only).

Files: `src/` (design), `test/` (cocotb test and a self-checking Icarus Verilog bench), `tools/` (program builder), `info.yaml`, `.github/workflows/` (`fpga` builds the bitstream; `test` runs the simulation).

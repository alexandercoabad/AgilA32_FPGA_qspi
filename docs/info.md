<!---
This file is used to generate the project datasheet.
-->

## How it works

FPGA-only test, not the AgilA32 ASIC. The AgilA32 RV32I core runs a short program from a ROM and uses the AgilA32 QSPI engine (single-line SPI,
commands 0x03 read and 0x02 write) to write 8 bytes to each of the two PSRAM chips on the Tiny Tapeout QSPI Pmod, read them back and compare.

## How to test

Plug the QSPI Pmod into the bidirectional Pmod connector, load the bitstream, enable the project, clock it at about 12 MHz and apply reset.
The 7-segment display shows `-` while testing, then `P A S S` (PASS) or `F` and `1`, `2` or `3` (RAM A, RAM B or both failed).

## External hardware

Tiny Tapeout QSPI Pmod (flash and two PSRAM chips).

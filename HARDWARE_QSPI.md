# QSPI Pmod test on the Tiny Tapeout FPGA board

The AgilA32 RV32I core runs a program that uses the AgilA32 QSPI engine (`qspi_shared_engine.v`, the same file as in the ASIC) to test
the two PSRAM chips on the Tiny Tapeout QSPI Pmod: for RAM A (chip select CS1) and RAM B (CS2) it writes 8 bytes ((i xor 0xA5) + device number)
at addresses 0 to 7, reads them back and compares. The result is on the demoboard's 7-segment display.

| Display | Meaning |
|---|---|
| `-` | test running (a fraction of a second) |
| `P`, `A`, `S`, blank, `S`, blank, repeating | PASS: both PSRAMs wrote and read back all 8 bytes correctly |
| `F`, `1` repeating | FAIL: RAM A returned wrong data |
| `F`, `2` repeating | FAIL: RAM B returned wrong data |
| `F`, `3` repeating | FAIL: both |

Pins (same as the AgilA32 ASIC): uio[0] CS0 (flash, not used by this test), uio[1] MOSI/SD0, uio[2] MISO/SD1, uio[3] SCK,
uio[4] SD2 and uio[5] SD3 (held high), uio[6] CS1 (PSRAM A), uio[7] CS2 (PSRAM B).

Status: RUN ON HARDWARE 13 Dec 2026 (Tiny Tapeout FPGA breakout with the Tiny Tapeout QSPI Pmod): the display showed P A S S at a 12 MHz clock (set with `tt.clock_project_PWM(12000000)`), so both PSRAMs wrote and read back
all 8 bytes correctly (video in the README). The fault case (F 1, F 2, F 3) was only checked in simulation (a dead RAM B is reported as `F 2`), not on hardware.
Also done: simulation against a behavioral PSRAM model (`test/spi_ram_model.v`, a hand-written model, not a vendor model), cocotb test (PASS), and synthesis and place-and-route for the iCE40UP5K:
4,292 of 5,280 logic cells (81 %), maximum clock about 16 MHz (nextpnr estimate; 12 MHz target passes).
Not tested: the flash chip on the Pmod.

## Clock

Run it at about 12 MHz. The engine's SCK is clock / 2, so a one-byte transfer keeps the PSRAM chip-select low for 81 clocks (6.75 us at 12 MHz).
The PSRAM datasheet limits chip-select low time to about 8 us (check your chip's datasheet), so do not run it slower than about 10 MHz.
The letters change about every 0.33 s at 12 MHz; if you use another clock, rebuild the memory file: `python3 tools/build_qspi_test.py <clock in Hz>`.

## Build and load (Mac, same method as the 7-segment demo)

1. Plug the QSPI Pmod into the demoboard's bidirectional Pmod connector (with the board powered off; check the Pmod's orientation marking).
2. Commit, then run the `fpga` workflow by hand and download the bitstream `build/tt_um_agila32_qspi_fpga.bin` from the artifacts.
3. `mpremote connect /dev/cu.usbmodemXXXX fs cp build/tt_um_agila32_qspi_fpga.bin :/bitstreams/`
4. In the REPL: `tt.shuttle.tt_um_agila32_qspi_fpga.enable()` then `tt.clock_project_PWM(12000000)`.
5. To make it the default, add to the board's `config.ini` (copy it off with `fs cp`, edit, copy back, and keep a backup):

```
[tt_um_agila32_qspi_fpga]
clock_frequency = 12000000
start_in_reset = no
mode = ASIC_RP_CONTROL
ui_in = 0
uio_oe_pico = 0
```
and set `project = tt_um_agila32_qspi_fpga` in the `[DEFAULT]` section. `uio_oe_pico = 0` keeps the RP2040 from driving the Pmod pins.

## Memory map (8-bit address space of the core)

| Address | Register |
|---|---|
| 0x00-0xEF | ROM (the test program and its tables) |
| 0xF0 | QADDR: 24-bit external address |
| 0xF4 | QDATA: write = data to write, read = result of the last read |
| 0xF8 | QCMD: write starts a one-byte transfer (bits 1:0 = device: 1 flash, 2 PSRAM A, 3 PSRAM B; bit 2 = write); read bit 0 = busy |
| 0xFC | SEG: 7-segment output (byte store) |

The flash chip is not tested: the engine can only read flash (command 0x03), and the content of the Pmod's flash is not known to this test.

Regenerate the memory file with `python3 tools/build_qspi_test.py [clock_hz]` (`src/fpga_qspi_mem.v` is generated).
Self-checking simulation: `cd test && iverilog -g2012 -o s.vvp tb_qspi_expect.v ../src/*.v spi_ram_model.v && vvp s.vvp`
(add `-DBREAK_RAM_B` to check that a dead RAM B is reported).

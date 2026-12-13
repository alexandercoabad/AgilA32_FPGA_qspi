import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles

P, A, S, F = 0x73, 0x77, 0x6D, 0x71


@cocotb.test()
async def test_project(dut):
    clock = Clock(dut.clk, 83, unit="ns")          # about 12 MHz
    cocotb.start_soon(clock.start())
    dut.ena.value = 1
    dut.ui_in.value = 0
    dut.uio_in_ext.value = 0
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 10)
    dut.rst_n.value = 1

    # While the test runs the display shows "-" (0x40).
    await ClockCycles(dut.clk, 200)
    assert int(dut.uo_out.value) == 0x40, f"expected '-' (0x40) while testing, got {dut.uo_out.value}"

    # Wait for the result: the final display is P A S S, or F then the failing RAM (1 = A, 2 = B, 3 = both).
    seen = []
    for _ in range(400):
        await ClockCycles(dut.clk, 2000)
        v = int(dut.uo_out.value)
        if not seen or seen[-1] != v:
            seen.append(v)
        if v in (P, F):
            break
    dut._log.info("display sequence: %s", [hex(x) for x in seen])
    if int(dut.uo_out.value) == P:
        dut._log.info("PASS shown: both PSRAMs wrote and read back 8 bytes correctly")
        assert len(seen) >= 2
    else:
        dut._log.info("FAIL shown")
        assert False, "the QSPI test reported FAIL (F)"

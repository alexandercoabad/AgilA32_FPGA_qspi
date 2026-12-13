`default_nettype none
`timescale 1ns / 1ps
// Testbench wrapper: the FPGA test design plus two behavioral PSRAM models (RAM A on CS1, RAM B on CS2) on the Pmod pins.
// Define BREAK_RAM_B to make RAM B's data line dead, which must make the test report FAIL (F, 2).
module tb ();
    initial begin
        $dumpfile("tb.fst");
        $dumpvars(0, tb);
        #1;
    end
    reg clk;
    reg rst_n;
    reg ena;
    reg [7:0] ui_in;
    reg [7:0] uio_in_ext;
    wire [7:0] uo_out;
    wire [7:0] uio_out;
    wire [7:0] uio_oe;
    wire miso_a, miso_b;
`ifdef BREAK_RAM_B
    wire miso = miso_a;
`else
    wire miso = miso_a | miso_b;
`endif
    wire [7:0] uio_in = {uio_in_ext[7:3], miso, uio_in_ext[1:0]};
    tt_um_agila32_qspi_fpga user_project (
        .ui_in(ui_in), .uo_out(uo_out), .uio_in(uio_in), .uio_out(uio_out), .uio_oe(uio_oe),
        .ena(ena), .clk(clk), .rst_n(rst_n));
    // uio[0] CS0 (flash), [1] MOSI, [2] MISO, [3] SCK, [6] CS1 (PSRAM A), [7] CS2 (PSRAM B)
    spi_ram_model ram_a (.cs_n(uio_out[6]), .sck(uio_out[3]), .mosi(uio_out[1]), .miso(miso_a));
    spi_ram_model ram_b (.cs_n(uio_out[7]), .sck(uio_out[3]), .mosi(uio_out[1]), .miso(miso_b));
endmodule

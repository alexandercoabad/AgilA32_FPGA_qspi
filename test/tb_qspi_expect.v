// Stand-alone self-checking bench (plain Icarus Verilog): runs the full test and checks the display sequence.
// Run:  cd test && iverilog -g2012 -o s.vvp tb_qspi_expect.v ../src/*.v spi_ram_model.v && vvp s.vvp
// Add -DBREAK_RAM_B to check that a dead RAM B makes the test report F then 2.
`timescale 1ns/1ps
module tb_qspi_expect;
    reg clk = 0, rst_n = 0; always #41.5 clk = ~clk;         // about 12 MHz
    wire [7:0] uo, uio_o, uio_e; wire miso_a, miso_b;
`ifdef BREAK_RAM_B
    wire miso = miso_a;
`else
    wire miso = miso_a | miso_b;
`endif
    tt_um_agila32_qspi_fpga dut (.ui_in(8'h0), .uo_out(uo), .uio_in({5'b0, miso, 2'b0}), .uio_out(uio_o), .uio_oe(uio_e),
                                 .ena(1'b1), .clk(clk), .rst_n(rst_n));
    spi_ram_model ram_a (.cs_n(uio_o[6]), .sck(uio_o[3]), .mosi(uio_o[1]), .miso(miso_a));
    spi_ram_model ram_b (.cs_n(uio_o[7]), .sck(uio_o[3]), .mosi(uio_o[1]), .miso(miso_b));
    integer n = 0, cyc = 0; reg [7:0] last = 8'hxx; reg [7:0] seq [0:15]; integer maxcs = 0, cscnt = 0;
    always @(posedge clk) begin
        cyc <= cyc + 1;
        if (!uio_o[6] || !uio_o[7]) cscnt <= cscnt + 1; else begin if (cscnt > maxcs) maxcs <= cscnt; cscnt <= 0; end
        if (rst_n && uo !== last) begin seq[n] <= uo; n <= n + 1; last <= uo; end
        if (n >= 8) begin
            $display("display sequence: %02x %02x %02x %02x %02x %02x %02x %02x after %0d cycles; longest chip-select low = %0d clocks (%0.2f us at 12 MHz)",
                     seq[0], seq[1], seq[2], seq[3], seq[4], seq[5], seq[6], seq[7], cyc, maxcs, maxcs / 12.0);
`ifdef BREAK_RAM_B
            if (seq[2] == 8'h71 && seq[3] == 8'h5B) $display("RESULT: PASS - dead RAM B reported as F 2"); else $display("RESULT: FAIL - dead RAM B not detected");
`else
            if (seq[1] == 8'h40 && seq[2] == 8'h73 && seq[3] == 8'h77 && seq[4] == 8'h6D && seq[5] == 8'h00 && seq[6] == 8'h6D) $display("RESULT: PASS - reset 00, '-', then P A S _ S, both PSRAMs read back correctly");
            else $display("RESULT: FAIL - unexpected display sequence");
`endif
            $finish;
        end
    end
    initial begin #3000 rst_n = 1; end
    initial begin #2000000000 $display("TIMEOUT n=%0d", n); $finish; end
endmodule

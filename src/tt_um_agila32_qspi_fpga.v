// tt_um_agila32_qspi_fpga.v -- FPGA test of the AgilA32 QSPI engine on the Tiny Tapeout QSPI Pmod (RAM A and RAM B).
// The RV32I core runs a program that writes and reads back 8 bytes on each PSRAM and shows PASS or FAIL on the
// 7-segment display (uo_out).  Pin use matches the AgilA32 ASIC: uio[0] CS0 (flash), uio[1] MOSI/SD0, uio[2] MISO/SD1,
// uio[3] SCK, uio[4] SD2 and uio[5] SD3 (driven high), uio[6] CS1 (PSRAM A), uio[7] CS2 (PSRAM B).
`default_nettype none
module tt_um_agila32_qspi_fpga (
    input  wire [7:0] ui_in, output wire [7:0] uo_out,
    input  wire [7:0] uio_in, output wire [7:0] uio_out, output wire [7:0] uio_oe,
    input  wire ena, input  wire clk, input  wire rst_n
);
    wire [7:0] mem_addr; wire [31:0] mem_wdata, mem_rdata; wire [1:0] mem_size;
    wire mem_we, mem_valid, mem_ready, halted; wire [575:0] dbg_regs;
    wire q_valid, q_we, q_ready; wire [1:0] q_dev; wire [23:0] q_addr; wire [31:0] q_wdata, q_rdata;
    wire [7:0] seg;
    wire cs0, cs1, cs2, sck, mosi;
    rv32i_core u_core (.clk(clk), .rst_n(rst_n), .mem_addr(mem_addr), .mem_wdata(mem_wdata),
        .mem_size(mem_size), .mem_we(mem_we), .mem_valid(mem_valid), .mem_ready(mem_ready),
        .mem_rdata(mem_rdata), .halted(halted), .dbg_regs(dbg_regs));
    fpga_qspi_mem u_mem (.clk(clk), .rst_n(rst_n), .addr(mem_addr), .wdata(mem_wdata), .size(mem_size),
        .we(mem_we), .valid(mem_valid), .ready(mem_ready), .rdata(mem_rdata),
        .q_valid(q_valid), .q_we(q_we), .q_dev(q_dev), .q_addr(q_addr), .q_wdata(q_wdata),
        .q_rdata(q_rdata), .q_ready(q_ready), .seg(seg));
    qspi_shared_engine u_qspi (.clk(clk), .rst_n(rst_n), .req_valid(q_valid), .req_we(q_we), .req_dev(q_dev),
        .req_addr(q_addr), .req_wdata(q_wdata), .req_size(2'd0), .req_div_sel(2'd0),
        .req_rdata(q_rdata), .req_ready(q_ready),
        .pin_cs0(cs0), .pin_cs1(cs1), .pin_cs2(cs2), .pin_sck(sck), .pin_mosi(mosi), .pin_miso(uio_in[2]));
    assign uo_out  = seg;
    assign uio_out = {cs2, cs1, 1'b1, 1'b1, sck, 1'b0, mosi, cs0};
    assign uio_oe  = 8'b1111_1011;
    wire _unused = &{ena, ui_in, uio_in[7:3], uio_in[1:0], halted, dbg_regs, 1'b0};
endmodule

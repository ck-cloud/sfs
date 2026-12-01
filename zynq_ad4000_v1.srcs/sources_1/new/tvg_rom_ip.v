// ============================================================================
// File Name   : tvg_rom_ip.v
// Module Name : tvg_rom_ip
// Description : TVG ROM wrapper for Block Memory Generator IP
// ============================================================================

`timescale 1ns / 1ps

module tvg_rom_ip #(
    parameter integer ADDR_WIDTH = 12,
    parameter integer DATA_WIDTH  = 10
)(
    input  wire [ADDR_WIDTH-1:0] addr,
    output wire [DATA_WIDTH-1:0]  dout,
    input  wire                   clk
);

    // 如果你的 IP 端口和这里不一致，按 Vivado 生成的实际端口改一下
    blk_mem_gen_0 u_rom (
        .clka  (clk),
        .ena   (1'b1),
        .addra (addr),
        .douta (dout)
    );

endmodule
// ============================================================================
// File Name   : tvg_rom.v
// Description : TVG 系数 ROM（分布式 RAM 实现）
//               仅用于无 Block RAM 的仿真/小规模场景，正式综合走 tvg_lut_player 内部 BRAM
// ============================================================================

`timescale 1ns / 1ps

module tvg_rom #(
    parameter integer ADDR_WIDTH = 12,
    parameter integer DATA_WIDTH  = 10,
    parameter integer ROM_DEPTH   = 2667,
    parameter         ROM_FILE    = "TVG_Code_ROM.mem"
)(
    input  wire [ADDR_WIDTH-1:0] addr,
    output reg  [DATA_WIDTH-1:0] dout
);

    always @(*) begin
        case (addr[3:0])
            4'd0:  dout = 10'd100;
            4'd1:  dout = 10'd103;
            4'd2:  dout = 10'd106;
            4'd3:  dout = 10'd109;
            4'd4:  dout = 10'd112;
            4'd5:  dout = 10'd115;
            4'd6:  dout = 10'd118;
            4'd7:  dout = 10'd121;
            4'd8:  dout = 10'd124;
            4'd9:  dout = 10'd127;
            4'd10: dout = 10'd130;
            4'd11: dout = 10'd133;
            4'd12: dout = 10'd136;
            4'd13: dout = 10'd139;
            4'd14: dout = 10'd142;
            4'd15: dout = 10'd145;
            default: dout = 10'd800;
        endcase
    end

endmodule

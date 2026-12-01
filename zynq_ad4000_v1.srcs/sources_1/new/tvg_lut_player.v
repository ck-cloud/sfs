// ============================================================================
// File Name   : tvg_lut_player.v
// Description : TVG LUT 播放器（BRAM 版）
//               TX 起始后按固定周期从 BRAM 取 AD5270 code，驱动 AD5270 Driver
//               支持 PS 通过 AXI 动态刷写整张 LUT（2667 点，1 ms 一步）
// ============================================================================

`timescale 1ns / 1ps

module tvg_lut_player #(
    parameter integer CLK_HZ     = 50_000_000,
    parameter integer UPDATE_US  = 1000,
    parameter integer ADDR_WIDTH = 12,
    parameter integer DATA_WIDTH = 10,
    parameter integer ROM_DEPTH  = 2667,
    parameter [DATA_WIDTH-1:0] SAFE_CODE = 10'd10
)(
    input  wire                   clk,
    input  wire                   rst_n,

    input  wire                   tx_start,
    input  wire                   tvg_enable,

    // ================= PS 动态 TVG RAM 写接口 =================
    input  wire                   ram_we,       // PS 写使能
    input  wire [ADDR_WIDTH-1:0]  ram_waddr,    // PS 写地址 (0 ~ 2666)
    input  wire [DATA_WIDTH-1:0]  ram_wdata,    // PS 写数据 (10-bit AD5270 code)
    // ==========================================================

    output reg                    set_req,
    output reg  [DATA_WIDTH-1:0]  ad_code,
    input  wire                   set_done,

    output reg                    tvg_active,
    output reg  [ADDR_WIDTH-1:0]  lut_addr,

    output reg  [2:0]             state_dbg,
    output wire [DATA_WIDTH-1:0]  rom_code_dbg
);

    // 1000us @ 50MHz = 50000 clocks
    localparam integer UPDATE_CYCLES =
        (CLK_HZ / 1_000_000) * UPDATE_US;

    // =========================================================================
    // 状态机
    // =========================================================================
    localparam [2:0]
        S_IDLE  = 3'd0,
        S_WAIT0 = 3'd1,
        S_WAIT1 = 3'd2,
        S_SEND0 = 3'd3,
        S_RUN   = 3'd4,
        S_WAITN = 3'd5,
        S_SENDN = 3'd6,
        S_STOP  = 3'd7;

    reg [2:0]  state;
    reg [31:0] update_cnt;
    reg        tx_start_d;
    reg        request_busy;
    reg        period_due;
    reg        stop_req_issued;

    reg [ADDR_WIDTH-1:0] rom_addr;
    wire tx_start_rise;

    assign tx_start_rise = tx_start & ~tx_start_d;

    // =========================================================================
    // 可由 PS 动态刷写的 Dual-Port BRAM (直接替代原 tvg_rom_ip)
    // =========================================================================
    (* ram_style = "block" *) reg [DATA_WIDTH-1:0] tvg_ram [0:(1<<ADDR_WIDTH)-1];
    reg [DATA_WIDTH-1:0] ram_dout;

    // FPGA 上电比特流加载时，默认初始化为 SAFE_CODE (10)
    integer i;
    initial begin
        for (i = 0; i < (1<<ADDR_WIDTH); i = i + 1) begin
            tvg_ram[i] = SAFE_CODE;
        end
    end

    always @(posedge clk) begin
        if (ram_we) begin
            tvg_ram[ram_waddr] <= ram_wdata;
        end
        ram_dout <= tvg_ram[rom_addr];
    end

    assign rom_code_dbg = ram_dout;

    // =========================================================================
    // 主逻辑
    // =========================================================================
    always @(posedge clk) begin
        if (!rst_n) begin
            state            <= S_IDLE;
            update_cnt       <= 32'd0;
            tx_start_d       <= 1'b0;
            request_busy     <= 1'b0;
            period_due       <= 1'b0;
            stop_req_issued  <= 1'b0;

            set_req          <= 1'b0;
            ad_code          <= SAFE_CODE;

            tvg_active       <= 1'b0;
            lut_addr         <= {ADDR_WIDTH{1'b0}};
            rom_addr         <= {ADDR_WIDTH{1'b0}};
            state_dbg        <= S_IDLE;
        end
        else begin
            set_req    <= 1'b0;
            tx_start_d <= tx_start;

            if (set_done) begin
                request_busy <= 1'b0;
            end

            // tvg_enable 关闭：进入停止状态，并回安全码
            if (!tvg_enable) begin
                tvg_active <= 1'b0;
                update_cnt <= 32'd0;
                period_due <= 1'b0;
                lut_addr   <= {ADDR_WIDTH{1'b0}};
                rom_addr   <= {ADDR_WIDTH{1'b0}};

                if (state != S_STOP) begin
                    state           <= S_STOP;
                    stop_req_issued <= 1'b0;
                end

                if (state == S_STOP) begin
                    if (!stop_req_issued && !request_busy) begin
                        ad_code         <= SAFE_CODE;
                        set_req         <= 1'b1;
                        request_busy    <= 1'b1;
                        stop_req_issued <= 1'b1;
                    end
                end
            end
            // 已经停住，等待 tvg_enable 重新拉高
            else if (state == S_STOP) begin
                tvg_active <= 1'b0;
                update_cnt <= 32'd0;
                period_due <= 1'b0;
                lut_addr   <= {ADDR_WIDTH{1'b0}};
                rom_addr   <= {ADDR_WIDTH{1'b0}};

                if (!request_busy) begin
                    state           <= S_IDLE;
                    stop_req_issued <= 1'b0;
                end
            end
            // 每次 tx_start 上升沿都重启 TVG
            else if (tx_start_rise) begin
                tvg_active      <= 1'b1;
                lut_addr        <= {ADDR_WIDTH{1'b0}};
                rom_addr        <= {ADDR_WIDTH{1'b0}};
                update_cnt      <= 32'd0;
                period_due      <= 1'b0;
                // Do not clear request_busy here: the previous SPI
                // transaction may still be active when a new ping starts.
                stop_req_issued <= 1'b0;

                state <= S_WAIT0;
            end
            // 正常运行
            else begin
                case (state)
                    S_IDLE: begin
                        tvg_active   <= 1'b0;
                        update_cnt   <= 32'd0;
                        period_due   <= 1'b0;
                        request_busy <= 1'b0;
                    end

                    S_WAIT0: begin
                        state <= S_WAIT1;
                    end

                    S_WAIT1: begin
                        state <= S_SEND0;
                    end

                    S_SEND0: begin
                        // Wait for the previous AD5270 transaction to finish.
                        if (!request_busy) begin
                            ad_code      <= ram_dout;
                            set_req      <= 1'b1;
                            request_busy <= 1'b1;
                            state        <= S_RUN;
                        end
                    end

                    S_RUN: begin
                        tvg_active <= 1'b1;

                        if (update_cnt < UPDATE_CYCLES - 1) begin
                            update_cnt <= update_cnt + 1'b1;
                        end
                        else begin
                            update_cnt <= 32'd0;
                            period_due <= 1'b1;
                        end

                        if (period_due && !request_busy) begin
                            period_due <= 1'b0;

                            if (lut_addr < ROM_DEPTH - 1) begin
                                lut_addr <= lut_addr + 1'b1;
                                rom_addr <= lut_addr + 1'b1;
                                state    <= S_WAITN;
                            end
                            else begin
                                tvg_active <= 1'b0;
                                state      <= S_IDLE;
                            end
                        end
                    end

                    S_WAITN: begin
                        state <= S_SENDN;
                    end

                    S_SENDN: begin
                        if (!request_busy) begin
                            ad_code      <= ram_dout;
                            set_req      <= 1'b1;
                            request_busy <= 1'b1;
                            state        <= S_RUN;
                        end
                    end

                    default: begin
                        state <= S_IDLE;
                    end
                endcase
            end

            state_dbg <= state;
        end
    end

endmodule

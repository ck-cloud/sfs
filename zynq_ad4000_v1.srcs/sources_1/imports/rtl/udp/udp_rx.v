// ============================================================================
// File Name   : udp_rx.v
// Description : UDP 接收 + 6 字节控制命令解析
//               5A 5A 00 xx : RX 停止 / RAW / IQ / MATCH
//               5A 5A 01 xx : TX 停止 / 启动
//               5A 5A 03 01 HH LL : ADC 采样周期（sys_clk 周期数）
//               5A 5A 04 01 MM 00 : DSP 输入源（0 = 外部 ADC2，1 = 内部仿真）
// ============================================================================

`timescale 1ns / 1ps

module udp_rx (
    input               clk,
    input               rst_n,

    input               gmii_rx_dv,
    input       [7:0]   gmii_rxd,

    output reg          rec_pkt_done,
    output reg          rec_en,
    output reg  [7:0]   rec_data,
    output reg  [15:0]  rec_byte_num,

    output reg          adc_start_en,
    output reg  [1:0]   adc_data_mode,
    output reg          sonar_tx_enable,

    output reg          adc_period_en,
    output reg  [15:0]  adc_period,

    output reg          dsp_use_sim
);

parameter BOARD_MAC = 48'h00_11_22_33_44_55;
parameter BOARD_IP  = {8'd192, 8'd168, 8'd1, 8'd10};


// ============================================================================
// States
// ============================================================================

localparam ST_IDLE     = 7'b0000001;
localparam ST_PREAMBLE = 7'b0000010;
localparam ST_ETH_HEAD = 7'b0000100;
localparam ST_IP_HEAD  = 7'b0001000;
localparam ST_UDP_HEAD = 7'b0010000;
localparam ST_RX_DATA  = 7'b0100000;
localparam ST_RX_END   = 7'b1000000;


// ============================================================================
// ADC modes
// ============================================================================

localparam ADC_MODE_RAW   = 2'd0;
localparam ADC_MODE_IQ    = 2'd1;
localparam ADC_MODE_MATCH = 2'd2;


// ============================================================================
// Protocol
// ============================================================================

localparam ETH_TYPE = 16'h0800;
localparam UDP_TYPE = 8'd17;


// ============================================================================
// Registers
// ============================================================================

reg [6:0] cur_state;
reg [6:0] next_state;

reg skip_en;
reg error_en;

reg [4:0] cnt;

reg [47:0] des_mac;
reg [15:0] eth_type;
reg [31:0] des_ip;

reg [5:0]  ip_head_byte_num;
reg [15:0] udp_byte_num;
reg [15:0] data_byte_num;
reg [15:0] data_cnt;

reg [31:0] cmd_shift_reg;


// ============================================================================
// State Register
// ============================================================================

always @(posedge clk) begin
    if (!rst_n)
        cur_state <= ST_IDLE;
    else
        cur_state <= next_state;
end


// ============================================================================
// Next State
// ============================================================================

always @(*) begin
    next_state = ST_IDLE;

    case (cur_state)

        ST_IDLE:
            next_state = skip_en ? ST_PREAMBLE : ST_IDLE;

        ST_PREAMBLE:
            next_state = error_en ? ST_RX_END :
                         skip_en  ? ST_ETH_HEAD :
                                    ST_PREAMBLE;

        ST_ETH_HEAD:
            next_state = error_en ? ST_RX_END :
                         skip_en  ? ST_IP_HEAD :
                                    ST_ETH_HEAD;

        ST_IP_HEAD:
            next_state = error_en ? ST_RX_END :
                         skip_en  ? ST_UDP_HEAD :
                                    ST_IP_HEAD;

        ST_UDP_HEAD:
            next_state = skip_en ? ST_RX_DATA : ST_UDP_HEAD;

        ST_RX_DATA:
            next_state = skip_en ? ST_RX_END : ST_RX_DATA;

        ST_RX_END:
            next_state = skip_en ? ST_IDLE : ST_RX_END;

        default:
            next_state = ST_IDLE;

    endcase
end


// ============================================================================
// RX Parser
// ============================================================================

always @(posedge clk) begin

    if (!rst_n) begin

        skip_en          <= 1'b0;
        error_en         <= 1'b0;

        cnt              <= 5'd0;

        des_mac          <= 48'd0;
        eth_type         <= 16'd0;
        des_ip           <= 32'd0;

        ip_head_byte_num <= 6'd0;
        udp_byte_num     <= 16'd0;
        data_byte_num    <= 16'd0;
        data_cnt         <= 16'd0;

        rec_en           <= 1'b0;
        rec_data         <= 8'd0;
        rec_pkt_done     <= 1'b0;
        rec_byte_num     <= 16'd0;

        adc_start_en     <= 1'b0;
        adc_data_mode    <= ADC_MODE_RAW;

        sonar_tx_enable  <= 1'b0;

        adc_period_en    <= 1'b0;
        adc_period       <= 16'd125;

        dsp_use_sim      <= 1'b1;

        cmd_shift_reg    <= 32'd0;

    end
    else begin

        skip_en      <= 1'b0;
        error_en     <= 1'b0;
        rec_pkt_done <= 1'b0;
        rec_en       <= 1'b0;
        adc_period_en<= 1'b0;


        case (next_state)

            // =================================================================
            // IDLE
            // =================================================================

            ST_IDLE: begin

                if (gmii_rx_dv && gmii_rxd == 8'h55)
                    skip_en <= 1'b1;

            end


            // =================================================================
            // Ethernet Preamble
            // =================================================================

            ST_PREAMBLE: begin

                if (gmii_rx_dv) begin

                    cnt <= cnt + 1'b1;

                    if (cnt < 6 && gmii_rxd != 8'h55) begin
                        error_en <= 1'b1;
                    end

                    else if (cnt == 6) begin

                        cnt <= 5'd0;

                        if (gmii_rxd == 8'hD5)
                            skip_en <= 1'b1;
                        else
                            error_en <= 1'b1;

                    end

                end

            end


            // =================================================================
            // Ethernet Header
            // =================================================================

            ST_ETH_HEAD: begin

                if (gmii_rx_dv) begin

                    cnt <= cnt + 1'b1;

                    if (cnt < 6) begin

                        des_mac <= {
                            des_mac[39:0],
                            gmii_rxd
                        };

                    end

                    else if (cnt == 12) begin

                        eth_type[15:8] <= gmii_rxd;

                    end

                    else if (cnt == 13) begin

                        eth_type[7:0] <= gmii_rxd;

                        cnt <= 5'd0;

                        if (
                            (
                                des_mac == BOARD_MAC ||
                                des_mac == 48'hFF_FF_FF_FF_FF_FF
                            ) &&
                            eth_type[15:8] == ETH_TYPE[15:8] &&
                            gmii_rxd == ETH_TYPE[7:0]
                        )
                            skip_en <= 1'b1;
                        else
                            error_en <= 1'b1;

                    end

                end

            end


            // =================================================================
            // IPv4 Header
            // =================================================================

            ST_IP_HEAD: begin

                if (gmii_rx_dv) begin

                    cnt <= cnt + 1'b1;

                    if (cnt == 0) begin

                        ip_head_byte_num <= {
                            gmii_rxd[3:0],
                            2'b00
                        };

                    end

                    else if (cnt == 9 && gmii_rxd != UDP_TYPE) begin

                        error_en <= 1'b1;
                        cnt      <= 5'd0;

                    end

                    else if (cnt >= 16 && cnt <= 18) begin

                        des_ip <= {
                            des_ip[23:0],
                            gmii_rxd
                        };

                    end

                    else if (cnt == 19) begin

                        des_ip <= {
                            des_ip[23:0],
                            gmii_rxd
                        };

                        cnt <= 5'd0;

                        if (
                            des_ip[23:0] == BOARD_IP[31:8] &&
                            gmii_rxd == BOARD_IP[7:0]
                        )
                            skip_en <= 1'b1;
                        else
                            error_en <= 1'b1;

                    end

                end

            end


            // =================================================================
            // UDP Header
            // =================================================================

            ST_UDP_HEAD: begin

                if (gmii_rx_dv) begin

                    cnt <= cnt + 1'b1;

                    if (cnt == 4) begin

                        udp_byte_num[15:8] <= gmii_rxd;

                    end

                    else if (cnt == 5) begin

                        udp_byte_num[7:0] <= gmii_rxd;

                    end

                    else if (cnt == 7) begin

                        data_byte_num <= udp_byte_num - 16'd8;

                        data_cnt      <= 16'd0;
                        cmd_shift_reg <= 32'd0;

                        cnt     <= 5'd0;
                        skip_en <= 1'b1;

                    end

                end

            end


            // =================================================================
            // UDP Payload
            // =================================================================

            ST_RX_DATA: begin

                if (gmii_rx_dv) begin

                    rec_en   <= 1'b1;
                    rec_data <= gmii_rxd;

                    data_cnt <= data_cnt + 1'b1;


                    // ---------------------------------------------------------
                    // Capture first 4 UDP payload bytes
                    // ---------------------------------------------------------

                    if (data_cnt < 4) begin

                        cmd_shift_reg <= {
                            cmd_shift_reg[23:0],
                            gmii_rxd
                        };

                    end


                    // ---------------------------------------------------------
                    // Command Complete
                    // ---------------------------------------------------------

                    if (data_cnt == 3) begin

                        case ({
                            cmd_shift_reg[23:0],
                            gmii_rxd
                        })

                            // -------------------------------------------------
                            // RX STOP
                            // -------------------------------------------------

                            32'h5A5A0000: begin

                                adc_start_en <= 1'b0;

                            end


                            // -------------------------------------------------
                            // RX RAW
                            // -------------------------------------------------

                            32'h5A5A0001: begin

                                adc_data_mode <= ADC_MODE_RAW;
                                adc_start_en  <= 1'b1;

                            end


                            // -------------------------------------------------
                            // RX IQ
                            // -------------------------------------------------

                            32'h5A5A0002: begin

                                adc_data_mode <= ADC_MODE_IQ;
                                adc_start_en  <= 1'b1;

                            end


                            // -------------------------------------------------
                            // RX MATCH
                            // -------------------------------------------------

                            32'h5A5A0003: begin

                                adc_data_mode <= ADC_MODE_MATCH;
                                adc_start_en  <= 1'b1;

                            end


                            // -------------------------------------------------
                            // TX STOP
                            // -------------------------------------------------

                            32'h5A5A0100: begin

                                sonar_tx_enable <= 1'b0;

                            end


                            // -------------------------------------------------
                            // TX START
                            // -------------------------------------------------

                            32'h5A5A0101: begin

                                sonar_tx_enable <= 1'b1;

                            end


                            default: begin
                            end

                        endcase

                    end


                    // ---------------------------------------------------------
                    // ADC Sample Period Command
                    //   5A 5A 03 01 HH LL
                    //
                    // cmd_shift_reg 在前 4 字节后保持 5A5A0301 不变
                    // (仅在 payload 结束时清零), 因此 data_cnt 4/5 时可直接判定
                    // ---------------------------------------------------------

                    if (data_cnt == 4) begin

                        if (cmd_shift_reg == 32'h5A5A0301)
                            adc_period[15:8] <= gmii_rxd;
                        else if (cmd_shift_reg == 32'h5A5A0401)
                            dsp_use_sim <= gmii_rxd[0];

                    end

                    if (data_cnt == 5) begin

                        if (cmd_shift_reg == 32'h5A5A0301) begin
                            adc_period[7:0] <= gmii_rxd;
                            adc_period_en   <= 1'b1;
                        end

                    end


                    // ---------------------------------------------------------
                    // Payload End
                    // ---------------------------------------------------------

                    if (data_cnt == data_byte_num - 1'b1) begin

                        skip_en      <= 1'b1;

                        data_cnt     <= 16'd0;

                        rec_pkt_done <= 1'b1;
                        rec_byte_num <= data_byte_num;

                        cmd_shift_reg <= 32'd0;

                    end

                end

            end


            // =================================================================
            // RX End
            // =================================================================

            ST_RX_END: begin

                rec_en <= 1'b0;

                if (!gmii_rx_dv && !skip_en) begin

                    skip_en <= 1'b1;

                    data_cnt      <= 16'd0;
                    cmd_shift_reg <= 32'd0;

                end

            end


            default: begin
            end

        endcase

    end

end

endmodule

// ============================================================================
// File Name   : udp_tx.v
// Description : UDP 发送
//               以太网 / IP / UDP 帧头生成，CRC32 校验，8 bit 流式数据搬移
// ============================================================================

`timescale 1ns / 1ps

module udp_tx (
    input               clk,
    input               rst_n,

    input               tx_start_en,
    input       [7:0]   tx_data,
    input       [15:0]  tx_byte_num,

    input       [47:0]  des_mac,
    input       [31:0]  des_ip,

    input       [31:0]  crc_data,
    input       [7:0]   crc_next,

    output reg          tx_done,
    output reg          tx_req,

    output reg          gmii_tx_en,
    output reg  [7:0]   gmii_txd,

    output reg          crc_en,
    output reg          crc_clr
);

parameter BOARD_MAC = 48'h00_11_22_33_44_55;
parameter BOARD_IP  = {8'd192,8'd168,8'd1,8'd123};
parameter DES_MAC   = 48'hff_ff_ff_ff_ff_ff;
parameter DES_IP    = {8'd192,8'd168,8'd1,8'd102};

localparam ST_IDLE      = 7'b0000001;
localparam ST_CHECKSUM  = 7'b0000010;
localparam ST_PREAMBLE  = 7'b0000100;
localparam ST_ETH_HEAD  = 7'b0001000;
localparam ST_IP_HEAD   = 7'b0010000;
localparam ST_TX_DATA   = 7'b0100000;
localparam ST_CRC       = 7'b1000000;

localparam ETH_TYPE     = 16'h0800;
localparam MIN_DATA_NUM = 16'd18;

reg [6:0] cur_state, next_state;

reg [7:0] preamble [0:7];
reg [7:0] eth_head [0:13];
reg [31:0] ip_head [0:6];

reg start_en_d0, start_en_d1, start_en_d2;

reg [15:0] tx_data_num;
reg [15:0] total_num;
reg [15:0] udp_num;

reg trig_tx_en;
reg skip_en;

reg [4:0] cnt;
reg [31:0] check_buffer;

reg [1:0] tx_bit_sel;
reg [15:0] data_cnt;

reg tx_done_t;
reg [4:0] real_add_cnt;

wire pos_start_en;
wire [15:0] real_tx_data_num;

assign pos_start_en = ~start_en_d2 & start_en_d1;

assign real_tx_data_num =
    (tx_data_num >= MIN_DATA_NUM) ? tx_data_num : MIN_DATA_NUM;


// Start edge
always @(posedge clk) begin
    if (!rst_n) begin
        start_en_d0 <= 0;
        start_en_d1 <= 0;
        start_en_d2 <= 0;
    end
    else begin
        start_en_d0 <= tx_start_en;
        start_en_d1 <= start_en_d0;
        start_en_d2 <= start_en_d1;
    end
end


// TX length
always @(posedge clk) begin
    if (!rst_n) begin
        tx_data_num <= 0;
        total_num   <= 0;
        udp_num     <= 0;
    end
    else if (pos_start_en && cur_state == ST_IDLE) begin
        tx_data_num <= tx_byte_num;
        total_num   <= tx_byte_num + 16'd28;
        udp_num     <= tx_byte_num + 16'd8;
    end
end


always @(posedge clk) begin
    if (!rst_n)
        trig_tx_en <= 0;
    else
        trig_tx_en <= pos_start_en;
end


always @(posedge clk) begin
    if (!rst_n)
        cur_state <= ST_IDLE;
    else
        cur_state <= next_state;
end


always @(*) begin
    next_state = ST_IDLE;

    case (cur_state)
        ST_IDLE:
            next_state = skip_en ? ST_CHECKSUM : ST_IDLE;

        ST_CHECKSUM:
            next_state = skip_en ? ST_PREAMBLE : ST_CHECKSUM;

        ST_PREAMBLE:
            next_state = skip_en ? ST_ETH_HEAD : ST_PREAMBLE;

        ST_ETH_HEAD:
            next_state = skip_en ? ST_IP_HEAD : ST_ETH_HEAD;

        ST_IP_HEAD:
            next_state = skip_en ? ST_TX_DATA : ST_IP_HEAD;

        ST_TX_DATA:
            next_state = skip_en ? ST_CRC : ST_TX_DATA;

        ST_CRC:
            next_state = skip_en ? ST_IDLE : ST_CRC;

        default:
            next_state = ST_IDLE;
    endcase
end


always @(posedge clk) begin
    if (!rst_n) begin
        skip_en <= 0;
        cnt <= 0;
        check_buffer <= 0;
        ip_head[1][31:16] <= 0;

        tx_bit_sel <= 0;
        crc_en <= 0;
        gmii_tx_en <= 0;
        gmii_txd <= 0;
        tx_req <= 0;
        tx_done_t <= 0;
        data_cnt <= 0;
        real_add_cnt <= 0;

        preamble[0] <= 8'h55;
        preamble[1] <= 8'h55;
        preamble[2] <= 8'h55;
        preamble[3] <= 8'h55;
        preamble[4] <= 8'h55;
        preamble[5] <= 8'h55;
        preamble[6] <= 8'h55;
        preamble[7] <= 8'hD5;

        eth_head[0]  <= DES_MAC[47:40];
        eth_head[1]  <= DES_MAC[39:32];
        eth_head[2]  <= DES_MAC[31:24];
        eth_head[3]  <= DES_MAC[23:16];
        eth_head[4]  <= DES_MAC[15:8];
        eth_head[5]  <= DES_MAC[7:0];

        eth_head[6]  <= BOARD_MAC[47:40];
        eth_head[7]  <= BOARD_MAC[39:32];
        eth_head[8]  <= BOARD_MAC[31:24];
        eth_head[9]  <= BOARD_MAC[23:16];
        eth_head[10] <= BOARD_MAC[15:8];
        eth_head[11] <= BOARD_MAC[7:0];

        eth_head[12] <= ETH_TYPE[15:8];
        eth_head[13] <= ETH_TYPE[7:0];
    end
    else begin
        skip_en    <= 0;
        crc_en     <= 0;
        gmii_tx_en <= 0;
        tx_done_t  <= 0;

        case (next_state)

            ST_IDLE: begin
                if (trig_tx_en) begin
                    skip_en <= 1;

                    ip_head[0] <= {8'h45, 8'h00, total_num};

                    ip_head[1][31:16] <=
                        ip_head[1][31:16] + 1'b1;

                    ip_head[1][15:0] <= 16'h4000;

                    ip_head[2] <= {
                        8'h40,
                        8'd17,
                        16'h0000
                    };

                    ip_head[3] <= BOARD_IP;
                    ip_head[4] <= (des_ip != 0) ? des_ip : DES_IP;

                    ip_head[5] <= {16'd1234, 16'd1234};
                    ip_head[6] <= {udp_num, 16'h0000};

                    if (des_mac != 0) begin
                        eth_head[0] <= des_mac[47:40];
                        eth_head[1] <= des_mac[39:32];
                        eth_head[2] <= des_mac[31:24];
                        eth_head[3] <= des_mac[23:16];
                        eth_head[4] <= des_mac[15:8];
                        eth_head[5] <= des_mac[7:0];
                    end
                end
            end


            ST_CHECKSUM: begin
                cnt <= cnt + 1'b1;

                if (cnt == 0)
                    check_buffer <=
                        ip_head[0][31:16] + ip_head[0][15:0] +
                        ip_head[1][31:16] + ip_head[1][15:0] +
                        ip_head[2][31:16] + ip_head[2][15:0] +
                        ip_head[3][31:16] + ip_head[3][15:0] +
                        ip_head[4][31:16] + ip_head[4][15:0];

                else if (cnt == 1 || cnt == 2)
                    check_buffer <=
                        check_buffer[31:16] +
                        check_buffer[15:0];

                else if (cnt == 3) begin
                    skip_en <= 1;
                    cnt <= 0;

                    ip_head[2][15:0] <=
                        ~check_buffer[15:0];
                end
            end


            ST_PREAMBLE: begin
                gmii_tx_en <= 1;
                gmii_txd <= preamble[cnt];

                if (cnt == 7) begin
                    skip_en <= 1;
                    cnt <= 0;
                end
                else
                    cnt <= cnt + 1'b1;
            end


            ST_ETH_HEAD: begin
                gmii_tx_en <= 1;
                crc_en <= 1;
                gmii_txd <= eth_head[cnt];

                if (cnt == 13) begin
                    skip_en <= 1;
                    cnt <= 0;
                end
                else
                    cnt <= cnt + 1'b1;
            end


            ST_IP_HEAD: begin
                crc_en <= 1;
                gmii_tx_en <= 1;
                tx_bit_sel <= tx_bit_sel + 1'b1;

                case (tx_bit_sel)
                    2'd0:
                        gmii_txd <= ip_head[cnt][31:24];

                    2'd1:
                        gmii_txd <= ip_head[cnt][23:16];

                    2'd2: begin
                        gmii_txd <= ip_head[cnt][15:8];

                        if (cnt == 6)
                            tx_req <= 1;
                    end

                    2'd3: begin
                        gmii_txd <= ip_head[cnt][7:0];

                        if (cnt == 6) begin
                            skip_en <= 1;
                            cnt <= 0;
                        end
                        else
                            cnt <= cnt + 1'b1;
                    end
                endcase
            end


            ST_TX_DATA: begin
                crc_en <= 1;
                gmii_tx_en <= 1;
                gmii_txd <= tx_data;

                tx_bit_sel <= tx_bit_sel + 1'b1;

                if (data_cnt < tx_data_num - 1)
                    data_cnt <= data_cnt + 1'b1;

                else if (data_cnt == tx_data_num - 1) begin
                    if (data_cnt + real_add_cnt <
                        real_tx_data_num - 1)
                        real_add_cnt <= real_add_cnt + 1'b1;

                    else begin
                        skip_en <= 1;
                        data_cnt <= 0;
                        real_add_cnt <= 0;
                        tx_bit_sel <= 0;
                    end
                end

                if (data_cnt == tx_data_num - 2)
                    tx_req <= 0;
            end


            ST_CRC: begin
                gmii_tx_en <= 1;
                tx_bit_sel <= tx_bit_sel + 1'b1;
                tx_req <= 0;

                case (tx_bit_sel)
                    2'd0:
                        gmii_txd <= {
                            ~crc_next[0], ~crc_next[1],
                            ~crc_next[2], ~crc_next[3],
                            ~crc_next[4], ~crc_next[5],
                            ~crc_next[6], ~crc_next[7]
                        };

                    2'd1:
                        gmii_txd <= {
                            ~crc_data[16], ~crc_data[17],
                            ~crc_data[18], ~crc_data[19],
                            ~crc_data[20], ~crc_data[21],
                            ~crc_data[22], ~crc_data[23]
                        };

                    2'd2:
                        gmii_txd <= {
                            ~crc_data[8], ~crc_data[9],
                            ~crc_data[10], ~crc_data[11],
                            ~crc_data[12], ~crc_data[13],
                            ~crc_data[14], ~crc_data[15]
                        };

                    2'd3: begin
                        gmii_txd <= {
                            ~crc_data[0], ~crc_data[1],
                            ~crc_data[2], ~crc_data[3],
                            ~crc_data[4], ~crc_data[5],
                            ~crc_data[6], ~crc_data[7]
                        };

                        tx_done_t <= 1;
                        skip_en <= 1;
                    end
                endcase
            end

            default: ;
        endcase
    end
end


always @(posedge clk) begin
    if (!rst_n) begin
        tx_done <= 0;
        crc_clr <= 0;
    end
    else begin
        tx_done <= tx_done_t;
        crc_clr <= tx_done_t;
    end
end

endmodule

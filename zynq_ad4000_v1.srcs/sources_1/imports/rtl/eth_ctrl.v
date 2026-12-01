// ============================================================================
// File Name   : eth_ctrl.v
// Description : ��̫��Э������� GMII ���Ͷ�·����
//               �� ARP / ICMP / UDP ����Э��֮���ٲò�ѡ�� GMII ����ͨ��
// ============================================================================

module eth_ctrl(
    input              clk              ,    // ʱ��
    input              rst_n            ,    // �͵�ƽ��λ

    // ARP��ض˿��ź�
    input              arp_rx_done      ,    // ARP��������ź�
    input              arp_rx_type      ,    // ARP�������� 0:���� 1:Ӧ��
    output reg         arp_tx_en        ,    // ARP����ʹ���ź�
    output             arp_tx_type      ,    // ARP�������� 0:���� 1:Ӧ��
    input              arp_tx_done      ,    // ARP��������ź�
    input              arp_gmii_tx_en   ,    // ARP GMII���������Ч�ź�
    input      [7:0]   arp_gmii_txd     ,    // ARP GMII�������

    // ICMP��ض˿��ź�
    input              icmp_tx_start_en ,    // ICMP��ʼ�����ź�
    input              icmp_tx_done     ,    // ICMP��������ź�
    input              icmp_gmii_tx_en  ,    // ICMP GMII���������Ч�ź�
    input      [7:0]   icmp_gmii_txd    ,    // ICMP GMII�������

    // ICMP fifo�ӿ��ź�
    input              icmp_rec_en      ,    // ICMP���յ�����ʹ���ź�
    input      [7:0]   icmp_rec_data    ,    // ICMP���յ�����
    input              icmp_tx_req      ,    // ICMP�����������ź�
    output     [7:0]   icmp_tx_data     ,    // ICMP����������

    // UDP��ض˿��ź�
    input              udp_tx_start_en  ,    // UDP��ʼ�����ź�
    input              udp_tx_done      ,    // UDP��������ź�
    input              udp_gmii_tx_en   ,    // UDP GMII���������Ч�ź�
    input      [7:0]   udp_gmii_txd     ,    // UDP GMII�������

    // UDP fifo�ӿ��ź�
    input      [7:0]   udp_rec_data     ,    // UDP���յ�����
    input              udp_rec_en       ,    // UDP���յ�����ʹ���ź�
    input              udp_tx_req       ,    // UDP�����������ź�
    output     [7:0]   udp_tx_data      ,    // UDP����������

    // fifo�ӿ��ź�
    input      [7:0]   tx_data          ,    // �����͵�����
    output             tx_req           ,    // �����������ź�

    // ����������������ｫֻ���ICMP���ݣ�����UDP��Ⱦping�ػ�FIFO
    output reg         rec_en           ,
    output reg [7:0]   rec_data         ,

    // GMII��������
    output reg         gmii_tx_en       ,
    output reg [7:0]   gmii_txd
);

//=========================================================
// reg define
//=========================================================
reg [1:0]  protocol_sw;       // Э���л��ź�
reg        icmp_tx_busy;      // ICMP���ڷ������ݱ�־
reg        udp_tx_busy;       // UDP���ڷ������ݱ�־
reg        arp_rx_flag;       // ���յ�ARP�����źŵı�־
reg        icmp_tx_req_d0;    // ICMP�����������źżĴ�һ��
reg        udp_tx_req_d0;     // UDP�����������źżĴ�һ��

localparam PROTO_IDLE = 2'b00;
localparam PROTO_UDP  = 2'b01;
localparam PROTO_ICMP = 2'b10;
localparam PROTO_ARP  = 2'b11;

//*****************************************************
//**                    main code
//*****************************************************

assign arp_tx_type = 1'b1;   // ARP�������͹̶�ΪARPӦ��

// �����������ź�ѡ��UDP������ICMP�������ھɽӿڼ���
assign tx_req = udp_tx_req ? 1'b1 : icmp_tx_req;

// ����������ѡ�񣺵�ǰ�����Ѿ��������������������������
assign icmp_tx_data = icmp_tx_req_d0 ? tx_data : 8'd0;
assign udp_tx_data  = udp_tx_req_d0  ? tx_data : 8'd0;

//=========================================================
// ������Ĵ�һ��
//=========================================================
always @(posedge clk) begin
    if(!rst_n) begin
        icmp_tx_req_d0 <= 1'b0;
        udp_tx_req_d0  <= 1'b0;
    end
    else begin
        icmp_tx_req_d0 <= icmp_tx_req;
        udp_tx_req_d0  <= udp_tx_req;
    end
end

//=========================================================
// �������������ֻ���ICMP���ݣ�����UDP��Ⱦping�ػ�FIFO
//=========================================================
always @(posedge clk) begin
    if(!rst_n) begin
        rec_en   <= 1'b0;
        rec_data <= 8'd0;
    end
    else begin
        if(icmp_rec_en) begin
            rec_en   <= 1'b1;
            rec_data <= icmp_rec_data;
        end
        else begin
            rec_en   <= 1'b0;
            rec_data <= rec_data;
        end
    end
end

//=========================================================
// ICMP/UDP busy��־
//=========================================================
always @(posedge clk) begin
    if(!rst_n)
        icmp_tx_busy <= 1'b0;
    else if(icmp_tx_start_en)
        icmp_tx_busy <= 1'b1;
    else if(icmp_tx_done)
        icmp_tx_busy <= 1'b0;
end

always @(posedge clk) begin
    if(!rst_n)
        udp_tx_busy <= 1'b0;
    else if(udp_tx_start_en)
        udp_tx_busy <= 1'b1;
    else if(udp_tx_done)
        udp_tx_busy <= 1'b0;
end

//=========================================================
// ARP�����־
//=========================================================
always @(posedge clk) begin
    if(!rst_n)
        arp_rx_flag <= 1'b0;
    else if(arp_rx_done && (arp_rx_type == 1'b0))
        arp_rx_flag <= 1'b1;
    else
        arp_rx_flag <= 1'b0;
end

//=========================================================
// Э��ѡ�񣺷���ռʽ���֣�����һ֡��;�л�
// ���ȼ����飺ARP > ICMP > UDP
//=========================================================
always @(posedge clk) begin
    if(!rst_n) begin
        protocol_sw <= PROTO_IDLE;
        arp_tx_en   <= 1'b0;
    end
    else begin
        arp_tx_en <= 1'b0;

        case(protocol_sw)
            PROTO_IDLE: begin
                // ����ʱ�����������ź�ѡ��Э��
                if(arp_rx_flag && (udp_tx_busy == 1'b0) && (icmp_tx_busy == 1'b0)) begin
                    protocol_sw <= PROTO_ARP;
                    arp_tx_en   <= 1'b1;
                end
                else if(icmp_gmii_tx_en) begin
                    protocol_sw <= PROTO_ICMP;
                end
                else if(udp_gmii_tx_en) begin
                    protocol_sw <= PROTO_UDP;
                end
                else begin
                    protocol_sw <= PROTO_IDLE;
                end
            end

            PROTO_ARP: begin
                // ���ֵ�ARP���ͽ���
                if(arp_tx_done)
                    protocol_sw <= PROTO_IDLE;
                else
                    protocol_sw <= PROTO_ARP;
            end

            PROTO_ICMP: begin
                // ���ֵ�ICMP���ͽ���
                if(icmp_gmii_tx_en == 1'b0)
                    protocol_sw <= PROTO_IDLE;
                else
                    protocol_sw <= PROTO_ICMP;
            end

            PROTO_UDP: begin
                // ���ֵ�UDP���ͽ���
                if(udp_gmii_tx_en == 1'b0)
                    protocol_sw <= PROTO_IDLE;
                else
                    protocol_sw <= PROTO_UDP;
            end

            default: begin
                protocol_sw <= PROTO_IDLE;
            end
        endcase
    end
end

//=========================================================
// GMII�����·ѡ��
//=========================================================
always @(posedge clk) begin
    if(!rst_n) begin
        gmii_tx_en <= 1'b0;
        gmii_txd   <= 8'd0;
    end
    else begin
        case(protocol_sw)
            PROTO_ARP: begin
                gmii_tx_en <= arp_gmii_tx_en;
                gmii_txd   <= arp_gmii_txd;
            end

            PROTO_UDP: begin
                gmii_tx_en <= udp_gmii_tx_en;
                gmii_txd   <= udp_gmii_txd;
            end

            PROTO_ICMP: begin
                gmii_tx_en <= icmp_gmii_tx_en;
                gmii_txd   <= icmp_gmii_txd;
            end

            default: begin
                gmii_tx_en <= 1'b0;
                gmii_txd   <= 8'd0;
            end
        endcase
    end
end

endmodule

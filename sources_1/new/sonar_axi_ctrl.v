module sonar_axi_ctrl #(
    parameter C_S_AXI_DATA_WIDTH = 32,
    parameter C_S_AXI_ADDR_WIDTH = 5
)(
    input  wire                                S_AXI_ACLK,
    input  wire                                S_AXI_ARESETN,
    input  wire [C_S_AXI_ADDR_WIDTH-1:0]       S_AXI_AWADDR,
    input  wire                                S_AXI_AWVALID,
    output wire                                S_AXI_AWREADY,
    input  wire [C_S_AXI_DATA_WIDTH-1:0]       S_AXI_WDATA,
    input  wire [(C_S_AXI_DATA_WIDTH/8)-1:0]   S_AXI_WSTRB,
    input  wire                                S_AXI_WVALID,
    output wire                                S_AXI_WREADY,
    output wire [1:0]                          S_AXI_BRESP,
    output wire                                S_AXI_BVALID,
    input  wire                                S_AXI_BREADY,
    input  wire [C_S_AXI_ADDR_WIDTH-1:0]       S_AXI_ARADDR,
    input  wire                                S_AXI_ARVALID,
    output wire                                S_AXI_ARREADY,
    output wire [C_S_AXI_DATA_WIDTH-1:0]       S_AXI_RDATA,
    output wire [1:0]                          S_AXI_RRESP,
    output wire                                S_AXI_RVALID,
    input  wire                                S_AXI_RREADY,

    output wire        ps_ctrl_enable,
    output wire        ps_adc_run,
    output wire        ps_sonar_tx_en,
    output wire        ps_dsp_use_sim,
    output wire [1:0]  ps_adc_data_mode,
    output wire        ps_ad5270_mode,
    output wire [15:0] ps_adc_period,
    output reg         ps_ad5270_cfg_valid,
    output wire [9:0]  ps_ad5270_cfg_val,
    output reg         tvg_ram_we,
    output wire [11:0] tvg_ram_waddr,
    output wire [9:0]  tvg_ram_wdata,
    input  wire [31:0] status_tx_seq,
    input  wire [31:0] status_abs_sample
);

    // Register map:
    // 0x00 CTRL, 0x04 ADC_PERIOD, 0x08 AD5270_MAN, 0x0C TVG_RAM_WR
    // 0x10 TX_SEQUENCE (RO), 0x14 ABS_SAMPLE (RO)
    reg [31:0] slv_reg0;
    reg [31:0] slv_reg1;
    reg [31:0] slv_reg2;
    reg [31:0] slv_reg3;

    // AXI4-Lite write channel: AW and W are accepted independently.
    reg aw_pending;
    reg w_pending;
    reg [C_S_AXI_ADDR_WIDTH-1:0] awaddr_hold;
    reg [31:0] wdata_hold;
    reg [3:0] wstrb_hold;
    reg axi_bvalid;

    wire aw_hs = S_AXI_AWVALID && S_AXI_AWREADY;
    wire w_hs  = S_AXI_WVALID  && S_AXI_WREADY;

    assign S_AXI_AWREADY = !aw_pending && !axi_bvalid;
    assign S_AXI_WREADY  = !w_pending  && !axi_bvalid;
    assign S_AXI_BVALID  = axi_bvalid;
    assign S_AXI_BRESP   = 2'b00;

    wire wr_fire = !axi_bvalid &&
                   (aw_pending || aw_hs) &&
                   (w_pending  || w_hs);

    wire [C_S_AXI_ADDR_WIDTH-1:0] wr_addr =
        aw_pending ? awaddr_hold : S_AXI_AWADDR;
    wire [31:0] wr_data =
        w_pending ? wdata_hold : S_AXI_WDATA;
    wire [3:0] wr_strb =
        w_pending ? wstrb_hold : S_AXI_WSTRB;

    integer byte_index;
    always @(posedge S_AXI_ACLK) begin
        if (!S_AXI_ARESETN) begin
            aw_pending          <= 1'b0;
            w_pending           <= 1'b0;
            awaddr_hold         <= {C_S_AXI_ADDR_WIDTH{1'b0}};
            wdata_hold          <= 32'd0;
            wstrb_hold          <= 4'd0;
            axi_bvalid          <= 1'b0;

            slv_reg0            <= 32'd0;
            slv_reg1            <= 32'd125;
            slv_reg2            <= 32'd10;
            slv_reg3            <= 32'd0;
            ps_ad5270_cfg_valid <= 1'b0;
            tvg_ram_we          <= 1'b0;
        end else begin
            ps_ad5270_cfg_valid <= 1'b0;
            tvg_ram_we          <= 1'b0;

            if (aw_hs) begin
                awaddr_hold <= S_AXI_AWADDR;
                aw_pending  <= 1'b1;
            end
            if (w_hs) begin
                wdata_hold <= S_AXI_WDATA;
                wstrb_hold <= S_AXI_WSTRB;
                w_pending  <= 1'b1;
            end

            if (wr_fire) begin
                aw_pending <= 1'b0;
                w_pending  <= 1'b0;
                axi_bvalid <= 1'b1;

                case (wr_addr[4:2])
                    3'h0: begin
                        for (byte_index = 0; byte_index < 4; byte_index = byte_index + 1)
                            if (wr_strb[byte_index])
                                slv_reg0[byte_index*8 +: 8] <= wr_data[byte_index*8 +: 8];
                    end
                    3'h1: begin
                        for (byte_index = 0; byte_index < 4; byte_index = byte_index + 1)
                            if (wr_strb[byte_index])
                                slv_reg1[byte_index*8 +: 8] <= wr_data[byte_index*8 +: 8];
                    end
                    3'h2: begin
                        for (byte_index = 0; byte_index < 4; byte_index = byte_index + 1)
                            if (wr_strb[byte_index])
                                slv_reg2[byte_index*8 +: 8] <= wr_data[byte_index*8 +: 8];
                        // Trigger only when byte lane 2 (bit 16) is written as 1.
                        if (wr_strb[2] && wr_data[16])
                            ps_ad5270_cfg_valid <= 1'b1;
                    end
                    3'h3: begin
                        for (byte_index = 0; byte_index < 4; byte_index = byte_index + 1)
                            if (wr_strb[byte_index])
                                slv_reg3[byte_index*8 +: 8] <= wr_data[byte_index*8 +: 8];
                        // RAM write strobe is bit 31 in byte lane 3.
                        if (wr_strb[3] && wr_data[31])
                            tvg_ram_we <= 1'b1;
                    end
                    default: ;
                endcase
            end

            if (axi_bvalid && S_AXI_BREADY)
                axi_bvalid <= 1'b0;
        end
    end

    // AXI4-Lite read channel. Hold RDATA stable until RREADY.
    reg axi_rvalid;
    reg [31:0] axi_rdata;

    assign S_AXI_ARREADY = !axi_rvalid;
    assign S_AXI_RVALID  = axi_rvalid;
    assign S_AXI_RDATA   = axi_rdata;
    assign S_AXI_RRESP   = 2'b00;

    always @(posedge S_AXI_ACLK) begin
        if (!S_AXI_ARESETN) begin
            axi_rvalid <= 1'b0;
            axi_rdata  <= 32'd0;
        end else begin
            if (S_AXI_ARVALID && S_AXI_ARREADY) begin
                axi_rvalid <= 1'b1;
                case (S_AXI_ARADDR[4:2])
                    3'h0: axi_rdata <= slv_reg0;
                    3'h1: axi_rdata <= slv_reg1;
                    3'h2: axi_rdata <= slv_reg2;
                    3'h3: axi_rdata <= slv_reg3;
                    3'h4: axi_rdata <= status_tx_seq;
                    3'h5: axi_rdata <= status_abs_sample;
                    default: axi_rdata <= 32'hDEAD_BEEF;
                endcase
            end else if (axi_rvalid && S_AXI_RREADY) begin
                axi_rvalid <= 1'b0;
            end
        end
    end

    assign ps_ctrl_enable    = slv_reg0[0];
    assign ps_adc_run        = slv_reg0[1];
    assign ps_sonar_tx_en    = slv_reg0[2];
    assign ps_dsp_use_sim    = slv_reg0[3];
    assign ps_adc_data_mode  = slv_reg0[5:4];
    assign ps_ad5270_mode    = slv_reg0[6];

    assign ps_adc_period     = slv_reg1[15:0];
    assign ps_ad5270_cfg_val = slv_reg2[9:0];

    assign tvg_ram_wdata     = slv_reg3[9:0];
    assign tvg_ram_waddr     = slv_reg3[27:16];

endmodule

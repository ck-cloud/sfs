// ============================================================================
// File Name   : adc_iq_fir.v
// Description : IQ 双路低通滤波 + 4 倍抽取
//               输入 400 kS/s 复基带，输出 100 kS/s 复基带
//               I/Q 共用输入队列，只有两路 FIR 同时 ready 才出队，
//               防止 I/Q 两路接受不同步；队列吸收短暂 AXI-Stream 反压。
// ============================================================================

module adc_iq_fir
(
    input  wire                 clk,
    input  wire                 rst_n,
    input  wire signed [32:0]   i_mix,
    input  wire signed [32:0]   q_mix,
    input  wire                 iq_valid,
    output wire signed [17:0]   i_mix_scaled,
    output wire signed [17:0]   q_mix_scaled,
    output wire signed [17:0]   i_baseband,
    output wire signed [17:0]   q_baseband,
    output wire                 i_baseband_valid,
    output wire                 q_baseband_valid,
    output wire                 fir_i_ready,
    output wire                 fir_q_ready,
    output wire [39:0]          fir_i_raw,
    output wire [39:0]          fir_q_raw
);

    // Mixer Q1.15 scaling. Keep these outputs as input-side debug taps.
    wire signed [32:0] i_shifted = i_mix >>> 15;
    wire signed [32:0] q_shifted = q_mix >>> 15;

    assign i_mix_scaled = i_shifted[17:0];
    assign q_mix_scaled = q_shifted[17:0];

    // The ADC/mixer source cannot be back-pressured. A paired I/Q queue
    // absorbs short FIR stalls while preserving sample alignment.
    localparam integer FIFO_ADDR_W = 4;
    localparam integer FIFO_DEPTH  = (1 << FIFO_ADDR_W);

    reg signed [17:0] i_fifo [0:FIFO_DEPTH-1];
    reg signed [17:0] q_fifo [0:FIFO_DEPTH-1];
    reg [FIFO_ADDR_W-1:0] wr_ptr;
    reg [FIFO_ADDR_W-1:0] rd_ptr;
    reg [FIFO_ADDR_W:0]   fifo_count;
    reg                   fifo_overflow;

    wire fifo_pop = (fifo_count != 0) && fir_i_ready && fir_q_ready;
    wire fifo_push = iq_valid && ((fifo_count < FIFO_DEPTH) || fifo_pop);
    wire fir_in_valid = (fifo_count != 0) && fir_i_ready && fir_q_ready;

    wire signed [17:0] i_fifo_head = i_fifo[rd_ptr];
    wire signed [17:0] q_fifo_head = q_fifo[rd_ptr];

    always @(posedge clk) begin
        if (!rst_n) begin
            wr_ptr        <= {FIFO_ADDR_W{1'b0}};
            rd_ptr        <= {FIFO_ADDR_W{1'b0}};
            fifo_count    <= {(FIFO_ADDR_W+1){1'b0}};
            fifo_overflow <= 1'b0;
        end else begin
            if (fifo_push) begin
                i_fifo[wr_ptr] <= i_mix_scaled;
                q_fifo[wr_ptr] <= q_mix_scaled;
                wr_ptr <= wr_ptr + 1'b1;
            end

            if (fifo_pop)
                rd_ptr <= rd_ptr + 1'b1;

            case ({fifo_push, fifo_pop})
                2'b10: fifo_count <= fifo_count + 1'b1;
                2'b01: fifo_count <= fifo_count - 1'b1;
                default: fifo_count <= fifo_count;
            endcase

            if (iq_valid && !fifo_push)
                fifo_overflow <= 1'b1;
        end
    end

    // FIR IP input bus: signed 18-bit sample sign-extended to 24 bits.
    wire [23:0] fir_i_s_data = {{6{i_fifo_head[17]}}, i_fifo_head};
    wire [23:0] fir_q_s_data = {{6{q_fifo_head[17]}}, q_fifo_head};

    wire        fir_i_m_valid;
    wire        fir_q_m_valid;
    wire [39:0] fir_i_m_data;
    wire [39:0] fir_q_m_data;

    // Both cores receive the exact same valid pulse and paired samples.
    // Pop occurs only when both cores can accept this sample.
    fir_decim_i u_fir_i
    (
        .aclk                   (clk),
        .s_axis_data_tvalid     (fir_in_valid),
        .s_axis_data_tready     (fir_i_ready),
        .s_axis_data_tdata      (fir_i_s_data),
        .m_axis_data_tvalid     (fir_i_m_valid),
        .m_axis_data_tdata      (fir_i_m_data)
    );

    fir_decim_q u_fir_q
    (
        .aclk                   (clk),
        .s_axis_data_tvalid     (fir_in_valid),
        .s_axis_data_tready     (fir_q_ready),
        .s_axis_data_tdata      (fir_q_s_data),
        .m_axis_data_tvalid     (fir_q_m_valid),
        .m_axis_data_tdata      (fir_q_m_data)
    );

    assign fir_i_raw = fir_i_m_data;
    assign fir_q_raw = fir_q_m_data;

    wire signed [33:0] fir_i_value = $signed(fir_i_m_data[33:0]);
    wire signed [33:0] fir_q_value = $signed(fir_q_m_data[33:0]);

    wire signed [33:0] fir_i_scaled = fir_i_value >>> 15;
    wire signed [33:0] fir_q_scaled = fir_q_value >>> 15;

    assign i_baseband = fir_i_scaled[17:0];
    assign q_baseband = fir_q_scaled[17:0];

    assign i_baseband_valid = fir_i_m_valid;
    assign q_baseband_valid = fir_q_m_valid;

endmodule

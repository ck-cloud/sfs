`timescale 1ns / 1ps

module tb_ad5270_gain_writer;

    reg         clk;
    reg         rst_n;
    reg         start;
    reg [9:0]   gain_code;

    wire        sync_n;
    wire        sclk;
    wire        din;
    wire        busy;
    wire        done;

    localparam [3:0] CMD_WR_RDAC = 4'b0001;
    wire [15:0] expected_frame = {2'b00, CMD_WR_RDAC, gain_code};

    ad5270_gain_writer #(
        .CLK_HZ(100_000_000),
        .SCLK_HZ(2_000_000),
        .CMD_WR_RDAC(CMD_WR_RDAC)
    ) dut (
        .clk       (clk),
        .rst_n     (rst_n),
        .start     (start),
        .gain_code (gain_code),
        .sync_n    (sync_n),
        .sclk      (sclk),
        .din       (din),
        .busy      (busy),
        .done      (done)
    );

    // 100MHz时钟：10ns周期
    initial clk = 1'b0;
    always #5 clk = ~clk;

    reg [15:0] cap_word;
    integer    cap_cnt;

    // 在SCLK上升沿采样DIN
    always @(posedge sclk or posedge sync_n) begin
        if (sync_n) begin
            cap_word <= 16'd0;
            cap_cnt  <= 0;
        end
        else begin
            cap_word <= {cap_word[14:0], din};
            cap_cnt  <= cap_cnt + 1;
        end
    end

    always @(posedge done) begin
        $display("--------------------------------------------------");
        $display("[%0t] DONE", $time);
        $display("gain_code      = 0x%0h (%0d)", gain_code, gain_code);
        $display("expected_frame  = 0x%0h", expected_frame);
        $display("captured_frame  = 0x%0h", cap_word);
        $display("captured_bits   = %0d", cap_cnt);

        if (cap_word !== expected_frame) begin
            $display("RESULT: FAIL");
        end
        else begin
            $display("RESULT: PASS");
        end
        $display("--------------------------------------------------");
    end

    initial begin
        $dumpfile("tb_ad5270_gain_writer.vcd");
        $dumpvars(0, tb_ad5270_gain_writer);

        rst_n = 1'b0;
        start = 1'b0;
        gain_code = 10'd0;
        cap_word = 16'd0;
        cap_cnt  = 0;

        #100;
        rst_n = 1'b1;
        #100;

        // 第一次写入
        gain_code = 10'd341;
        @(posedge clk);
        start = 1'b1;
        @(posedge clk);
        start = 1'b0;

        wait(done);
        #200;

        // 第二次写入
        gain_code = 10'd800;
        @(posedge clk);
        start = 1'b1;
        @(posedge clk);
        start = 1'b0;

        wait(done);
        #500;

        $finish;
    end

endmodule
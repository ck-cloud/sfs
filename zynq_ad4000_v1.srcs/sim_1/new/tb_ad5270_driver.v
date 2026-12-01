// `timescale 1ns / 1ps

// module tb_ad5270_driver;

//     //====================================================
//     // 时钟 / 复位 / 触发
//     //====================================================
//     reg         clk;
//     reg         rst_n;
//     reg         set_req;
//     reg [9:0]   res_val;

//     //====================================================
//     // DUT输出
//     //====================================================
//     wire        set_done;
//     wire        spi_sync_n;
//     wire        spi_sclk;
//     wire        spi_mosi;

//     //====================================================
//     // 实例化 DUT
//     // 这里参数要和你当前 ad5270_driver 一致
//     //====================================================
//     ad5270_driver #(
//         .CLK_HZ            (50_000_000),   // 你的系统时钟 50MHz
//         .SPI_HZ            (1_000_000),    // SPI 1MHz，方便看波形
//         .GAP_CYCLES        (50),           // 两帧之间间隔
//         .CTRL_UNLOCK_WORD  (16'h1C02)      // 你当前先用 1C02
//     ) dut (
//         .clk        (clk),
//         .rst_n      (rst_n),
//         .set_req    (set_req),
//         .res_val    (res_val),
//         .set_done   (set_done),
//         .spi_sync_n (spi_sync_n),
//         .spi_sclk   (spi_sclk),
//         .spi_mosi   (spi_mosi)
//     );

//     //====================================================
//     // 50MHz 时钟：20ns 周期
//     //====================================================
//     initial clk = 1'b0;
//     always #10 clk = ~clk;

//     //====================================================
//     // 采样逻辑
//     // 在 SCLK 上升沿采样 MOSI
//     //====================================================
//     reg [15:0] shift_word;
//     reg [15:0] frame0;
//     reg [15:0] frame1;
//     integer    bit_cnt;
//     integer    frame_cnt;

//     always @(negedge spi_sync_n or negedge rst_n) begin
//         if (!rst_n) begin
//             shift_word <= 16'd0;
//             bit_cnt    <= 0;
//         end
//         else begin
//             // 每一帧开始时清零
//             shift_word <= 16'd0;
//             bit_cnt    <= 0;
//         end
//     end

//     always @(posedge spi_sclk) begin
//         if (!spi_sync_n) begin
//             #1; // 避免 delta cycle 竞争
//             shift_word = {shift_word[14:0], spi_mosi};
//             bit_cnt    = bit_cnt + 1;

//             $display("[%0t] frame=%0d bit=%0d mosi=%0b shift=0x%04h",
//                      $time, frame_cnt, bit_cnt-1, spi_mosi, shift_word);

//             if (bit_cnt == 16) begin
//                 if (frame_cnt == 0) begin
//                     frame0 = shift_word;
//                     $display(">>> frame0 captured = 0x%04h", frame0);
//                 end
//                 else if (frame_cnt == 1) begin
//                     frame1 = shift_word;
//                     $display(">>> frame1 captured = 0x%04h", frame1);
//                 end

//                 frame_cnt = frame_cnt + 1;
//             end
//         end
//     end

//     //====================================================
//     // 单次触发任务
//     //====================================================
//     task do_one_write;
//         input [9:0] code;
//         reg [15:0] expected0;
//         reg [15:0] expected1;
//         begin
//             expected0 = 16'h1C02;
//             expected1 = {2'b00, 4'b0001, code};

//             res_val   = code;
//             set_req   = 1'b0;
//             frame0    = 16'h0000;
//             frame1    = 16'h0000;
//             shift_word= 16'h0000;
//             bit_cnt   = 0;
//             frame_cnt = 0;

//             // 给 set_req 一个 1 拍脉冲
//             @(posedge clk);
//             set_req = 1'b1;
//             @(posedge clk);
//             set_req = 1'b0;

//             // 等待完成
//             wait(set_done == 1'b1);
//             #50;

//             $display("--------------------------------------------------");
//             $display("res_val      = 0x%03h (%0d)", code, code);
//             $display("expected0    = 0x%04h", expected0);
//             $display("captured0    = 0x%04h", frame0);
//             $display("expected1    = 0x%04h", expected1);
//             $display("captured1    = 0x%04h", frame1);
//             $display("frame_cnt    = %0d", frame_cnt);
//             $display("set_done     = %0b", set_done);
//             $display("--------------------------------------------------");

//             if (frame0 !== expected0)
//                 $display("ERROR: frame0 mismatch!");
//             else
//                 $display("PASS: frame0 ok.");

//             if (frame1 !== expected1)
//                 $display("ERROR: frame1 mismatch!");
//             else
//                 $display("PASS: frame1 ok.");

//             if (frame_cnt !== 2)
//                 $display("ERROR: frame count != 2");
//             else
//                 $display("PASS: frame count ok.");
//         end
//     endtask

//     //====================================================
//     // 主仿真过程
//     //====================================================
//     initial begin
//         $dumpfile("tb_ad5270_driver.vcd");
//         $dumpvars(0, tb_ad5270_driver);

//         rst_n   = 1'b0;
//         set_req = 1'b0;
//         res_val = 10'd155;

//         repeat(10) @(posedge clk);
//         rst_n = 1'b1;
//         repeat(10) @(posedge clk);

//         // 测试1：十进制155
//         do_one_write(10'd155);

//         // 再测一次：更换成 800 看是否连续可写
//         repeat(50) @(posedge clk);
//         do_one_write(10'd800);

//         #200;
//         $finish;
//     end

// endmodule


`timescale 1ns / 1ps

module tb_ad5270_driver;

    //=====================================================
    // 时钟 / 复位 / 触发
    //=====================================================
    reg         clk;
    reg         rst_n;
    reg         set_req;
    reg [9:0]   res_val;

    //=====================================================
    // DUT输出
    //=====================================================
    wire        set_done;
    wire        spi_sync_n;
    wire        spi_sclk;
    wire        spi_mosi;

    //=====================================================
    // DUT实例化
    // 注意：这里参数要和你当前 ad5270_driver 保持一致
    //=====================================================
    ad5270_driver #(
        .CLK_HZ            (50_000_000),   // 50MHz系统时钟
        .SPI_HZ            (1_000_000),     // SPI 1MHz，方便观察
        .T7_HOLD_CYCLES    (10),            // 最后一位后保持一段时间
        .GAP_CYCLES        (50),            // 两帧之间间隔
        .CTRL_UNLOCK_WORD  (16'h1C02)       // 你当前先用 1C02
    ) dut (
        .clk        (clk),
        .rst_n      (rst_n),
        .set_req    (set_req),
        .res_val    (res_val),
        .set_done   (set_done),
        .spi_sync_n (spi_sync_n),
        .spi_sclk   (spi_sclk),
        .spi_mosi   (spi_mosi)
    );

    //=====================================================
    // 50MHz时钟：20ns周期
    //=====================================================
    initial clk = 1'b0;
    always #10 clk = ~clk;

    //=====================================================
    // 帧采样逻辑
    // 这里按你的要求：下降沿采样 MOSI
    //=====================================================
    reg [15:0] shift_word;
    reg [15:0] frame0;
    reg [15:0] frame1;
    integer    bit_cnt;
    integer    frame_cnt;

    // 每次一帧开始时，清零当前采样
    // 注意：frame_cnt 不清零，因为我们要区分第一帧和第二帧
    always @(negedge spi_sync_n or negedge rst_n) begin
        if (!rst_n) begin
            shift_word = 16'd0;
            bit_cnt    = 0;
        end
        else begin
            shift_word = 16'd0;
            bit_cnt    = 0;
            $display("[%0t] ---- NEW FRAME START ----", $time);
        end
    end

    // 在 SCLK 下降沿采样 MOSI
    always @(negedge spi_sclk) begin
        if (!spi_sync_n && rst_n) begin
            #1; // 避免仿真delta cycle竞争
            shift_word = {shift_word[14:0], spi_mosi};
            bit_cnt    = bit_cnt + 1;

            $display("[%0t] frame=%0d bit=%0d  MOSI=%0b  shift=0x%04h",
                     $time, frame_cnt, bit_cnt-1, spi_mosi, shift_word);

            if (bit_cnt == 16) begin
                if (frame_cnt == 0) begin
                    frame0 = shift_word;
                    $display("[%0t] >>> frame0 captured = 0x%04h", $time, frame0);
                end
                else if (frame_cnt == 1) begin
                    frame1 = shift_word;
                    $display("[%0t] >>> frame1 captured = 0x%04h", $time, frame1);
                end

                frame_cnt = frame_cnt + 1;
            end
        end
    end

    //=====================================================
    // 单次写入任务
    //=====================================================
    task do_one_write;
        input [9:0] code;
        reg   [15:0] exp0;
        reg   [15:0] exp1;
        begin
            exp0 = 16'h1C02;
            exp1 = {2'b00, 4'b0001, code};

            res_val    = code;
            set_req    = 1'b0;

            shift_word = 16'h0000;
            frame0     = 16'h0000;
            frame1     = 16'h0000;
            bit_cnt    = 0;
            frame_cnt  = 0;

            // 给 set_req 一个 1clk 脉冲
            @(posedge clk);
            set_req = 1'b1;
            @(posedge clk);
            set_req = 1'b0;

            // 等待完成脉冲
            @(posedge set_done);
            #100;

            $display("==================================================");
            $display("res_val      = 0x%03h (%0d)", code, code);
            $display("expected0    = 0x%04h", exp0);
            $display("captured0    = 0x%04h", frame0);
            $display("expected1    = 0x%04h", exp1);
            $display("captured1    = 0x%04h", frame1);
            $display("frame_cnt    = %0d", frame_cnt);
            $display("set_done     = %0b", set_done);
            $display("==================================================");

            if (frame0 !== exp0)
                $display("ERROR: frame0 mismatch!");
            else
                $display("PASS: frame0 ok.");

            if (frame1 !== exp1)
                $display("ERROR: frame1 mismatch!");
            else
                $display("PASS: frame1 ok.");

            if (frame_cnt !== 2)
                $display("ERROR: frame count != 2");
            else
                $display("PASS: frame count ok.");
        end
    endtask

    //=====================================================
    // 主仿真过程
    //=====================================================
    initial begin
        $dumpfile("tb_ad5270_driver.vcd");
        $dumpvars(0, tb_ad5270_driver);

        rst_n   = 1'b0;
        set_req = 1'b0;
        res_val = 10'd155;

        repeat(10) @(posedge clk);
        rst_n = 1'b1;
        repeat(10) @(posedge clk);

        // 测试1：十进制155
        do_one_write(10'd155);

        repeat(50) @(posedge clk);

        // 测试2：十进制800
        do_one_write(10'd800);

        repeat(100) @(posedge clk);
        $finish;
    end

endmodule
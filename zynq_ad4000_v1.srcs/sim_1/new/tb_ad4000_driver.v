`timescale 1ns / 1ps

module tb_dual_ad4000();

    reg         clk;
    reg         rst_n;
    
    // ADC1
    wire        adc1_cnv;
    wire        adc1_sck;
    wire        adc1_sdi;
    reg         adc1_sdo;
    wire [15:0] adc1_data;
    
    // ADC2
    wire        adc2_cnv;
    wire        adc2_sck;
    wire        adc2_sdi;
    reg         adc2_sdo;
    wire [15:0] adc2_data;
    
    wire        adc_valid;

    // 例化双路驱动模块
    dual_ad4000_driver u_ad4000 (
        .clk        (clk),
        .rst_n      (rst_n),
        
        .adc1_cnv   (adc1_cnv),
        .adc1_sck   (adc1_sck),
        .adc1_sdi   (adc1_sdi),
        .adc1_sdo   (adc1_sdo),
        
        .adc2_cnv   (adc2_cnv),
        .adc2_sck   (adc2_sck),
        .adc2_sdi   (adc2_sdi),
        .adc2_sdo   (adc2_sdo),
        
        .adc1_data  (adc1_data),
        .adc2_data  (adc2_data),
        .adc_valid  (adc_valid)
    );

    // 产生 50MHz 时钟 (周期 20ns)
    initial begin
        clk = 0;
        forever #10 clk = ~clk;
    end

    // 模拟数据注入：路1跳变(波峰谷), 路2固定发一个特定值测试(例如16'hAAAA)
    reg [15:0] sim_val1 = 16'd33168; // 16'h8190
    reg [15:0] sim_val2 = 16'hAAAA;
    integer i;

    // 模拟 AD4000 硬件行为
    initial begin
        rst_n = 0;
        adc1_sdo = 0;
        adc2_sdo = 0;
        #100;
        rst_n = 1;
        
        forever begin
            @(negedge adc1_cnv); // CNV 拉低的瞬间，AD4000 立即输出 MSB (D15)
            adc1_sdo = sim_val1[15];
            adc2_sdo = sim_val2[15];
            
            // 剩下的 15 个位 (D14 到 D0)，在 SCK 的下降沿切换输出
            for (i = 14; i >= 0; i = i - 1) begin
                @(negedge adc1_sck); 
                adc1_sdo = sim_val1[i];
                adc2_sdo = sim_val2[i];
            end
            
            // 发送完毕，制造动态跳变数据
            if (sim_val1 == 16'd33168)
                sim_val1 = 16'd32368;
            else
                sim_val1 = 16'd33168;
        end
    end

endmodule
// ============================================================================
// File Name   : ad5270_ctrl.v
// Module Name : ad5270_ctrl
// Description : AD5270 数字电位器配置控制器
//
//   从 UDP 解析结果 (cfg_valid / cfg_res_val) 仲裁出 set_req 给 ad5270_driver。
//   实现上电延迟 + 默认值写入 + 命令排队 (pending) 逻辑。
//
//  上电流程 :
//    1. 等待 BOOT_DELAY_CYCLES 个周期
//    2. 写入默认阻值，置 boot_issued
//    3. 此后允许 UDP 配置命令；忙时挂起到 pending
// ============================================================================

module ad5270_ctrl #(
    parameter [23:0] BOOT_DELAY_CYCLES = 24'd1_250_000,
    parameter [9:0]  DEFAULT_RES_VAL   = 10'd10
) (
    input  wire       clk,
    input  wire       rst_n,

    // 来自 UDP 解析器
    input  wire       cfg_valid,
    input  wire [9:0] cfg_res_val,

    // 来自驱动
    input  wire       set_done,

    // 输出给驱动
    output reg        set_req,
    output reg [9:0]  res_val
);

    reg        cmd_busy;
    reg        boot_issued;
    reg [23:0] boot_cnt;

    reg        pending_valid;
    reg [9:0]  pending_res_val;

    always @(posedge clk) begin
        if (!rst_n) begin
            set_req         <= 1'b0;
            res_val         <= DEFAULT_RES_VAL;

            cmd_busy        <= 1'b0;

            boot_issued     <= 1'b0;
            boot_cnt        <= 24'd0;

            pending_valid   <= 1'b0;
            pending_res_val <= DEFAULT_RES_VAL;
        end
        else begin
            set_req <= 1'b0;

            if (set_done)
                cmd_busy <= 1'b0;

            // 上电延迟计数
            if (!boot_issued && boot_cnt < BOOT_DELAY_CYCLES)
                boot_cnt <= boot_cnt + 1'b1;

            if (cfg_valid) begin
                // 忙或尚未完成上电写入 -> 挂起
                if (cmd_busy || !boot_issued) begin
                    pending_valid   <= 1'b1;
                    pending_res_val <= cfg_res_val;
                end
                else begin
                    res_val       <= cfg_res_val;
                    set_req       <= 1'b1;
                    cmd_busy      <= 1'b1;
                    pending_valid <= 1'b0;
                end
            end
            else if (!cmd_busy) begin
                // 上电后首次写入默认值
                if (!boot_issued && boot_cnt >= BOOT_DELAY_CYCLES) begin
                    res_val      <= DEFAULT_RES_VAL;
                    set_req      <= 1'b1;
                    cmd_busy     <= 1'b1;
                    boot_issued  <= 1'b1;
                end
                // 处理挂起的配置命令
                else if (boot_issued && pending_valid) begin
                    res_val       <= pending_res_val;
                    set_req       <= 1'b1;
                    cmd_busy      <= 1'b1;
                    pending_valid <= 1'b0;
                end
            end
        end
    end

endmodule

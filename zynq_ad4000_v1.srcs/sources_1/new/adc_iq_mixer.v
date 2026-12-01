// ============================================================================
// File Name   : adc_iq_mixer.v
// Description : ADC 数字正交混频器
//               400 kS/s 实信号 × NCO(150kHz) 得到复基带 I/Q
//               NCO 相位步进 3/8，对应 8 点查表 (cos / -sin)
// ============================================================================

`timescale 1ns / 1ps

module adc_iq_mixer
(
    input  wire                 clk,
    input  wire                 rst_n,

    input  wire [15:0]          adc_data,
    input  wire                 adc_valid,

    output reg signed [32:0]    i_data,
    output reg signed [32:0]    q_data,

    output reg                  iq_valid,

    output wire [2:0]           debug_phase,
    output wire signed [16:0]   debug_adc_ac
);

    // =========================================================
    // Fs = 400 kHz
    // FLO = 150 kHz
    //
    // 150 / 400 = 3 / 8
    //
    // 每个ADC sample：
    //
    // phase += 3
    //
    // phase:
    //
    // 0 -> 3 -> 6 -> 1 ->
    // 4 -> 7 -> 2 -> 5 -> 0
    //
    // 对应：
    //
    // 0°
    // 135°
    // 270°
    // 45°
    // 180°
    // 315°
    // 90°
    // 225°
    //
    // =========================================================

    reg [2:0] phase_acc;


    // =========================================================
    // Pipeline Stage 1
    // =========================================================

    reg signed [16:0] adc_ac_d;

    reg signed [15:0] cos_d;
    reg signed [15:0] neg_sin_d;

    reg valid_d;


    assign debug_phase =
        phase_acc;

    assign debug_adc_ac =
        adc_ac_d;


    // =========================================================
    // COS LUT
    //
    // Q1.15
    //
    // 1.0      = 32767
    // 0.707107 = 23170
    //
    // index本身：
    //
    // 0 =   0°
    // 1 =  45°
    // 2 =  90°
    // 3 = 135°
    // 4 = 180°
    // 5 = 225°
    // 6 = 270°
    // 7 = 315°
    //
    // =========================================================

    function signed [15:0] cos_lut;

        input [2:0] phase;

        begin

            case (phase)

                3'd0:
                    cos_lut = 16'sd32767;

                3'd1:
                    cos_lut = 16'sd23170;

                3'd2:
                    cos_lut = 16'sd0;

                3'd3:
                    cos_lut = -16'sd23170;

                3'd4:
                    cos_lut = -16'sd32767;

                3'd5:
                    cos_lut = -16'sd23170;

                3'd6:
                    cos_lut = 16'sd0;

                3'd7:
                    cos_lut = 16'sd23170;

                default:
                    cos_lut = 16'sd0;

            endcase

        end

    endfunction


    // =========================================================
    // -SIN LUT
    // =========================================================

    function signed [15:0] neg_sin_lut;

        input [2:0] phase;

        begin

            case (phase)

                3'd0:
                    neg_sin_lut = 16'sd0;

                3'd1:
                    neg_sin_lut = -16'sd23170;

                3'd2:
                    neg_sin_lut = -16'sd32767;

                3'd3:
                    neg_sin_lut = -16'sd23170;

                3'd4:
                    neg_sin_lut = 16'sd0;

                3'd5:
                    neg_sin_lut = 16'sd23170;

                3'd6:
                    neg_sin_lut = 16'sd32767;

                3'd7:
                    neg_sin_lut = 16'sd23170;

                default:
                    neg_sin_lut = 16'sd0;

            endcase

        end

    endfunction


    // =========================================================
    // Stage 1
    //
    // ADC + NCO
    // =========================================================

    always @(posedge clk) 
    begin

        if (!rst_n)
        begin

            phase_acc <=
                3'd0;

            adc_ac_d <=
                17'sd0;

            cos_d <=
                16'sd0;

            neg_sin_d <=
                16'sd0;

            valid_d <=
                1'b0;

        end
        else
        begin

            valid_d <=
                adc_valid;


            if (adc_valid)
            begin

                // ---------------------------------------------
                // ADC:
                //
                // 0       -> 0V
                // 32768   -> 2.048V
                // 65535   -> 4.096V
                //
                // 转成：
                //
                // -32768 ~ +32767
                // ---------------------------------------------

                adc_ac_d <=
                    $signed(
                        {
                            1'b0,
                            adc_data
                        }
                    )
                    -
                    17'sd32768;


                // ---------------------------------------------
                // 保存当前NCO值
                // ---------------------------------------------

                cos_d <=
                    cos_lut(
                        phase_acc
                    );


                neg_sin_d <=
                    neg_sin_lut(
                        phase_acc
                    );


                // ---------------------------------------------
                // NCO phase
                // ---------------------------------------------

                phase_acc <=
                    phase_acc
                    +
                    3'd3;

            end

        end

    end


    // =========================================================
    // Stage 2
    //
    // Mixer
    // =========================================================

    always @(posedge clk) 
    begin

        if (!rst_n)
        begin

            i_data <=
                33'sd0;

            q_data <=
                33'sd0;

            iq_valid <=
                1'b0;

        end
        else
        begin

            iq_valid <=
                valid_d;


            if (valid_d)
            begin

                i_data <=
                    adc_ac_d
                    *
                    cos_d;


                q_data <=
                    adc_ac_d
                    *
                    neg_sin_d;

            end

        end

    end


endmodule
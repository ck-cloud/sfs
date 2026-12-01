# -*- coding: utf-8 -*-
"""
主动声纳测距仿真 Demo（纯标准库，零依赖，参数对齐 FPGA 工程）

完整复现你 FPGA 里的信号处理链：
    sonar_lfm_tx      -> 发射 130~170kHz LFM 实信号
    水声信道          -> 时延 + 衰减 + 噪声
    adc_iq_mixer      -> 数字下变频（实 -> 复基带 I/Q）
    iq_matched_filter -> 复匹配滤波（脉冲压缩）
    sonar_rx_timing   -> 时间戳对齐 -> 测距

运行：python sonar_ranging_demo.py

这个版本刻意按"实信号收发 + 复基带下变频 + 复匹配滤波"的真实声纳流程写，
和你的 FPGA 实现一一对应，方便对照理解。
"""

import math
import random


# ============================================================
# 0. 全局参数（对齐 FPGA 工程）
# ============================================================
FS      = 400_000      # 采样率 400 kS/s
F_START = 130_000      # LFM 起始频率
F_STOP  = 170_000      # LFM 终止频率
F_CENTER= 150_000      # 中心频率（下变频 NCO 频率）
T_PULSE = 0.001        # 脉冲宽度 1 ms
C_SOUND = 1500.0       # 声速 m/s

BANDWIDTH = F_STOP - F_START
N_PULSE   = int(T_PULSE * FS)         # 400 点


# ============================================================
# 1. 发射 LFM 实信号（对应 sonar_lfm_tx）
# ============================================================
def gen_lfm():
    f0 = F_START
    k  = BANDWIDTH / T_PULSE
    s = []
    for n in range(N_PULSE):
        t = n / FS
        phase = 2 * math.pi * (f0 * t + 0.5 * k * t * t)
        s.append(math.cos(phase))
    return s


# ============================================================
# 2. 水声信道：时延 + 衰减 + 噪声
# ============================================================
def apply_channel(s, target_distance):
    tau     = 2.0 * target_distance / C_SOUND
    delay_n = int(round(tau * FS))
    total_n = delay_n + N_PULSE
    atten   = 1.0 / max(target_distance, 0.5)

    rx = [0.0] * total_n
    for n in range(N_PULSE):
        rx[delay_n + n] += s[n] * atten

    noise_std = 0.02 * atten
    for n in range(total_n):
        u1 = random.random()
        u2 = random.random()
        g  = math.sqrt(-2.0 * math.log(u1 + 1e-12)) * math.cos(2 * math.pi * u2)
        rx[n] += g * noise_std

    return rx, delay_n


# ============================================================
# 3. 数字下变频（对应 adc_iq_mixer）
# ============================================================
def iq_downconvert(rx):
    """
    把实信号下变频到复基带。
    NCO = exp(-j*2*pi*F_CENTER*n/Fs)，与实信号相乘，再低通滤波（这里用
    简单的滑动平均近似低通，去除 2*Fc 的高频镜像）。

    输出复信号 I/Q。
    """
    n_samples = len(rx)
    iq = []
    for n in range(n_samples):
        w = 2 * math.pi * F_CENTER * n / FS
        # 与 NCO 相乘（正交下变频）
        i = rx[n] * math.cos(w)
        q = -rx[n] * math.sin(w)
        iq.append(complex(i, q))

    # 简单低通（滑动平均，长度取 4，近似 4 倍抽取前的抗混叠）
    L = 4
    iq_lp = []
    half = L // 2
    for n in range(n_samples):
        acc = 0.0 + 0.0j
        cnt = 0
        for m in range(-half, half + 1):
            idx = n + m
            if 0 <= idx < n_samples:
                acc += iq[idx]
                cnt += 1
        iq_lp.append(acc / cnt)
    return iq_lp


# ============================================================
# 4. 复匹配滤波（对应 iq_matched_filter）
# ============================================================
def gen_lfm_baseband():
    """发射 LFM 的复基带参考（下变频后的理想信号）。"""
    f0 = F_START
    f_lo = F_CENTER
    k  = BANDWIDTH / T_PULSE
    s = []
    for n in range(N_PULSE):
        t = n / FS
        # 基带相位 = 载波相位 - 本振相位
        phase = 2 * math.pi * ((f0 - f_lo) * t + 0.5 * k * t * t)
        s.append(complex(math.cos(phase), math.sin(phase)))
    return s


def matched_filter(iq, ref):
    """复匹配滤波 = 与参考信号共轭反褶做卷积。"""
    h = [x.conjugate() for x in reversed(ref)]
    M = len(h)
    N = len(iq)
    out = [0.0 + 0.0j] * (N - M + 1)
    for i in range(len(out)):
        acc = 0.0 + 0.0j
        for j in range(M):
            acc += iq[i + j] * h[j]
        out[i] = acc
    return out


# ============================================================
# 5. 检测 + 测距
# ============================================================
def detect_and_range(mf_out, fs):
    """
    在匹配滤波输出里找幅度最大点 -> 得到回波时延 -> 换算距离。

    复基带匹配滤波的峰值位置，恰好就等于回波时延的采样点数：
      peak_idx == delay_n
    （因为下变频后的复基带参考信号与回波基带对齐时，卷积峰值落在时延处。）

    因此：距离 = 声速 x (peak_idx / fs) / 2
    """
    mags = [abs(x) for x in mf_out]
    peak_idx = max(range(len(mags)), key=lambda i: mags[i])
    peak_mag = mags[peak_idx]

    delay_n  = peak_idx                 # 峰值位置即回波时延（采样点）
    tau      = delay_n / fs             # 时延 秒
    distance = C_SOUND * tau / 2.0      # 距离 米（往返除 2）
    return delay_n, tau, distance, peak_mag, mags, peak_idx


# ============================================================
# 6. 主流程
# ============================================================
def main():
    random.seed(42)

    print("=" * 62)
    print("主动声纳测距仿真（复现你的 FPGA 信号处理链）")
    print("=" * 62)
    print(f"LFM {F_START/1e3:.0f}~{F_STOP/1e3:.0f} kHz, 脉宽 {T_PULSE*1e3:.0f} ms, "
          f"采样 {FS/1e3:.0f} kS/s")
    print(f"带宽 {BANDWIDTH/1e3:.0f} kHz, 时宽带宽积 {T_PULSE*BANDWIDTH:.0f}, "
          f"理论分辨率 {C_SOUND/BANDWIDTH/2*1e2:.1f} cm")
    print()

    TRUE_DIST = 12.0

    print(f"[1] 目标真实距离 = {TRUE_DIST} m")
    s = gen_lfm()
    print(f"    sonar_lfm_tx 发射 {len(s)} 点 LFM 实信号")

    rx, delay_n_true = apply_channel(s, TRUE_DIST)
    print(f"[2] 水声信道：往返时延 = {delay_n_true} 采样点 "
          f"({delay_n_true/FS*1e6:.0f} us)")

    iq = iq_downconvert(rx)
    print(f"[3] adc_iq_mixer 下变频 -> 复基带 I/Q，{len(iq)} 点")

    ref = gen_lfm_baseband()
    mf = matched_filter(iq, ref)
    print(f"[4] iq_matched_filter 复匹配滤波 -> {len(mf)} 点")

    delay_n, tau, distance, peak_mag, mags, peak_idx = detect_and_range(mf, FS)
    print(f"[5] 检测峰值 @ {peak_idx}，回波时延 {delay_n} 采样点 "
          f"({tau*1e6:.0f} us)")

    print()
    print("-" * 62)
    print("测距结果")
    print("-" * 62)
    print(f"真实距离 : {TRUE_DIST:.2f} m")
    print(f"测量距离 : {distance:.2f} m")
    err = abs(distance - TRUE_DIST)
    print(f"误差     : {err:.3f} m ({err/TRUE_DIST*100:.2f}%)")

    noise_floor = sum(mags) / len(mags)
    print()
    print("脉冲压缩：")
    print(f"峰值 {peak_mag:.0f} vs 噪声底 {noise_floor:.2f}，"
          f"约 {20*math.log10(peak_mag/max(noise_floor,1e-12)):.0f} dB 增益")

    print()
    print("-" * 62)
    print("匹配滤波 |幅度| 波形（应看到单一尖峰）：")
    print("-" * 62)
    lo = max(0, peak_idx - 40)
    hi = min(len(mags), peak_idx + 60)
    peak_disp = max(mags[lo:hi])
    for i in range(lo, hi, 1):
        bar = int(mags[i] / peak_disp * 40)
        mark = " <-- 峰值" if i == peak_idx else ""
        print(f"{i:5d} |" + "#" * bar + mark)

    print()
    print("说明：")
    print(" - sonar_lfm_tx 发射 1ms LFM 实信号")
    print(" - 水声信道引入时延/衰减/噪声")
    print(" - adc_iq_mixer 下变频到复基带（I/Q）")
    print(" - iq_matched_filter 复匹配滤波 -> 脉冲压缩成尖峰")
    print(" - 尖峰位置 -> 时延 -> 距离 = 声速 x 时延 / 2")
    print("   每个环节对应你 FPGA 里的一个模块")


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
AD4000 turbo mode 时序核算工具
==============================

用途：在不装 Vivado 的情况下，用纯算术验证 ad4000_driver.v 的 turbo 路径
      是否满足 AD4000 手册 (Rev.F) 的全部时序约束，并打印每个约束的余量。

设计前提（与 ad4000_driver.v 中的参数一一对应）：
    sys_clk   = 50 MHz   （CNV 节奏 / sample_period 单位）
    clk_fast  = 200 MHz  （SCK 生成 + SDO 采样）
    SCK       = 100 MHz  （由 clk_fast 每拍翻转一次）

注意 SCK = 100 MHz 只在 AD4000 的 VIO > 2.7V 时合法（t_SCK max = 9.8 ns）。
若你的板子 VIO = 1.8V，t_SCK max = 12.3 ns，必须改用 FAST_DIV=4 (SCK=50MHz)。
脚本会用 --vio 参数自动判断。

运行：
    python3 tools/ad4000_timing_check.py
    python3 tools/ad4000_timing_check.py --vio 1.8 --fast-div 4
"""

import argparse

# ---- AD4000 手册 Rev.F 关键时序（ns）----------------------------------------
T_CONV_MAX      = 320.0   # CNV↑ 到数据可用
T_QUIET1_MIN    = 190.0   # CNV↑ 到首个 SCK 有效沿
T_QUIET2_MIN    = 60.0    # 末个 SCK↓ 到下次 CNV↑
T_EN_MAX        = 10.0    # CNV↓ 到 D15 有效
T_DSDO_MAX      = 7.5     # SCK↓ 到数据有效（VIO > 2.7V）
T_HSDO_MIN      = 1.5     # SCK↓ 到数据失效
T_SCNVSCK_MIN   = 6.0     # CNV↓ 到 SCK 有效沿
T_SCK_MIN_27    = 9.8     # SCK 周期下限，VIO > 2.7V
T_SCK_MIN_17    = 12.3    # SCK 周期下限，VIO > 1.7V
T_CYC_MIN_2MSPS = 500.0   # 2 MSPS 的周期预算

# ---- 本设计的固定结构参数 ---------------------------------------------------
SYS_HZ    = 50_000_000
FAST_HZ   = 200_000_000
FAST_NS   = 1e9 / FAST_HZ          # 5.0 ns / clk_fast 周期

# turbo 帧内各事件的 clk_fast 拍号（与 ad4000_driver.v 完全一致）
C_CNV_RISE   = 0
C_CNV_FALL   = 40     # = 200 ns，满足 t_QUIET1 >= 190 ns
C_SCK_FIRST  = 44     # = 220 ns after CNV↑，即 CNV↓ 后 20 ns >= t_EN 10 ns
C_SCK_LAST   = C_SCK_FIRST + 2 * 16 - 1   # 末个 SCK↓
C_QUIET2_END = 100    # 下一个 CNV↑（sample_period=25 -> 500 ns）
BITS         = 16


def ns(cycles):
    return cycles * FAST_NS


def check(ok, name, got, limit, margin):
    flag = "OK  " if ok else "FAIL"
    print(f"  [{flag}] {name:<42s} 实测 {got:7.1f} ns   要求 {limit:7.1f} ns   "
          f"余量 {margin:+7.1f} ns")
    return ok


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--vio", type=float, default=3.3, help="AD4000 VIO 电压 (V)")
    ap.add_argument("--fast-div", type=int, default=2,
                    help="SCK = clk_fast / fast_div，默认 2 -> 100 MHz")
    ap.add_argument("--period", type=int, default=25,
                    help="sample_period（sys_clk 周期数），默认 25 -> 2 MSPS")
    ap.add_argument("--idelay-tap-ps", type=float, default=78.0,
                    help="IDELAYE2 每 tap 延时（200MHz refclk 时约 78 ps）")
    args = ap.parse_args()

    sck_ns = FAST_NS * args.fast_div
    t_cyc_ns = args.period * (1e9 / SYS_HZ)

    print("=" * 78)
    print("AD4000 turbo mode 时序核算")
    print("=" * 78)
    print(f"  sys_clk        = {SYS_HZ/1e6:.1f} MHz  ({1e9/SYS_HZ:.1f} ns/拍)")
    print(f"  clk_fast       = {FAST_HZ/1e6:.1f} MHz  ({FAST_NS:.1f} ns/拍)")
    print(f"  SCK            = {1e9/sck_ns/1e6:.1f} MHz  (周期 {sck_ns:.2f} ns)")
    print(f"  sample_period  = {args.period}  ->  t_CYC = {t_cyc_ns:.1f} ns "
          f"= {SYS_HZ/args.period/1e3:.1f} kS/s")
    print(f"  VIO            = {args.vio} V")
    print()

    all_ok = True

    # ---- 1. 采样率是否达标 ----
    print("[1] 采样率目标")
    fs = SYS_HZ / args.period
    all_ok &= check(fs >= 2e6 - 1, "采样率 >= 2 MSPS", fs / 1e3,
                    2000.0, (fs - 2e6) / 1e3)
    all_ok &= check(t_cyc_ns >= T_CYC_MIN_2MSPS, "t_CYC >= 2MSPS 预算",
                    t_cyc_ns, T_CYC_MIN_2MSPS, t_cyc_ns - T_CYC_MIN_2MSPS)
    print()

    # ---- 2. SCK 周期合法性 ----
    print("[2] SCK 周期合法性")
    sck_min = T_SCK_MIN_27 if args.vio > 2.7 else T_SCK_MIN_17
    all_ok &= check(sck_ns >= sck_min,
                    f"t_SCK >= {sck_min} ns (VIO={args.vio}V)", sck_ns, sck_min,
                    sck_ns - sck_min)
    print()

    # ---- 3. 帧内时序 ----
    print("[3] turbo 帧内时序（CNV↑ 为 0 时刻）")
    t_quiet1 = ns(C_CNV_FALL - C_CNV_RISE)
    all_ok &= check(t_quiet1 >= T_QUIET1_MIN, "t_QUIET1 (CNV↑ -> CNV↓)",
                    t_quiet1, T_QUIET1_MIN, t_quiet1 - T_QUIET1_MIN)

    t_cnv_sck = ns(C_SCK_FIRST - C_CNV_FALL)
    all_ok &= check(t_cnv_sck >= T_SCNVSCK_MIN, "t_SCNVSCK (CNV↓ -> SCK有效沿)",
                    t_cnv_sck, T_SCNVSCK_MIN, t_cnv_sck - T_SCNVSCK_MIN)

    t_en = ns(C_SCK_FIRST - C_CNV_FALL)
    all_ok &= check(t_en >= T_EN_MAX, "t_EN (CNV↓ -> D15 有效)",
                    t_en, T_EN_MAX, t_en - T_EN_MAX)

    t_quiet2 = ns(C_QUIET2_END - C_SCK_LAST)
    all_ok &= check(t_quiet2 >= T_QUIET2_MIN, "t_QUIET2 (末个SCK↓ -> 下次CNV↑)",
                    t_quiet2, T_QUIET2_MIN, t_quiet2 - T_QUIET2_MIN)

    t_read = ns(C_SCK_LAST - C_SCK_FIRST)
    print(f"        16 bit 读出耗时 = {t_read:.1f} ns "
          f"({BITS} bit @ {1e9/sck_ns/1e6:.1f} MHz)")
    print()

    # ---- 4. SDO 采样窗口 ----
    print("[4] SDO 采样窗口（最关键，也是需要上板校准的部分）")
    # 数据在 SCK↓ 后 t_DSDO_max 有效，到下一个 SCK↓ 后 t_HSDO_min 失效
    win_start = T_DSDO_MAX
    win_end = sck_ns + T_HSDO_MIN
    win_center = (win_start + win_end) / 2.0
    print(f"        数据有效窗口 = [SCK↓ + {win_start:.1f}, "
          f"SCK↓ + {win_end:.1f}] ns    宽度 {win_end - win_start:.1f} ns")
    print(f"        窗口中心       = SCK↓ + {win_center:.1f} ns")

    # 本设计：SDO 经 FAST_SDO_DELAY 拍延时后，在 SCK↓ 那一拍采样
    for delay in (1, 2, 3):
        samp = delay * FAST_NS
        if samp < win_start:
            state = "踩空（数据尚未有效）"
        elif samp > win_end:
            state = "越界（数据已失效）"
        else:
            state = "窗口内"
        m_before = samp - win_start
        m_after = win_end - samp
        print(f"        延时 {delay} 拍 = {samp:5.1f} ns -> {state:<22s}"
              f" 前余量 {m_before:+6.1f}  后余量 {m_after:+6.1f}")

    # 选最接近窗口中心的整数拍
    best_k = min((1, 2, 3), key=lambda k: abs(k * FAST_NS - win_center))
    samp_ns = best_k * FAST_NS
    offset_needed = win_center - samp_ns
    taps = offset_needed / (args.idelay_tap_ps / 1000.0)
    print()
    print(f"        选定时延       = {best_k} 拍 ({samp_ns:.1f} ns)")
    print(f"        为居中还需位移 = {offset_needed:+.2f} ns "
          f"= {taps:+.1f} 个 IDELAY tap ({args.idelay_tap_ps} ps/tap)")
    idelay_ok = 0 <= taps <= 31
    print(f"        IDELAY 量程   = 0..31 tap = 0..{31*args.idelay_tap_ps:.0f} ps  "
          f"-> {'量程内 OK' if idelay_ok else '超出量程，需换采样相位！'}")
    print()

    # ---- 5. 带宽与抗混叠 ----
    print("[5] 数据通路与抗混叠（RAW @ 2 MSPS）")
    pps = fs / 256
    wire_bytes = 1036 + 14 + 20 + 8 + 4 + 20
    mbps = pps * wire_bytes * 8 / 1e6
    print(f"        UDP 包速率     = {pps:.1f} pkt/s (间隔 {1e6/pps:.1f} us)")
    print(f"        线上带宽       = {mbps:.1f} Mbps ({mbps/1000*100:.1f}% of 1Gbps)")
    print(f"        调度器 COOLDOWN= 12500 @125MHz = 100.0 us, "
          f"加发包 8.8 us = 108.8 us -> 余量 "
          f"{128.0/108.8*100-100:+.1f}%")
    print()
    fc, bw = 900e3, 40e3
    print(f"        900kHz +/-20kHz 带通：通带 {fc-bw/2:.0f}~{fc+bw/2:.0f} Hz")
    print(f"        混叠危险区     = {fs-(fc+bw/2):.0f}~{fs-(fc-bw/2):.0f} Hz")
    print(f"        过渡带宽度     = {fs-(fc+bw/2)-(fc+bw/2):.0f} Hz  <- 需要陡峭模拟滤波")
    print()

    print("=" * 78)
    print("结论：" + ("全部时序约束满足 ✓" if all_ok else "存在不满足的约束 ✗，见上面 FAIL 行"))
    print("=" * 78)
    return 0 if all_ok else 1


if __name__ == "__main__":
    raise SystemExit(main())

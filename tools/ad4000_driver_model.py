#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
ad4000_driver.v turbo 路径逐拍行为模型
=====================================

按 Verilog 非阻塞赋值语义（本拍读旧值、拍末统一更新）逐拍复现 RTL，
输出 CNV / SCK / SDI 波形，并用 AD4000 手册约束核对。

本脚本的 parameter 必须与 ad4000_driver.v 保持一致；
tools/ad4000_timing_check.py 是纯算术版，两者互为交叉验证。

运行：
    python3 tools/ad4000_driver_model.py
    python3 tools/ad4000_driver_model.py --period 50   # 1 MSPS
"""

import argparse
import sys

FAST_NS = 5.0     # clk_fast = 200 MHz
RATIO   = 4       # FAST_HZ / CLK_HZ = 200/50

# ---- 与 RTL parameter 一致 ----
C_CNV_FALL  = 40
C_SCK_START = 46
C_BITS      = 16
C_BOOT      = 12        # 模型里缩短（RTL 默认 500_000）
C_CFG_HOLD  = 40
CFG_WORD    = 0x1402

C_SCK_FALL_LAST = C_SCK_START + 2 * (C_BITS - 1) + 1   # 77
C_LAST_SAMPLE   = C_SCK_FALL_LAST + 2                  # 79

T_BOOT, T_CFG, T_CHOLD, T_STEADY = 0, 1, 2, 3

# ---- AD4000 手册约束 (ns) ----
T_QUIET1_MIN = 190.0
T_QUIET2_MIN = 60.0
T_EN_MAX     = 10.0
T_SCNVSCK_MIN= 6.0
T_SCK_MIN_27 = 9.8
T_DSDO_MAX   = 7.5
T_HSDO_MIN   = 1.5


class Model:
    """逐拍复现 ad4000_driver.v 的 turbo 分支"""

    def __init__(self, period=25):
        self.frame_cycles = period * RATIO
        self.st = T_BOOT
        self.t_cnt = 0
        self.boot_cnt = 0
        self.cfg_cnt = 0
        self.shift1 = 0
        self.shift2 = 0
        self.cfg_done = False
        # 输出寄存器
        self.cnv = 0
        self.sck = 0
        self.sdi = 1
        # 观测
        self.trace = []
        self.valid_edges = []
        self.out_data = []

    def step(self, t):
        st = self.st
        # 组合译码（用旧值 t_cnt）
        in_frame = (st == T_STEADY) and (self.t_cnt < self.frame_cycles)
        n_cnv_c  = 1 if (in_frame and self.t_cnt < C_CNV_FALL) else 0
        sck_win  = in_frame and (C_SCK_START <= self.t_cnt <= C_SCK_FALL_LAST)
        n_sck_c  = 1 if (sck_win and (self.t_cnt & 1) == 0) else 0
        n_samp   = (in_frame and (self.t_cnt & 1) == 1
                    and C_SCK_START + 3 <= self.t_cnt <= C_LAST_SAMPLE)

        n_cnv, n_sck, n_sdi = self.cnv, self.sck, self.sdi
        n_st, n_tcnt, n_boot, n_cfg = st, self.t_cnt, self.boot_cnt, self.cfg_cnt
        n_shift = self.shift1
        valid = False

        if st == T_BOOT:
            n_sdi, n_cnv, n_sck = 1, 0, 0
            if self.boot_cnt >= C_BOOT:
                n_boot, n_cfg, n_st = 0, 0, T_CFG
            else:
                n_boot = self.boot_cnt + 1

        elif st == T_CFG:
            n_cnv = 0
            if self.cfg_cnt < C_BITS:
                n_sdi = (CFG_WORD >> (C_BITS - 1 - self.cfg_cnt)) & 1
                n_sck = 0 if (self.cfg_cnt & 1) else 1
                n_cfg = self.cfg_cnt + 1
            else:
                n_sck, n_sdi = 0, 1
                n_cfg, n_st = 0, T_CHOLD

        elif st == T_CHOLD:
            n_sdi, n_sck = 1, 0
            if self.t_cnt >= C_CFG_HOLD:
                n_tcnt, n_st = 0, T_STEADY
                self.cfg_done = True
            else:
                n_tcnt = self.t_cnt + 1

        elif st == T_STEADY:
            n_sdi = 1
            n_cnv = n_cnv_c
            n_sck = n_sck_c
            if n_samp:
                n_shift = ((self.shift1 << 1) | 1) & 0xFFFF
            if self.t_cnt >= self.frame_cycles - 1:
                n_tcnt = 0
                valid = True
                self.out_data.append(self.shift1)
                self.valid_edges.append(t)
            else:
                n_tcnt = self.t_cnt + 1

        self.trace.append((t, n_cnv, n_sck, n_sdi, st, self.t_cnt))
        self.cnv, self.sck, self.sdi = n_cnv, n_sck, n_sdi
        self.st, self.t_cnt, self.boot_cnt, self.cfg_cnt = n_st, n_tcnt, n_boot, n_cfg
        self.shift1 = n_shift
        return valid

    def run(self, n_frames=5, max_cycles=100000):
        t = 0.0
        while len(self.valid_edges) < n_frames and t < max_cycles * FAST_NS:
            self.step(t)
            t += FAST_NS
        return t


def find_frames(m):
    """按 t_cnt==0 且状态为 STEADY 切帧"""
    frames = []
    cur = None
    for (t, cnv, sck, sdi, st, cnt) in m.trace:
        if st == T_STEADY and cnt == 0:
            if cur:
                frames.append(cur)
            cur = {'start': t, 'rows': []}
        if cur is not None:
            cur['rows'].append((t, cnv, sck, sdi, cnt))
    if cur:
        frames.append(cur)
    return frames


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--period", type=int, default=25)
    args = ap.parse_args()

    print("=" * 76)
    print("ad4000_driver.v turbo 路径 —— 逐拍模型验证")
    print("=" * 76)
    m = Model(period=args.period)
    total = m.run(n_frames=5)
    frames = find_frames(m)
    print(f"仿真 {total:.0f} ns / {len(m.trace)} 拍，采样 {len(m.valid_edges)} 次，"
          f"配置写入={m.cfg_done}")
    print()

    ok = True
    need = [round(args.period * 20.0 * i, 1) for i in range(1, 6)]

    # ---------- 采样率 ----------
    print("[1] 采样率")
    if len(m.valid_edges) >= 2:
        gaps = [m.valid_edges[i+1] - m.valid_edges[i]
                for i in range(len(m.valid_edges) - 1)]
        steady = gaps[-1]
        fs = 1e9 / steady
        good = abs(steady - args.period * 20.0) < 1e-6
        print(f"  采样间隔序列 : {[f'{g:.0f}' for g in gaps]} ns")
        print(f"  稳态 t_CYC   : {steady:.0f} ns -> {fs/1e3:.1f} kS/s   "
              f"{'OK' if good else 'FAIL'}")
        ok &= good
    print()

    # ---------- 逐帧时序 ----------
    print("[2] 帧内时序（取稳态帧，CNV↑ 为 0 时刻）")
    for idx, f in enumerate(frames[-2:], 1):
        rows = f['rows']
        t0 = f['start']
        # 找事件
        cnv_rise = [t for (t, c, s, d, k) in rows if c == 1]
        cnv_fall = [t for (t, c, s, d, k) in rows if c == 0 and t > t0]
        sck_rise = [t for (t, c, s, d, k) in rows if s == 1]
        sck_all  = [(t, s) for (t, c, s, d, k) in rows]
        sck_fall = []
        prev = sck_all[0][1] if sck_all else 0
        for (t, s) in sck_all:
            if prev == 1 and s == 0:
                sck_fall.append(t)
            prev = s

        if not cnv_rise or not cnv_fall:
            print(f"  帧{idx}: 缺 CNV 事件 FAIL")
            ok = False
            continue

        t_cr = cnv_rise[0]
        t_cf = cnv_fall[0]
        print(f"  帧{idx}: t0={t0:.0f}ns  CNV↑={t_cr:.0f}  CNV↓={t_cf:.0f}  "
              f"SCK↑ 数={len(sck_rise)}  SCK↓ 数={len(sck_fall)}")

        q1 = t_cf - t_cr
        c1 = q1 >= T_QUIET1_MIN
        print(f"        t_QUIET1        = {q1:6.1f} ns  >= {T_QUIET1_MIN:.0f}"
              f"   余量 {q1-T_QUIET1_MIN:+6.1f}  {'OK' if c1 else 'FAIL'}")

        if sck_rise:
            ts = sck_rise[0] - t_cr
            c2 = ts >= T_QUIET1_MIN
            print(f"        CNV↑→首SCK↑     = {ts:6.1f} ns  >= {T_QUIET1_MIN:.0f}"
                  f"   余量 {ts-T_QUIET1_MIN:+6.1f}  {'OK' if c2 else 'FAIL'}")
            gap = sck_rise[0] - t_cf
            c3 = gap >= T_EN_MAX and gap >= T_SCNVSCK_MIN
            print(f"        CNV↓→首SCK↑     = {gap:6.1f} ns  >= {max(T_EN_MAX,T_SCNVSCK_MIN):.0f}"
                  f"   余量 {gap-max(T_EN_MAX,T_SCNVSCK_MIN):+6.1f}  {'OK' if c3 else 'FAIL'}")
            c4 = len(sck_rise) == C_BITS
            print(f"        SCK 上升沿数    = {len(sck_rise):6d}     == {C_BITS}"
                  f"                    {'OK' if c4 else 'FAIL'}")
            ok &= c1 and c2 and c3 and c4
        else:
            print("        未观测到 SCK  FAIL")
            ok = False

        if sck_fall and sck_rise:
            # SCK 周期
            per = sck_rise[1] - sck_rise[0] if len(sck_rise) > 1 else 0
            c5 = per >= T_SCK_MIN_27
            print(f"        t_SCK 周期      = {per:6.1f} ns  >= {T_SCK_MIN_27}"
                  f"   余量 {per-T_SCK_MIN_27:+6.1f}  {'OK' if c5 else 'FAIL'}")
            # t_QUIET2：本帧末个 SCK↓ 到下一帧 CNV↑
            if idx == len(frames[-2:]) and len(frames) >= 2:
                nxt = None
                for (t, c, s, d, st, k) in m.trace:
                    if t > sck_fall[-1] and c == 1:
                        nxt = t
                        break
                if nxt:
                    q2 = nxt - sck_fall[-1]
                    c6 = q2 >= T_QUIET2_MIN
                    print(f"        t_QUIET2        = {q2:6.1f} ns  >= {T_QUIET2_MIN:.0f}"
                          f"   余量 {q2-T_QUIET2_MIN:+6.1f}  {'OK' if c6 else 'FAIL'}")
                    ok &= c5 and c6
            else:
                ok &= c5
    print()

    # ---------- SDO 采样窗口 ----------
    print("[3] SDO 采样窗口（每 bit 独立核算）")
    worst_pre = 1e9
    worst_post = 1e9
    for k in range(C_BITS):
        f_cyc = C_SCK_START + 2 * k + 1
        s_cyc = f_cyc + 2
        delay = (s_cyc - f_cyc) * FAST_NS
        pre = delay - T_DSDO_MAX
        post = (10.0 + T_HSDO_MIN) - delay
        worst_pre = min(worst_pre, pre)
        worst_post = min(worst_post, post)
    print(f"  采样点固定 = SCK↓ + {2*FAST_NS:.0f} ns")
    print(f"  数据有效窗 = [SCK↓+{T_DSDO_MAX}, SCK↓+{10.0+T_HSDO_MIN}] ns")
    print(f"  最差前余量 = {worst_pre:+.1f} ns   最差后余量 = {worst_post:+.1f} ns   "
          f"{'OK' if worst_pre > 0 and worst_post > 0 else 'FAIL'}")
    ok &= (worst_pre > 0 and worst_post > 0)
    print()

    # ---------- 数据通路 ----------
    print("[4] 数据通路")
    print(f"  采样值（模型 SDO 恒 1）: {[hex(d) for d in m.out_data[:4]]}")
    d_ok = all(d == 0xFFFF for d in m.out_data)
    print(f"  全部 = 0xFFFF          : {'OK' if d_ok else 'FAIL'}")
    ok &= d_ok
    print()

    print("=" * 76)
    print("结论：" + ("turbo 状态机符合 AD4000 手册时序约束 ✓" if ok
                    else "存在不合格项 ✗ 见上面 FAIL"))
    print("=" * 76)
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())

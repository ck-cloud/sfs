"""
sonar_lfm_tx 逐时钟行为模型
============================
按 RTL 的寄存器语义（非阻塞赋值：本拍用旧值、拍末统一更新）逐拍复现，
用于验证波形首尾、扫频斜率、死区宽度。new / old 两版可对比。

运行：python lfm_sim.py
"""

CLK_MHZ = 50
SYS_HZ = 50_000_000


def _edge_times(p, n, sig):
    """提取信号上升沿时刻（单位：clk）"""
    out = []
    prev = 0
    for i in range(len(sig)):
        if sig[i] == 1 and prev == 0:
            out.append(i)
        prev = sig[i]
    return out


def sim_new(fcw_start=11166915, fcw_stop=14602889, step_q8=17592,
            pulse_us=1000, prt_us=20000, dead_clk=10, n_cycles=110_000):
    fcw_start_r, fcw_stop_r, step_q8_r = fcw_start, fcw_stop, step_q8
    pulse_us_r, prt_us_r, dead_clk_r = pulse_us, prt_us, dead_clk

    pulse_cycles = pulse_us_r * CLK_MHZ
    prt_cycles = prt_us_r * CLK_MHZ
    prt_eff = prt_cycles if prt_cycles > pulse_cycles + 64 else pulse_cycles + 64
    stop_eff = fcw_stop_r if fcw_stop_r > fcw_start_r else fcw_start_r
    dead = min(dead_clk_r, 255)
    dead_last = dead - 1 if dead > 0 else 0
    step_int = step_q8_r >> 8
    step_fra = step_q8_r & 0xFF

    phase_acc = 0
    fcw = 0
    frac_acc = 0
    phase_msb_d = 0
    frame_cnt = 0
    tx_active = 0
    tx_start = 0
    cur = 0
    want = 0
    dead_cnt = 0
    tx_p = 0
    tx_n = 0

    tr_p, tr_n, tr_act, tr_fcw = [], [], [], []

    for _ in range(n_cycles):
        # ---- 用旧值算组合量 ----
        carrier = (phase_acc >> 31) & 1
        phase_edge = 1 if carrier != phase_msb_d else 0
        pulse_timeout = frame_cnt >= pulse_cycles
        pulse_end = (pulse_timeout and phase_edge) or (frame_cnt >= prt_eff - 2)

        # ---- 输出级 next（用旧的 cur/want/dead_cnt）----
        n_p, n_n, n_cur, n_dead_cnt = tx_p, tx_n, cur, dead_cnt
        n_want = 0 if not tx_active else (1 if carrier else 2)

        if cur == want:
            n_dead_cnt = 0
        elif cur != 0:
            n_p, n_n, n_cur, n_dead_cnt = 0, 0, 0, 0
        else:
            if dead_cnt >= dead_last:
                n_cur = want
                n_p = 1 if want == 1 else 0
                n_n = 1 if want == 2 else 0
                n_dead_cnt = 0
            else:
                n_dead_cnt = dead_cnt + 1

        # ---- 帧定时 next ----
        n_frame = 0 if frame_cnt >= prt_eff - 1 else frame_cnt + 1
        n_act, n_start = tx_active, 0
        if frame_cnt == 0:
            n_act, n_start = 1, 1
        elif pulse_end:
            n_act = 0

        # ---- DDS next ----
        frac_sum = step_fra + frac_acc
        fcw_inc = step_int + (1 if frac_sum >= 256 else 0)
        fcw_next = fcw + fcw_inc

        if not tx_active:
            n_phase, n_fcw, n_frac = 0, fcw_start_r, 0
        else:
            n_phase = (phase_acc + fcw) & 0xFFFFFFFF
            n_frac = frac_sum & 0xFF
            n_fcw = fcw_next if fcw_next < stop_eff else stop_eff

        # ---- 统一更新 ----
        phase_msb_d = carrier
        phase_acc, fcw, frac_acc = n_phase, n_fcw, n_frac
        frame_cnt, tx_active, tx_start = n_frame, n_act, n_start
        cur, want, dead_cnt = n_cur, n_want, n_dead_cnt
        tx_p, tx_n = n_p, n_n

        tr_p.append(tx_p)
        tr_n.append(tx_n)
        tr_act.append(tx_active)
        tr_fcw.append(fcw)

    return tr_p, tr_n, tr_act, tr_fcw


def sim_old(n_cycles=110_000):
    """旧版 sonar_lfm_tx 的行为复现，用于对比。"""
    PULSE, PRT, DEAD = 50_000, 1_000_000, 10
    FCW_START, FCW_STOP, FCW_STEP = 11166915, 14602889, 69

    frame_cnt = 0
    tx_active = 0
    phase_acc = 0
    fcw = FCW_START
    tx_p = tx_n = 0
    carrier_d = 0
    dead_active = 0
    target_side = 0
    dead_cnt = 0

    tr_p, tr_n, tr_act = [], [], []

    for _ in range(n_cycles):
        carrier_raw = 1 if (tx_active and ((phase_acc >> 31) & 1)) else 0

        # 帧定时
        n_frame = 0 if frame_cnt == PRT - 1 else frame_cnt + 1
        n_act = tx_active
        if frame_cnt == 0:
            n_act = 1
        elif frame_cnt == PULSE:
            n_act = 0

        # DDS
        if not tx_active:
            n_phase, n_fcw = 0, FCW_START
        else:
            n_phase = (phase_acc + fcw) & 0xFFFFFFFF
            n_fcw = fcw + FCW_STEP if fcw < FCW_STOP else fcw

        # 输出级（边沿检测 + target_side）
        n_p, n_n = tx_p, tx_n
        n_dead_active, n_target, n_dead_cnt = dead_active, target_side, dead_cnt

        if not tx_active:
            n_p, n_n, n_dead_active, n_dead_cnt = 0, 0, 0, 0
        elif carrier_raw != carrier_d:
            n_p, n_n = 0, 0
            n_target, n_dead_active, n_dead_cnt = carrier_raw, 1, 0
        elif dead_active:
            if dead_cnt == DEAD - 1:
                n_dead_active, n_dead_cnt = 0, 0
                if target_side:
                    n_p, n_n = 1, 0
                else:
                    n_p, n_n = 0, 1
            else:
                n_dead_cnt = dead_cnt + 1

        carrier_d = carrier_raw
        frame_cnt, tx_active = n_frame, n_act
        phase_acc, fcw = n_phase, n_fcw
        tx_p, tx_n = n_p, n_n
        dead_active, target_side, dead_cnt = n_dead_active, n_target, n_dead_cnt

        tr_p.append(tx_p)
        tr_n.append(tx_n)
        tr_act.append(tx_active)

    return tr_p, tr_n, tr_act, None


def report(name, tr_p, tr_n, tr_act, tr_fcw):
    n = len(tr_p)
    rises = _edge_times(0, n, tr_p)

    # 脉宽
    act_rise = next(i for i in range(n) if tr_act[i] == 1)
    act_fall = next(i for i in range(act_rise, n) if tr_act[i] == 0)
    width_us = (act_fall - act_rise) / CLK_MHZ

    # 首尾电平
    first_rise = rises[0] if rises else -1
    last_rise = rises[-1] if rises else -1
    tail_gap = (act_fall - last_rise) / CLK_MHZ

    # 频率
    def freq(a, b):
        return CLK_MHZ * 1e6 / (b - a)

    print(f"\n===== {name} =====")
    print(f"  脉宽 (tx_active)      : {width_us:.4f} us")
    print(f"  首个 tx_p 上升沿      : {first_rise/CLK_MHZ:.3f} us  (相对 tx_active 起点 +{(first_rise-act_rise)/CLK_MHZ:.3f} us)")
    print(f"  起始前 4 个周期频率   : ", end="")
    print(", ".join(f"{freq(rises[i-1], rises[i])/1e3:.2f}k" for i in range(1, 5)))
    print(f"  结束前 4 个周期频率   : ", end="")
    print(", ".join(f"{freq(rises[i-1], rises[i])/1e3:.2f}k" for i in range(len(rises)-4, len(rises))))
    print(f"  末个上升沿到脉宽结束  : {tail_gap:.3f} us")
    print(f"  结束时刻 tx_p/tx_n    : {tr_p[act_fall]}/{tr_n[act_fall]}")

    # 死区
    lows, run = [], 0
    for i in range(n):
        if tr_act[i] and tr_p[i] == 0 and tr_n[i] == 0:
            run += 1
        else:
            if run:
                lows.append(run)
            run = 0
    if lows:
        print(f"  死区（双低）时长      : min={min(lows)} max={max(lows)} clk"
              f"  ({min(lows)*20}~{max(lows)*20} ns)")

    # 起始 12 us 的电平序列
    seg = "".join("P" if tr_p[i] else ("N" if tr_n[i] else ".") for i in range(act_rise, act_rise + 600))
    print(f"  起始 12 us 电平       : {seg}")
    seg2 = "".join("P" if tr_p[i] else ("N" if tr_n[i] else ".") for i in range(act_fall - 600, act_fall))
    print(f"  结束前 12 us 电平     : {seg2}")


if __name__ == "__main__":
    tr_p, tr_n, tr_act, tr_fcw = sim_new()
    report("NEW  sonar_lfm_tx (130->170kHz)", tr_p, tr_n, tr_act, tr_fcw)

    op, on, oa, _ = sim_old()
    report("OLD  sonar_lfm_tx", op, on, oa, None)

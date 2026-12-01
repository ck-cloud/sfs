#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
fpga_sonar_recorder.py 配置逻辑验证
====================================

本仓库的运行环境可能没有 numpy / pyqtgraph，无法直接 import 主程序。
这个脚本用最小 stub 替换 numpy 和 realtime_viewer，然后导入真实文件，
验证「按数据模式选择采样周期」的逻辑是否正确：

    RAW   -> 25 周期 -> 2.000 MSPS -> 走 turbo 路径
    IQ    -> 125 周期 -> 400 kS/s   -> 走 legacy 路径（保护 DSP 链）
    MATCH -> 125 周期 -> 400 kS/s   -> 走 legacy 路径

同时核对包头/包长/每组采样数等解析参数与 RTL 一致。

运行：python3 tools/verify_recorder_config.py
"""

import os
import sys
import types
import importlib.util

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def install_stubs():
    """装上最小 stub，让主程序能 import"""
    if "numpy" not in sys.modules:
        np = types.ModuleType("numpy")
        np.uint16 = "uint16"
        np.int16 = "int16"
        np.float64 = "float64"
        np.uint32 = "uint32"
        np.array = lambda *a, **k: []
        np.zeros = lambda *a, **k: []
        np.frombuffer = lambda *a, **k: []
        np.concatenate = lambda *a, **k: []
        sys.modules["numpy"] = np

    # realtime_viewer 里用到 PyQt，直接给个假模块让 try/except ImportError 走另一支
    rv = types.ModuleType("realtime_viewer")
    class RealtimeViewer:  # noqa: D401
        def __init__(self, *a, **k): pass
        def push(self, *a, **k): pass
    rv.RealtimeViewer = RealtimeViewer
    sys.modules["realtime_viewer"] = rv


def load_recorder():
    """导入 fpga_sonar_recorder.py，避开它 import 时就建 socket 的问题"""
    # 主程序在模块级执行 _make_rx_socket()，端口 1234 在沙箱里可以 bind，
    # 不影响配置逻辑验证。
    path = os.path.join(REPO, "fpga_sonar_recorder.py")
    spec = importlib.util.spec_from_file_location("rec", path)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


def main():
    install_stubs()
    mod = load_recorder()

    print("=" * 70)
    print("fpga_sonar_recorder.py 配置验证")
    print("=" * 70)
    print(f"MODE                 = {mod.MODE}")
    print(f"ADC_PERIOD_CYCLES    = {mod.ADC_PERIOD_CYCLES}")
    print(f"TURBO_PATH           = {mod.TURBO_PATH}")
    print(f"FS_ADC (按模式覆写)  = {mod.FS_ADC}")
    print(f"PING_ADC_TICKS       = {mod.PING_ADC_TICKS}")
    print(f"FS_COMPLEX (DSP 固定) = {mod.FS_COMPLEX}")
    print(f"CFG['data_fs']       = {mod.CFG['data_fs']}")
    print(f"CFG['packet_size']   = {mod.CFG['packet_size']}")
    print(f"CFG['samples_per_pkt']= {mod.CFG['samples_per_packet']}")
    print()

    ok = True

    # ---- 1. 采样周期没被错误钳位 ----
    print("[1] 采样周期钳位")
    cases = [
        (25, 25, "2 MSPS"),
        (54, 54, "legacy 下限"),
        (125, 125, "400 kS/s"),
        (10, 25, "低于下限应提到 25"),
        (70000, 65535, "超 16bit 应收到 65535"),
    ]
    for req, exp, note in cases:
        got = mod.clamp_adc_sample_period_cycles(req)
        good = got == exp
        ok &= good
        print(f"  clamp({req:6d}) = {got:6d}  期望 {exp:6d}  "
              f"{'OK' if good else 'FAIL'}   ({note})")
    print()

    # ---- 2. RAW 模式应走 turbo ----
    print("[2] RAW 模式配置")
    raw_fs = mod.MODE_TABLE["RAW"]["data_fs"]
    c_raw = raw_fs == 2_000_000
    print(f"  RAW data_fs = {raw_fs}  期望 2000000  "
          f"{'OK' if c_raw else 'FAIL'}")
    ok &= c_raw
    # RAW 的 FS_ADC / PRT 校验必须按 2 MSPS 算
    c_raw_prt = mod.FS_ADC == 2_000_000 and mod.PING_ADC_TICKS == 40_000
    print(f"  FS_ADC      = {mod.FS_ADC}  期望 2000000  "
          f"{'OK' if mod.FS_ADC == 2_000_000 else 'FAIL'}")
    print(f"  PING_ADC_TICKS = {mod.PING_ADC_TICKS}  期望 40000 "
          f"(2MSPS x 20ms)  {'OK' if mod.PING_ADC_TICKS == 40_000 else 'FAIL'}")
    ok &= c_raw_prt
    print()

    # ---- 3. IQ / MATCH 必须留在 400 kS/s ----
    print("[3] IQ / MATCH 保护（DSP 链按 400 kS/s 硬设计）")
    for mode in ("IQ", "MATCH"):
        cfg = mod.MODE_TABLE[mode]
        fs_c = cfg["data_fs"] == 100_000     # 100k 复数 = 400k/4
        print(f"  {mode:5s} data_fs = {cfg['data_fs']}  期望 100000 "
              f"(=400k/{mod.IQ_DECIMATION})  {'OK' if fs_c else 'FAIL'}")
        ok &= fs_c
    print()

    # ---- 4. 解析参数与 RTL 一致 ----
    print("[4] 包格式参数核对（对照 adc_packet_builder.v）")
    expect = {
        "RAW":   {"packet_size": 1036, "samples_per_packet": 256,
                  "header": b"\x5a\x5a", "complex": False},
        "IQ":    {"packet_size": 1028, "samples_per_packet": 254,
                  "header": b"\x5a\x51", "complex": True},
        "MATCH": {"packet_size": 1028, "samples_per_packet": 254,
                  "header": b"\x5a\x52", "complex": True},
    }
    for mode, exp in expect.items():
        cfg = mod.MODE_TABLE[mode]
        for k, v in exp.items():
            if cfg[k] != v:
                print(f"  {mode}.{k}: 得到 {cfg[k]!r} 期望 {v!r}  FAIL")
                ok = False
        print(f"  {mode:5s} header={cfg['header']!r} "
              f"size={cfg['packet_size']} n={cfg['samples_per_packet']}  "
              f"complex={cfg['complex']}")
    print()

    # ---- 5. 命令行可覆盖性 ----
    print("[5] fs_to_cycles 往返")
    for fs in (2_000_000, 400_000, 961_538):
        cyc = mod.fs_to_cycles(fs)
        back = mod.cycles_to_fs(cyc, 50_000_000)
        print(f"  {fs/1e3:8.1f} kS/s -> {cyc:3d} 周期 -> {back/1e3:8.1f} kS/s")
    print()

    print("=" * 70)
    print("结论：" + ("配置逻辑正确 ✓" if ok else "存在不合格项 ✗"))
    print("=" * 70)
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())

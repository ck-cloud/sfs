
"""
FPGA SONAR RECORDER
===================

ZYNQ + 双 AD4000 声纳数据采集上位机程序。

功能链路
--------
1. 通过 UDP 向 FPGA 下发控制命令（启停采集 / 启停发射 / 配置 AD5270 / 配置 ADC 采样周期）。
2. 接收 FPGA 回传的 UDP 数据包（RAW / IQ / MATCH 三种模式）。
3. 校验包头 / 包长 / 序号，统计丢包。
4. 解析数据并保存为 .bin + CSV 元数据。
5. 利用 FPGA 上报的绝对采样时间戳做离线后处理：
   - 时序连续性校验；
   - TX 发射事件定位与 PRT 校验；
   - 按发射脉冲（ping）重排复数数据、统计覆盖率。

数据包格式
----------
RAW   : 5A5A + 序号 + 首采样绝对位置 + TX 绝对位置 + 256 组 ADC1/ADC2
IQ    : 5A51 + 序号 + 首采样绝对位置 + TX 绝对位置 + 254 组 I/Q
MATCH : 5A52 + 序号 + 首采样绝对位置 + TX 绝对位置 + 254 组匹配结果

AD5270 控制模式
----------------
TVG 模式    : FPGA 内部 LUT 自动控制 AD5270
MANUAL 模式 : Python 直接下发固定 AD5270 code

模式切换命令
------------
5A 5A 02 02 MM 00

其中：
    MM = 0 -> MANUAL
    MM = 1 -> TVG

固定 code 命令
------------
5A 5A 02 01 HH LL

其中 HH LL 为 10-bit code

ADC 采样周期命令
---------------
5A 5A 03 01 HH LL

其中 HH LL 为采样周期（sys_clk 周期数）
"""

import socket
import time
import csv

import numpy as np

try:
    from realtime_viewer import RealtimeViewer
    _HAS_REALTIME_VIEW = True
except ImportError:
    _HAS_REALTIME_VIEW = False


# ============================================================================
# 工具函数
# ============================================================================

def clamp_adc_sample_period_cycles(cycles):
    """
    ADC 采样周期（sys_clk 周期数）合法化。

    FPGA 侧有两条路径，下限不同：
      legacy（IQ/MATCH，以及 RAW 的常规采样率）：硬件下限 54
          状态机转换+读数约 51 拍，54 拍时 t_QUIET2 有 80ns 余量
      turbo （RAW @ 高采样率）：下限 25，25 拍 = 500ns = 2.000 MSPS

    因此这里只做「物理可实现」的下限 25 和 16bit 上限 65535，
    具体走哪条路径由 FPGA 侧根据 数据模式 自动判定。
    """
    cycles = int(cycles)
    if cycles < MIN_ADC_SAMPLE_PERIOD_CYCLES:
        cycles = MIN_ADC_SAMPLE_PERIOD_CYCLES
    if cycles > MAX_ADC_SAMPLE_PERIOD_CYCLES:
        cycles = MAX_ADC_SAMPLE_PERIOD_CYCLES
    return cycles


def cycles_to_fs(cycles, sys_clk_hz=50_000_000):
    return int(round(sys_clk_hz / cycles))


def fs_to_cycles(fs_hz, sys_clk_hz=50_000_000):
    """采样率 -> 周期数，取最近的整数周期"""
    return clamp_adc_sample_period_cycles(int(round(sys_clk_hz / float(fs_hz))))


# ============================================================================
# 配置区
# ============================================================================

FPGA_IP = "192.168.1.10"
PORT = 1234

# ------------------------------------------------------------
# 数据采集模式
# ------------------------------------------------------------
MODE = "RAW"          # "RAW" / "IQ" / "MATCH"
CAPTURE_TIME = 5.0    # 采集时长（秒）

# ------------------------------------------------------------
# ADC 采样周期配置
# ------------------------------------------------------------
SYS_CLK_HZ = 50_000_000

# 采样周期下限/上限（sys_clk 周期数），与 FPGA 侧一致
#   25   -> 2.000 MSPS（需 FPGA 走 turbo 路径，仅 RAW 模式支持）
#   54   -> 925.9 kS/s（legacy 硬件下限）
#   125  -> 400.0 kS/s（IQ/MATCH 的 DSP 链按此设计，勿改）
#   200  -> 250.0 kS/s
# 65535 ->   762.9 Hz
MIN_ADC_SAMPLE_PERIOD_CYCLES = 25
MAX_ADC_SAMPLE_PERIOD_CYCLES = 65535

# 【核心开关】按数据模式自动选择采样周期
#   True  : RAW 用 RAW_ADC_PERIOD_CYCLES，IQ/MATCH 用 125（保护 DSP 链）
#   False : 全部使用下面的 ADC_SAMPLE_PERIOD_CYCLES_REQ 手动值
USE_PER_MODE_ADC_PERIOD = True

# RAW 模式采样周期：25 -> 2 MSPS（FPGA 自动切 turbo 路径）
RAW_ADC_PERIOD_CYCLES = 25

# 手动模式 / 关闭 USE_PER_MODE_ADC_PERIOD 时使用
ADC_SAMPLE_PERIOD_CYCLES_REQ = 125
ADC_SAMPLE_PERIOD_CYCLES = clamp_adc_sample_period_cycles(ADC_SAMPLE_PERIOD_CYCLES_REQ)

# ------------------------------------------------------------
# AD5270 控制模式
# ------------------------------------------------------------
AD5270_CTRL_MODE = "MANUAL"   # "TVG" / "MANUAL"
AD5270_VALUE = 10             # 仅在 MANUAL 模式有效（0..1023）

TX_ENABLE = True              # 是否使能声纳发射

# ------------------------------------------------------------
# 发射 LFM 波形参数（运行时下发，命令 5A 5A 05 ID HH LL）
# ------------------------------------------------------------
TX_F_START_HZ = 130_000       # 扫频起始频率
TX_F_STOP_HZ  = 170_000       # 扫频终止频率
TX_PULSE_US   = 1000          # 脉宽（us）
TX_PRT_US     = 20000         # 脉冲重复周期（us）
TX_DEAD_NS    = 200           # 互补输出死区（ns），FPGA 侧按 20 ns 量化

PRT = TX_PRT_US * 1e-6        # 由 PRT_US 推导，保证上下位机一致

DSP_INPUT_SOURCE = "SIM"      # "SIM" uses FPGA echo simulator, "ADC" uses external ADC2

# ------------------------------------------------------------
# 采样参数
# ------------------------------------------------------------
# RAW 模式的真实 ADC 采样率由 ADC_PERIOD_CYCLES 决定（可能是 2 MSPS），
# 但 FS_ADC 在 MODE 确定之前就要用于下面的派生参数，
# 所以这里先给一个占位值，真正的值在 "派生参数" 段按模式覆写。
FS_ADC = cycles_to_fs(ADC_SAMPLE_PERIOD_CYCLES, SYS_CLK_HZ)

IQ_DECIMATION = 4
# DSP 链（NCO/FIR/匹配滤波）的采样率是综合时固定的 400 kS/s，
# 与当前是否走 RAW 提速无关，复数率恒为 100 kS/s。
DSP_FS_ADC = 400_000
FS_COMPLEX = DSP_FS_ADC // IQ_DECIMATION

# ------------------------------------------------------------
# UDP 参数
# ------------------------------------------------------------
TIMEOUT = 2.0
RX_BUFFER_SIZE = 16 * 1024 * 1024

# ------------------------------------------------------------
# 保存开关
# ------------------------------------------------------------
SAVE_ADC1 = False
SAVE_ADC2 = True
SAVE_RAW_META = False

SAVE_COMPLEX_FILE = True
SAVE_COMPLEX_META = True
SAVE_PINGS = True

# ------------------------------------------------------------
# TVG / RAW 相关参数
# ------------------------------------------------------------
TVG_UPDATE_US = 1000
GUARD_US = 100
OUT_CSV = "TVG_RAW_Analysis_Result.csv"

# ------------------------------------------------------------
# 实时预览（pyqtgraph，独立线程，不阻塞采集）
# ------------------------------------------------------------
# True 打开采集时的实时波形窗口；False 走纯批处理（与之前行为完全一致）
REALTIME_VIEW = True


# ============================================================================
# 控制命令定义
# ============================================================================

CMD_RX_STOP  = b"\x5A\x5A\x00\x00"
CMD_RX_RAW   = b"\x5A\x5A\x00\x01"
CMD_RX_IQ    = b"\x5A\x5A\x00\x02"
CMD_RX_MATCH = b"\x5A\x5A\x00\x03"

CMD_TX_STOP  = b"\x5A\x5A\x01\x00"
CMD_TX_START = b"\x5A\x5A\x01\x01"

CMD_ADC_SAMPLE_PERIOD = b"\x5A\x5A\x03\x01"
CMD_DSP_INPUT_SOURCE = b"\x5A\x5A\x04\x01"


# ============================================================================
# 模式参数表
# ============================================================================

MODE = MODE.upper()

# ------------------------------------------------------------
# 按数据模式确定实际下发的采样周期
#   IQ / MATCH 的 NCO / FIR / 匹配滤波 ROM 全部按 400 kS/s 硬设计，
#   采样率必须是 125 周期，否则 DSP 链输出无意义（见协议文档 §4.3）。
#   RAW 模式不走 DSP，可以自由提速到 2 MSPS。
# ------------------------------------------------------------
_LEGACY_DSP_PERIOD = 125

if USE_PER_MODE_ADC_PERIOD:
    ADC_PERIOD_CYCLES = (
        clamp_adc_sample_period_cycles(RAW_ADC_PERIOD_CYCLES)
        if MODE == "RAW" else _LEGACY_DSP_PERIOD
    )
else:
    ADC_PERIOD_CYCLES = ADC_SAMPLE_PERIOD_CYCLES

# 该模式是否走 FPGA 的 turbo 路径（与 eth_udp_loop.v 的 adc_turbo_active 一致）
TURBO_PATH = (MODE == "RAW") and (ADC_PERIOD_CYCLES < 54)

MODE_TABLE = {
    "RAW": {
        "start_cmd": CMD_RX_RAW,
        "header": b"\x5A\x5A",
        "data_fs": cycles_to_fs(ADC_PERIOD_CYCLES, SYS_CLK_HZ),
        "samples_per_packet": 256,
        "complex": False,
        "packet_size": 1036,
    },
    "IQ": {
        "start_cmd": CMD_RX_IQ,
        "header": b"\x5A\x51",
        "data_fs": FS_COMPLEX,
        "samples_per_packet": 254,
        "complex": True,
        "packet_size": 1028,
    },
    "MATCH": {
        "start_cmd": CMD_RX_MATCH,
        "header": b"\x5A\x52",
        "data_fs": FS_COMPLEX,
        "samples_per_packet": 254,
        "complex": True,
        "packet_size": 1028,
    },
}

if MODE not in MODE_TABLE:
    raise ValueError("MODE must be RAW, IQ or MATCH")

CFG = MODE_TABLE[MODE]

# 按当前模式覆写真实 ADC 采样率：
#   RAW -> ADC_PERIOD_CYCLES（2 MSPS 时为 2_000_000）
#   IQ/MATCH -> DSP 链固定 400 kS/s
# 若不覆写，RAW 的 PRT 校验会按 400 kS/s 算，与 2 MSPS 的实际数据差 5 倍。
FS_ADC = CFG["data_fs"] if MODE == "RAW" else DSP_FS_ADC


# ============================================================================
# 派生参数
# ============================================================================

TARGET_SAMPLES = int(CFG["data_fs"] * CAPTURE_TIME)
PING_ADC_TICKS = int(FS_ADC * PRT)
PING_COMPLEX_SAMPLES = int(FS_COMPLEX * PRT)
COMPLEX_PACKET_ADC_TICKS = CFG["samples_per_packet"] * IQ_DECIMATION


# ============================================================================
# 全局套接字
# ============================================================================

def _make_rx_socket():
    sock = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    sock.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    sock.setsockopt(socket.SOL_SOCKET, socket.SO_RCVBUF, RX_BUFFER_SIZE)
    sock.bind(("0.0.0.0", PORT))
    sock.settimeout(TIMEOUT)
    return sock


RX_SOCKET = _make_rx_socket()
CMD_SOCKET = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)


# ============================================================================
# 控制函数
# ============================================================================

def send_command(data, repeat=2):
    """下发控制命令，重复多次以提高可靠性。"""
    for index in range(repeat):
        CMD_SOCKET.sendto(data, (FPGA_IP, PORT))
        if index != repeat - 1:
            time.sleep(0.01)


def set_ad5270(value):
    """配置 AD5270 阻值码（0..1023），命令格式 5A 5A 02 01 HH LL。"""
    if not 0 <= value <= 1023:
        raise ValueError("AD5270 value must be 0..1023")

    data = bytes([
        0x5A, 0x5A, 0x02, 0x01,
        (value >> 8) & 0x03,
        value & 0xFF,
    ])
    send_command(data)


def set_ad5270_mode(mode):
    """
    设置 AD5270 工作模式。

    mode = 0 -> MANUAL
    mode = 1 -> TVG
    """
    if mode not in (0, 1):
        raise ValueError("mode must be 0 or 1")

    data = bytes([
        0x5A, 0x5A, 0x02, 0x02,
        mode & 0xFF,
        0x00,
    ])
    send_command(data)


def set_adc_sample_period_cycles(cycles):
    """配置 ADC 采样周期，单位为 sys_clk 周期数。"""
    cycles = clamp_adc_sample_period_cycles(cycles)

    data = bytes([
        0x5A, 0x5A, 0x03, 0x01,
        (cycles >> 8) & 0xFF,
        cycles & 0xFF,
    ])
    send_command(data)
    return cycles


def set_dsp_input_source(source):
    """Select FPGA DSP input: SIM for internal echo, ADC for external ADC2."""
    source = source.upper()
    if source == "SIM":
        mode = 1
    elif source == "ADC":
        mode = 0
    else:
        raise ValueError("DSP_INPUT_SOURCE must be SIM or ADC")

    data = CMD_DSP_INPUT_SOURCE + bytes([mode, 0x00])
    send_command(data)
    return source


# ============================================================================
# 发射波形配置
# ============================================================================

def hz_to_fcw(freq_hz, sys_clk_hz=SYS_CLK_HZ):
    """频率 -> DDS 频率控制字（32 bit 相位累加器）。"""
    return int(round(freq_hz * (1 << 32) / sys_clk_hz))


def _tx_cfg_write(param_id, value):
    """下发一条发射参数：5A 5A 05 ID HH LL。"""
    data = bytes([
        0x5A, 0x5A, 0x05,
        param_id & 0xFF,
        (value >> 8) & 0xFF,
        value & 0xFF,
    ])
    send_command(data)


def set_tx_waveform(f_start_hz=None, f_stop_hz=None,
                    pulse_us=None, prt_us=None, dead_ns=None):
    """配置发射 LFM 波形，返回 (fcw_start, fcw_stop, step_q8, dead_clk)。

    扫频步进在这里算好再下发，FPGA 侧只做累加，不需要除法器：
        step_fcw_per_clk = (fcw_stop - fcw_start) / (pulse_us * 50)
        step_q8          = step_fcw_per_clk * 256      （Q8，1/256 FCW 分辨率）

    注意：FPGA 侧在 tx_enable = 1 时锁存参数，所以本函数应在发射停止
    状态下调用（initialize_system 已经先执行 stop_system）。
    """
    f_start_hz = TX_F_START_HZ if f_start_hz is None else f_start_hz
    f_stop_hz = TX_F_STOP_HZ if f_stop_hz is None else f_stop_hz
    pulse_us = TX_PULSE_US if pulse_us is None else pulse_us
    prt_us = TX_PRT_US if prt_us is None else prt_us
    dead_ns = TX_DEAD_NS if dead_ns is None else dead_ns

    if not (0 < f_start_hz < SYS_CLK_HZ // 2):
        raise ValueError("TX_F_START_HZ out of range")
    if not (f_start_hz < f_stop_hz < SYS_CLK_HZ // 2):
        raise ValueError("TX_F_STOP_HZ must be > f_start and < Nyquist")
    if not (1 <= pulse_us <= 65000):
        raise ValueError("TX_PULSE_US must be 1..65000")
    if not (pulse_us + 20 <= prt_us <= 65000):
        raise ValueError("TX_PRT_US must be >= pulse_us + 20 and <= 65000")

    fcw_start = hz_to_fcw(f_start_hz)
    fcw_stop = hz_to_fcw(f_stop_hz)

    pulse_cycles = pulse_us * SYS_CLK_HZ // 1_000_000
    step_per_clk = (fcw_stop - fcw_start) / pulse_cycles
    step_q8 = int(round(step_per_clk * 256))

    dead_clk = int(round(dead_ns * SYS_CLK_HZ / 1e9))
    dead_clk = max(0, min(255, dead_clk))

    _tx_cfg_write(0x00, fcw_start & 0xFFFF)
    _tx_cfg_write(0x01, (fcw_start >> 16) & 0xFFFF)
    _tx_cfg_write(0x02, fcw_stop & 0xFFFF)
    _tx_cfg_write(0x03, (fcw_stop >> 16) & 0xFFFF)
    _tx_cfg_write(0x04, step_q8 & 0xFFFF)
    _tx_cfg_write(0x05, (step_q8 >> 16) & 0xFFFF)
    _tx_cfg_write(0x06, pulse_us)
    _tx_cfg_write(0x07, prt_us)
    _tx_cfg_write(0x08, dead_clk)
    _tx_cfg_write(0x0F, 0x0001)

    print(f"TX LFM waveform      : {f_start_hz/1e3:.1f} -> {f_stop_hz/1e3:.1f} kHz"
          f" | {pulse_us} us / {prt_us} us | dead {dead_clk} clk")
    print(f"TX FCW               : start={fcw_start} stop={fcw_stop}"
          f" step={step_per_clk:.4f} ({step_q8}/256) per clk")

    return fcw_start, fcw_stop, step_q8, dead_clk


def configure_ad5270_mode():
    """根据 AD5270_CTRL_MODE 配置 FPGA 侧 AD5270 工作模式。"""
    mode = AD5270_CTRL_MODE.upper()

    if mode == "TVG":
        print("Setting AD5270 mode: TVG")
        set_ad5270_mode(1)
        time.sleep(0.05)

    elif mode == "MANUAL":
        print("Setting AD5270 mode: MANUAL")
        set_ad5270_mode(0)
        time.sleep(0.05)
        set_ad5270(AD5270_VALUE)
        time.sleep(0.05)

    else:
        raise ValueError("AD5270_CTRL_MODE must be TVG or MANUAL")


def flush_rx():
    """清空接收缓冲区中的残留数据。"""
    RX_SOCKET.setblocking(False)
    while True:
        try:
            RX_SOCKET.recvfrom(4096)
        except BlockingIOError:
            break
    RX_SOCKET.setblocking(True)
    RX_SOCKET.settimeout(TIMEOUT)


def stop_system():
    """停止采集与发射。"""
    try:
        send_command(CMD_TX_STOP)
        send_command(CMD_RX_STOP)
    except OSError:
        pass


# ============================================================================
# 工具函数
# ============================================================================

def sample_diff(a, b):
    """32 位无符号时间戳差值（处理回绕）。"""
    d = (a - b) & 0xFFFFFFFF
    if d >= 0x80000000:
        d -= 0x100000000
    return d


def ternary(cond, a, b):
    return a if cond else b


# ============================================================================
# 信息打印
# ============================================================================

def print_config():
    print("=" * 64)
    print("FPGA SONAR RECORDER")
    print("=" * 64)
    print(f"Data mode            : {MODE}")
    print(f"FPGA                 : {FPGA_IP}:{PORT}")
    print(f"SYS clock            : {SYS_CLK_HZ} Hz")
    print(f"ADC period cycles    : {ADC_PERIOD_CYCLES}"
          f"  ({'per-mode' if USE_PER_MODE_ADC_PERIOD else 'manual'})")
    print(f"ADC turbo path       : {'YES' if TURBO_PATH else 'no'}")
    print(f"ADC sample rate      : {FS_ADC} Sa/s")
    print(f"Complex sample rate  : {FS_COMPLEX} Sa/s")
    print(f"Capture time         : {CAPTURE_TIME:.3f} s")
    print(f"Target samples       : {TARGET_SAMPLES}")
    print(f"Packet size          : {CFG['packet_size']}")
    print(f"Samples / packet     : {CFG['samples_per_packet']}")
    print(f"TX enable            : {TX_ENABLE}")
    print(f"DSP input source     : {DSP_INPUT_SOURCE.upper()}")
    print(f"AD5270 ctrl mode     : {AD5270_CTRL_MODE.upper()}")
    print(f"AD5270 value         : {AD5270_VALUE}")

    print(f"Save ADC1            : {SAVE_ADC1}")
    print(f"Save ADC2            : {SAVE_ADC2}")
    print(f"Save RAW META        : {SAVE_RAW_META}")
    print(f"Save COMPLEX file    : {SAVE_COMPLEX_FILE}")
    print(f"Save COMPLEX META    : {SAVE_COMPLEX_META}")
    print(f"Save PINGS           : {SAVE_PINGS}")

    if TX_ENABLE:
        print(f"TX LFM sweep         : {TX_F_START_HZ/1e3:.1f} -> {TX_F_STOP_HZ/1e3:.1f} kHz")
        print(f"TX pulse / PRT       : {TX_PULSE_US} us / {TX_PRT_US} us")
        print(f"PRT                  : {PRT * 1000:.3f} ms")
        print(f"ADC ticks / PRT      : {PING_ADC_TICKS}")
        if CFG["complex"]:
            print(f"Complex samples/PRT  : {PING_COMPLEX_SAMPLES}")

    print("=" * 64)


def print_summary(summary, start_time):
    print("\n" + "=" * 64)
    print("SUMMARY")
    print("=" * 64)
    print(f"Saved samples        : {summary['save_samples']}")
    print(f"Packets              : {summary['packet_count']}")
    print(f"Lost packets         : {summary['lost_packets']}")
    print(f"Bad headers          : {summary['bad_headers']}")
    print(f"Bad sizes            : {summary['bad_sizes']}")
    if start_time is not None:
        print(f"Receive time         : {time.time() - start_time:.3f} s")


# ============================================================================
# 初始化系统
# ============================================================================

def initialize_system():
    """停止系统，配置 AD5270 模式，配置 ADC 采样周期，然后清空 UDP 缓冲。"""
    stop_system()
    time.sleep(0.05)

    configure_ad5270_mode()
    time.sleep(0.05)

    set_tx_waveform()
    time.sleep(0.05)

    effective_cycles = set_adc_sample_period_cycles(ADC_PERIOD_CYCLES)
    print(f"ADC sample period set : {effective_cycles} cycles")
    time.sleep(0.05)

    dsp_source = set_dsp_input_source(DSP_INPUT_SOURCE)
    print(f"DSP input source set  : {dsp_source}")
    time.sleep(0.05)

    flush_rx()


# ============================================================================
# 采集
# ============================================================================

def capture():
    """接收 UDP 数据包，返回数据块、元数据和统计信息。"""
    data1_blocks = []
    data2_blocks = []
    metadata = []

    sample_count = 0
    packet_count = 0
    lost_packets = 0
    bad_headers = 0
    bad_sizes = 0

    last_packet = None
    start_time = None

    # 实时预览窗口（可选，默认关闭）
    viewer = None
    if REALTIME_VIEW and _HAS_REALTIME_VIEW:
        viewer = RealtimeViewer(title=f"FPGA SONAR - {MODE}")
        print("Realtime preview enabled.")
    elif REALTIME_VIEW:
        print("WARNING: REALTIME_VIEW=True 但 realtime_viewer.py 未找到，跳过预览。")

    print(f"\nStarting RX {MODE}...")
    send_command(CFG["start_cmd"])

    try:
        while sample_count < TARGET_SAMPLES:
            try:
                data, addr = RX_SOCKET.recvfrom(4096)
            except socket.timeout:
                print("\nERROR: UDP receive timeout.")
                break

            # 包长 / 包头校验
            if len(data) != CFG["packet_size"]:
                bad_sizes += 1
                continue

            if data[:2] != CFG["header"]:
                bad_headers += 1
                continue

            # 首个有效包：记录时间，启动发射
            if start_time is None:
                start_time = time.time()
                print(f"First packet: {addr[0]}:{addr[1]}")
                if TX_ENABLE:
                    print("Starting sonar TX...")
                    send_command(CMD_TX_START)

            # 包序号与丢包统计
            packet_index = int.from_bytes(data[2:4], "big")

            if last_packet is not None:
                gap = (packet_index - last_packet) & 0xFFFF
                if 1 < gap < 0x8000:
                    lost_packets += gap - 1
            last_packet = packet_index

            # 解析数据
            if not CFG["complex"]:
                d1, d2, meta_row = parse_raw(data, packet_index, sample_count)
            else:
                d1, d2, meta_row = parse_complex(data, packet_index, sample_count)

            if d1 is None:
                bad_sizes += 1
                continue

            data1_blocks.append(d1.copy())
            data2_blocks.append(d2.copy())

            if meta_row is not None:
                metadata.append(meta_row)

            sample_count += len(d1)
            packet_count += 1

            # 实时预览（独立线程消费，不阻塞采集）
            if viewer is not None:
                viewer.push(d1, d2)

            # 进度显示
            if packet_count % 100 == 0:
                progress = min(100.0, 100.0 * sample_count / TARGET_SAMPLES)
                print(
                    f"\r{progress:6.2f}%"
                    f" | samples={sample_count}"
                    f" | packets={packet_count}"
                    f" | lost={lost_packets}",
                    end="",
                    flush=True,
                )

    except KeyboardInterrupt:
        print("\nCapture interrupted.")

    finally:
        print("\nStopping system...")
        stop_system()

    summary = {
        "sample_count": sample_count,
        "packet_count": packet_count,
        "lost_packets": lost_packets,
        "bad_headers": bad_headers,
        "bad_sizes": bad_sizes,
    }

    return data1_blocks, data2_blocks, metadata, summary, start_time


# ============================================================================
# RAW 解析
# ============================================================================

def parse_raw(data, packet_index, sample_count):
    """解析 RAW 包：256 组 ADC1/ADC2，各 16bit。

    RAW v2 格式：
      [0:1]  header
      [2:3]  packet_index
      [4:7]  first_absolute_sample
      [8:11] tx_absolute_sample
      [12:]  ADC1/ADC2

    返回:
      d1, d2, meta_row
    """
    first_abs = int.from_bytes(data[4:8], "big")
    tx_abs = int.from_bytes(data[8:12], "big")

    words = np.frombuffer(data, dtype=">u2", offset=12)
    if words.size != 512:
        return None, None, None

    d1 = words[0::2].astype(np.uint16)
    d2 = words[1::2].astype(np.uint16)

    meta_row = [
        packet_index,
        sample_count,
        len(d1),
        first_abs,
        tx_abs,
        sample_diff(first_abs, tx_abs),
    ]
    return d1, d2, meta_row


# ============================================================================
# IQ / MATCH 解析
# ============================================================================

def parse_complex(data, packet_index, sample_count):
    """解析 IQ/MATCH 包：254 组 I/Q + 时间戳。"""
    first_abs = int.from_bytes(data[4:8], "big")
    tx_abs = int.from_bytes(data[8:12], "big")

    words = np.frombuffer(data, dtype=">i2", offset=12)
    if words.size != 508:
        return None, None, None

    d1 = words[0::2].astype(np.int16)
    d2 = words[1::2].astype(np.int16)

    meta_row = [
        packet_index,
        sample_count,
        len(d1),
        first_abs,
        tx_abs,
        sample_diff(first_abs, tx_abs),
    ]
    return d1, d2, meta_row


# ============================================================================
# 存盘：RAW
# ============================================================================

def save_raw(data1, data2, metadata, timestamp):
    """保存 RAW 双通道数据为 .bin，同时按开关保存元数据 CSV。"""
    saved_files = []

    if SAVE_ADC1:
        adc1_file = f"ADC1_{timestamp}.bin"
        data1.astype("<u2").tofile(adc1_file)
        saved_files.append(adc1_file)
        print(f"ADC1 file            : {adc1_file}")

    if SAVE_ADC2:
        adc2_file = f"ADC2_{timestamp}.bin"
        data2.astype("<u2").tofile(adc2_file)
        saved_files.append(adc2_file)
        print(f"ADC2 file            : {adc2_file}")

    if SAVE_RAW_META:
        meta_file = f"RAW_META_{timestamp}.csv"
        with open(meta_file, "w", newline="", encoding="utf-8") as fh:
            writer = csv.writer(fh)
            writer.writerow([
                "packet_index",
                "file_sample_index",
                "samples_in_packet",
                "first_absolute_sample",
                "tx_absolute_sample",
                "relative_to_tx_adc_ticks",
            ])
            writer.writerows(metadata)
        saved_files.append(meta_file)
        print(f"RAW metadata file    : {meta_file}")

    if not saved_files:
        print("RAW capture finished. No file selected to save.")
    else:
        print("\nRAW capture finished.")

    return saved_files


# ============================================================================
# 存盘：IQ / MATCH
# ============================================================================

def save_complex(data1, data2, metadata, timestamp):
    """保存 IQ/MATCH 复数数据为 .bin + CSV 元数据。"""
    complex_i = data1
    complex_q = data2

    interleaved = np.empty(len(complex_i) * 2, dtype="<i2")
    interleaved[0::2] = complex_i
    interleaved[1::2] = complex_q

    saved_files = []

    if MODE == "IQ":
        data_file = f"IQ_{timestamp}.bin"
        meta_file = f"IQ_META_{timestamp}.csv"
        ping_file_prefix = "PINGS"
    else:
        data_file = f"MATCH_{timestamp}.bin"
        meta_file = f"MATCH_META_{timestamp}.csv"
        ping_file_prefix = "PINGS_MATCH"

    if SAVE_COMPLEX_FILE:
        interleaved.tofile(data_file)
        saved_files.append(data_file)

    if SAVE_COMPLEX_META:
        with open(meta_file, "w", newline="", encoding="utf-8") as fh:
            writer = csv.writer(fh)
            writer.writerow([
                "packet_index",
                "file_sample_index",
                "samples_in_packet",
                "first_absolute_sample",
                "tx_absolute_sample",
                "relative_to_tx_adc_ticks",
            ])
            writer.writerows(metadata)
        saved_files.append(meta_file)

    print(f"\n{MODE} capture finished.")
    if SAVE_COMPLEX_FILE:
        print(f"Data file            : {data_file}")
    if SAVE_COMPLEX_META:
        print(f"Metadata file        : {meta_file}")

    print(f"I range              : {int(complex_i.min())} .. {int(complex_i.max())}")
    print(f"Q range              : {int(complex_q.min())} .. {int(complex_q.max())}")

    i_clip = np.count_nonzero((complex_i == 32767) | (complex_i == -32768))
    q_clip = np.count_nonzero((complex_q == 32767) | (complex_q == -32768))
    print(f"I clipped            : {i_clip}")
    print(f"Q clipped            : {q_clip}")

    return saved_files, ping_file_prefix


# ============================================================================
# 后处理：时序校验
# ============================================================================

def check_packet_continuity(metadata):
    """校验连续包的绝对采样间隔是否等于理论值。"""
    continuity_ok = 0
    continuity_bad = 0

    for index in range(1, len(metadata)):
        previous = metadata[index - 1]
        current = metadata[index]

        packet_gap = (current[0] - previous[0]) & 0xFFFF
        if packet_gap != 1:
            continue

        abs_gap = sample_diff(current[3], previous[3])
        if abs_gap == COMPLEX_PACKET_ADC_TICKS:
            continuity_ok += 1
        else:
            continuity_bad += 1

    print("\nComplex packet timing:")
    print(f"Expected gap         : {COMPLEX_PACKET_ADC_TICKS} ADC ticks")
    print(f"Correct              : {continuity_ok}")
    print(f"Discontinuity        : {continuity_bad}")


def find_tx_events(metadata):
    """从元数据中提取 TX 发射事件（tx_absolute_sample 变化点）。"""
    tx_events = []
    last_tx = metadata[0][4]

    for row in metadata[1:]:
        tx_abs = row[4]
        if tx_abs != last_tx:
            tx_events.append(tx_abs)
            last_tx = tx_abs

    print("\nTX timing:")
    print(f"TX events            : {len(tx_events)}")

    intervals = [
        sample_diff(tx_events[i], tx_events[i - 1])
        for i in range(1, len(tx_events))
    ]

    if intervals:
        correct = sum(v == PING_ADC_TICKS for v in intervals)
        print(f"Expected PRT         : {PING_ADC_TICKS} ADC ticks")
        print(f"PRT correct          : {correct}/{len(intervals)}")
        print(f"First PRTs           : {intervals[:10]}")

    return tx_events


# ============================================================================
# 后处理：按 ping 重排
# ============================================================================

def build_pings(data1, data2, metadata, tx_events, timestamp, ping_file_prefix):
    """按发射脉冲（ping）把连续复数流重排成对齐帧，并保存。"""
    complex_data = data1.astype(np.float32) + 1j * data2.astype(np.float32)

    ping_list = []
    ping_coverage = []

    for tx_abs in tx_events:
        ping = np.zeros(PING_COMPLEX_SAMPLES, dtype=np.complex64)
        valid = np.zeros(PING_COMPLEX_SAMPLES, dtype=bool)

        for row in metadata:
            file_index = row[1]
            count = row[2]
            first_abs = row[3]

            start_adc = sample_diff(first_abs, tx_abs)
            start = int(round(start_adc / IQ_DECIMATION))
            end = start + count

            if end <= 0 or start >= PING_COMPLEX_SAMPLES:
                continue

            dst0 = max(start, 0)
            dst1 = min(end, PING_COMPLEX_SAMPLES)
            src0 = file_index + (dst0 - start)
            src1 = min(file_index + (dst1 - start), len(complex_data))
            ncopy = src1 - src0

            if ncopy <= 0:
                continue

            ping[dst0:dst0 + ncopy] = complex_data[src0:src0 + ncopy]
            valid[dst0:dst0 + ncopy] = True

        coverage = 100.0 * np.count_nonzero(valid) / PING_COMPLEX_SAMPLES

        if np.any(valid):
            ping_list.append(ping)
            ping_coverage.append(coverage)

    if not ping_list or not SAVE_PINGS:
        return

    ping_array = np.stack(ping_list).astype(np.complex64)
    pings_file = f"{ping_file_prefix}_{timestamp}.bin"
    ping_array.astype("<c8").tofile(pings_file)

    print("\nPING generation:")
    print(f"Pings generated       : {len(ping_array)}")
    print(f"Samples / ping        : {PING_COMPLEX_SAMPLES}")
    print(f"Complex sample rate   : {FS_COMPLEX} Sa/s")
    print(f"Coverage min          : {min(ping_coverage):.2f}%")
    print(f"Coverage mean         : {np.mean(ping_coverage):.2f}%")
    print(f"PINGS file            : {pings_file}")


# ============================================================================
# 主流程
# ============================================================================

def main():
    print_config()
    initialize_system()

    # 采集
    data1_blocks, data2_blocks, metadata, summary, start_time = capture()

    if summary["sample_count"] == 0:
        print("No valid data received.")
        RX_SOCKET.close()
        CMD_SOCKET.close()
        raise SystemExit

    # 合并数据块
    data1 = np.concatenate(data1_blocks)
    data2 = np.concatenate(data2_blocks)

    save_samples = min(TARGET_SAMPLES, len(data1))
    data1 = data1[:save_samples]
    data2 = data2[:save_samples]
    summary["save_samples"] = save_samples

    timestamp = time.strftime("%Y%m%d_%H%M%S")

    # 存盘
    if not CFG["complex"]:
        save_raw(data1, data2, metadata, timestamp)
    else:
        _, ping_file_prefix = save_complex(
            data1,
            data2,
            metadata,
            timestamp,
        )

    # 汇总
    print_summary(summary, start_time)

    # 后处理（仅 IQ/MATCH）
    if CFG["complex"] and metadata:
        check_packet_continuity(metadata)

        if TX_ENABLE:
            tx_events = find_tx_events(metadata)
            if tx_events:
                build_pings(
                    data1,
                    data2,
                    metadata,
                    tx_events,
                    timestamp,
                    ping_file_prefix,
                )

    print("=" * 64)
    RX_SOCKET.close()
    CMD_SOCKET.close()


if __name__ == "__main__":
    main()



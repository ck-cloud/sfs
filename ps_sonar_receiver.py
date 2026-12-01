"""
PS-CONTROLLED FPGA SONAR RECEIVER (v2 - Continuous Monitor & Zero-Drop Start)
=============================================================================
配合 Zynq PS 端 AXI-Lite 控制的上位机接收、实时示波器与数据录制程序。

更新亮点：
1. 新增 CONTINUOUS_MONITOR 开关：
   - True  : 无限时长实时示波器模式（只画图，不往内存攒数据，内存占用恒定，关窗口或按 Ctrl+C 停止）。
   - False : 定时录制模式（按 CAPTURE_TIME 采集并保存 .bin / .csv / PINGS 文件）。
2. 修复开头数据丢失问题：
   - 预先初始化 RealtimeViewer 窗口，避免 GUI 启动耗时导致开头 UDP 缓冲区溢出丢包。
   - 若需捕获 PS 启动瞬间的第 0 个点，请【先运行本脚本等待】，再去 SDK 点击【Run】。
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
# 配置区
# ============================================================================

PORT = 1234

# ------------------------------------------------------------
# 【核心开关】无限监视模式 vs 定时存盘模式
# ------------------------------------------------------------
CONTINUOUS_MONITOR = False           # True  = 无限时长看波形（不存盘，不占内存）
                                    # False = 录制 CAPTURE_TIME 秒后自动存盘退出
CAPTURE_TIME = 5.0                  # 仅在 CONTINUOUS_MONITOR = False 时生效（秒）

# ------------------------------------------------------------
# 是否清空启动前积压在网卡里的旧包
# ------------------------------------------------------------
# True  : 适合 PS 已经在跑，你想从运行 Python 的“当前最新时刻”开始看
# False : 适合保留 Socket 绑定瞬间收到的一切最开头数据
FLUSH_OLD_PACKETS_ON_START = True

# ------------------------------------------------------------
# 系统时钟与采样率参数（需与 PS 端 main.c 设置一致）
# ------------------------------------------------------------
SYS_CLK_HZ = 50_000_000
ADC_SAMPLE_PERIOD_CYCLES = 125      # 125 -> 400 kS/s
PRT = 0.020                         # 脉冲重复周期 20 ms

FS_ADC = int(round(SYS_CLK_HZ / ADC_SAMPLE_PERIOD_CYCLES))
IQ_DECIMATION = 4
FS_COMPLEX = FS_ADC // IQ_DECIMATION

PING_ADC_TICKS = int(FS_ADC * PRT)
PING_COMPLEX_SAMPLES = int(FS_COMPLEX * PRT)

# UDP 参数
TIMEOUT = 5.0                       # 等待数据流超时时间（秒），留足时间去 SDK 点 Run
RX_BUFFER_SIZE = 32 * 1024 * 1024   # 扩大到 32MB 防止窗口初始化瞬间丢弃开头数据

# 实时预览与存盘开关
REALTIME_VIEW = True

SAVE_ADC1 = False
SAVE_ADC2 = True
SAVE_RAW_META = False

SAVE_COMPLEX_FILE = True
SAVE_COMPLEX_META = True
SAVE_PINGS = True


# ============================================================================
# 包头与模式自动映射表
# ============================================================================

HEADER_TO_MODE = {
    b"\x5A\x5A": {
        "name": "RAW",
        "data_fs": FS_ADC,
        "samples_per_packet": 256,
        "complex": False,
        "packet_size": 1036,
    },
    b"\x5A\x51": {
        "name": "IQ",
        "data_fs": FS_COMPLEX,
        "samples_per_packet": 254,
        "complex": True,
        "packet_size": 1028,
    },
    b"\x5A\x52": {
        "name": "MATCH",
        "data_fs": FS_COMPLEX,
        "samples_per_packet": 254,
        "complex": True,
        "packet_size": 1028,
    },
}


# ============================================================================
# 工具与解析函数
# ============================================================================

def sample_diff(a, b):
    """32 位无符号时间戳差值（处理回绕）。"""
    d = (a - b) & 0xFFFFFFFF
    if d >= 0x80000000:
        d -= 0x100000000
    return d


def make_rx_socket():
    sock = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    sock.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    sock.setsockopt(socket.SOL_SOCKET, socket.SO_RCVBUF, RX_BUFFER_SIZE)
    sock.bind(("0.0.0.0", PORT))
    sock.settimeout(TIMEOUT)
    return sock


def flush_rx(sock):
    """清空操作系统网卡缓冲区中的历史积压旧包。"""
    sock.setblocking(False)
    dropped = 0
    while True:
        try:
            sock.recvfrom(4096)
            dropped += 1
        except BlockingIOError:
            break
    sock.setblocking(True)
    sock.settimeout(TIMEOUT)
    if dropped > 0:
        print(f"Flushed {dropped} stale UDP packets from OS buffer.")


def parse_raw(data, packet_index, sample_count):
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


def parse_complex(data, packet_index, sample_count):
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
# 自适应监听与采集主循环
# ============================================================================

def capture(rx_sock):
    # 1. 预先创建并打开 GUI 窗口！
    #    防止收到首包后再初始化 PyQt 窗口耗时几百毫秒，导致最开头的数据丢失。
    viewer = None
    if REALTIME_VIEW and _HAS_REALTIME_VIEW:
        mode_label = "CONTINUOUS MONITOR" if CONTINUOUS_MONITOR else f"REC {CAPTURE_TIME}s"
        viewer = RealtimeViewer(title=f"ZYNQ PS SONAR [{mode_label}]")
        print("Realtime preview window initialized and ready.")
    elif REALTIME_VIEW:
        print("WARNING: REALTIME_VIEW=True 但未找到 realtime_viewer.py。")

    # 2. 清空窗口加载期间积压的旧包（如果开启）
    if FLUSH_OLD_PACKETS_ON_START:
        flush_rx(rx_sock)

    print(f"\nListening on UDP port {PORT} (waiting for PS data stream)...")
    if not CONTINUOUS_MONITOR:
        print("提示：若想完整录制 PS 刚启动时的第 0 毫秒瞬态过程，请先启动本脚本，再在 SDK 中点击 Run！")

    # 3. 接收首个包，自动侦测模式
    try:
        first_data, addr = rx_sock.recvfrom(4096)
    except socket.timeout:
        print(f"ERROR: {TIMEOUT} 秒内未收到任何 UDP 包！请确认 SDK 中 PS 程序已运行。")
        return None, None, None, None, None, None

    header = first_data[:2]
    if header not in HEADER_TO_MODE:
        print(f"ERROR: Unknown packet header 0x{header.hex().upper()}.")
        return None, None, None, None, None, None

    cfg = HEADER_TO_MODE[header]
    mode_name = cfg["name"]
    target_samples = int(cfg["data_fs"] * CAPTURE_TIME)
    first_pkt_idx = int.from_bytes(first_data[2:4], "big")
    first_abs_cnt = int.from_bytes(first_data[4:8], "big")

    print("=" * 68)
    print(f"Auto-Detected Mode   : {mode_name} (Header: 0x{header.hex().upper()})")
    print(f"Source FPGA          : {addr[0]}:{addr[1]}")
    print(f"First Packet Index   : {first_pkt_idx} | First Abs Sample: {first_abs_cnt}")
    print(f"Sample Rate          : {cfg['data_fs']} Sa/s")
    if CONTINUOUS_MONITOR:
        print("Run Mode             : CONTINUOUS MONITOR (无限示波器模式，按 Ctrl+C 停止)")
    else:
        print(f"Run Mode             : RECORDING ({CAPTURE_TIME:.1f} s -> {target_samples} samples)")
    print("=" * 68)

    data1_blocks = []
    data2_blocks = []
    metadata = []

    sample_count = 0
    packet_count = 0
    lost_packets = 0
    bad_headers = 0
    bad_sizes = 0
    last_packet = None
    start_time = time.time()

    # 首包直接进入处理，绝不丢弃
    pending_data = first_data

    try:
        while CONTINUOUS_MONITOR or (sample_count < target_samples):
            if pending_data is not None:
                data = pending_data
                pending_data = None
            else:
                try:
                    data, _ = rx_sock.recvfrom(4096)
                except socket.timeout:
                    print("\nERROR: UDP stream interrupted (timeout).")
                    break

            if len(data) != cfg["packet_size"]:
                bad_sizes += 1
                continue

            if data[:2] != header:
                bad_headers += 1
                continue

            packet_index = int.from_bytes(data[2:4], "big")
            if last_packet is not None:
                gap = (packet_index - last_packet) & 0xFFFF
                if 1 < gap < 0x8000:
                    lost_packets += gap - 1
            last_packet = packet_index

            if not cfg["complex"]:
                d1, d2, meta_row = parse_raw(data, packet_index, sample_count)
            else:
                d1, d2, meta_row = parse_complex(data, packet_index, sample_count)

            if d1 is None:
                bad_sizes += 1
                continue

            # 仅在录制模式下才将数据块存入内存列表，保证无限监视模式下内存为 0 增长
            if not CONTINUOUS_MONITOR:
                data1_blocks.append(d1.copy())
                data2_blocks.append(d2.copy())
                if meta_row is not None:
                    metadata.append(meta_row)

            sample_count += len(d1)
            packet_count += 1

            # 推送给实时预览窗口
            if viewer is not None:
                viewer.push(d1, d2)

            # 状态栏实时刷新
            if packet_count % 100 == 0:
                elapsed = time.time() - start_time
                if CONTINUOUS_MONITOR:
                    print(
                        f"\r[MONITOR] Time={elapsed:6.1f}s"
                        f" | samples={sample_count}"
                        f" | packets={packet_count}"
                        f" | lost={lost_packets}"
                        f" | Ch2_min={d2.min():6d}, Ch2_max={d2.max():6d}   ",
                        end="",
                        flush=True,
                    )
                else:
                    progress = min(100.0, 100.0 * sample_count / target_samples)
                    print(
                        f"\r[RECORD] {progress:6.2f}%"
                        f" | samples={sample_count}"
                        f" | packets={packet_count}"
                        f" | lost={lost_packets}",
                        end="",
                        flush=True,
                    )

    except KeyboardInterrupt:
        print("\nStopped by user (Ctrl+C).")

    summary = {
        "sample_count": sample_count,
        "packet_count": packet_count,
        "lost_packets": lost_packets,
        "bad_headers": bad_headers,
        "bad_sizes": bad_sizes,
        "target_samples": target_samples,
    }
    return data1_blocks, data2_blocks, metadata, summary, start_time, cfg


# ============================================================================
# 存盘与后处理函数
# ============================================================================

def save_raw(data1, data2, metadata, timestamp):
    if SAVE_ADC1:
        adc1_file = f"ADC1_{timestamp}.bin"
        data1.astype("<u2").tofile(adc1_file)
        print(f"ADC1 file            : {adc1_file}")

    if SAVE_ADC2:
        adc2_file = f"ADC2_{timestamp}.bin"
        data2.astype("<u2").tofile(adc2_file)
        print(f"ADC2 file            : {adc2_file}")

    if SAVE_RAW_META:
        meta_file = f"RAW_META_{timestamp}.csv"
        with open(meta_file, "w", newline="", encoding="utf-8") as fh:
            writer = csv.writer(fh)
            writer.writerow([
                "packet_index", "file_sample_index", "samples_in_packet",
                "first_absolute_sample", "tx_absolute_sample", "relative_to_tx_adc_ticks",
            ])
            writer.writerows(metadata)
        print(f"RAW metadata file    : {meta_file}")


def save_complex(data1, data2, metadata, timestamp, mode_name):
    interleaved = np.empty(len(data1) * 2, dtype="<i2")
    interleaved[0::2] = data1
    interleaved[1::2] = data2

    if mode_name == "IQ":
        data_file = f"IQ_{timestamp}.bin"
        meta_file = f"IQ_META_{timestamp}.csv"
        ping_file_prefix = "PINGS"
    else:
        data_file = f"MATCH_{timestamp}.bin"
        meta_file = f"MATCH_META_{timestamp}.csv"
        ping_file_prefix = "PINGS_MATCH"

    if SAVE_COMPLEX_FILE:
        interleaved.tofile(data_file)
        print(f"\nData file            : {data_file}")

    if SAVE_COMPLEX_META:
        with open(meta_file, "w", newline="", encoding="utf-8") as fh:
            writer = csv.writer(fh)
            writer.writerow([
                "packet_index", "file_sample_index", "samples_in_packet",
                "first_absolute_sample", "tx_absolute_sample", "relative_to_tx_adc_ticks",
            ])
            writer.writerows(metadata)
        print(f"Metadata file        : {meta_file}")

    print(f"I range              : {int(data1.min())} .. {int(data1.max())}")
    print(f"Q range              : {int(data2.min())} .. {int(data2.max())}")
    return ping_file_prefix


def find_tx_events_and_build_pings(data1, data2, metadata, timestamp, ping_file_prefix):
    tx_events = []
    last_tx = metadata[0][4]
    for row in metadata[1:]:
        tx_abs = row[4]
        if tx_abs != last_tx:
            tx_events.append(tx_abs)
            last_tx = tx_abs

    print(f"\nTX events detected   : {len(tx_events)}")
    if not tx_events or not SAVE_PINGS:
        return

    complex_data = data1.astype(np.float32) + 1j * data2.astype(np.float32)
    ping_list = []
    ping_coverage = []

    for tx_abs in tx_events:
        ping = np.zeros(PING_COMPLEX_SAMPLES, dtype=np.complex64)
        valid = np.zeros(PING_COMPLEX_SAMPLES, dtype=bool)

        for row in metadata:
            file_index, count, first_abs = row[1], row[2], row[3]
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

            if ncopy > 0:
                ping[dst0:dst0 + ncopy] = complex_data[src0:src0 + ncopy]
                valid[dst0:dst0 + ncopy] = True

        if np.any(valid):
            ping_list.append(ping)
            ping_coverage.append(100.0 * np.count_nonzero(valid) / PING_COMPLEX_SAMPLES)

    if ping_list:
        ping_array = np.stack(ping_list).astype(np.complex64)
        pings_file = f"{ping_file_prefix}_{timestamp}.bin"
        ping_array.astype("<c8").tofile(pings_file)
        print(f"Pings saved          : {len(ping_array)} pings -> {pings_file} (Mean cov: {np.mean(ping_coverage):.1f}%)")


def main():
    rx_sock = make_rx_socket()
    data1_blocks, data2_blocks, metadata, summary, start_time, cfg = capture(rx_sock)
    rx_sock.close()

    if summary is None or summary["sample_count"] == 0:
        return

    print("\n" + "=" * 68)
    print(f"Session Summary | Total Samples: {summary['sample_count']} | Packets: {summary['packet_count']} | Lost: {summary['lost_packets']}")
    print("=" * 68)

    # 无限监视模式下不存盘，直接退出
    if CONTINUOUS_MONITOR or not data1_blocks:
        return

    data1 = np.concatenate(data1_blocks)[:summary["target_samples"]]
    data2 = np.concatenate(data2_blocks)[:summary["target_samples"]]
    timestamp = time.strftime("%Y%m%d_%H%M%S")

    if not cfg["complex"]:
        save_raw(data1, data2, metadata, timestamp)
    else:
        ping_prefix = save_complex(data1, data2, metadata, timestamp, cfg["name"])
        if metadata:
            find_tx_events_and_build_pings(data1, data2, metadata, timestamp, ping_prefix)


if __name__ == "__main__":
    main()
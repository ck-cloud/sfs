# FPGA ↔ 上位机 通信协议规范

> 工程：zynq_ad4000_v16（ZYNQ xc7z010 + 双 AD4000 声纳数据采集）
> 板卡 IP：192.168.1.10，端口：1234（UDP）
> 上位机 IP：192.168.1.102
> 最后更新：2026-10-27

---

## 1. 总览

通信分为两个方向：

| 方向 | 通道 | 内容 |
|---|---|---|
| 上位机 → FPGA | UDP 控制命令 | 采集启停、模式、采样率、增益、DSP 输入源 |
| FPGA → 上位机 | UDP 数据包 | RAW / IQ / MATCH 三种数据包 |

所有控制命令为 6 字节固定格式，以 `5A 5A` 为帧头。上位机发送时每条命令重复 2 次（`repeat=2`）以提高可靠性。

---

## 2. 控制命令（上位机 → FPGA）

### 2.1 命令总表

| 命令 | 字节序列 | 功能 | 解析模块 |
|---|---|---|---|
| RX STOP | `5A 5A 00 00` | 停止接收采集 | `udp_rx` |
| RX RAW | `5A 5A 00 01` | 启动 RAW 模式采集 | `udp_rx` |
| RX IQ | `5A 5A 00 02` | 启动 IQ 模式采集 | `udp_rx` |
| RX MATCH | `5A 5A 00 03` | 启动 MATCH 模式采集 | `udp_rx` |
| TX STOP | `5A 5A 01 00` | 停止发射 | `udp_rx` |
| TX START | `5A 5A 01 01` | 启动发射 | `udp_rx` |
| AD5270 阻值码 | `5A 5A 02 01 HH LL` | 设置数字电位器阻值码（10bit） | `udp_ad5270_cfg_parser` |
| AD5270 模式 | `5A 5A 02 02 MM 00` | 切换 MANUAL / TVG 模式 | `udp_ad5270_cfg_parser` |
| ADC 采样周期 | `5A 5A 03 01 HH LL` | 设置采样周期（sys_clk 周期数） | `udp_rx` |
| DSP 输入源 | `5A 5A 04 01 MM 00` | 切换 DSP 输入（仿真/真实 ADC） | `udp_rx` |
| LFM 波形参数 | `5A 5A 05 ID HH LL` | 配置发射频率/脉宽/PRT/死区 | `udp_tx_cfg_parser` |

### 2.2 命令详解

**RX 模式**（`5A 5A 00 xx`）
- `00` 停止；`01` RAW；`02` IQ；`03` MATCH
- 设置 `adc_data_mode[1:0]` + `adc_start_en`

**TX 控制**（`5A 5A 01 xx`）
- `00` 停止；`01` 启动，控制 `sonar_tx_enable`

**AD5270 阻值码**（`5A 5A 02 01 HH LL`）
- `HH LL` 为 16bit，仅取低 10 位（0~1023）
- `HH` 只用低 2 位：`cfg_res_val = {b4[1:0], b5}`

**AD5270 模式**（`5A 5A 02 02 MM 00`）
- `MM = 0` → MANUAL（固定阻值码）；`MM = 1` → TVG（按 LUT 播放）
- 复位默认 TVG 模式

**ADC 采样周期**（`5A 5A 03 01 HH LL`）
- `HH LL` = 周期数（sys_clk = 50MHz 周期），16bit
- 采样率 = 50MHz ÷ 周期数
- 下限 25（**2.000 MSPS**，仅 RAW 模式），legacy 路径下限 54（≈926 kS/s），上限 65535（≈762 Hz）

### 2.2.1 采样率双档案与 turbo mode（2 MSPS）

FPGA 侧根据「数据模式 + 采样周期」自动选择 ADC 驱动路径，无需额外命令：

| 数据模式 | 采样周期 | 实际采样率 | ADC 路径 | 说明 |
|---|---|---|---|---|
| **RAW** | 25 | **2.000 MSPS** | **turbo** | 上电自动写配置寄存器开 turbo |
| RAW | 54 ~ 65535 | ≤926 kS/s | legacy | 与旧版行为一致 |
| **IQ / MATCH** | **125（必须）** | 400 kS/s | legacy | NCO/FIR/MF 按 400 kS/s 硬设计 |

判定条件（`eth_udp_loop.v` 的 `adc_turbo_active`）：
`数据模式 == RAW 且 采样周期 < 54`

turbo 模式下每帧时序（CNV↑ 为起点，`sys_clk`=50MHz / `clk_fast`=200MHz）：

| 时刻 | 事件 | 约束 |
|---|---|---|
| c=0 | CNV↑ | — |
| c=40 (200 ns) | CNV↓ | `t_QUIET1` ≥ 190 ns |
| c=46 (230 ns) | 首 SCK↑ | CNV↓ 后 30 ns，满足 `t_EN` 10 ns |
| c=47+2k | 第 k bit 采样 | SCK↓ 后 10 ns，窗口 [7.5, 11.5] ns |
| c=77 (385 ns) | 末 SCK↓ | — |
| c=100 (500 ns) | 下次 CNV↑ | `t_QUIET2` = 115 ns ≥ 60 ns |

SCK = 100 MHz。**仅当 AD4000 的 VIO > 2.7 V 时合法**（`t_SCK` 下限 9.8 ns）；
若 VIO = 1.8 V（下限 12.3 ns），需把 SCK 降到 50 MHz 并相应调整帧内拍号。

> ⚠ **turbo 是流水线模式**，SDO 上读到的是**上一次**转换的结果，时间戳
> `首采样绝对位置` 与数据相差一个 `t_CYC`（500 ns）。上位机按 ping 对齐时
> 需注意这个固定偏移。

> ⚠ **2 MSPS + 900 kHz 中心频率只有 10% 奈奎斯特余量**（上限 1000 kHz）。
> 混叠防护完全依赖模拟前端带通：通带 880–920 kHz，混叠危险区 1080–1120 kHz，
> 过渡带仅 160 kHz。RAW 模式不经过任何数字滤波，FPGA 侧无法补救。

> ⚠ **RAW 模式不经过 DSP 链**，因此 2 MSPS 只对 RAW 有意义。
> IQ / MATCH 的采样率必须保持 125 周期（400 kS/s）。

**DSP 输入源**（`5A 5A 04 01 MM 00`）
- `MM = 0` → 外部真实 ADC2；`MM = 1` → 内部回波仿真器
- 复位默认仿真（`dsp_use_sim = 1`）

### 2.3 发射波形配置（`5A 5A 05 ID HH LL`）

一条命令写一个参数，`ID` 为参数索引，`HH LL` 为 16 bit 数值（大端）。

| ID | 参数 | 单位 | 说明 |
|---|---|---|---|
| `00` | FCW_START 低 16 位 | — | 起始频率 `f_start × 2^32 / 50e6` |
| `01` | FCW_START 高 16 位 | — | |
| `02` | FCW_STOP 低 16 位 | — | 终止频率 FCW |
| `03` | FCW_STOP 高 16 位 | — | |
| `04` | STEP_Q8 低 16 位 | — | 每 clk 的 FCW 增量 × 256 |
| `05` | STEP_Q8 高 16 位 | — | |
| `06` | PULSE_US | µs | 脉宽 |
| `07` | PRT_US | µs | 脉冲重复周期 |
| `08` | DEAD_CLK | sys_clk 周期 | 死区，200 ns = 10 |
| `0F` | COMMIT | — | 提交，翻转一次同步标志 |

要点：

1. **FCW 由上位机算好下发**，FPGA 侧只做累加，不含除法器：
   `fcw = f × 2^32 / 50e6`，130 kHz → 11166915，170 kHz → 14602889。
2. **扫频步进**取 `(fcw_stop − fcw_start) / (pulse_us × 50)`，
   用 Q8 表示（低 8 位是小数）。1 ms 脉宽、40 kHz 带宽时约为
   `68.72 FCW/clk` → `17592/256`。
3. 参数在 **tx_enable = 0 时写入并立即生效**；`tx_enable = 1` 期间 FPGA 会
   锁存参数，因此运行中改写不会破坏当前 ping，改动在下次启动时生效。
4. 复位默认值与原硬编码一致：130→170 kHz / 1 ms / 20 ms / 200 ns，
   不配置也能直接跑。
5. **脉宽结束点会对齐到载波过零点**，实际脉宽可能比设定值长最多半个
   载波周期（170 kHz 时约 2.9 µs），这是为了输出完整的半周波形。


---

## 3. 数据包（FPGA → 上位机）

每包数据以 32bit word（4 字节）为单位写入 FIFO，经 UDP 发送。

### 3.1 RAW 包（1036 字节）

| Word | 字节 | 内容 |
|---|---|---|
| 0 | 4 | `5A5A`（2B）+ 包序号（2B） |
| 1 | 4 | 首采样绝对位置（32bit） |
| 2 | 4 | TX 绝对位置（32bit） |
| 3~259 | 1024 | 256 组 ADC1/ADC2（每组 4B：ADC1 高 16bit + ADC2 低 16bit） |

> 包序号 `packet_cnt` 16bit，每包递增。时间戳用于上位机离线对齐与丢包检测。

### 3.2 IQ 包（1028 字节）

| Word | 字节 | 内容 |
|---|---|---|
| 0 | 4 | `5A51`（2B）+ 包序号（2B） |
| 1 | 4 | 首采样绝对位置 |
| 2 | 4 | TX 绝对位置 |
| 3~257 | 1016 | 254 组 I/Q（每组 4B：I 16bit + Q 16bit） |

### 3.3 MATCH 包（1028 字节）

| Word | 字节 | 内容 |
|---|---|---|
| 0 | 4 | `5A52`（2B）+ 包序号（2B） |
| 1 | 4 | 首采样绝对位置 |
| 2 | 4 | TX 绝对位置 |
| 3~257 | 1016 | 254 组匹配结果（I 16bit + Q 16bit） |

### 3.4 三种模式对比

| 模式 | 包头 | 每组内容 | 每组字节 | 每组数 | 总字节 |
|---|---|---|---|---|---|
| RAW | `5A5A` | ADC1+ADC2 | 4 | 256 | 1036 |
| IQ | `5A51` | I+Q | 4 | 254 | 1028 |
| MATCH | `5A52` | I+Q（匹配后） | 4 | 254 | 1028 |

---

## 4. 关键设计说明

1. **帧头 `5A 5A`**：所有控制命令和 RAW 数据包都用 `5A5A` 开头。区分命令/数据靠方向（命令是上位机发、数据是 FPGA 发）和长度（命令 6 字节、数据 1036/1028 字节）。

2. **时间戳对齐**：`首采样绝对位置` 和 `TX 绝对位置` 由 `sonar_rx_timing` 维护，让上位机在 UDP 包乱序/丢包时仍能按 ping 重排数据。这是"FPGA 只采集、上位机做算法"架构的关键契约。

3. **采样周期与 DSP 参数解耦**：改采样率（`03 01`）只影响 RAW 模式干净。IQ/MATCH 的 NCO/FIR/抽取比按 400kS/s 固定设计，非 400k 时频偏关系会偏移。RAW 提速到 2 MSPS 时 FPGA 自动切 turbo 路径，IQ/MATCH 保持在 400 kS/s 的 legacy 路径，两者互不影响。

4. **DSP 输入源切换**（`04 01`）：运行时在上位机切换"内部回波仿真器"或"外部真实 ADC2"，无需重新综合。

---

## 5. Python 端命令映射

| Python 常量/函数 | 命令 |
|---|---|
| `CMD_RX_RAW` | `5A 5A 00 01` |
| `CMD_RX_IQ` | `5A 5A 00 02` |
| `CMD_RX_MATCH` | `5A 5A 00 03` |
| `set_ad5270(value)` | `5A 5A 02 01 HH LL` |
| `set_ad5270_mode(mode)` | `5A 5A 02 02 MM 00` |
| `set_adc_sample_period_cycles(cycles)` | `5A 5A 03 01 HH LL` |
| `set_dsp_input_source(source)` | `5A 5A 04 01 MM 00` |
| `set_tx_waveform(...)` | `5A 5A 05 ID HH LL`（9 条 + COMMIT） |

配置项：`MODE`、`USE_PER_MODE_ADC_PERIOD`、`RAW_ADC_PERIOD_CYCLES`、
`ADC_SAMPLE_PERIOD_CYCLES`、`AD5270_VALUE`、`AD5270_CTRL_MODE`、
`DSP_INPUT_SOURCE`、`TX_F_START_HZ`、`TX_F_STOP_HZ`、`TX_PULSE_US`、`TX_PRT_US`、`TX_DEAD_NS`。

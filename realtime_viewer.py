# -*- coding: utf-8 -*-
"""
实时波形预览模块（pyqtgraph，GPU 加速，不阻塞采集）。

用法
----
采集程序 capture() 每收到一包数据后，调用:
    viewer.push(d1, d2)

预览窗口在独立线程运行，用一个线程安全队列缓冲数据，
QTimer 定时取出刷新，与采集线程完全解耦，不会拖慢 UDP 收包。

依赖: pip install pyqtgraph PyQt5
（如果已有 matplotlib 环境，通常 PyQt5 已随 Qt 安装）

数据含义
--------
RAW   模式 : d1=ADC1, d2=ADC2 (uint16)，画两路实时采样
IQ    模式 : d1=I, d2=Q (int16)，画 I/Q 两条曲线
MATCH 模式 : d1=I, d2=Q (int16)，画 I/Q 两条曲线
"""

import queue
import threading

import numpy as np


class RealtimeViewer:
    """后台实时预览。创建后立即启动窗口线程，push() 喂数据。"""

    def __init__(self, title="FPGA SONAR Realtime", max_points=20000):
        self._queue = queue.Queue(maxsize=2000)
        self._max_points = max_points
        self._title = title
        self._ready = False          # 窗口是否已创建完毕
        self._thread = threading.Thread(target=self._run, daemon=True)
        self._thread.start()

        # 等窗口线程初始化完成（最多 3 秒）
        deadline = __import__("time").time() + 3.0
        while not self._ready and __import__("time").time() < deadline:
            __import__("time").sleep(0.02)

    # ------------------------------------------------------------------
    # 采集线程调用：把一包数据推进预览队列（非阻塞）
    # ------------------------------------------------------------------
    def push(self, d1, d2):
        """d1, d2 是 numpy 数组（RAW: uint16；IQ/MATCH: int16）。"""
        try:
            self._queue.put_nowait((d1, d2))
        except queue.Full:
            # 预览跟不上采集时丢弃旧数据，绝不阻塞采集
            try:
                self._queue.get_nowait()
                self._queue.put_nowait((d1, d2))
            except queue.Empty:
                pass

    # ------------------------------------------------------------------
    # 窗口线程
    # ------------------------------------------------------------------
    def _run(self):
        try:
            import pyqtgraph as pg
            from pyqtgraph.Qt import QtCore, QtGui
        except ImportError as e:
            print(f"[RealtimeViewer] 缺少依赖，实时预览不可用: {e}")
            print("[RealtimeViewer] 请执行: pip install pyqtgraph PyQt5")
            self._ready = True
            return

        app = pg.mkQApp()

        win = pg.GraphicsLayoutWidget(title=self._title)
        win.resize(1000, 600)

        # 上下两个子图：ch1 / ch2
        p1 = win.addPlot(row=0, col=0, title="Channel 1")
        p2 = win.addPlot(row=1, col=0, title="Channel 2")
        p1.showGrid(x=True, y=True, alpha=0.3)
        p2.showGrid(x=True, y=True, alpha=0.3)
        p1.setLabel("bottom", "sample")
        p2.setLabel("bottom", "sample")

        c1 = p1.plot(pen=pg.mkPen("#ff5555", width=1))
        c2 = p2.plot(pen=pg.mkPen("#55aaff", width=1))

        win.show()

        self._buf1 = np.empty(0)
        self._buf2 = np.empty(0)
        self._p1 = p1
        self._p2 = p2
        self._c1 = c1
        self._c2 = c2
        self._ready = True

        # 定时器：每 33ms（约 30fps）刷新一次
        timer = QtCore.QTimer()
        timer.timeout.connect(self._update)
        timer.start(33)

        pg.exec()

    def _update(self):
        """取出队列中累积的所有数据并刷新曲线。"""
        chunks = []
        try:
            while True:
                chunks.append(self._queue.get_nowait())
        except queue.Empty:
            pass

        if not chunks:
            return

        d1 = np.concatenate([c[0] for c in chunks])
        d2 = np.concatenate([c[1] for c in chunks])

        self._buf1 = np.concatenate([self._buf1, d1])
        self._buf2 = np.concatenate([self._buf2, d2])

        # 限制长度，保持滚动窗口
        if len(self._buf1) > self._max_points:
            self._buf1 = self._buf1[-self._max_points:]
            self._buf2 = self._buf2[-self._max_points:]

        x = np.arange(len(self._buf1), dtype=np.float64)
        self._c1.setData(x, self._buf1.astype(np.float64))
        self._c2.setData(x, self._buf2.astype(np.float64))

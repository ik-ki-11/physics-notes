# 物理随笔

我在自学物理。这里记下那些让我想拿纸笔算一算的问题，也把用到的图和代码放在一起。欢迎在 [Issues](https://github.com/ik-ki-11/physics-notes/issues) 里讨论、纠错，或提出更好的例子。

## [从驻波到曲率，量子涨落能留下多少引力？](geometry-lab/README.md)

换一把尺，空间里同一组曲率涨落竟然读不到了。换一个时刻，起初恰好满足宇宙学常数压强比例的几何项，在宇宙半径加倍后只剩初始密度的 3.31%。这两个现象各自从哪里来？

这篇研究随笔接着下方的球面定位问题，尝试把欧氏张量几何用到弯曲空间，再计算一个闭宇宙模型中的量子应力、曲率涨落和引力反作用。结果限于文中的模型和测量方法，未经同行评议。

[![不同测量半径对曲率信号的影响，右图放大四阶信号消失的位置](geometry-lab/figures/aperture-zh.png)](geometry-lab/README.md)

[中文导读与复算](geometry-lab/README.md) · [中文手稿](geometry-lab/paper-zh.pdf) · [English guide](geometry-lab/README.en.md) · [English PDF](geometry-lab/paper-en.pdf) · [离线实验](geometry-lab/explore.html)

## [两极的驻波读数一样，空间就少了一半吗？](standing-wave-notes/README.md)

从北极走到南极，里程表说你走了半圈，定位仪却说你回到了起点。两台仪器都没坏。只靠一路记下的驻波读数，能看出自己到底去了哪儿吗？

[![两幅球面驻波图和两组读数随球心角变化的距离曲线](standing-wave-notes/figures/poles.png)](standing-wave-notes/README.md)

[阅读全文](standing-wave-notes/README.md) · [查看计算和绘图代码](standing-wave-notes/reproduce.py)

在仓库根目录运行 `python3 standing-wave-notes/reproduce.py` 即可复算。正文的折叠段落给出推导，文末附有重画配图的方法和写作分工。

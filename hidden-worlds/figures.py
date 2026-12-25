"""Draw every chart from the released data. The SVGs have outlined fonts."""
import os
from pathlib import Path
import numpy as np
import matplotlib as mpl

mpl.use("Agg")
from matplotlib import pyplot as plt, font_manager as fm
from matplotlib.patches import Rectangle
import csv
from matplotlib.patches import Circle, FancyArrowPatch

ROOT = Path(__file__).resolve().parent


def read(name):
    with (ROOT / "data" / (name + ".csv")).open(encoding="utf-8") as file:
        return list(csv.DictReader(file))


OUT = ROOT / "figures"
INK = "#132D42"
SLATE = "#496174"
BLUE = "#175897"
ORANGE = "#B34719"
JADE = "#007767"
PLUM = "#674986"
GOLD = "#F2C476"
GRID = "#DBE6EE"
SKY = "#E8F1F9"
SAND = "#FCEEDD"


def lang(tag):
    global zh, suffix
    zh = tag == "zh"
    suffix = "-" + tag
    known = {x.name for x in fm.fontManager.ttflist}
    cjk = next(
        (
            x
            for x in [
                os.getenv("NOTES_CJK_SANS"),
                "Hiragino Sans GB",
                "Noto Sans CJK SC",
                "Microsoft YaHei",
                "Source Han Sans SC",
            ]
            if x in known
        ),
        None,
    )
    if zh and not cjk:
        raise RuntimeError("Set NOTES_CJK_SANS to the family name of a Chinese font.")
    mpl.rcParams.update(
        {
            "font.family": ["DejaVu Sans"] + ([cjk] if zh else []),
            "font.size": 9.35,
            "text.color": INK,
            "axes.spines.top": False,
            "axes.spines.right": False,
            "axes.spines.left": False,
            "axes.spines.bottom": False,
            "axes.labelpad": 5.6,
            "axes.axisbelow": True,
            "axes.labelcolor": SLATE,
            "xtick.major.size": 0,
            "ytick.major.size": 0,
            "xtick.major.pad": 4.6,
            "ytick.major.pad": 4.2,
            "xtick.color": SLATE,
            "ytick.color": SLATE,
            "grid.color": GRID,
            "grid.linewidth": 0.7,
            "legend.frameon": False,
            "legend.fontsize": 8.4,
            "legend.handlelength": 1.8,
            "legend.handletextpad": 0.55,
            "legend.labelspacing": 0.4,
            "mathtext.fontset": "dejavusans",
            "svg.fonttype": "path",
            "svg.hashsalt": "echo8",
            "lines.solid_capstyle": "round",
            "savefig.facecolor": "white",
            "figure.facecolor": "white",
            "axes.facecolor": "white",
        }
    )


def say(c, e):
    return c if zh else e


def sample(name, **keys):
    return [r for r in read(name) if all(r[k] == str(v) for k, v in keys.items())]


def finish(f, name):
    for ext in ["png", "svg"]:
        tgt = OUT / (name + suffix + "." + ext)
        md = (
            {"Date": None, "Creator": "OpenAI Codex"}
            if ext == "svg"
            else {"Software": "OpenAI Codex"}
        )
        f.savefig(tgt, dpi=266, metadata=md)
        if ext == "svg":
            tgt.write_bytes(
                b"\n".join(l.rstrip() for l in tgt.read_bytes().splitlines()) + b"\n"
            )
    plt.close(f)


def canvas(h):
    return plt.figure(figsize=(7.1, h))


def panel(f, box, off=False):
    a = f.add_axes(box)
    if off:
        a.set_axis_off()
    return a


def label(f, x, y, c, e=None, col=INK, size=9.6, bold=True, ha="left"):
    f.text(
        x,
        y,
        say(c, e or c),
        ha=ha,
        va="center",
        color=col,
        fontsize=size,
        fontweight="bold" if bold else "normal",
    )


def stamp(a, x, y, text, col=INK, size=9.1, bold=False, ha="center", **kw):
    a.text(
        x,
        y,
        text,
        ha=ha,
        va="center",
        fontsize=size,
        color=col,
        fontweight="bold" if bold else "normal",
        **kw,
    )


def ring(x, y, r, n):
    t = np.pi / 2 - np.arange(n) * 2 * np.pi / n
    return np.stack((x + np.cos(t) * r, y + np.sin(t) * r), axis=1)


def clock():
    f = canvas(2.88)
    a = panel(f, [0, 0, 1, 1], True)
    a.set(xlim=(0, 7.1), ylim=(0, 2.88), aspect="equal")
    one = sample("reports", record="amber")[0]["loops"].split("–")
    two = [s.split("–") for s in sample("reports", record="plum")[0]["loops"].split(" | ")]
    for x, r, seq in [(1.44, 0.878, one), (3.95, 0.641, two[0]), (5.97, 0.641, two[1])]:
        loc = ring(x, 1.35, r, len(seq))
        a.plot(*np.vstack((loc, loc[0])).T, color=SLATE, lw=1.25, zorder=1)
        for (i, j), v in zip(loc, seq):
            c = BLUE if v in two[0] else ORANGE
            a.add_patch(Circle((i, j), 0.151, color="white", zorder=2))
            a.add_patch(
                Circle((i, j), 0.131, fc=SKY if c == BLUE else SAND, ec=c, lw=1.1, zorder=3)
            )
            stamp(a, i, j, v, c, 9.9, True, zorder=4)
        stamp(a, x, 1.35, str(len(seq)), INK, 18, True)
    a.plot([2.9, 2.9], [0.17, 2.72], color=GRID, lw=1.0)
    stamp(a, 1.44, 2.66, say("每拍记录", "Every tick"), INK, 11, True)
    stamp(a, 4.96, 2.66, say("只记偶数拍", "Only even ticks"), INK, 11, True)
    stamp(a, 1.44, 0.12, say("第 3 拍首次传到别站", "First transfer at tick 3"), SLATE, 9.25)
    stamp(a, 4.96, 0.12, say("第 6 拍首次传到别站", "First recorded transfer at tick 6"), SLATE, 9.25)
    finish(f, "clock")


def gallery():
    f = canvas(2.77)
    a = panel(f, [0, 0, 1, 1], True)
    a.set(xlim=(0, 7.1), ylim=(0, 2.77), aspect="equal")
    for x, key, c, e in [
        (1.21, "equal", "两轨重合", "Aligned"),
        (3.55, "shortcut", "固定跳步", "Fixed skip"),
        (5.89, "shuffled", "随机配对", "Shuffled"),
    ]:
        pts = ring(x, 1.35, 0.957, 36)
        edges = sample("gallery", world=key)
        for row in edges:
            i, j = int(row["i"]), int(row["j"])
            if row["lane_A"] == "1":
                a.plot(*pts[[i, j]].T, color=BLUE, lw=2.0, zorder=2)
            if row["lane_B"] == "1":
                a.plot(
                    *pts[[i, j]].T,
                    color=ORANGE,
                    lw=0.76 if key != "equal" else 1.0,
                    zorder=3 if row["lane_A"] == "1" else 1,
                    alpha=0.82,
                )
        a.scatter(*pts.T, s=9, c=SLATE, edgecolors="white", linewidths=0.53, zorder=4)
        a.scatter(*pts[::3].T, s=36, c=INK, edgecolors="white", linewidths=0.9, zorder=5)
        stamp(a, x, 2.57, say(c, e), INK, 10.8, True)
        stamp(a, x, 0.122, say(f"{len(edges)} 条边", f"{len(edges)} edges"), SLATE, 9.25)
    finish(f, "gallery")


def twins():
    f = canvas(3.12)
    label(f, 0.022, 0.935, "前五帧都一样", "Five identical frames")
    label(f, 0.542, 0.935, "多留一帧能省多少误差？", "How much does one more frame buy?")
    a = panel(f, [0.006, 0.068, 0.48, 0.81], True)
    a.set(xlim=(0, 6.35), ylim=(0, 4.62))
    R = read("twins")[:6]
    for y, tag, c, e in [
        (3.89, "total", "全部", "Total"),
        (3.15, "at_ports", "在站内", "At ports"),
        (2.41, "observed_norm2", "读数²和", "Readout²"),
        (1.44, "F", "F", "F"),
        (0.7, "G", "G", "G"),
    ]:
        stamp(a, 1.36, y, say(c, e), SLATE, 8.65, ha="right")
        for i, row in enumerate(R):
            x = 1.86 + i * 0.756
            v = float(row[tag])
            tile = "#F0F4F6" if not v else BLUE if v > 0 else ORANGE
            a.add_patch(Rectangle((x - 0.35, y - 0.33), 0.7, 0.66, color=tile, lw=0))
            stamp(
                a,
                x,
                y,
                "0" if not v else str(v).replace(".0", "").replace("-", "−"),
                "white" if v else SLATE,
                8.05,
                bool(v),
            )
    for i in range(6):
        stamp(a, 1.86 + i * 0.756, 4.43, str(i), SLATE, 8.6, True)
    stamp(a, 1.36, 4.43, say("拍", "Tick"), SLATE, 8.7, True, ha="right")
    a.plot([1.49, 6.05], [1.94, 1.94], c=GRID, lw=0.8)
    stamp(
        a,
        3.54,
        -0.023,
        say("翻转初态，只有末两行变号", "Negate the state to flip the last two rows"),
        SLATE,
        8.25,
    )
    b = panel(f, [0.584, 0.215, 0.387, 0.612])
    vals = sample("prediction", record="amber")
    L = np.arange(1, 7)
    mse = [float(r["mse"]) for r in vals]
    empirical = [float(r["test_mse"]) for r in vals]
    b.grid(axis="y")
    b.step(L, mse, where="post", color=BLUE, lw=2.0, label=say("精确值", "Exact"))
    b.scatter(
        L,
        empirical,
        color=ORANGE,
        ec="white",
        lw=0.8,
        s=34,
        zorder=4,
        label=say("4,096 次试验", "4,096 trials"),
    )
    b.set(
        ylim=(-0.07, 1.13),
        xlim=(0.78, 6.23),
        xticks=L,
        yticks=[0, 0.5, 1],
        xlabel=say("连续保存的帧数", "Consecutive frames kept"),
    )
    b.legend(loc="lower left", fontsize=8.2)
    label(f, 0.581, 0.848, "下一帧每站均方误差", "Next-frame MSE per port", SLATE, 8.3, False)
    finish(f, "memory")


def growth():
    f = canvas(3.06)
    a = panel(f, [0.084, 0.202, 0.563, 0.626])
    label(f, 0.03, 0.937, "走同样多的步，能到几个点？", "How many sites can you reach?")
    label(f, 0.083, 0.842, "含出发点", "Includes the starting site", SLATE, 8.4, False)
    label(f, 0.715, 0.937, "走 16 步以内", "Within 16 steps")
    a.grid(axis="y")
    vals = []
    for key, c, sty in [
        ("shuffled", PLUM, "-."),
        ("shortcut", ORANGE, "-"),
        ("equal", BLUE, "--"),
    ]:
        r = sample("balls", world=key)
        t = np.array([int(p["radius"]) for p in r[1:]])
        med = np.array([float(p["median"]) for p in r[1:]])
        vals.append(int(med[15]))
        if key == "shuffled":
            lo, hi = [np.array([float(p[v]) for p in r[1:]]) for v in ("low", "high")]
            a.fill_between(t, lo, hi, color=PLUM, alpha=0.19, lw=0)
        a.plot(t, med, lw=1.86, ls=sty, color=c)
        a.scatter([16], [med[15]], s=30, c=c, edgecolor="white", lw=0.8, zorder=5)
    a.axvline(16, c=INK, alpha=0.52, ls=":", zorder=0)
    a.set(
        yscale="log",
        xscale="log",
        xlim=(0.93, 67),
        ylim=(2.2, 6500),
        xlabel=say("步数上限", "Step limit"),
    )
    a.set_xticks([1, 2, 4, 8, 16, 32, 64], ["1", "2", "4", "8", "16", "32", "64"])
    a.set_yticks([3, 10, 100, 1000, 4356], ["3", "10", "100", "1,000", "4,356"])
    a.minorticks_off()
    for i, (cn, en, c) in enumerate(
        [
            ("随机配对的中位数", "Shuffled median", PLUM),
            ("固定跳步", "Fixed skip", ORANGE),
            ("两轨重合", "Aligned", BLUE),
        ]
    ):
        label(f, 0.72, 0.754 - i * 0.26, f"{vals[i]:,}", col=c, size=15)
        label(f, 0.72, 0.652 - i * 0.26, cn, en, c, 9.2, False)
    finish(f, "growth")


def probe():
    import json

    obj = json.loads((ROOT / "inputs" / "joint.json").read_text())
    E, R = (np.asarray(obj[k])[0, 0] for k in ("exchange", "turn"))
    W = np.rint(2 * (E + R)).astype(int)
    order = next(p["order"] for p in read("joint_choices") if p["true_order"] == "1")
    observed = sorted((u + 1, order.index(chr(65 + j))) for u, j in np.argwhere(W))
    assert observed == [(1, 4), (1, 5), (4, 2), (4, 7)]
    f = canvas(3.19)
    a = panel(f, [0, 0, 1, 1], True)
    a.set(xlim=(0, 7.1), ylim=(0, 3.19), aspect="equal")
    stamp(
        a,
        0.11,
        2.97,
        say("从 A 出发，第二拍换轨", "Tap A and switch at tick 2"),
        INK,
        10.5,
        True,
        "left",
    )
    stamp(a, 6.95, 2.97, say("每两拍读一次", "Read every two ticks"), SLATE, 9.0, False, "right")
    stamp(a, 1.20, 2.50, say("拍", "Tick"), SLATE, 8.8, True, "right")

    def x(j):
        return 1.5 + 0.475 * j

    def y(t):
        return 2.53 - 0.374 * t

    for j, v in enumerate(order):
        stamp(a, x(j), 2.51, v, SLATE, 8.85, True)
    for t in range(1, 6):
        stamp(a, 1.20, y(t), str(2 + 2 * t), SLATE, 8.6, False, "right")
        for j, v in enumerate(order):
            a.add_patch(Circle((x(j), y(t)), 0.031, color="#CCD7E1"))
    for first, last, c in [(5, 7, BLUE), (4, 2, ORANGE)]:
        a.add_patch(
            FancyArrowPatch(
                (x(first), y(1)),
                (x(last), y(4)),
                arrowstyle="-|>",
                mutation_scale=10,
                shrinkA=9,
                shrinkB=11,
                color=c,
                lw=1.6,
            )
        )
        for t, j in [(1, first), (4, last)]:
            a.add_patch(Circle((x(j), y(t)), 0.116, color=c))
            stamp(a, x(j), y(t), "1", "white", 8.6, True)
    stamp(
        a,
        0.26,
        0.232,
        say("反向　L → I　配对 34 ↦ 14", "Backward   L → I      34 ↦ 14"),
        ORANGE,
        9.25,
        True,
        "left",
    )
    stamp(
        a,
        6.85,
        0.232,
        say("正向　B → E　配对 2 ↦ 13", "Forward   B → E      2 ↦ 13"),
        BLUE,
        9.25,
        True,
        "right",
    )
    finish(f, "probe")


def forecast():
    f = canvas(3.15)
    label(f, 0.018, 0.934, "两个零挑出哪张图？", "Which map gives two zeros?")
    label(f, 0.495, 0.934, "新实验里，F 站会听到什么？", "What will F hear in the new test?")
    a = panel(f, [0.077, 0.2, 0.30, 0.612])
    b = panel(f, [0.548, 0.2, 0.433, 0.612])
    a.grid()
    for j, r in enumerate(read("two_numbers")):
        i, k = float(r["B"]), float(r["D"])
        selected = (not i) and (not k)
        c = ORANGE if selected else BLUE
        a.scatter([i], [k], s=271 if selected else 206, c=c, ec="white", lw=0.9, zorder=4)
        stamp(a, i, k, str(j + 1), "white", 8.35, True, zorder=5)
    a.set(
        xlim=(-0.19, 1.19),
        ylim=(-0.19, 1.19),
        xticks=[0, 0.5, 1],
        yticks=[0, 0.5, 1],
        xlabel=say("B 站", "Port B"),
    )
    label(f, 0.071, 0.844, "D 站", "Port D", SLATE, 8.55, False)
    label(f, 0.547, 0.844, "从 A 发出单位脉冲", "Unit tap at A", SLATE, 8.55, False)
    Y = sample("forecast", receiver="F")[:37]
    t = np.arange(len(Y))
    lo, hi, m, z = [
        np.array([float(v[k]) for v in Y])
        for k in ("min_no_odd", "max_no_odd", "predicted_A", "actual_A")
    ]
    b.grid(axis="y")
    b.vlines(t, lo, hi, color="#A3BDD0", linewidths=2.4, label=say("六解范围", "Six-map range"))
    b.plot(t, m, color=ORANGE, lw=1.15, label=say("预报", "Forecast"))
    b.scatter(t, z, color=INK, ec="white", lw=0.48, s=12, zorder=5, label=say("独立复算", "Check"))
    b.set(
        xlim=(-1, 37),
        ylim=(-0.46, 0.79),
        xticks=[0, 6, 12, 18, 24, 30, 36],
        yticks=[-0.4, 0, 0.4],
        xlabel=say("拍数", "Tick"),
    )
    b.legend(loc="upper right", fontsize=8.1, ncols=2, columnspacing=0.64, handlelength=1.4)
    finish(f, "forecast")


def beats():
    f = canvas(3.20)
    a = panel(f, [0.071, 0.205, 0.444, 0.609])
    b = panel(f, [0.635, 0.205, 0.34, 0.609])
    label(f, 0.018, 0.94, "同一次敲击，两种节奏", "One tap, two clocks")
    label(f, 0.582, 0.94, "转角越小，等待越久", "Smaller turns, longer waits")
    label(f, 0.069, 0.844, "每圈一次，转角 5°", "Once per lap at 5°", SLATE, 8.45, False)
    label(
        f, 0.631, 0.844, "首次非正读数的拍数", "First nonpositive lap sample (ticks)", SLATE, 8.45, False
    )
    rows = sample("beats", divisor=1)
    for k, c, s, t in [
        ("fast", BLUE, "o", say("和", "Sum")),
        ("slow", ORANGE, "D", say("差", "Contrast")),
    ]:
        z = np.array([float(r[k]) for r in rows])
        x = np.arange(len(z))
        a.plot(
            x, z, color=c, lw=0.6 if k == "fast" else 1.8, alpha=0.33 if k == "fast" else 1.0
        )
        a.scatter(
            x,
            z,
            color=c,
            marker=s,
            s=9 if k == "fast" else 11,
            lw=0.34,
            ec="white",
            zorder=4,
            label=t,
        )
        y = "first_" + k
        T = read("periods")
        b.plot(
            [float(r["divisor"]) for r in T],
            [float(r[y]) for r in T],
            c=c,
            marker=s,
            lw=1.6,
            ms=4.4,
            markeredgecolor="white",
            mew=0.5,
        )
    a.axhline(0, color=SLATE, ls=":", lw=0.88)
    a.axvline(20, color=SLATE, ls=":", lw=0.88)
    a.set(
        xlim=(-1.3, 41),
        ylim=(-1.17, 1.58),
        yticks=[-1, 0, 1],
        xticks=[0, 10, 20, 30, 40],
        xlabel=say("圈数（每圈 36 拍）", "Laps of 36 ticks"),
    )
    a.legend(
        loc="upper left",
        fontsize=8.65,
        ncols=2,
        handlelength=1.2,
        columnspacing=0.9,
        borderaxespad=0.15,
    )
    b.set(
        yscale="log",
        xscale="log",
        xlim=(0.76, 1450),
        ylim=(17, 2.0e9),
        xlabel=say("5° 除以每拍转角", "5° divided by turn per tick"),
    )
    b.set_xticks([1, 10, 100, 1000], ["1", "10", "100", "1,000"])
    b.set_yticks([1.0e2, 1.0e4, 1.0e6, 1.0e8])
    b.grid(axis="y")
    b.minorticks_off()
    finish(f, "beats")


def precision():
    f = canvas(3.03)
    a = panel(f, [0.08, 0.199, 0.411, 0.652])
    b = panel(f, [0.594, 0.199, 0.365, 0.652])
    label(f, 0.013, 0.94, "连续预报 96 帧的均方根误差", "RMS error across 96 forecast frames", size=9.45)
    label(f, 0.545, 0.94, "截断后保留的方向数", "Directions retained after truncation", size=9.45)
    for d, c, m in [(4, PLUM, "v"), (6, ORANGE, "s"), (8, BLUE, "o")]:
        r = sample("rounding", decimals=d)
        k = [int(v["frames"]) for v in r]
        for u, key in [(a, "rollout_rms"), (b, "rank")]:
            u.plot(
                k,
                [float(v[key]) for v in r],
                c=c,
                lw=1.67,
                marker=m,
                ms=5.8,
                markeredgecolor="white",
                mew=0.61,
                label=say(f"{d} 位", f"{d} decimals"),
            )
            u.set(xlim=(3.3, 16.7), xticks=k, xlabel=say("已知的连续帧数", "Frames supplied"))
            u.grid(axis="y")
    a.set(yscale="log", ylim=(1.0e-6, 1.3))
    a.set_yticks([1.0e-6, 1.0e-4, 1.0e-2, 1.0])
    a.minorticks_off()
    b.set(ylim=(25, 46), yticks=[28, 32, 36, 40, 44])
    b.legend(loc="center right", fontsize=8.5)
    finish(f, "precision")


def four():
    f = canvas(3.14)
    label(f, 0.019, 0.94, "四次读数能分出几类？", "How many distinct records?")
    label(f, 0.542, 0.94, "最接近的两张图", "The closest pair")
    a = panel(f, [0.068, 0.22, 0.408, 0.576])
    b = panel(f, [0.64, 0.22, 0.329, 0.576])
    series = [
        int(sample("readout_sets", mask="1" * j + "0" * (4 - j))[0]["numeric_classes"])
        for j in range(1, 5)
    ]
    cols = [BLUE] * 3 + [ORANGE]
    a.bar(range(4), series, color=cols, width=0.6)
    for i, n in enumerate(series):
        stamp(a, i, n + 55, str(n), cols[i], 9.85, True)
    a.set_ylim(0, 860)
    a.set_yticks([0, 360, 720])
    a.set_xticks([0, 1, 2, 3], ["3 / P₀", "3 / P₁", "4 / P₀", "5 / P₀"])
    a.set_xlabel(say("依次加入的拍数 / 测站", "New sample, tick / port"))
    a.grid(axis="y")
    label(f, 0.54, 0.81, "误差半径", "Error radius", SLATE, 8.25, False)
    ids = read("sample_limit")[0]
    x, y = [
        1.0e3 * float(sample("four_samples", pairing=ids[k])[0]["t5_P0"])
        for k in ("example_u", "example_v")
    ]
    lo, hi = sorted([x, y])
    for k, eps in enumerate((0.4, 0.6)):
        v = 1 - k
        for j, (pos, c) in enumerate([(lo, BLUE), (hi, ORANGE)]):
            t = v + (0.108 if not j else -0.108)
            b.plot([pos - eps, pos + eps], [t, t], c=c, lw=4, alpha=0.72)
            b.scatter([pos], [t], c=c, s=30, ec="white", lw=0.8, zorder=4)
        if k:
            b.axvspan(hi - eps, lo + eps, ymin=0.021, ymax=0.44, fc=PLUM, alpha=0.16)
    b.set(
        xlim=(-3.15, -0.53),
        ylim=(-0.45, 1.45),
        xticks=[-3, -2, -1],
        xlabel=say("第 5 拍读数 × 1,000", "Tick 5 reading × 1,000"),
    )
    b.set_yticks([1, 0], ["0.0004", "0.0006"])
    b.grid(axis="x")
    finish(f, "four")


if __name__ == "__main__":
    OUT.mkdir(exist_ok=True)
    for tag in ("zh", "en"):
        lang(tag)
        for func in (clock, twins, gallery, growth, probe, forecast, beats, precision, four):
            func()
    print("9 charts in two languages and two formats")

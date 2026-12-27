"""Bilingual figures from checked tables. Fonts are outlined in the SVGs."""

import os

import matplotlib as mpl
import numpy as np

mpl.use("Agg")
from math import comb

from matplotlib import font_manager as fm
from matplotlib import pyplot as plt
from matplotlib.patches import Circle, FancyArrowPatch, FancyBboxPatch, Rectangle

from model import HERE, LEFT, LETTERS, RIGHT, edges, read

OUT = HERE / "figures"
INK, MUTED, GRID = "#123048", "#466076", "#D8E4EB"
BLUE, RUST, TEAL, VIOLET = "#176699", "#BB481C", "#00766B", "#704A89"
COLD, WARM, MINT, LIGHT = "#E2F0FA", "#FCE9DD", "#DDF2EA", "#F4F7FA"
GOLD = "#E7AE43"


def lang(tag):
    global zh, suffix
    zh = tag == "zh"
    suffix = "-" + tag
    fonts = {x.name for x in fm.fontManager.ttflist}
    cjk = next(
        (
            n
            for n in [
                os.environ.get("NOTES_CJK_SANS"),
                "Hiragino Sans GB",
                "Noto Sans CJK SC",
                "Source Han Sans SC",
                "Microsoft YaHei",
            ]
            if n in fonts
        ),
        None,
    )
    if zh and cjk is None:
        raise ValueError("Set NOTES_CJK_SANS to a Chinese font")
    mpl.rcParams.update(
        {
            "font.family": ["DejaVu Sans"] + ([cjk] if zh else []),
            "font.size": 10.2,
            "text.color": INK,
            "axes.labelcolor": MUTED,
            "axes.spines.top": False,
            "axes.spines.right": False,
            "axes.spines.left": False,
            "axes.spines.bottom": False,
            "axes.axisbelow": True,
            "axes.labelpad": 6,
            "xtick.major.size": 0,
            "ytick.major.size": 0,
            "xtick.major.pad": 5,
            "ytick.major.pad": 5,
            "xtick.labelsize": 9.2,
            "ytick.labelsize": 9.2,
            "xtick.color": MUTED,
            "ytick.color": MUTED,
            "grid.color": GRID,
            "grid.linewidth": 0.75,
            "legend.frameon": False,
            "legend.fontsize": 9,
            "lines.solid_capstyle": "round",
            "mathtext.fontset": "dejavusans",
            "svg.fonttype": "path",
            "svg.hashsalt": "measure-again",
            "figure.facecolor": "white",
            "axes.facecolor": "white",
            "savefig.facecolor": "white",
        }
    )


def say(c, e):
    return c if zh else e


def finish(f, name):
    OUT.mkdir(exist_ok=True)
    for ext in ("png", "svg"):
        f.savefig(
            OUT / (name + suffix + "." + ext),
            dpi=300,
            metadata={"Date": None} if ext == "svg" else {},
        )
    svg = OUT / (name + suffix + ".svg")
    lines = svg.read_text(encoding="utf-8").splitlines()
    svg.write_text("\n".join(line.rstrip() for line in lines) + "\n", encoding="utf-8")
    plt.close(f)


def canvas(y):
    f = plt.figure(figsize=(7.2, y * 0.72))
    ax = f.add_axes([0, 0, 1, 1])
    ax.set(xlim=(0, 10), ylim=(0, y))
    ax.set_axis_off()
    return f, ax


def label(ax, x, y, s, c=INK, size=10, bold=False, **kw):
    ax.text(
        x,
        y,
        s,
        fontsize=size,
        color=c,
        ha=kw.pop("ha", "center"),
        va="center",
        weight="bold" if bold else "normal",
        **kw,
    )


def tile(ax, x, y, w, h, s="", fill=LIGHT, c=INK, fs=11, bold=True):
    ax.add_patch(
        FancyBboxPatch(
            (x - w / 2, y - h / 2),
            w,
            h,
            boxstyle="round,pad=0.01,rounding_size=0.08",
            fc=fill,
            ec="none",
        )
    )
    if s:
        label(ax, x, y, s, c, fs, bold)


def lead(ax, x, y, X, Y, c=GRID, arrow=False, lw=1.6):
    if arrow:
        ax.add_patch(
            FancyArrowPatch(
                (x, y), (X, Y), arrowstyle="-|>", mutation_scale=11, color=c, linewidth=lw
            )
        )
    else:
        ax.plot([x, X], [y, Y], color=c, lw=lw)


def example():
    row = next(r for r in read("nine") if r["archive"] == "+-+-++-+-")
    assert row["bright"] == "1" and row["target"] == "1"
    f, ax = canvas(4.42)
    label(
        ax,
        0.2,
        4.14,
        say("波穿过前八格", "Let waves traverse the first eight cells"),
        BLUE,
        11,
        True,
        ha="left",
    )
    label(ax, 8.69, 4.14, say("手翻一格", "Read one cell"), RUST, 11, True)
    for i, x in enumerate([2.03, 5.95]):
        for j in range(4):
            px = x + 0.85 * (j - 1.5)
            ch = row["archive"][i * 4 + j].replace("-", "−")
            tile(ax, px, 3.46, 0.73, 0.62, ch, COLD, BLUE, 16)
            if j % 2 == 0:
                a = px + 0.425
                val = "+" if row[f"arm{2 * i + j // 2 + 1}"] == "1" else "−"
                lead(ax, px, 3.05, a, 2.77, BLUE)
                lead(ax, px + 0.85, 3.05, a, 2.77, BLUE)
                label(ax, a, 2.54, val, BLUE, 15, True)
                lead(ax, a, 2.32, x, 2.01, BLUE)
        tile(
            ax,
            x,
            1.67,
            3.18,
            0.56,
            say(["同相    0", "反相    ½"][i], ["Agree    0", "Differ    ½"][i]),
            [LIGHT, MINT][i],
            [MUTED, TEAL][i],
        )
        lead(ax, x, 1.29, x, 0.92, TEAL)
        lead(ax, x, 0.92, 4, 0.92, TEAL)
    tile(ax, 8.69, 3.46, 0.73, 0.62, "−", WARM, RUST, 16)
    lead(ax, 8.69, 3.05, 8.69, 1.2, RUST, True)
    label(ax, 8.69, 0.87, r"$x_9=-1$", RUST, 12)
    lead(ax, 4, 0.92, 4, 0.69, TEAL)
    tile(
        ax,
        4,
        0.39,
        4.71,
        0.56,
        say("总表    ½    ·    亮了一对", "Total    ½    ·    one bright pair"),
        MINT,
        TEAL,
    )
    label(ax, 7.89, 0.36, r"$(-1)^1\times(-1)=+1$", INK, 12)
    finish(f, "nine")


def layers():
    f, ax = canvas(4.52)
    lead(ax, 5, 4.44, 5, 0.15, GRID, lw=1)
    for i, (p, near, far) in enumerate(
        ((LEFT, [1, 4, 5, 8], [3, 2, 7, 6]), (RIGHT, [1, 2, 7, 8], [3, 4, 5, 6]))
    ):
        title = say("甲乙"[i], "AB"[i]) + "     " + p
        x = 2.5 + 5 * i
        label(ax, x, 4.22, title, INK, 11.6, True)
        for group, y, c, t in [
            (near, 3.06, TEAL, say("近层", "Near")),
            (far, 1.4, RUST, say("远层", "Far")),
        ]:
            label(ax, x, y + 0.65, t, c, 9.6, True)
            pos = {a: x + 1.22 * (j - 1.5) for j, a in enumerate(group)}
            pairs = {}
            for a, (u, v) in zip(LETTERS, edges(tuple(map(int, p)))):
                if u in group and v in group:
                    pairs.setdefault(tuple(sorted((pos[u], pos[v]))), []).append(a)
            for (l, r), marks in pairs.items():
                for index, mark in enumerate(marks):
                    rise = (
                        -0.65
                        if mark == "O" and i
                        else ((0.265 if index == 0 else -0.265) if len(marks) > 1 else 0)
                    )
                    z = np.linspace(0, 1, 65)
                    col = VIOLET if i and mark in "EOP" else c
                    ax.plot(l + z * (r - l), y + rise * 4 * z * (1 - z), color=col, lw=1.65)
                    label(
                        ax,
                        (l + r) / 2,
                        y + rise,
                        mark,
                        col,
                        9.6,
                        True,
                        bbox={"facecolor": "white", "edgecolor": "none", "pad": 1},
                    )
            for v, X in pos.items():
                ax.add_patch(Circle((X, y), 0.19, color=c, zorder=4))
                label(ax, X, y, str(v), "white", 9.9, True, zorder=6)
        label(ax, x, 0.24, ["K E Q   /   C M N G O", "B H K   /   D E F O P"][i], MUTED, 9.2)
    finish(f, "layers")


def transition():
    f, ax = canvas(3.68)
    rows = {r["map"]: r for r in read("frontier") if r["T"] == "5"}
    for i, k in enumerate((0, 1, 2, 3, 4, 8)):
        x = 2.19 + 1.34 * i
        label(ax, x, 3.31, str(k), MUTED, 11.2, True)
        for j, p in enumerate((LEFT, RIGHT)):
            n = int(rows[p][f"k{k}"]) + 1
            color = (BLUE, RUST)[j]
            tile(ax, x, 2.58 - 0.87 * j, 1.18, 0.72, str(n), [COLD, WARM][j], color, 14)
        a, b = [int(rows[p][f"k{k}"]) for p in (LEFT, RIGHT)]
        v = say("甲", "A") if a < b else say("乙", "B") if b < a else "="
        if a == b:
            label(ax, x, 0.73, v, MUTED, 12)
        else:
            tile(ax, x, 0.73, 0.6, 0.57, v, BLUE if a < b else RUST, "white", 11)
    for y, t in zip(
        (3.31, 2.58, 1.71, 0.73),
        [
            say("可翻格数", "Cells"),
            say("甲所需档数", "Bins on A"),
            say("乙所需档数", "Bins on B"),
            say("谁省一档", "Cheaper"),
        ],
    ):
        label(ax, 0.13, y, t, MUTED, 9.9, True, ha="left")
    finish(f, "reversal")


def energy():
    rows = [r for r in read("energy") if r["model"] == "relay"]
    t = [int(v["T"]) for v in rows]
    cost = [float(v["approx"]) for v in rows]
    f = plt.figure(figsize=(7.2, 3.21))
    ax = f.add_axes([0.107, 0.19, 0.846, 0.70])
    ax.grid(axis="y")
    ax.plot(t, cost, color=BLUE, marker="o", markersize=3.7, lw=1.65)
    ax.set(
        xlim=(0.2, 33),
        ylim=(8, 186),
        yticks=[20, 60, 100, 140, 180],
        xticks=[1, 4, 8, 11, 16, 20, 24, 28, 32],
        xlabel=say("每臂的层数  T", "Layers per arm  T"),
    )
    ax.text(
        0,
        1.083,
        say(
            "发射能量 / 容许误差    ·    严格超过曲线才有保证",
            "Launch energy / error bound    ·    stay strictly above the curve",
        ),
        transform=ax.transAxes,
        color=INK,
        weight="bold",
    )
    for tick, offset in [(8, (-2, 18)), (16, (0, 23)), (32, (-32, -39))]:
        y = cost[tick - 1]
        c = RUST if tick == 8 else TEAL
        ax.scatter(tick, y, s=54, marker="o", color=c, zorder=4, edgecolor="white", linewidth=1)
        n = rows[tick - 1]["bins"]
        ax.annotate(
            say(f"{n} 档", f"{n} bins") + "   " + f"{y:.2f}",
            (tick, y),
            xytext=offset,
            textcoords="offset points",
            fontsize=9.4,
            ha="center",
            weight="bold",
            color=c,
        )
    finish(f, "energy")


def rigidity():
    f, ax = canvas(3.24)
    xs = np.linspace(1.06, 8.94, 5)
    for x in (xs[1:] + xs[:-1]) / 2:
        lead(ax, x, 0.85, x, 2.84, GRID, lw=1)
    for j, x in enumerate(xs):
        c = TEAL if j % 2 == 0 else RUST
        label(ax, x, 2.94, "+" if j % 2 == 0 else "−", c, 15, True)
        n = comb(4, j)
        ax.add_patch(
            Rectangle((x - 0.41, 0.82), 0.82, 0.23 * n, fc=MINT if j % 2 == 0 else WARM, ec=c, lw=1)
        )
        label(ax, x, 0.82 + 0.23 * n + 0.2, f"{n}/16", c, 10.4, True)
        label(ax, x, 0.49, ["0", "¼", "½", "¾", "1"][j], INK, 11)
    lead(ax, 0.3, 0.82, 9.7, 0.82, MUTED, lw=1)
    label(ax, 5, 0.14, say("总能量占满量程的比例", "Fraction of full scale"), MUTED, 9.4)
    finish(f, "grid")


def gaussian():
    f = plt.figure(figsize=(7.2, 3.38))
    ax = f.add_axes([0.09, 0.198, 0.88, 0.65])
    x = np.linspace(-3.6, 5.6, 900)
    item = next(r for r in read("gaussian") if r["b"] == "2" and float(r["range_over_sigma"]) == 2)
    t, u = map(float, item["thresholds"].split())

    def phi(x):
        return np.exp(-x * x / 2) / np.sqrt(2 * np.pi)

    a = (phi(x) + phi(x - 2)) / 4
    b = phi(x - 1) / 2
    ax.set(
        xlim=(x[0], x[-1]),
        ylim=(0, 0.224),
        xticks=range(-3, 6),
        yticks=[0, 0.05, 0.1, 0.15, 0.2],
        xlabel=say("读数 / 噪声标准差", "Reading / noise standard deviation"),
    )
    ax.fill_between(x, a, b, where=a >= b, color=MINT)
    ax.fill_between(x, a, b, where=a < b, color=WARM)
    ax.plot(x, a, color=TEAL, lw=2.4, label=say("偶数对亮", "Even"))
    ax.plot(x, b, color=RUST, lw=2.1, ls="--", label=say("奇数对亮", "Odd"))
    for v in [t, u]:
        ax.axvline(v, color=INK, lw=1, ls=":")
        ax.text(
            v,
            0.227,
            f"{v:.3f}".replace("-", "−"),
            ha="center",
            va="bottom",
            fontsize=9.6,
            weight="bold",
        )
    ax.axhline(0, color=MUTED, lw=1)
    ax.legend(loc="upper right", ncol=1)
    ax.text(
        0,
        1.14,
        say("含先验权重的概率密度", "Prior-weighted density"),
        color=INK,
        fontsize=10,
        weight="bold",
        transform=ax.transAxes,
    )
    finish(f, "gaussian")


def gains():
    f = plt.figure(figsize=(7.2, 3.44))
    ax = f.add_axes([0.113, 0.235, 0.849, 0.64])
    for b, c, mk in zip(range(1, 5), [BLUE, TEAL, RUST, VIOLET], "osD^"):
        rows = [r for r in read("gaussian") if int(r["b"]) == b]
        ax.plot(
            [float(v["range_over_sigma"]) for v in rows],
            [float(v["advantage"]) for v in rows],
            lw=1.55,
            marker=mk,
            ms=4.3,
            color=c,
            label=f"b = {b}",
        )
    ax.set(xscale="log", yscale="log", ylim=(1e-7, 1.4), xlim=(0.11, 17))
    ax.grid()
    ax.set_xticks([0.125, 0.25, 0.5, 1, 2, 4, 8, 16], ["⅛", "¼", "½", "1", "2", "4", "8", "16"])
    ax.set_yticks([1, 1e-2, 1e-4, 1e-6], ["1", r"$10^{-2}$", r"$10^{-4}$", r"$10^{-6}$"])
    ax.set_xlabel(say("满量程 / 噪声标准差", "Full scale / noise standard deviation"))
    ax.legend(loc="lower right", ncol=2)
    ax.text(
        0,
        1.08,
        say(
            "比抛硬币多出的优势    1 − 2 × 错误率",
            "Advantage over guessing    1 − 2 × error probability",
        ),
        transform=ax.transAxes,
        weight="bold",
    )
    finish(f, "gains")


def calibration():
    f = plt.figure(figsize=(7.2, 3.25))
    ax = f.add_axes([0.097, 0.208, 0.876, 0.655])
    rows = read("calibration")
    x = np.array([float(v["drift_approx"]) * 1e9 for v in rows])
    y = np.array([float(v["max_error_approx"]) * 1e10 for v in rows])
    stop = float(read("calibration_root")[0]["approx"]) * 1e9
    x, y = np.r_[x[x < stop], stop], np.r_[y[x < stop], 0]
    ax.fill_between(x, 0, y, color=MINT)
    ax.plot(x, y, color=TEAL, lw=2.2)
    ax.grid()
    ax.scatter([0, stop], [y[0], 0], s=38, c="white", edgecolors=TEAL, lw=1.7, zorder=4)
    ax.text(0.09, 1.94, "1.9360", color=TEAL, ha="left", fontsize=10, weight="bold")
    ax.text(2.56, 0.18, "2.5298", color=RUST, ha="right", fontsize=10, weight="bold")
    ax.text(0.23, 0.65, say("仍能保底", "Guaranteed"), color=TEAL, weight="bold", fontsize=12)
    ax.text(
        1.52, 1.43, say("可发生碰撞", "Collisions possible"), color=RUST, weight="bold", fontsize=11
    )
    ax.set(
        ylim=(-0.04, 2.12),
        xlim=(-0.03, 2.65),
        xticks=[0, 0.5, 1, 1.5, 2, 2.5],
        yticks=[0, 0.5, 1, 1.5, 2],
    )
    ax.text(
        0,
        1.1,
        say("读出绝对误差上限", "Readout error bound") + r"   (10⁻¹⁰)",
        transform=ax.transAxes,
        weight="bold",
    )
    ax.set_xlabel(say("上环权重份额的绝对漂移", "Absolute drift of the upper share") + r"   (10⁻⁹)")
    finish(f, "calibration")


def first_question():
    f, ax = canvas(4.03)
    for i, p in enumerate([LEFT, RIGHT]):
        x = 2.5 + 5 * i
        mid = p.index("1")
        assert (
            (mid, 1) in edges(tuple(map(int, p)))
            if i == 0
            else (mid, 1) not in edges(tuple(map(int, p)))
        )
        label(ax, x, 3.75, say("甲乙"[i], "AB"[i]) + "     " + p, INK, 11, True)
        l, r = x - 1.24, x + 1.24
        h = 0.99
        for px, ch, col in ((l, "A", BLUE), (r, "J", RUST)):
            lead(ax, x, 3.13, px, h, col, lw=2.55)
            label(
                ax,
                (x + px) / 2,
                2.07,
                ch,
                col,
                12,
                True,
                bbox={"facecolor": "white", "edgecolor": "none", "pad": 1.5},
            )
        if i == 0:
            ax.plot([l, r], [h, h], ls=(0, (3, 2)), color=TEAL, lw=2.1)
        label(
            ax,
            x,
            h,
            ["K", "?"][i],
            [TEAL, MUTED][i],
            12,
            True,
            bbox={"facecolor": "white", "edgecolor": "none", "pad": 1.6},
        )
        for X, Y, k in ((x, 3.13, 0), (l, h, 1), (r, h, mid)):
            ax.add_patch(Circle((X, Y), 0.221, color=INK, zorder=4))
            label(ax, X, Y, str(k), "white", 10.5, True, zorder=6)
        if i == 0:
            tile(
                ax,
                x,
                0.32,
                3.96,
                0.48,
                say("能   ·   补 K 后闭合", "Yes   ·   K closes the loop"),
                MINT,
                TEAL,
                10.3,
            )
        else:
            tile(
                ax,
                x,
                0.32,
                3.96,
                0.48,
                say("不能   ·   缺边", "No   ·   no closing edge"),
                WARM,
                RUST,
                10.3,
            )
    lead(ax, 5, 3.95, 5, 0.1, GRID, lw=1)
    finish(f, "triangle")


def splits():
    f, ax = canvas(3.25)
    for y, tag, c in [
        (2.53, say("不查档", "No file"), 120),
        (1.04, say("可查一格", "One entry"), 336),
    ]:
        x = 0.24 + 9.52 * c / 720
        label(ax, 0.24, y + 0.36, tag, INK, 10, True, ha="left")
        for a, b, col, w in [
            (0.24, x, TEAL, say("能  ", "Yes  ") + str(c)),
            (x, 9.76, BLUE, say("不能  ", "No  ") + str(720 - c)),
        ]:
            ax.add_patch(Rectangle((a, y - 0.59), b - a, 0.69, fc=col, ec="white", lw=1))
            label(ax, (a + b) / 2, y - 0.24, w, "white", 10.4, True)
    ax.plot([5, 5], [0.24, 2.79], color=GOLD, lw=1.55, ls=(0, (2, 2)))
    label(ax, 5, 3.02, say("正中   360", "Half   360"), MUTED, 9.9, True)
    finish(f, "first")


def lengths():
    f, ax = canvas(4.29)
    data = read("lengths")
    for z in range(5, 16):
        x = 2.27 + 0.73 * (z - 5)
        label(ax, x, 0.47, str(z), MUTED, 10)
    for i, (g, col) in enumerate(zip(("plain", "clock", "file"), [RUST, BLUE, TEAL])):
        base = 3.06 - i * 1.13
        line = {int(r["depth"]): int(r["maps"]) for r in data if r["mode"] == g}
        label(
            ax,
            0.12,
            base + 0.32,
            say(["不限时", "指定时限", "可翻一格"][i], ["No limit", "Timed", "One cell"][i]),
            col,
            10,
            True,
            ha="left",
        )
        lead(ax, 1.88, base, 9.96, base, GRID, lw=1.05)
        for j, n in line.items():
            x = 2.27 + 0.73 * (j - 5)
            height = n * 0.00161
            ax.add_patch(Rectangle((x - 0.247, base), 0.494, height, color=col))
            label(ax, x, base + height + 0.162, str(n), col, 8.9, True)
    label(
        ax,
        5,
        0.127,
        say("认出一张地图所用的问数", "Questions used to identify one map"),
        MUTED,
        9.2,
    )
    finish(f, "lengths")


def twins():
    f, ax = canvas(3.84)
    for i, p in enumerate(("012345678", "012354678")):
        x = 2.51 + i * 4.96
        label(ax, x, 3.53, p, INK, 11, True)
        v = [x + (j - 4.5) * 1.22 for j in (3, 4, 5, 6)]
        for j, X in enumerate(v):
            for y, col, num in ((2.82, BLUE, j + 3), (1.05, RUST, j + 3)):
                if j < 3:
                    lead(ax, X, y, X + 1.22, y, col, lw=1.8)
                ax.add_patch(Circle((X, y), 0.188, color=col, zorder=5))
                label(ax, X, y, str(num), "white", 9.4, True, zorder=6)
            Y = v[int(p[j + 3]) - 3]
            lead(ax, X, 2.59, Y, 1.28, TEAL if j in (1, 2) else GRID, lw=2.2)
        label(
            ax,
            x,
            0.40,
            say("第 8 步   ·   DM  ", "Step 8   ·   DM  ")
            + say(["能", "不能"][i], ["yes", "no"][i]),
            [TEAL, RUST][i],
            10.1,
            True,
        )
    lead(ax, 5, 3.72, 5, 0.12, GRID, lw=1)
    finish(f, "twins")


def waiting():
    costs = {int(row["limit"]): 0 for row in read("batches")}
    for row in read("batches"):
        n = int(row["limit"])
        costs[n] = max(costs[n], int(row["bits_used"]))
    assert costs == {1: 18, 2: 13, 3: 11, 6: 10}
    f, ax = canvas(3.74)
    label(
        ax,
        0.18,
        3.46,
        say("最坏需要的回答位数", "Worst-case reply bits"),
        INK,
        11.2,
        True,
        ha="left",
    )
    for i in range(1, 7):
        n = min(v for k, v in costs.items() if k <= i)
        x = 0.97 + 1.62 * (i - 1)
        col = TEAL if n == 10 else BLUE if n == 11 else RUST
        ax.add_patch(Rectangle((x - 0.41, 0.85), 0.82, 0.111 * n, fc=col, lw=0))
        label(ax, x, 0.85 + 0.111 * n + 0.21, str(n), col, 11.5, True)
        label(ax, x, 0.57, str(i), INK, 10.2, True)
    lead(ax, 0.21, 0.85, 9.79, 0.85, MUTED, lw=1)
    ax.plot([0.2, 9.75], [1.96, 1.96], color=TEAL, lw=1.3, ls=(0, (2, 3)))
    label(ax, 5, 0.16, say("允许几轮信件往返", "Maximum number of rounds"), MUTED, 10)
    finish(f, "mail")


def two_letters():
    f, ax = canvas(3.81)
    data = [r for r in read("batches") if r["limit"] == "2"]
    p = next(r for r in data if r["leaf"] == LEFT)
    l = data[int(p["parent"])]
    assert (p["reply"], l["reply"]) == ("011001", "1111011")
    for i, (a, b) in enumerate([(data[0], l), (l, p)]):
        y = 3.47 - 1.86 * i
        label(
            ax,
            0.21,
            y,
            say("第 " + str(i + 1) + " 封", "Letter " + str(i + 1)),
            INK,
            11,
            True,
            ha="left",
        )
        label(
            ax,
            9.73,
            y,
            a["maps"] + "   →   " + b["maps"] + say(" 张图", " maps"),
            BLUE,
            10.6,
            True,
            ha="right",
        )
        for j, (ch, bit) in enumerate(zip(a["tests"].split(), b["reply"], strict=True)):
            X = 0.87 + 1.37 * j
            tile(ax, X, y - 0.85, 1.18, 1.02, "", MINT if bit == "1" else WARM)
            label(ax, X, y - 0.65, ch, INK, 10, True)
            label(ax, X, y - 1.09, bit, TEAL if bit == "1" else RUST, 12.5, True)
    finish(f, "letters")


def errors():
    """Two maps and two possible stories for a persistent wrong answer."""
    from fixed import direct_tests
    from model import MAPS, name

    labels, words = direct_tests()
    by_map = dict(zip(map(name, MAPS), words, strict=True))
    lists = {r["rule"]: r["tests"].split() for r in read("reliable")}
    a, b = "014358627", "015348627"
    f, ax = canvas(3.35)
    for col, key in enumerate(("d3", "once")):
        left = col * 5.15
        label(
            ax,
            left + 0.05,
            3.12,
            say("37 题　重复确认", "37 questions · repeat")
            if not col
            else say("49 题　换一种问法", "49 questions · change test"),
            INK,
            11.8,
            True,
            ha="left",
        )
        diff = [q for q in lists[key] if ((by_map[a] ^ by_map[b]) >> labels.index(q)) & 1]
        assert diff == (["EF", "EO", "FO"] if col else ["EF", "FO", "FO"])
        for j, q in enumerate(diff):
            label(ax, left + 2.56 + 0.86 * j, 2.53, q, MUTED, 11, True)
        for i, (p, wrong) in enumerate(((a, "FO"), (b, "EF"))):
            y = 1.98 - i * 0.88
            label(ax, left + 0.05, y + 0.13, p, INK, 11.7, True, ha="left")
            label(
                ax,
                left + 0.05,
                y - 0.19,
                say(wrong + " 一直答反", wrong + " inverted"),
                RUST,
                9.6,
                False,
                ha="left",
            )
            for j, q in enumerate(diff):
                bit = ((by_map[p] >> labels.index(q)) & 1) ^ (q == wrong)
                tile(
                    ax,
                    left + 2.56 + 0.86 * j,
                    y,
                    0.73,
                    0.71,
                    str(bit),
                    WARM if q == wrong else COLD,
                    RUST if q == wrong else INK,
                    14,
                )
        label(
            ax,
            left + 2.37,
            0.26,
            (
                say("同一封回信", "Same reply")
                if not col
                else say("中间一位分开两图", "The middle bit separates")
            ),
            TEAL if col else RUST,
            11,
            True,
        )
    lead(ax, 4.93, 0.09, 4.93, 3.26, GRID)
    finish(f, "errors")


if __name__ == "__main__":
    for tag in ("zh", "en"):
        lang(tag)
        for make in (
            example,
            layers,
            transition,
            energy,
            rigidity,
            gaussian,
            gains,
            calibration,
            first_question,
            splits,
            lengths,
            twins,
            waiting,
            two_letters,
            errors,
        ):
            make()
        print(tag, "figures written")

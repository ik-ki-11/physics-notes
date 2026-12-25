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
    with (ROOT / "tables" / (name + ".csv")).open(encoding="utf-8") as file:
        return list(csv.DictReader(file))


OUT = ROOT / "figures"
INK = "#132D42"
SLATE = "#496174"
BLUE = "#126291"
ORANGE = "#BC471B"
JADE = "#007966"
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
            "svg.hashsalt": "quiet9",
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


from matplotlib.patches import Ellipse
from matplotlib.lines import Line2D
from matplotlib.ticker import FuncFormatter


def col(rows, name):
    return np.asarray([float(r[name]) for r in rows])


def plain(a, which="y"):
    a.grid(axis=which)
    a.tick_params(labelsize=8.55)


def title(f, c, e):
    label(f, 0.04, 0.93, c, e, size=12.15)


def note(f, c, e):
    label(f, 0.04, 0.052, c, e, col=SLATE, size=8.3, bold=False)


def road(a, code):
    p = list(map(int, code))
    angle = np.pi / 2 - np.arange(9) * np.pi * 2 / 9
    z = np.column_stack([np.cos(angle), np.sin(angle)])
    a.axis("off")
    a.set_aspect("equal")
    a.set_xlim(-1.29, 1.29)
    a.set_ylim(-1.18, 1.21)
    path = np.r_[np.arange(9), 0]
    a.plot(*z[path].T, color=BLUE, lw=2.65)
    x = z[np.argsort(p)]
    for j in range(9):
        u, v = x[j], x[(j + 1) % 9]
        shared = np.linalg.norm(v - u) < 0.8
        a.add_patch(
            FancyArrowPatch(
                u,
                v,
                arrowstyle="-",
                connectionstyle=f"arc3,rad={.36 if shared else 0}",
                shrinkA=0,
                shrinkB=0,
                lw=1.55,
                color=ORANGE,
                linestyle=(0, (3, 1.35)),
            )
        )
    for i, (u, v) in enumerate(z):
        on = i % 3 == 0
        a.scatter(
            [u],
            [v],
            s=170 if on else 128,
            color=INK if on else "white",
            edgecolors=INK,
            lw=0.85,
            zorder=4,
        )
        stamp(a, u, v, str(i), "white" if on else INK, 8.5, True, zorder=5)


def apparatus():
    f = canvas(3.95)
    title(f, "九个位置，两条轨道，三个听筒", "Nine sites, two routes, three listening posts")
    a = panel(f, [0.04, 0.555, 0.92, 0.29], True)
    a.set(xlim=(-0.55, 8.55), ylim=(-0.36, 1.36))
    p = list(map(int, read("turn")[0]["pairing"]))
    for i, j in enumerate(p):
        a.plot(
            [i, j],
            [1, 0],
            lw=1.8 if i % 3 == 0 else 1.15,
            color=JADE if i % 3 == 0 else "#95aabe",
            zorder=1,
        )
    for y, c in [(1, BLUE), (0, ORANGE)]:
        a.plot([-0.52, 8.52], [y, y], lw=1.65, color=c)
        for i in range(9):
            a.scatter(
                [i],
                [y],
                s=220,
                c=INK if i % 3 == 0 else "white",
                edgecolors=INK if i % 3 == 0 else c,
                linewidths=1.4,
                zorder=2,
            )
            stamp(a, i, y, str(i), "white" if i % 3 == 0 else c, 9.5, True, zorder=3)
    a = panel(f, [0.084, 0.185, 0.871, 0.28])
    data = np.loadtxt(ROOT / "inputs/first.csv", skiprows=1, delimiter=",")
    hold = col(read("forecast")[:24], "truth").reshape(8, 3)
    y = np.vstack([data[:, 1:], hold])
    a.axvspan(20.5, 28.4, color=SKY, zorder=0)
    for i, c in enumerate((BLUE, ORANGE, JADE)):
        a.plot(np.arange(len(y)), y[:, i], color=c, lw=1.15, marker="o", ms=2.5)
    a.set(
        xlim=(-0.3, 28.3),
        xticks=[0, 4, 8, 12, 16, 20, 24, 28],
        ylim=(-3.2, 3.1),
        yticks=[-2, 0, 2],
    )
    plain(a)
    label(f, 0.088, 0.507, "已读的 21 帧", "21 observed frames", size=9.25)
    label(f, 0.842, 0.507, "留出检验", "Held out", col=BLUE, size=9.25, ha="center")
    note(
        f,
        "同一列波一直在走。每条斜线把两条轨道各一格配在一起，首尾相接。",
        "The two routes wrap around. A connecting line pairs slots at the same site.",
    )
    finish(f, "apparatus")


def twins():
    f = canvas(4.4)
    title(f, "两张地图，三个听筒，一模一样的声音", "Two maps. The same three signals forever.")
    codes = [sample("edges", example=g)[0]["pairing"] for g in "AB"]
    for i, p in enumerate(codes):
        a = panel(f, [0.035 + 0.48 * i, 0.395, 0.45, 0.429])
        road(a, p)
        lab = "A" if i == 0 else "B"
        n = len(sample("edges", example=lab))
        label(
            f,
            0.254 + 0.48 * i,
            0.837,
            f"{lab}   /   {n} 条不同的边",
            f"{lab}   /   {n} distinct edges",
            ha="center",
            size=9.6,
        )
    a = panel(f, [0.081, 0.151, 0.867, 0.185])
    d = read("twins")[:40]
    for k, c in enumerate((BLUE, ORANGE, JADE)):
        a.plot(col(d, "tick"), col(d, "P" + str(k)), color=c, lw=1.25, marker=".", ms=3)
    a.set(xlim=(0, 39), xticks=[0, 10, 20, 30, 39], ylim=(-3.44, 3.2), yticks=[-2, 0, 2])
    plain(a)
    note(
        f,
        "黑点是听筒。两图初态可以不同，下方三条曲线在两图逐点重合。",
        "Dark dots mark ports. Different initial states make all three traces coincide.",
    )
    finish(f, "twins")


def twelve():
    f = canvas(3.67)
    title(f, "第十二帧留下唯一解，也留下一个近邻", "Frame 12 leaves a unique answer and a near miss")
    a = panel(f, [0.111, 0.234, 0.39, 0.531])
    b = panel(f, [0.626, 0.234, 0.328, 0.531])
    d = read("prefix")[:14]
    a.step(col(d, "frames"), col(d, "compatible"), where="post", color=BLUE, lw=1.9)
    a.scatter(col(d, "frames"), col(d, "compatible"), c=BLUE, s=12)
    a.scatter([12], [1], c=ORANGE, s=24, zorder=4)
    stamp(a, 11.13, 658, "522", BLUE, 9, True)
    stamp(a, 12.65, 106, "1", ORANGE, 10, True)
    a.set(
        xlim=(0.6, 14.4),
        xticks=[1, 4, 7, 10, 12, 14],
        ylim=(-35, 800),
        yticks=[0, 240, 480, 720],
        xlabel=say("帧数", "Frames"),
    )
    d = read("separation")[:6]
    b.set_yscale("log")
    b.plot(col(d, "frames"), col(d, "l2_distance"), lw=1.7, c=JADE, marker="o", ms=4)
    b.scatter([12], [float(d[0]["l2_distance"])], s=24, c=ORANGE, zorder=3)
    stamp(b, 14.1, 0.0052, "0.00406", ORANGE, 8.55, True, "left")
    b.set(
        xlim=(11, 37),
        xticks=[12, 16, 21, 28, 36],
        ylim=(0.002, 3.1),
        yticks=[0.01, 0.1, 1],
        xlabel=say("帧数", "Frames"),
    )
    b.yaxis.set_major_formatter(FuncFormatter(lambda x, pos: f"{x:g}"))
    b.tick_params(which="minor", length=0)
    for a, x, c, e in [
        (a, 0.111, "仍相容的地图数", "Compatible maps"),
        (b, 0.626, "最近错图的残差", "Nearest wrong fit"),
    ]:
        plain(a)
        label(f, x, 0.812, c, e, size=9.6)
    note(
        f,
        "两图均固定真转角。允许转角连续变化的另一次精确消元也只留下同一解。",
        "Both plots fix the true turn. Exact elimination also allows the angle to vary.",
    )
    finish(f, "twelve")


def rain():
    f = canvas(3.6)
    title(f, "时间加长，误差会停在哪儿？", "When does waiting stop helping?")
    a = panel(f, [0.104, 0.21, 0.847, 0.56])
    for r, c in [(1, ORANGE), (0.97, BLUE)]:
        m = sample("contrast", retention=r)
        x = np.log2(col(m, "frames"))
        a.plot(x, col(m, "sd_A"), lw=2.3, c=c, marker="o", ms=4.3)
    a.plot(x, col(m, "iid_A"), lw=1.3, c=SLATE, ls="--")
    a.set_yscale("log")
    a.set(
        xlim=(4.88, 15.15),
        xticks=[5, 7, 9, 11, 13, 15],
        xticklabels=["32", "128", "512", "2,048", "8,192", "32,768"],
        ylim=(0.0065, 0.65),
        yticks=[0.01, 0.03, 0.1, 0.3],
    )
    a.yaxis.set_major_formatter(FuncFormatter(lambda x, pos: f"{x:g}"))
    a.tick_params(which="minor", length=0)
    plain(a)
    stamp(a, 11.2, 0.445, say("只有初态随机", "Random start only"), ORANGE, 9.25, True)
    stamp(a, 12.7, 0.052, say("持续有新涨落", "Fresh fluctuations"), BLUE, 9.1, True)
    stamp(a, 8.85, 0.018, say("假设各项独立", "Treating products as independent"), SLATE, 8.2)
    label(f, 0.105, 0.821, "同一延迟乘积平均值的标准差", "SD of the same lag-product average", size=9.4)
    note(
        f,
        "横轴是记录帧数。两组都有仪器噪声。虚线忽略了同一条记录里的时间相关。",
        "Frames on the horizontal axis. Both cases include noise. Dashes ignore time dependence.",
    )
    finish(f, "rain")


def atlas():
    f = canvas(3.85)
    title(f, "720 根刻线，最挤的两根相差多少？", "How close are the closest two marks?")
    d = read("two_ports")
    x = (col(d, "lower") + col(d, "upper")) / 2
    a = panel(f, [0.085, 0.60, 0.86, 0.17])
    a.vlines(x, 0, 1, color=BLUE, lw=0.56, alpha=0.66)
    a.set(xlim=(-0.26, 0.31), xticks=np.arange(-0.2, 0.31, 0.1), yticks=[])
    plain(a, "x")
    i = np.argmin(np.diff(x))
    mid = x[i : i + 2].mean()
    a.plot([mid], [1.175], marker="v", ms=7, color=ORANGE, clip_on=False)
    label(f, 0.087, 0.82, "按理论比值从小到大排列", "Ordered population ratios", size=9.1)
    b = panel(f, [0.084, 0.186, 0.86, 0.254], True)
    b.set(xlim=(-0.5, 1.5), ylim=(0, 1))
    b.plot([-0.3, 1.3], [0.5, 0.5], color=GRID, lw=2)
    for j in (0, 1):
        b.plot([j, j], [0.31, 0.68], lw=2.3, c=ORANGE)
        stamp(b, j, 0.885, d[i + j]["pairing"], INK, 9.3, True)
        stamp(b, j, 0.119, f"{x[i+j]:.9f}", SLATE, 8.85)
    b.annotate(
        "",
        (0.975, 0.5),
        (0.025, 0.5),
        arrowprops=dict(arrowstyle="<->", color=ORANGE, lw=1),
    )
    stamp(b, 0.50, 0.77, r"$> 3.5 \times 10^{-6}$", ORANGE, 10.4, True)
    label(f, 0.087, 0.485, "放大", "Zoom", col=ORANGE, size=8.7)
    note(
        f,
        "每根刻线代表一张地图。数字显示区间中点，下界使用精确端点。",
        "One mark per map. Labels are interval midpoints. The bound uses exact endpoints.",
    )
    finish(f, "atlas")


def challenge():
    f = canvas(4.3)
    title(f, "同一段自然涨落，两种读法", "Same fluctuations, two ways of reading them")
    a = panel(f, [0.068, 0.613, 0.88, 0.197])
    y = np.loadtxt(ROOT / "inputs/only_two.csv.gz", delimiter=",", skiprows=1, max_rows=170)
    for k, c in enumerate((BLUE, ORANGE)):
        h = y[:, k + 1]
        a.plot(y[:, 0], h, lw=1.02, color=c)
    a.axhline(0, c=SLATE, lw=0.55, zorder=-1)
    a.set(xlim=(0, 169), ylim=(-3.5, 5.05), yticks=[-2, 0, 2, 4], xticks=[])
    plain(a)
    label(f, 0.068, 0.854, "两个测站的前 170 帧", "The first 170 frames at two ports", size=9.1)
    a = panel(f, [0.195, 0.166, 0.688, 0.3], True)
    a.set(xlim=(0, 720), ylim=(-0.58, 2.55))
    data = read("two_score")
    for j, v in enumerate(data):
        for k, c, key in [(0, ORANGE, "nearest_right"), (1, BLUE, "right")]:
            pos = (1 - j) * 1.65 + 0.55 * (1 - k)
            raw = int(v[key])
            a.barh(pos, 720, 0.40, color="#E7EEF3")
            a.barh(pos, raw, 0.40, color=c)
            if raw < 10:
                a.plot([raw, raw], [pos - 0.19, pos + 0.19], lw=1.4, color=c)
            stamp(a, raw + 13, pos, str(raw), c, 9.8, True, "left", clip_on=False)
        stamp(
            a,
            -22,
            (1 - j) * 1.65 + 0.27,
            f"{int(v['frames']):,}",
            INK,
            9.3,
            True,
            "right",
            clip_on=False,
        )
    label(f, 0.066, 0.52, "帧数", "Frames", size=9, col=SLATE)
    label(f, 0.195, 0.52, "单一比值", "One ratio", size=9.4, col=ORANGE)
    label(f, 0.468, 0.52, "多组相关联合拟合", "Joint correlation fit", size=9.4, col=BLUE)
    label(f, 0.944, 0.52, "认对 / 720", "Right / 720", size=8.9, col=SLATE, ha="right")
    note(
        f,
        "合成实验。每张图只听一段记录。单一比值法还预先得知了真实转角和衰减。",
        "Synthetic, one record per map. Only the ratio method gets the true turn and decay.",
    )
    finish(f, "challenge")


def mistake():
    f = canvas(3.55)
    title(f, "那张认错的地图，什么时候翻了盘？", "When did the losing map take the lead?")
    a = panel(f, [0.107, 0.236, 0.84, 0.514])
    for n, c, dy in [(18, BLUE, -0.014), (36, ORANGE, 0.014)]:
        p = sample("mistake", lags=n, truth=1)
        q = sample("mistake", lags=n, truth=0)
        diff = 100 * (col(q, "loss") - col(p, "loss")) / (col(p, "loss") + col(q, "loss"))
        a.plot(
            np.arange(len(p)) + dy,
            diff,
            lw=1.65,
            c=c,
            marker="o" if n == 18 else "s",
            ms=4.6,
        )
    a.axhline(0, c=INK, lw=0.9)
    a.axvspan(1.5, 3.5, facecolor=SAND, zorder=-5)
    a.set(
        xlim=(-0.2, 5.2),
        xticks=range(6),
        xticklabels=["4,096", "16,384", "32,768", "65,536", "98,304", "131,072"],
        xlabel=say("持续观测的帧数", "Frames in the same record"),
        ylim=(-13, 13),
        yticks=[-10, -5, 0, 5, 10],
    )
    plain(a)
    label(f, 0.11, 0.818, "相对损失差（%）", "Relative loss difference (%)", size=9.4)
    label(f, 0.612, 0.818, "18 个延迟", "18 lags", col=BLUE, size=9.15)
    label(f, 0.79, 0.818, "36 个延迟", "36 lags", col=ORANGE, size=9.15)
    stamp(a, 2.5, 7, say("错图暂时领先", "Wrong map leads"), ORANGE, 9.1, True)
    note(
        f,
        "正值表示真图更好。纵轴为错图损失减去真图损失，除以二者之和。",
        "Positive favours the truth. Difference (wrong minus true) divided by the sum.",
    )
    finish(f, "mistake")


def watch():
    f = canvas(3.36)
    title(f, "两条记录，开头都选反了", "Both records point the wrong way at first")
    a = panel(f, [0.103, 0.236, 0.859, 0.514])
    cut = float(read("watch")[0]["cut"])
    lim = (0.143, 0.224)
    a.axhspan(cut, lim[1], color=SKY, zorder=-6)
    a.axhspan(lim[0], cut, color="#FFF5EA", zorder=-6)
    a.axhline(cut, color=SLATE, ls=(0, (4, 3)), lw=1)
    for i, colour, marker in (("A", BLUE, "o"), ("B", ORANGE, "s")):
        rows = sample("watch", truth=i)[1:]
        n = col(rows, "frames")
        a.plot(
            np.log2(n),
            col(rows, "observed"),
            color=colour,
            marker=marker,
            ms=5,
            lw=1.75,
            mec="white",
            mew=0.6,
        )
    a.set(
        xticks=np.log2(n),
        xticklabels=["4,096", "16,384", "65,536", "262,144", "1.05M", "4.19M", "16.15M"],
        yticks=[0.15, 0.17, 0.19, 0.21],
        xlim=(11.66, 24.38),
        ylim=lim,
        xlabel=say("同一条记录的帧数（对数轴）", "Ticks elapsed in each record (log scale)"),
    )
    plain(a)
    stamp(a, 22.1, 0.210, say("判为甲", "Decide A"), BLUE, 9.25, True)
    stamp(a, 22.1, 0.152, say("判为乙", "Decide B"), ORANGE, 9.25, True)
    label(f, 0.107, 0.814, "判别统计量", "Test statistic", size=9.3)
    label(f, 0.49, 0.814, "圆点 · 真甲", "Circles · true A", col=BLUE, size=9.2)
    label(f, 0.756, 0.814, "方点 · 真乙", "Squares · true B", col=ORANGE, size=9.2)
    note(
        f,
        "虚线为事先算定的阈值 0.177038。每张图只模拟一条平稳记录，M 表示百万。",
        "Fixed threshold 0.177038 (dashes). One stationary record per map. M denotes a million.",
    )
    finish(f, "watch")


def angular():
    f = canvas(3.38)
    title(f, "一种拉伸，两种解释", "One stretch, two explanations")
    u = np.linspace(0, 1, 161)
    for i, n in enumerate((4, -1)):
        a = panel(f, [0.098 + 0.47 * i, 0.239, 0.386, 0.516])
        for g, b, c, style in [(1, 0.44, BLUE, "-"), (1.2, 0, ORANGE, (0, (3, 2)))]:
            q = (1 + (g * g - 1) * u**2) ** (n / 2 - 2) * (
                1 + ((1 + b) * g * g - 1) * u**2
            ) ** 2
            a.plot(u, q, c=c, lw=2.65 if style == "-" else 1.8, ls=style)
        a.set(
            xlim=(0, 1),
            xticks=[0, 0.25, 0.5, 0.75, 1],
            yticks=[1, 1.5, 2],
            ylim=(0.74, 2.18),
            xlabel=say("视线方向余弦", "Line-of-sight cosine"),
        )
        plain(a)
        label(f, 0.1 + 0.47 * i, 0.808, "斜率  " + str(n), "Slope  " + str(n), size=9.45)
    label(f, 0.098, 0.056, r"$g = 1,\ \beta = 0.44$", col=BLUE, size=10.1)
    label(f, 0.568, 0.056, r"$g = 1.2,\ \beta = 0$", col=ORANGE, size=10.1)
    finish(f, "angular")


def skyplot():
    f = canvas(5.52)
    title(f, "同一批星系，三个方向分量", "Three angular components of one survey")
    for j, z in enumerate((0.38, 0.61)):
        left = 0.107 + 0.467 * j
        label(f, left, 0.843, f"z = {z:.2f}", size=10.15)
        for row, ell in enumerate((0, 2, 4)):
            a = panel(f, [left, 0.155 + 0.229 * (2 - row), 0.373, 0.192])
            for t, c, mark, shift in [
                ("NGC", BLUE, "o", -0.0009),
                ("SGC", ORANGE, "s", 0.0009),
            ]:
                d = sample("survey_pred", tag=t + "_z" + ("1" if j == 0 else "3"), ell=ell)
                x = col(d, "k")
                a.errorbar(
                    x + shift,
                    col(d, "power") / 1000,
                    col(d, "sigma") / 1000,
                    fmt=mark,
                    color=c,
                    ms=3.1,
                    lw=0.85,
                    capsize=1.4,
                )
                a.plot(
                    x,
                    col(d, "model") / 1000,
                    color=c,
                    lw=1.23,
                    ls="-" if mark == "o" else "--",
                )
            a.set(
                xlim=(0.018, 0.122),
                xticks=[0.025, 0.055, 0.085, 0.115],
                ylim=[(0, 80), (-5, 70), (-29, 33)][row],
                yticks=[[0, 30, 60], [0, 25, 50], [-20, 0, 20]][row],
            )
            if row < 2:
                a.set_xticklabels([])
            else:
                a.set_xlabel(r"$k\ (h\,\mathrm{Mpc}^{-1})$", fontsize=9)
            if j == 0:
                a.set_ylabel(r"$P_" + str(ell) + r"/10^3$", fontsize=9.1, labelpad=2)
            plain(a)
    label(f, 0.4, 0.845, "北天区 ●", "North ●", col=BLUE, size=8.8, ha="right")
    label(f, 0.53, 0.845, "南天区 ■", "South ■", col=ORANGE, size=8.8, ha="right")
    note(
        f,
        "BOSS DR12。点为观测及边际误差，线为卷积后的拟合。功率单位为 (Mpc/h)³。",
        "BOSS DR12. Marginal errors and windowed models. Power units of (Mpc/h)³.",
    )
    finish(f, "sky")


def fits():
    f = canvas(3.79)
    title(f, "几何量变大时，拟合也偏爱更快的增长", "Fitted geometry and growth move together")
    for i, z in enumerate((0.38, 0.61)):
        left = 0.103 + 0.48 * i
        a = panel(f, [left, 0.221, 0.361, 0.53])
        d = sample("survey_draws", z=z)
        ctr = sample("survey_fits", z=z, run="base")[0]
        x, y = map(float, (ctr["AP"], ctr["growth"]))
        ex, ey, co = map(float, (ctr["sd_AP"], ctr["sd_growth"], ctr["corr"]))
        a.scatter(col(d, "AP"), col(d, "growth"), s=7, c=BLUE, ec="none", alpha=0.37)
        C = np.array([[ex * ex, co * ex * ey], [co * ex * ey, ey * ey]])
        L = np.linalg.cholesky(C)
        t = np.linspace(0, 2 * np.pi, 180)
        for k, style in [(2.30, "-"), (5.99, "--")]:
            w = (L @ np.array([np.cos(t), np.sin(t)])) * k**0.5
            a.plot(x + w[0], y + w[1], color=INK, lw=1, ls=style)
        a.scatter(
            [x], [y], marker="D", color=ORANGE, s=28, edgecolor="white", lw=0.55, zorder=4
        )
        a.set(
            xlabel=r"$F_{\rm AP}$",
            xlim=[(0.35, 0.5), (0.588, 0.864)][i],
            ylim=(0.208, 0.625),
            yticks=[0.25, 0.35, 0.45, 0.55],
            xticks=[[0.36, 0.4, 0.44, 0.48], [0.60, 0.68, 0.76, 0.84]][i],
        )
        if i == 0:
            a.set_ylabel(r"$f\sigma_8$", fontsize=10)
        plain(a, "both")
        label(
            f,
            left,
            0.812,
            f"z = {z:.2f}    /    " + r"$r = " + f"{co:.2f}" + r"$",
            size=9.5,
        )
    note(
        f,
        "菱形为巡天拟合，细点为各 256 次高斯模拟重拟合。椭圆取局部二次近似。",
        "Diamonds show survey fits. Points show 256 Gaussian refits each. Ellipses are local.",
    )
    finish(f, "fit")


def loose():
    f = canvas(3.96)
    title(f, "换一条允许弯曲的谱，地图会移动", "Loosen the shape and the geometry can move")
    for i, z in enumerate((0.38, 0.61)):
        left = 0.12 + 0.47 * i
        a = panel(f, [left, 0.258, 0.348, 0.49])
        b = sample("survey_fits", z=z, run="base")[0]
        a.axvspan(
            float(b["AP"]) - float(b["sd_AP"]),
            float(b["AP"]) + float(b["sd_AP"]),
            color=SKY,
        )
        a.axvline(float(b["AP"]), ls="--", color=BLUE, lw=1.35)
        d = sample("free_fits", z=z)[:4]
        for offset, key in enumerate(("main", "dense", "denser", "densest")):
            v = sample("free_starts", z=z, version=key)
            a.scatter(
                col(v, "AP"),
                3 - offset + np.linspace(-0.12, 0.12, len(v)),
                c="#7e92a4",
                s=15,
                marker="|",
                lw=1,
            )
        a.scatter(
            col(d, "AP"),
            np.arange(4)[::-1],
            c=ORANGE,
            marker="D",
            s=38,
            edgecolor="white",
            lw=0.55,
        )
        a.set(
            xlabel=r"$F_{\rm AP}$",
            xlim=[(0.375, 0.475), (0.565, 0.805)][i],
            xticks=[[0.38, 0.41, 0.44, 0.47], [0.58, 0.65, 0.72, 0.79]][i],
            yticks=[0, 1, 2, 3],
            yticklabels=["12", "10", "8", "6"],
            ylim=(-0.4, 3.4),
        )
        if i == 0:
            a.set_ylabel(say("自由节点数", "Knots"))
        label(f, left, 0.796, f"z = {z:.2f}", size=9.3)
        plain(a)
    label(
        f,
        0.12,
        0.125,
        "蓝带为固定谱的局部误差",
        "Blue shows local fixed-shape error",
        col=BLUE,
        size=8.75,
    )
    label(
        f,
        0.58,
        0.125,
        "菱形为五个起点中最优解",
        "Best of five starts in orange",
        col=ORANGE,
        size=8.75,
    )
    note(
        f,
        "短竖线是各起点找到的解。自由谱曲线没有标成置信区间。",
        "Ticks are fits from individual starts. Free-shape points carry no confidence interval.",
    )
    finish(f, "free")


def test4():
    f = canvas(3.64)
    title(f, "先遮住第四阶，再预测它", "Predict the hidden fourth multipole")
    for i, z in enumerate((0.38, 0.61)):
        a = panel(f, [0.095 + 0.475 * i, 0.235, 0.379, 0.52])
        a.axhspan(-1, 1, facecolor=SKY)
        a.axhline(0, color=SLATE, lw=0.8)
        for tag, c, h in [("NGC", BLUE, "o"), ("SGC", ORANGE, "s")]:
            d = sample("p4_points", z=z, tag=tag + ("_z1" if i == 0 else "_z3"))
            y = (col(d, "measured") - col(d, "conditional")) / col(d, "sd_predict")
            a.scatter(
                col(d, "k") + 0.00083 * (-1 if h == "o" else 1), y, c=c, marker=h, s=20
            )
        a.set(
            ylim=(-3.15, 3.15),
            yticks=[-2, 0, 2],
            xticks=[0.025, 0.055, 0.085, 0.115],
            xlabel=r"$k\ (h\,\mathrm{Mpc}^{-1})$",
            xlim=(0.018, 0.122),
        )
        if i == 0:
            a.set_ylabel(say("标准化残差", "Scaled residual"), fontsize=9)
        plain(a)
        q = sample("p4", z=z)[0]
        label(
            f,
            0.095 + 0.475 * i,
            0.81,
            f"z = {z:.2f}    /    Q = {float(q['quad_V']):.2f}",
            size=9.3,
        )
    note(
        f,
        "圆为北天区，方为南天区。标准差包括条件噪声与局部参数误差，各点仍有关联。",
        "North circles and south squares. Conditional noise plus fit uncertainty. Points correlate.",
    )
    finish(f, "heldout")


def triangle():
    f = canvas(3.85)
    title(f, "三条边的贡献能不能直接相加？", "Does a triangle reduce to its three sides?")
    a = panel(f, [0.328, 0.195, 0.61, 0.575])
    for j, case in enumerate(("constant", "common", "ordered")):
        d = sample("tri_combined", null=case)
        for k, r in enumerate(d):
            c = [BLUE, ORANGE][k]
            a.errorbar(
                float(r["amplitude"]),
                2 - j + (0.107 if not k else -0.107),
                xerr=float(r["sd"]),
                c=c,
                fmt=("o" if k == 0 else "s"),
                mfc=(c if k == 0 else "white"),
                ms=5,
                lw=1.5,
                capsize=3,
            )
    a.axvline(0, color=INK, lw=1)
    a.axvline(1, color=SLATE, lw=1, ls="--")
    a.set(
        ylim=(-0.48, 2.48),
        xlim=(-0.43, 1.17),
        xticks=[-0.4, 0, 0.4, 0.8, 1],
        yticks=[0, 1, 2],
        yticklabels=[
            say("按边长排序分开算", "By ordered side"),
            say("三条边共用函数", "Common function"),
            say("仅扣除常数", "Constant only"),
        ],
    )
    plain(a)
    label(f, 0.326, 0.828, "模拟目录前半定方向", "First half sets weights", size=8.55, col=BLUE)
    label(f, 0.651, 0.828, "后半定方向", "Second half sets weights", size=8.55, col=ORANGE)
    label(
        f,
        0.612,
        0.105,
        "剩余信号振幅（模拟模板为 1）",
        "Residual amplitude (mock template = 1)",
        ha="center",
        size=8.7,
    )
    note(
        f,
        "误差由另一半模拟估计。每行都使用相同的星系。组合近似忽略天区及红移组间相关。",
        "Errors from the other half. Same galaxies. Combination neglects cross-region correlations.",
    )
    finish(f, "triangles")


def draw():
    OUT.mkdir(exist_ok=True)
    for tag in ("zh", "en"):
        lang(tag)
        for fn in (
            challenge,
            apparatus,
            twins,
            twelve,
            rain,
            atlas,
            mistake,
            watch,
            angular,
            skyplot,
            fits,
            loose,
            test4,
            triangle,
        ):
            fn()
        print(tag, "14 figures × 2 formats")


if __name__ == "__main__":
    draw()

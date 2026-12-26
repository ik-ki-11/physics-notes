"""Bilingual figures from checked tables. Fonts are outlined in the SVGs."""

import gzip
import os

import matplotlib as mpl
import numpy as np

mpl.use("Agg")
from matplotlib import font_manager as fm
from matplotlib import pyplot as plt
from matplotlib.colors import ListedColormap
from matplotlib.patches import Circle, Polygon

from apparatus import HERE, NAMES, TABLES, read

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
            "svg.hashsalt": "one-knock",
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


def title(ax, s):
    ax.text(0, 1.08, s, transform=ax.transAxes, fontsize=12.1, weight="bold", va="baseline")


def label(ax, x, y, s, c=INK, **style):
    opts = {"ha": "center", "va": "center", "color": c, "fontsize": 10.1, "weight": "bold"}
    opts.update(style)
    return ax.text(x, y, s, **opts)


def array(name, *fields):
    return np.array([[float(r[k]) for k in fields] for r in read(name)])


def one_step():
    data = array("integer", "five", "six")
    obs = read("reports")[210]
    p = np.array([int(obs[t]) for t in ("adc5", "adc6")])
    assert list(p) == [12632, 18835]
    a, b = data[[NAMES.index(t) for t in ("021384675", "081345627")]]
    f = plt.figure(figsize=(8.72, 4.1))
    ax = f.add_axes([0.091, 0.176, 0.374, 0.69])
    title(ax, say("两次读数，720 个落点", "Two readings, 720 points"))
    ax.grid()
    ax.scatter(*data.T, s=13, color=BLUE, alpha=0.59, edgecolors="none")
    ax.scatter(*np.stack([a, b]).T, s=85, edgecolor=RUST, lw=1.8, facecolor="none")
    ax.annotate(
        say("第 211 份", "Report 211"),
        (b[0] - 10, b[1] + 44),
        xytext=(-970, 818),
        color=RUST,
        weight="bold",
        fontsize=10.2,
        bbox={"facecolor": "white", "edgecolor": "none", "pad": 1.4},
        arrowprops={"arrowstyle": "-", "lw": 1.4, "color": RUST},
    )
    ax.set(
        xlim=(-1080, 1000),
        ylim=(-570, 1040),
        xticks=[-1000, -500, 0, 500, 1000],
        yticks=[-500, 0, 500, 1000],
        xlabel=say("第 5 拍的振幅", "Amplitude at tick 5"),
        ylabel=say("第 6 拍的振幅", "Amplitude at tick 6"),
    )
    ax = f.add_axes([0.61, 0.176, 0.361, 0.69])
    title(ax, say("第二个数，只差一格", "One notch on the second dial"))
    x = np.linspace(-3.7, 3.7, 2)
    xx = (p[0] + x + 0.5) / 16 - 1024
    yy = (b @ b - a @ a - 2 * xx * (b[0] - a[0])) / (2 * (b[1] - a[1]))
    y = 16 * (yy + 1024) - 0.5 - p[1]
    ax.fill_between(x, y, 4, color=COLD)
    ax.fill_between(x, -4, y, color=WARM)
    ax.plot(x, y, color=INK, lw=1.3)
    g = np.arange(-3, 4)
    i, j = np.meshgrid(g, g)
    ax.scatter(i, j, s=9, c=np.where(j > -0.674 + 0.163 * i, BLUE, RUST).ravel(), alpha=0.36)
    for m, c, word in [
        (0, BLUE, say("原记录", "Recorded")),
        (-1, RUST, say("减一格", "One lower")),
    ]:
        ax.scatter(0, m, marker="o" if not m else "D", s=61, c=c, edgecolor="white", zorder=5)
        dx, dy = (-0.35, 0.25) if not m else (0.37, -0.26)
        label(ax, dx, m + dy, word, c, ha="right" if not m else "left", fontsize=9)
    label(ax, 0, 2.48, "021384675", BLUE, fontsize=12)
    label(ax, 0, -2.62, "081345627", RUST, fontsize=12)
    ax.set(
        xlim=(-3.6, 3.6),
        ylim=(-3.4, 3.4),
        xticks=[-2, 0, 2],
        xticklabels=["12630", "12632", "12634"],
        yticks=[-3, -1, 0, 2],
        yticklabels=["18832", "18834", "18835", "18837"],
        xlabel=say("第 5 拍的整数读数", "Tick 5 code"),
        ylabel=say("第 6 拍的整数读数", "Tick 6 code"),
    )
    finish(f, "one-step")


def braid():
    labels = ["021354687", "057381624", "084327651"]
    r = read("code")
    d = int(read("compression")[0]["denominator"])
    f = plt.figure(figsize=(8.6, 4.4))
    ax = f.add_axes([0.02, 0.045, 0.59, 0.83])
    title(ax, say("三张地图，三个固定测站", "Three maps, three fixed stations"))
    ax.set(xlim=(-3.35, 8.47), ylim=(-0.44, 7.4))
    ax.axis("off")
    for k, key in enumerate(labels):
        y = 6.5 - 2.6 * k
        c = [BLUE, TEAL, RUST][k]
        label(ax, -3.3, y - 0.49, key, c, ha="left", fontsize=9.65)
        for h in (y, y - 1):
            ax.plot([-0.34, 8.34], [h, h], color=GRID, lw=1.4)
        for i, j in enumerate(map(int, key)):
            shade = INK if i % 3 == 0 else c
            ax.plot([i, j], [y, y - 1], lw=1.6 if i % 3 == 0 else 1.1, color=shade, alpha=0.86)
            for x, h in [(i, y), (j, y - 1)]:
                ax.scatter(
                    x,
                    h,
                    s=157,
                    facecolor=INK if i % 3 == 0 else "white",
                    edgecolor=shade,
                    zorder=3,
                    linewidth=0.9,
                )
                label(ax, x, h, str(x), "white" if i % 3 == 0 else c, fontsize=8.45)
    ax = f.add_axes([0.657, 0.14, 0.317, 0.72])
    title(ax, say("第 5 拍可以分开", "Separated at tick 5"))
    ax.set(
        xlim=(-0.09, 0.17),
        ylim=(-0.5, 2.5),
        xticks=[-0.05, 0, 0.05, 0.1, 0.15],
        yticks=[],
        xlabel=say("单位脉冲的响应", "Unit pulse response"),
    )
    ax.axvline(0, lw=1.1, c=MUTED)
    for i, key in enumerate(labels):
        q = int(r[NAMES.index(key)]["five"]) / d / np.sqrt(6)
        c = [BLUE, TEAL, RUST][i]
        ax.barh(2 - i, q, height=0.23, color=c)
        label(ax, q / 2 - (0.008 if q < 0 else 0), 2 - i + 0.29, f"{q:+.4f}", c, fontsize=10.25)
    ax.grid(axis="x")
    finish(f, "triple")


def cost():
    f = plt.figure(figsize=(8.68, 3.86))
    a = f.add_axes([0.092, 0.186, 0.385, 0.665])
    title(a, say("越早听见，越省力吗？", "Is the first echo the best?"))
    echo = array("echo", "k", "gain")
    ids = np.arange(3, 55, 3)
    y = echo[ids, 1]
    a.bar(ids, y, width=1.85, color=[RUST if t == 21 else BLUE for t in ids])
    for t in (3, 12, 21):
        label(a, t, echo[t, 1] + 0.012, str(t), RUST if t == 21 else BLUE)
    a.set(
        xlim=(0, 56),
        ylim=(0, 0.19),
        xticks=[0, 9, 18, 27, 36, 45, 54],
        xlabel=say("敲击后的拍数", "Ticks after launch"),
        ylabel=say("单位振幅的最大均值差", "Largest gap per unit amplitude"),
    )
    a.grid(axis="y")
    a = f.add_axes([0.596, 0.186, 0.38, 0.665])
    title(a, say("多听几帧，最佳时刻变了", "The best time shifts"))
    n, a21, a12 = array("memory", "full_frames", "e21", "e12").T
    for val, c, l, t in [(a21, BLUE, "-", 21), (a12, RUST, "--", 12)]:
        a.step(n, val, where="post", lw=2, c=c, ls=l, label=say(f"第 {t} 拍", f"Tick {t}"))
    a.scatter([0, 4], [a21[0], a12[2]], s=38, c=[BLUE, RUST], edgecolor="white", zorder=4)
    a.axhline(352.7550928, lw=1, c=MUTED, ls=":")
    label(a, 28, 342, say("无限前史 352.76", "Infinite past 352.76"), MUTED, fontsize=9)
    a.set(
        xlim=(-1, 42),
        ylim=(330, 535),
        yticks=[350, 400, 450, 500],
        xticks=[0, 4, 12, 24, 36],
        xlabel=say("敲击前连续记录的帧数", "Contiguous pre-launch frames"),
        ylabel=say("达到 5% 所需的能量", "Energy for 5% error"),
    )
    a.legend(loc="upper right")
    a.grid(axis="y")
    finish(f, "memory")


def density():
    f = plt.figure(figsize=(8.6, 3.27))
    rec = next(r for r in read("pair") if r["energy"] == "500")
    ma, mb = float(rec["mu_a"]), float(rec["mu_b"])
    for j in range(2):
        a = f.add_axes([0.055 + j * 0.495, 0.202, 0.423, 0.622])
        title(a, say("固定伪装", "Fixed mimic") if not j else say("允许换波源", "Unknown source"))
        line = float(rec["threshold" if j else "mid"])
        x = np.linspace(-4, 7, 900)
        for m, s, c, ls in [
            (ma, np.sqrt(1.0064), BLUE, "-"),
            (mb, 1.17732066246 if j else np.sqrt(1.0064), RUST, "--"),
        ]:
            y = np.exp(-0.5 * ((x - m) / s) ** 2) / (np.sqrt(2 * np.pi) * s)
            a.plot(x, y, c=c, lw=2, ls=ls)
            a.fill_between(x, 0, y, where=x < line if c == BLUE else x > line, alpha=0.67, color=c)
        a.axvline(line, color=INK, ls=":", lw=1.2, ymax=0.79)
        a.set(
            xlim=(-4, 7),
            ylim=(0, 0.51),
            yticks=[],
            xticks=[-3, -1, 1, 3, 5, 7],
            xlabel=say("第 21 拍的读数", "Reading at tick 21"),
        )
        label(a, mb, 0.449 if not j else 0.39, say("乙", "B"), RUST)
        label(a, ma, 0.45, say("甲", "A"), BLUE)
        label(a, line, 0.46, "4.00%" if not j else "5.36%", fontsize=10.1)
    finish(f, "density")


def three_on_a_line():
    m, d, binary, equal, middle = array(
        "line", "amplitude", "gap_sigma", "binary", "equal_prior", "centre"
    ).T
    f = plt.figure(figsize=(8.6, 3.7))
    a = f.add_axes([0.035, 0.20, 0.411, 0.65])
    title(a, say("振幅 99，给两端各留 95%", "Keep 95% at each end, m = 99"))
    x = np.linspace(-6.9, 6.9, 2201)
    gap = d[m == 99][0]
    cut = gap - 1.6448536269514722
    for mu, color, mark in ((-gap, BLUE, "L"), (0, RUST, "M"), (gap, TEAL, "R")):
        y = np.exp(-0.5 * (x - mu) ** 2) / np.sqrt(2 * np.pi)
        a.plot(x, y, c=color, lw=2.1)
        if mu == 0:
            a.fill_between(x, y, where=abs(x) > cut, color=RUST, alpha=0.73)
        label(a, mu, 0.455, mark, color, fontsize=10.5)
    for z in [-cut, cut]:
        a.axvline(z, c=INK, lw=1.1, ls=(0, (3, 3)))
    a.set(
        xticks=[-4, -2, 0, 2, 4],
        xlim=(-6.3, 6.3),
        ylim=(-0.01, 0.50),
        yticks=[],
        xlabel=say("第 2 拍的读数  /  σ", "Tick 2 reading  /  σ"),
    )
    a.axhline(0, lw=0.8, color=MUTED)
    a = f.add_axes([0.565, 0.20, 0.408, 0.65])
    title(a, say("三种考法，三种结果", "Three different tests"))
    for y, color, ls, t in (
        (middle, RUST, "-", say("保住两端后，中图最优", "Middle, ends protected")),
        (equal, TEAL, "--", say("三张平均最优", "Optimal average")),
        (binary, BLUE, ":", say("最难的一对", "Hardest pair")),
    ):
        a.plot(m, y * 100, c=color, ls=ls, lw=2.3, label=t)
        a.scatter(
            [99, 100],
            y[(m == 99) | (m == 100)] * 100,
            s=26,
            edgecolor="white",
            lw=0.7,
            c=color,
            zorder=5,
        )
    a.axhline(5, c=INK, lw=1, ls=(0, (4, 4)))
    a.set(
        xlim=(90, 108),
        ylim=(1.75, 10.6),
        xticks=[92, 96, 100, 104, 108],
        yticks=[2, 5, 8, 10],
        ylabel=say("误判率  /  %", "Error  /  %"),
        xlabel=say("反相发射的振幅", "Opposite pulse amplitude"),
    )
    a.legend(loc="upper right", fontsize=8.5)
    a.grid(axis="y")
    finish(f, "line")


def coin():
    # Each point is a pair of rigorous row bounds, not simulated mistakes.
    lab = ("021384675", "084327651", "051342687")
    data = 100 * array("coin", "heads", "tails", "average")
    f = plt.figure(figsize=(8.6, 3.78))
    a = f.add_axes([0.089, 0.192, 0.362, 0.686])
    title(a, say("真图在抛硬币前固定", "Fix the map before the toss"))
    a.fill_between([0, 10], [10, 0], color=MINT)
    a.plot([0, 10], [10, 0], color=TEAL, lw=1.25, ls="--")
    a.scatter(*data[:, :2].T, s=15, edgecolors="none", color=BLUE, alpha=0.7)
    for tag, c, mark in zip(lab, [RUST, VIOLET, TEAL], ["s", "D", "^"]):
        x, y, _ = data[NAMES.index(tag)]
        a.scatter(x, y, color=c, edgecolor="white", lw=0.9, s=56, marker=mark, zorder=5)
    a.set(
        xlim=(-0.5, 10.75),
        ylim=(-0.5, 10.75),
        xticks=[0, 2, 4, 6, 8, 10],
        yticks=[0, 2, 4, 6, 8, 10],
        xlabel=say("正面方案的上界  /  %", "Heads bound  /  %"),
        ylabel=say("反面方案的上界  /  %", "Tails bound  /  %"),
    )
    label(a, 7.6, 8.3, say("平均超过 5%", "Mean above 5%"), MUTED, fontsize=9.1)
    label(a, 3.3, 3.1, say("平均 ≤ 5%", "Mean ≤ 5%"), TEAL, fontsize=9.2)
    a = f.add_axes([0.538, 0.192, 0.435, 0.686])
    title(a, say("三张图，两套安排", "Three maps, two branches"))
    for pos, (tag, c, mark) in enumerate(zip(lab, [RUST, VIOLET, TEAL], ["s", "D", "^"])):
        yy = 2 - pos
        v, w, _ = data[NAMES.index(tag)]
        a.scatter(0.12, yy + 0.27, color=c, edgecolor="white", marker=mark, s=55)
        label(a, 0.7, yy + 0.268, tag, c, ha="left", fontsize=10.0)
        a.barh(yy, v, height=0.16, color=BLUE)
        a.barh(yy - 0.187, w, height=0.16, color=RUST)
    a.axvline(5, color=INK, lw=0.9, ls="--")
    a.set(
        xlim=(-0.24, 10.35),
        ylim=(-0.45, 2.54),
        xticks=[0, 2, 4, 6, 8, 10],
        yticks=[],
        xlabel=say(
            "误判上界  /  %      蓝为正面，橙为反面",
            "Error bound  /  %      blue heads, orange tails",
        ),
    )
    finish(f, "coin")


def triangle():
    f = plt.figure(figsize=(8.68, 3.83))
    data = read("decoder")
    y = array("decoder", "x_sigma", "y_sigma", "offset")[[489, 659, 26]]
    y[:, :2] -= y[0, :2].copy()
    for col in (0, 1):
        a = f.add_axes([0.065 + 0.493 * col, 0.16, 0.416, 0.704])
        title(
            a,
            say("就近选地图", "Nearest centre")
            if not col
            else say("为难分的一对多留空间", "More room for the closest pair"),
        )

        def cell(i, col=col):
            verts = [np.array(x, float) for x in [(-10, -6), (3, -6), (3, 4.7), (-10, 4.7)]]
            for j in range(3):
                if i == j:
                    continue
                u, v = y[i, :2], y[j, :2]

                def margin(q, u=u, v=v, j=j):
                    return q @ (u - v) + (v @ v - u @ u) / 2 + col * (y[i, 2] - y[j, 2])

                res = []
                for p, q in zip(verts, verts[1:] + verts[:1]):
                    if margin(p) >= 0:
                        res.append(p)
                    if (margin(p) >= 0) != (margin(q) >= 0):
                        res.append(p + (q - p) * margin(p) / (margin(p) - margin(q)))
                verts = res
            return verts

        for i, (shade, c, mark) in enumerate(
            zip([COLD, WARM, MINT], [BLUE, RUST, TEAL], ["o", "s", "^"])
        ):
            a.add_patch(Polygon(cell(i), fc=shade, ec="white", lw=1.3))
            x, v = y[i, :2]
            a.add_patch(Circle((x, v), 1, fill=False, edgecolor=c, lw=1.1, ls="--"))
            a.scatter(x, v, c=c, s=47, marker=mark, edgecolor="white", zorder=5)
            dx, dy = [(0, 1.60), (-0.77, -1.55), (-0.80, 1.58)][i]
            label(a, x + dx, v + dy, data[[489, 659, 26][i]]["pairing"], c, fontsize=9.05)
        a.set(
            xlim=(-10, 3),
            ylim=(-6, 4.7),
            xticks=[-9, -6, -3, 0, 3],
            yticks=[-6, -3, 0, 3],
            xlabel=say("第 5 拍  /  σ", "Tick 5  /  σ"),
            ylabel=say("第 6 拍  /  σ", "Tick 6  /  σ") if not col else "",
        )
        a.set_aspect("equal", adjustable="box")
    finish(f, "triangle")


def direction():
    # First mask, second cube face. Rasterise only the dyadic depth colours.
    raw = gzip.decompress((TABLES / "squares.bin.gz").read_bytes())
    pos = 0
    squares = []

    def decode(x, y, r, level, keep):
        nonlocal pos
        n = int.from_bytes(raw[pos : pos + 3], "big")
        pos += 3
        if n == 0:
            for a in (-1, 1):
                for b in (-1, 1):
                    decode(x + a * r / 2, y + b * r / 2, r / 2, level + 1, keep)
        elif keep:
            squares.append((y, x, r, level, n))

    decode(0, 0, 1, 0, False)
    decode(0, 0, 1, 0, True)
    f = plt.figure(figsize=(8.6, 4.04))
    cx, cy = -0.499539060160, -0.774109366206
    for t, (x0, y0, r) in enumerate([(0, 0, 1), (cx, cy, 0.00000015)]):
        a = f.add_axes([0.075 + 0.5 * t, 0.171, 0.38, 0.704])
        title(
            a,
            say("一整个发射方向面", "One face of directions")
            if not t
            else say("放大到最后的方格", "The last few squares"),
        )
        n = 850
        z = np.zeros((n, n))
        for x, y, h, k, code in squares:
            if abs(x - x0) > r + h or abs(y - y0) > r + h:
                continue

            def sl(q, b, h=h, r=r, n=n):
                return slice(
                    max(0, round((q - b - h + r) * n / (2 * r))),
                    min(n, round((q - b + h + r) * n / (2 * r))),
                )

            z[sl(y, y0), sl(x, x0)] = 33 if code == 1 else k
        lo, hi = (3, 11) if not t else (22, 31)
        z = np.where(z == 33, 9, np.clip((z - lo) * 8 / (hi - lo), 0, 8).astype(int))
        cmap = ListedColormap(
            [
                "#EDF5F8",
                "#D7EAF4",
                "#BDD9E9",
                "#96C9D8",
                "#74AFCB",
                "#488DB4",
                "#236D98",
                "#154D75",
                "#133751",
                RUST,
            ]
        )
        extent = [-1, 1, -1, 1] if not t else [-1.5, 1.5, -1.5, 1.5]
        a.imshow(z, extent=extent, origin="lower", interpolation="none", vmin=0, vmax=9, cmap=cmap)
        if not t:
            a.scatter(cx, cy, s=140, facecolor="none", edgecolor=RUST, linewidth=1.7)
            a.set(
                xlabel="$u_0/u_1$",
                ylabel="$u_2/u_1$",
                xticks=[-1, -0.5, 0, 0.5, 1],
                yticks=[-1, -0.5, 0, 0.5, 1],
            )
        else:
            a.scatter(0, 0, marker="+", c="white", s=63, lw=1.55)
            a.set(
                xlabel=say("发射比的偏移  /  10⁻⁷", "Offset in ratio  /  10⁻⁷"),
                xticks=[-1, 0, 1],
                yticks=[-1, 0, 1],
            )
    finish(f, "cover")


def budgets():
    f = plt.figure(figsize=(8.5, 3.0))
    a = f.add_axes([0.32, 0.243, 0.642, 0.67])
    a.set(
        xlim=(7.55, 15.68),
        ylim=(-0.55, 2.58),
        yticks=[0, 1, 2],
        yticklabels=[
            say("空间相关上限 0.18", "Correlations up to 0.18"),
            say("整数激励，15 位读数", "Integer launch, 15-bit ADC"),
            say("白噪声，理想读数", "White noise, ideal readout"),
        ],
        xticks=range(8, 16),
        xlabel=say("发射能量  /  百万", "Launch energy  /  millions"),
    )
    a.grid(axis="x")
    a.plot([10.00893164, 15], [0, 0], lw=3.2, c=TEAL)
    a.scatter(
        [10.00893164, 15], [0, 0], zorder=3, facecolor=["white", TEAL], edgecolor=TEAL, s=62, lw=1.6
    )
    label(a, 12.5, 0.24, say("仍有空白", "Remaining gap"), TEAL, fontsize=9.4)
    for i, m, c, t, mark in [
        (1, 9.960804, RUST, say("9,960,804  够用", "9,960,804  sufficient"), "s"),
        (2, 8.349627, BLUE, say("8,349,627  最小整数", "8,349,627  first integer"), "o"),
    ]:
        a.scatter(m, i, marker=mark, s=68, c=c, zorder=3)
        label(a, m + 0.30, i, t, c, ha="left", fontsize=10.2)
    finish(f, "budgets")


def calibration():
    from fractions import Fraction as Q

    from apparatus import design
    from gain import FOUR, SAMPLE, bin_index

    _, h = design()
    rows = read("code")
    f = plt.figure(figsize=(8.72, 2.60))
    a = f.add_axes([0.168, 0.173, 0.423, 0.666])
    a.set_xlim(0.701, 0.731)
    a.set_ylim(-0.5, 3.5)
    a.set_xticks([0.704, 0.710, 0.716, 0.722, 0.728])
    a.set_yticks([])
    a.grid(axis="x")
    a.axvline(float(SAMPLE), c=RUST, lw=1.6, zorder=2)
    for x, s in [
        (0.080, say("图号", "Map")),
        (0.379, say("第 6 拍相关的绝对值", "Tick 6, absolute covariance")),
        (0.695, say("所需增益", "Gain")),
        (0.834, say("格号", "Bin")),
        (0.939, say("低三位", "Bits")),
    ]:
        f.text(x, 0.904, s, ha="center", va="center", fontsize=11.1, weight="bold")
    for row, i in enumerate(FOUR):
        y = 3 - row
        v = Q(-int(rows[i]["six"]), h)
        g = SAMPLE / v
        k = bin_index(g)
        a.plot([float(v) * 0.99, float(v) * 1.01], [y, y], c=BLUE, lw=5.3, solid_capstyle="round")
        a.scatter(
            [float(SAMPLE)], [y], s=66, color=RUST, edgecolor="white", linewidth=1.3, zorder=4
        )
        for x, s in [
            (0.080, NAMES[i]),
            (0.695, f"{float(g):.7f}"),
            (0.834, str(k)),
            (0.939, f"{k % 8:03b}"),
        ]:
            f.text(
                x,
                0.173 + (y + 0.5) * 0.666 / 4,
                s,
                ha="center",
                va="center",
                fontfamily="DejaVu Sans Mono",
                fontsize=11.4,
                color=TEAL if x > 0.9 else INK,
                weight="bold" if x > 0.9 else "regular",
            )
    finish(f, "calibration")


if __name__ == "__main__":
    for tag in ("zh", "en"):
        lang(tag)
        for draw in (
            one_step,
            braid,
            three_on_a_line,
            coin,
            cost,
            density,
            triangle,
            direction,
            budgets,
            calibration,
        ):
            draw()

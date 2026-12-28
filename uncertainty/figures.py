"""Bilingual figures from checked tables. Fonts are outlined in the SVGs."""

import os

import matplotlib as mpl
import numpy as np

mpl.use("Agg")

from matplotlib import font_manager as fm
from matplotlib import pyplot as plt
from matplotlib.patches import Circle, FancyArrowPatch, FancyBboxPatch

from common import HERE, read

OUT = HERE / "figures"
INK, MUTED, GRID = "#173347", "#466076", "#D8E4EB"
BLUE, RUST, TEAL, VIOLET = "#296893", "#B44020", "#00766B", "#704A89"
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
            "svg.hashsalt": "uncertainty",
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
            zorder=1.25 if s else 0.3,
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
        ax.plot([x, X], [y, Y], color=c, lw=lw, zorder=1.08)


def plot(h=3.1):
    f = plt.figure(figsize=(7.2, h))
    ax = f.add_axes([0.112, 0.205, 0.848, 0.695])
    ax.grid(axis="y")
    return f, ax


def draws():
    rows = read("source")
    ls = [
        ("1 + 1 + 1 + 1 + 1 + 1", [1] * 6, 1.0),
        ("6", [6], 8 / 31),
        ("2 + 2 + 2", [2] * 3, float(rows[2]["paired_risk"])),
        ("3 + 3", [3, 3], 7 / 32),
    ]
    f, a = canvas(4.04)
    for x, zh, en in [
        (1.12, "每批取几颗", "Group sizes"),
        (5.18, "相连的来自同一次抽签", "Joined dots share a draw"),
        (9.02, "最坏均方误差", "Worst MSE"),
    ]:
        label(a, x, 3.75, say(zh, en), MUTED, 10.4, True)
    for j, (title, counts, risk) in enumerate(ls):
        y = 3.05 - j * 0.847
        if j == 3:
            tile(a, 5, y, 9.94, 0.75, fill=MINT)
        label(a, 1.1, y, title, INK, 9 if j == 0 else 12, True)
        idx = 0
        for h, n in enumerate(counts):
            col = (TEAL, BLUE, VIOLET)[h % 3]
            loc = lambda t: 3.08 + 0.84 * t
            lead(a, loc(idx), y, loc(idx + n - 1), y, col, lw=2.1)
            for k in range(n):
                a.add_patch(Circle((loc(idx + k), y), 0.182, fc=col, ec="white", lw=1.1, zorder=6))
            idx += n
        label(a, 9.02, y, f"{risk:.5f}", TEAL if j == 3 else INK, 12.3, True)
    finish(f, "draws")


def spin():
    f, a = canvas(3.87)
    for i, theta in enumerate([-0.8, 0, 0.8]):
        x = 1.6 + i * 3.4
        y = 2.31
        r = 1.08
        a.add_patch(Circle((x, y), r, fc=LIGHT, ec=GRID))
        for j, (dx, dy, txt) in enumerate([(0, 1, "0"), (0, -1, "1"), (1, 0, "+"), (-1, 0, "−")]):
            k = 1 if j < 2 else -1
            z = (1 + k * theta) / 4
            c = BLUE if j < 2 else RUST
            lead(a, x, y, x + dx * r, y + dy * r, c, lw=1)
            a.add_patch(
                Circle(
                    (x + r * dx, y + r * dy),
                    0.306 * np.sqrt(z / 0.45),
                    ec="white",
                    fc=c,
                    lw=0.7,
                    zorder=4,
                )
            )
            label(a, x + 1.49 * dx, y + 1.49 * dy, txt, c, 11, True)
        a.add_patch(Circle((x, y), 0.066, ec="white", fc=INK, lw=0.7, zorder=5))
        label(a, x, 0.30, rf"$\theta={theta:+.1f}$" if i != 1 else r"$\theta=0$", INK, 12, True)
    finish(f, "spin")


def pairs():
    f, a = canvas(3.48)
    for j, x in enumerate([1.38, 4.96, 8.57]):
        tile(a, x, 1.4, 2.75, 2.44, fill=(COLD, LIGHT, WARM)[j])
        for i in range(2):
            lead(a, 5, 3.04, x, 2.62, GRID, lw=1.2)
        label(
            a,
            x,
            2.16,
            [r"$|\Phi^{-}\rangle$", r"$|\Phi^{+}\rangle$", r"$|\Psi^{+}\rangle$"][j],
            INK,
            13,
            True,
        )
        label(
            a,
            x,
            1.47,
            [
                say("知道是竖轴", "Vertical axis"),
                say("看不出轴向", "No axis revealed"),
                say("知道是横轴", "Horizontal axis"),
            ][j],
            (BLUE, MUTED, RUST)[j],
            11,
            True,
        )
        label(a, x, 0.73, [r"$(1+\theta)/4$", r"$1/2$", r"$(1-\theta)/4$"][j], INK, 12.5)
    tile(
        a,
        5,
        3.15,
        4.3,
        0.55,
        say("同一抽签，发射两颗", "Two spins from one draw"),
        INK,
        "white",
        11.3,
    )
    finish(f, "pairs")


def scaling():
    f, a = plot(3.4)
    rows = read("source")
    N = np.array([int(t["budget"]) for t in rows])
    for key, c in [("all_fresh", RUST), ("all_locked", BLUE), ("paired_risk", TEAL)]:
        y = np.array([float(t[key]) for t in rows])
        a.loglog(N, y, color=c, lw=2.3)
    a.set(xlim=(1.85, 1150), ylim=(0.0027, 1.6))
    a.tick_params(which="minor", size=0)
    a.set_xticks([2, 6, 20, 60, 200, 600, 1000], ["2", "6", "20", "60", "200", "600", "1000"])
    a.set_yticks([1, 0.25, 0.05, 0.01, 0.003], ["1", "0.25", "0.05", "0.01", "0.003"])
    a.set_xlabel(say("发射总数", "Total emissions"))
    a.set_ylabel(say("最坏均方误差", "Worst MSE"))
    a.text(16, 0.57, say("每颗都重抽", "Fresh draw every time"), color=RUST, fontsize=10.6)
    a.text(16, 0.31, say("只抽一次", "One draw in all"), color=BLUE, fontsize=10.6)
    a.text(90, 0.071, say("每两颗重抽", "New draw every two spins"), color=TEAL, fontsize=10.6)
    finish(f, "scaling")


def efficiency():
    f, a = plot(2.92)
    m = np.arange(1, 11)
    y = (1.0 - 2.0 ** (1 - m)) / m
    a.bar(m, y, width=0.72, color=[TEAL if t in (2, 3) else BLUE for t in m])
    a.set_xticks(m)
    a.set_xlabel(say("同一次抽签发几颗", "Emissions per draw"))
    a.set_ylabel(r"$s_m/m$")
    a.set_ylim(0, 0.31)
    a.set_yticks([0, 0.1, 0.2, 0.25], ["0", "0.10", "0.20", "0.25"])
    for x, v in zip(m, y, strict=True):
        a.text(
            x, v + 0.012, f"{v:.3f}".rstrip("0").rstrip("."), ha="center", color=INK, fontsize=9.2
        )
    finish(f, "efficiency")


def tree():
    f, a = canvas(4.65)
    lead(a, 0.88, 2.3, 3.2, 3.92, TEAL, lw=1.5)
    lead(a, 0.88, 2.3, 3.2, 1.38, BLUE, lw=1.5)
    lead(a, 3.2, 1.38, 6.56, 2.25, TEAL, lw=1.5)
    lead(a, 3.2, 1.38, 6.56, 0.54, BLUE, lw=1.5)
    lead(a, 3.2, 3.92, 6.56, 3.92, TEAL, lw=1.5)
    tile(a, 0.89, 2.3, 1.69, 0.81, say("先取两颗", "First pair"), INK, "white", 10)
    tile(
        a, 3.46, 3.95, 2.72, 0.83, say("添一颗，再抽三颗", "Add 1, then new draw"), MINT, TEAL, 10.1
    )
    tile(a, 3.46, 1.38, 2.72, 0.83, say("换新签，再取两颗", "New draw, take 2"), COLD, BLUE, 10.1)
    for y, s, n in [(3.95, "3 + 3", 1), (2.25, "2 + 4", 0), (0.54, "2 + 2 + 2", 0)]:
        tile(a, 6.95, y, 2.01, 0.81, s, MINT if n else LIGHT, INK, 11.1)
    v = {r["symbol"]: float(r["value"]) for r in read("filters")}
    for y, z in zip(
        [3.95, 2.25, 0.54],
        [v["p"], (1 - v["p"]) * v["q"], (1 - v["p"]) * (1 - v["q"])],
        strict=True,
    ):
        label(a, 9.03, y, f"{100 * z:.3f}%", INK, 11.5, True)
    label(a, 1.44, 3.39, "p", TEAL, 11, True)
    label(a, 1.30, 1.30, "1 − p", BLUE, 10, True)
    label(a, 5.28, 2.33, "q", TEAL, 11, True)
    label(a, 5.11, 0.52, "1 − q", BLUE, 10, True)
    finish(f, "tree")


def gain():
    # Pick v anew at each p, so the two endpoint risks of the same rule agree.
    from source import ROOT_LEFT, parameters, strategy

    def cal(p, q):
        l = 0.0
        h = 0.99
        for _ in range(55):
            m = (l + h) / 2
            if strategy(p, q, m)[1] > 0:
                l = m
            else:
                h = m
        return (strategy(p, q, m)[0] - 7 / 32) * 1e6

    f, a = plot(3.22)
    params = parameters(float(ROOT_LEFT))
    q = params["q"]
    p = params["p"]
    s = cal(p, q)
    x = np.linspace(0, 3, 121)
    y = [cal(1 - v / 100, q) for v in x]
    a.axhline(0, c=MUTED, lw=1, ls="--")
    a.plot(x, y, color=TEAL, lw=2.1)
    a.fill_between(x, 0, y, where=np.array(y) < 0, color=MINT)
    a.scatter([(1 - p) * 100], [s], s=42, color=RUST, zorder=5)
    a.set(xlim=(-0.04, 3.04), ylim=(-5.45, 8.1))
    a.set_xticks([0, 0.5, 1, 1.5, 2, 2.5, 3], ["0", "0.5", "1", "1.5", "2", "2.5", "3"])
    a.set_yticks([-4, -2, 0, 2, 4, 6, 8])
    a.set_xlabel(
        say("第一道试探触发重抽的概率（%）", "Probability of restarting at the first test (%)")
    )
    a.set_ylabel(say("误差差值 × 10⁶", "MSE difference × 10⁶"))
    a.text(
        0.22, 1, say("零线是预定的 3 + 3", "Zero marks a fixed 3 + 3"), fontsize=10.5, color=MUTED
    )
    a.text(1.29, s + 1.03, "−4.382", color=RUST, fontsize=10.8, weight="bold")
    finish(f, "gain")


def questions():
    f, a = canvas(3.7)
    for i, (s, sub, c, cl) in enumerate(
        [("U", "5%", BLUE, COLD), ("V", "10%", TEAL, MINT), ("UV", "25%", RUST, WARM)]
    ):
        pos = 1.62 + 3.38 * i
        lead(a, 5, 2.96, pos, 1.82, GRID, lw=1.75)
        tile(a, pos, 1.11, 2.94, 1.86, fill=cl)
        label(a, pos, 1.56, s, c, 13, True)
        label(a, pos, 0.78, sub, INK, 17, True)
    tile(
        a,
        5,
        3.12,
        5.64,
        0.81,
        say("把两个符号交给一个盒子", "Encode two signs in one box"),
        INK,
        "white",
        11.4,
    )
    finish(f, "questions")


def region():
    f = plt.figure(figsize=(7.2, 3.95))
    a = f.add_axes([0.105, 0.175, 0.459, 0.788])
    a.set(xlim=(0, 0.25), ylim=(0, 0.25), aspect="equal")
    x = np.linspace(0, 0.25, 601)
    b = 0.25 - np.sqrt(0.25**2 - (0.25 - x) ** 2)
    a.fill_between(x, 0, b, color=WARM)
    a.fill_between(x, b, 0.25 - x, color=COLD)
    a.fill_between(x, 0.25 - x, 0.25, color=MINT)
    a.plot(x, b, c=BLUE, lw=2.1)
    a.plot(x, 0.25 - x, c=TEAL, lw=1.8)
    a.plot(0.05, 0.1, "o", c=RUST, ms=7, mec="white", zorder=5)
    a.set_xticks(np.arange(0, 0.251, 0.05))
    a.set_yticks(np.arange(0, 0.251, 0.05))
    a.set_xlabel(say("猜 U 的最小错误率  a", "Minimum error for U,  a"))
    a.set_ylabel(say("猜 V 的最小错误率  b", "Minimum error for V,  b"))
    for y, c, s, t in [
        (0.865, TEAL, say("经典记录可行", "Classical"), r"$a+b\geq c$"),
        (0.63, BLUE, say("只能用量子存储¹", "Quantum only¹"), r"$a+b+\sqrt{2ab}\geq c$"),
        (0.39, RUST, say("两者都做不到", "Neither"), r"$a+b+\sqrt{2ab}< c$"),
    ]:
        f.text(0.612, y, s, color=c, fontsize=12, weight="bold")
        f.text(0.612, y - 0.104, t, color=INK, fontsize=11.6)
    f.text(0.612, 0.15, say("¹ 同时 a + b < c", "¹ with a + b < c"), color=MUTED, fontsize=10.5)
    f.text(0.612, 0.044, r"$c=0.25$", color=INK, fontsize=12)
    finish(f, "region")


def joint():
    f, a = plot(3.69)
    rows = read("mean")
    p = np.array([float(r["single"]) for r in rows])
    lower = np.array([float(r["min_quantum"]) for r in rows])
    cls = np.array([float(r["min_classical"]) for r in rows])
    a.fill_between(p, p, cls, color=MINT)
    a.fill_between(p, cls, lower, color=COLD)
    a.plot(p, p, color=MUTED, lw=1.5)
    a.plot(p, cls, color=TEAL, lw=2)
    a.plot(p, lower, color=BLUE, lw=2.3)
    for x, y in [(2 / 3, 1 / 3), (0.5 + np.sqrt(2) / 4, 0.5)]:
        a.plot(x, y, "o", c=BLUE, ms=6, mec="white")
    a.set(xlim=(0.482, 1.012), ylim=(0.194, 1.035))
    a.set_xticks(np.arange(0.50, 1.01, 0.1))
    a.set_yticks([0.25, 0.33333, 0.50, 0.75, 1], ["1/4", "1/3", "1/2", "3/4", "1"])
    a.set_xlabel(say("随机抽一问的平均成功率 P", "Mean success on one randomly chosen sign P"))
    a.set_ylabel(say("一次猜对两个的最优概率 g", "Optimal pair success g"))
    a.text(0.593, 0.493, say("经典可行", "Classical"), color=TEAL, fontsize=10.5)
    a.text(0.751, 0.757, say("g = P", "g = P"), va="bottom", ha="right", color=MUTED, fontsize=10.5)
    a.annotate(
        say("量子下界", "Quantum limit"),
        xy=(0.849, 0.497),
        xytext=(0.798, 0.244),
        color=BLUE,
        fontsize=10.5,
        arrowprops={"arrowstyle": "->", "color": BLUE},
    )
    finish(f, "joint")


def sectors():
    f, a = canvas(3.55)
    label(a, 2, 3.21, say("两个维度", "Two dimensions"), BLUE, 11.2, True)
    label(a, 7, 3.21, say("四个维度", "Four dimensions"), TEAL, 11.2, True)
    tile(a, 2, 1.63, 3.75, 2.31, fill=COLD)
    lead(a, 2, 0.62, 2, 2.59, BLUE, lw=1)
    lead(a, 0.89, 1.62, 3.11, 1.62, BLUE, lw=1)
    for x in (-1, 1):
        for y in (-1, 1):
            lead(a, 2, 1.62, 2 + x * 0.62, 1.62 + y * 0.62, BLUE, True, 1.6)
            label(
                a,
                2 + x * 0.91,
                1.62 + y * 0.69,
                ("+" if x == 1 else "−") + ("+" if y == 1 else "−"),
                INK,
                10.6,
                True,
            )
    for i, s in enumerate(["++", "+−", "−+", "−−"]):
        x = 4.91 + i * 1.41
        tile(a, x, 1.63, 1.24, 2.31, s, MINT, TEAL, 13.3)
    label(a, 2, 0.187, say("一个量子比特", "One qubit"), BLUE, 10.4)
    label(a, 7, 0.187, say("四个可无误区分的标记", "Four distinguishable tags"), TEAL, 10.4)
    finish(f, "sectors")


def distances():
    f = plt.figure(figsize=(7.2, 3.8))
    a = f.add_axes([0.126, 0.186, 0.813, 0.759])
    x = np.linspace(0.956, 1.0, 801)
    y = np.sqrt(1 - x * x)
    a.fill_between(x, 0, y, color=COLD)
    a.plot(x, y, color=BLUE, lw=2.3)
    t = (6 - np.sqrt(34)) / 10
    d = 1 - t
    h = 0.2 - t
    a.plot([d, 1], [h, 0.2], color=RUST, lw=1.75)
    a.plot([1, 1, d, d, 1], [0.2, 0.2 - t, 0.2 - t, 0.2, 0.2], "--", color=RUST, lw=1)
    a.scatter([1, d], [0.2, h], s=51, color=[RUST, BLUE], zorder=4)
    a.scatter([144 / 145], [17 / 145], s=48, color=TEAL, zorder=4)
    a.set(xlim=(0.9565, 1.003), ylim=(0.04, 0.282))
    a.set_xlabel(say("对角线两格的平均偏置 D", "Mean bias D on the diagonal"))
    a.set_ylabel(say("另两格的平均偏置 E", "Off-diagonal bias E"))
    a.annotate(
        say("乙表", "Table B"),
        (1, 0.2),
        (0.997, 0.246),
        fontsize=11.1,
        color=RUST,
        arrowprops={"arrowstyle": "->", "color": RUST},
    )
    a.annotate(
        say("按最大误差修正", "Minimax repair"),
        (d, h),
        (0.968, 0.249),
        color=BLUE,
        fontsize=11.1,
        arrowprops={"arrowstyle": "->", "color": BLUE},
    )
    a.annotate(
        say("用来累积证据的参照", "Reference for testing"),
        (144 / 145, 17 / 145),
        (0.964, 0.105),
        color=TEAL,
        fontsize=10.6,
        arrowprops={"arrowstyle": "->", "color": TEAL},
    )
    a.set_xticks([0.96, 0.97, 0.98, 0.99, 1])
    finish(f, "distances")


def rates():
    f, a = plot(3.13)
    rows = read("growth")
    x = np.array([float(t["off"]) for t in rows])
    for key, c in [("diag_kl", TEAL), ("off_kl", RUST)]:
        a.plot(x, 1000 * np.array([float(t[key]) for t in rows]), color=c, lw=2.15)
    a.axvline(0.117556713, c=MUTED, ls="--", lw=1.12)
    a.scatter([0.117556713], [3.4729384], s=45, c=INK, zorder=4)
    a.text(0.124, 3.53, say("交点", "Balance"), fontsize=10.5, color=INK)
    a.text(0.044, 14.1, say("另一组", "Off diagonal"), fontsize=10.7, color=RUST)
    a.text(0.153, 9.1, say("对角组", "Diagonal"), fontsize=10.7, color=TEAL)
    a.set(xlim=(-0.002, 0.202), ylim=(-0.42, 21.9))
    a.set_xlabel(say("量子参照表的非对角偏置 E", "Off-diagonal bias E of the quantum reference"))
    a.set_ylabel(say("每轮相对熵 × 1000", "Relative entropy × 1,000"))
    finish(f, "rates")


def betting():
    f, a = canvas(3.82)
    for j, (txt, prob, win, loss, col, background) in enumerate(
        [
            (say("对角组", "Diagonal"), "17 / 29", "290 / 289", "0", BLUE, COLD),
            (say("另两格", "Off diagonal"), "12 / 29", "29 / 27", "29 / 32", TEAL, MINT),
        ]
    ):
        y = 2.28 - 1.35 * j
        tile(a, 1.33, y, 2.43, 1.11, txt, background, col, 11.4)
        label(a, 3.66, y, prob, INK, 11.5, True)
        tile(a, 6.02, y, 2.37, 1.11, win, LIGHT, INK, 12.4)
        tile(a, 8.7, y, 2.37, 1.11, loss, WARM, RUST, 12.4)
    for x, t in [
        (1.33, say("选哪组", "Group")),
        (3.66, say("抽取概率", "Probability")),
        (6.02, say("赢了乘", "On a win ×")),
        (8.7, say("输了乘", "On a loss ×")),
    ]:
        label(a, x, 3.42, t, MUTED, 10.7, True)
    finish(f, "betting")


def branch():
    f, a = canvas(3.72)
    for i, s in enumerate([say("抽到对角格", "Diagonal"), say("抽到另一组", "Off diagonal")]):
        x = 1.30
        y = 2.80 if i == 0 else 0.93
        tile(a, x, y, 2.50, 0.90, s, COLD if i == 0 else MINT, BLUE if i == 0 else TEAL, 11)
        for j in (0, 1):
            h = y + (0.43 if j == 0 else -0.43)
            lead(a, 1.66, y, 4.17, h, GRID, lw=1.4)
            tile(
                a, 4.14, h, 1.28, 0.69, ([say("胜", "Win"), say("负", "Loss")][j]), LIGHT, INK, 10.5
            )
            lead(a, 4.8, h, 5.76, h, MUTED, arrow=True, lw=1.1)
            k = i * 2 + j
            u = [
                say("按策略 d 接着测", "Continue with rule d"),
                say("不排除量子模型", "Do not reject"),
                say("按策略 w 接着测", "Continue with rule w"),
                say("按策略 l 接着测", "Continue with rule l"),
            ][k]
            tile(
                a, 7.86, h, 4.05, 0.72, u, WARM if k == 1 else LIGHT, RUST if k == 1 else INK, 10.5
            )
    finish(f, "branch")


def profiles():
    f, a = canvas(3.86)
    for j, row in enumerate(read("models")[:2]):
        x = 1.31 + j * 5.05
        for i, key in enumerate(["00", "01", "10", "11"]):
            v = float(row["loss" + key])
            xi = x + (i % 2) * 2.1
            yi = 2.29 - (i // 2) * 1.11
            bg = {0.2: COLD, 0.0: MINT, 0.4: WARM}[v]
            fg = {0.2: BLUE, 0.0: TEAL, 0.4: RUST}[v]
            tile(a, xi, yi, 1.98, 1.00, fill=bg)
            label(a, xi - 0.611, yi, key, MUTED, 9.1)
            label(a, xi + 0.32, yi, f"{v:.0%}", fg, 13, True)
        label(a, x + 1.05, 3.37, say("总胜率 80%", "Win rate 80%"), INK, 12.4, True)
        label(
            a,
            x + 1.05,
            0.29,
            [say("量子可行", "Quantum compatible"), say("量子不可行", "Beyond quantum theory")][j],
            [TEAL, RUST][j],
            11,
            True,
        )
    lead(a, 4.91, 0.31, 4.91, 3.62, GRID, lw=0.93)
    finish(f, "profiles")


def overlap():
    f, a = plot(3.26)
    i = 0
    for j, row in enumerate(read("models")[:2]):
        for k in (0, 1):
            left, right = [float(row[z + str(k)]) for z in ["low", "high"]]
            c = (TEAL, BLUE)[k]
            a.plot([left, right], [3 - i] * 2, "o-", c=c, lw=3.3, ms=7.5)
            if j == 1:
                a.text(
                    left + 0.06, 3 - i, f"{left:+.1f}", ha="left", va="center", color=c, fontsize=11
                )
            i += 1
    a.axvspan(-0.28, 0.28, 0.57, 0.993, color=MINT)
    a.axvline(0, color=MUTED, lw=0.9)
    a.set_yticks(
        [3, 2, 1, 0],
        [say("甲 0", "A 0"), say("甲 1", "A 1"), say("乙 0", "B 0"), say("乙 1", "B 1")],
    )
    a.set(xlim=(-1.04, 1.04), ylim=(-0.38, 3.38))
    a.set_xlabel(say("右站两方向的内积 r", "Dot product r of Bob’s two directions"))
    a.set_xticks([-1, -0.5, 0, 0.5, 1])
    finish(f, "overlap")


def floor():
    f, a = plot(3.21)
    rows = read("settings")
    t = np.array([float(v["t"]) for v in rows])
    for key, col in [("split_margin", RUST), ("flat_margin", BLUE)]:
        a.plot(t, [float(v[key]) for v in rows], color=col, lw=2.2)
    a.set(xlim=(0.30, 0.502), ylim=(-0.065, 0.124))
    a.axhline(0, c=MUTED, lw=1.1)
    for x, c, s in [(0.4, RUST, say("乙", "B")), (np.sqrt(0.2), BLUE, say("甲", "A"))]:
        a.plot(x, 0, "o", ms=7.5, mec="white", c=c)
        a.text(x, 0.016, s + f"   {x:.4f}", fontsize=10.8, color=c, ha="center")
    a.set_xlabel(
        say("每台机器每项选择的条件概率下限 t", "Lower bound t on either setting at each site")
    )
    a.set_ylabel(say("最小余量", "Smallest margin"))
    finish(f, "floor")


def tails():
    from worlds import upper_tail

    f, a = plot(3.4)
    t = np.linspace(0.45, 0.5, 121)
    a.axhline(0.05, color=MUTED, ls="--", lw=1.2)
    for row, c in zip(read("trials"), [BLUE, TEAL, RUST], strict=True):
        n, k = int(row["n"]), int(row["wins"])
        prob = [upper_tail(n, k, 1 - s * s) for s in t]
        a.semilogy(t, prob, color=c, lw=2.2, label=f"{k} / {n}")
    a.set(xlim=(0.449, 0.501), ylim=(0.005, 1.16))
    a.set_yticks([0.01, 0.05, 0.1, 0.5, 1], ["0.01", "0.05", "0.10", "0.50", "1"])
    a.tick_params(which="minor", size=0)
    a.set_xlabel(say("条件概率下限 t", "Setting probability floor t"))
    a.set_ylabel(say("局域模型胜场尾概率上界", "Local upper tail bound"))
    a.legend(loc="lower left")
    finish(f, "tails")


def dimensions():
    rows = [v for v in read("memory") if float(v["p"]) == 0.5 and int(v["d"]) >= 2]
    f, a = plot(3.03)
    bs = [float(v["best"]) for v in rows]
    ds = list(range(2, 7))
    a.bar(ds, bs, width=0.59, color=[BLUE] * 3 + [RUST, TEAL])
    for d, b in zip(ds, bs, strict=True):
        a.text(
            d, b + 0.003, f"{100 * b:.3f}%", ha="center", va="bottom", fontsize=10.8, weight="bold"
        )
    a.set_xticks(ds)
    a.set_yticks([0.84, 0.86, 0.88, 0.90, 0.92, 0.94], ["84%", "86%", "88%", "90%", "92%", "94%"])
    a.set_xlabel(say("可用的存储维数 d", "Available memory dimension d"))
    a.set_ylabel(say("最大答对概率", "Best success probability"))
    a.set_ylim(0.83, 0.953)
    finish(f, "dimensions")


def twins():
    f, a = canvas(4.28)
    for j in range(2):
        start = 0.54 + j * 5.00
        col = RUST if j else TEAL
        for i in range(6):
            x = start + 0.477 * i
            label(a, x, 3.53, str(i + 1), MUTED, 9)
            label(a, start - 0.39, 3.10 - i * 0.477, str(i + 1), MUTED, 9)
            for h in range(6):
                y = 3.10 - h * 0.477
                hole = i == h and j == 1
                tile(a, x, y, 0.428, 0.428, "", LIGHT if hole else (WARM if j else MINT))
                if hole:
                    label(a, x, y, "0", RUST, 8.9)
                else:
                    a.add_patch(Circle((x, y), 0.10 if j else 0.09, color=col, zorder=1.8))
        label(
            a,
            start + 1.18,
            4.01,
            say("每颗各抽一次", "Draw independently")
            if not j
            else say("第二颗避开第一颗", "Draw without replacement"),
            INK,
            11,
            True,
        )
        label(a, start + 3.47, 2.33, say("每个点", "Each dot"), MUTED, 9.5)
        label(a, start + 3.47, 1.86, "1 / 30" if j else "1 / 36", col, 12, True)
        label(
            a,
            start + 1.18,
            0.16,
            say("每行之和 = 每列之和 = 1 / 6", "All row and column sums = 1 / 6"),
            col,
            10,
        )
    finish(f, "twins")


def curve():
    f, a = plot(3.02)
    x = np.linspace(0, 1, 301)
    a.plot(x, x**2 + (1 - x) ** 2, color=TEAL, lw=2.55)
    a.plot([0.25, 0.75], [0.625, 0.625], color=RUST, lw=1.75)
    a.plot([0.5, 0.5], [0.5, 0.625], color=INK, ls=":", lw=1.5)
    a.scatter([0.25, 0.75], [0.625, 0.625], c=INK, s=49, zorder=3, edgecolors="white")
    a.scatter([0.5, 0.5], [0.5, 0.625], c=[TEAL, RUST], s=59, zorder=4, edgecolors="white")
    a.text(
        0.50,
        0.685,
        say("先选硬币，再连抛两次", "Choose a coin once, then flip twice"),
        ha="center",
        c=RUST,
    )
    a.text(0.5, 0.446, say("公平硬币", "Fair coin"), ha="center", c=TEAL)
    a.set(
        xlim=(0, 1),
        ylim=(0.41, 1.02),
        xticks=[0, 0.25, 0.5, 0.75, 1],
        yticks=[0.5, 0.625, 0.75, 0.875, 1],
    )
    a.set_ylabel(say("两次同面的概率", "Probability of a match"))
    a.set_xlabel(say("第一次正面朝上的概率", "Probability of heads on the first flip"))
    finish(f, "curve")


def subset():
    f, a = canvas(3.83)
    label(a, 1.38, 3.48, say("一  ·  第一颗", "1   First system"), INK, 11, True)
    label(a, 4.99, 3.48, say("二  ·  第二颗", "2   Second system"), INK, 11, True)
    label(a, 8.5, 3.48, say("三  ·  记录", "3   Record"), INK, 11, True)
    for i in range(6):
        for offset in [0, 3.61]:
            chosen = i in [1, 4]
            tile(
                a,
                0.28 + 0.44 * i + offset,
                2.66,
                0.38,
                0.61,
                str(i + 1),
                MINT if chosen else LIGHT,
                TEAL if chosen else MUTED,
                10.7,
                chosen,
            )
    tile(a, 1.38, 1.56, 2.68, 0.63, say("留下二维量子态", "Store in 2 dimensions"), MINT, TEAL, 10)
    label(a, 1.38, 0.65, say("仅知道子集 {2, 5}", "Know the subset {2, 5}"), MUTED, 9.9)
    label(a, 1.38, 0.29, say("不问落在哪一格", "Do not read the index"), MUTED, 9.9)
    for i in [1, 4]:
        lead(a, 0.28 + 0.44 * i, 2.35, 0.28 + 0.44 * i, 1.91, TEAL, arrow=True, lw=1.4)
    tile(a, 4.99, 1.56, 2.48, 0.67, say("落在同一子空间", "Same subspace"), MINT, TEAL, 10)
    tile(a, 4.99, 0.46, 2.48, 0.67, say("落在外面", "Outside"), COLD, BLUE, 10)
    lead(a, 2.72, 1.56, 3.72, 1.56, TEAL, arrow=True, lw=1.25)
    lead(a, 5, 2.35, 5, 1.93, TEAL, arrow=True, lw=1.25)
    lead(a, 6.37, 2.35, 6.37, 0.46, BLUE, lw=1.15)
    lead(a, 6.37, 0.46, 6.22, 0.46, BLUE, lw=1.15)
    for i, code in enumerate(
        [
            say("+   对称", "+   Symmetric"),
            say("−   反对称", "−   Antisymmetric"),
            say("0   在外", "0   Outside"),
        ]
    ):
        h = 2.58 - i * 1.06
        tile(a, 8.57, h, 2.67, 0.76, code, [MINT, WARM, COLD][i], [TEAL, RUST, BLUE][i], 10.25)
        lead(
            a,
            6.39 if i == 2 else 6.24,
            0.46 if i == 2 else 1.56,
            7.22,
            h,
            [TEAL, RUST, BLUE][i],
            arrow=True,
            lw=1.35,
        )
    finish(f, "subset")


def swaps():
    f, a = plot(3.04)
    x = np.linspace(0, 1, 100)
    a.axvspan(0, 1 / 6, color=WARM, zorder=0)
    a.axvline(1 / 6, c=MUTED, ls=":", lw=1.2)
    for y, c, tag in [
        (3 * (1 + x) / 14, TEAL, say("+  对称", "+  Symmetric")),
        [4 * (6 - x) / 35, BLUE, say("0  在外", "0  Outside")],
        [(1 - x) / 10, RUST, say("−  反对称", "−  Antisymmetric")],
    ]:
        a.plot(x, y, c=c, lw=2.4)
        a.text(0.70, y[70] + 0.03, tag, color=c, ha="left", va="bottom", fontsize=9.3)
    a.set(xlim=(0, 1), ylim=(-0.02, 0.79), yticks=[0, 0.2, 0.4, 0.6])
    a.set_xticks([0, 1 / 6, 0.5, 0.75, 1], ["0", "1 / 6", "1 / 2", "3 / 4", "1"])
    a.set_xlabel(say("交换测量的平均值 s", "Mean swap value s"))
    a.set_ylabel(say("读数的概率", "Outcome probability"))
    finish(f, "swaps")


def storage():
    names = [
        say("只留经典记录", "Classical only"),
        say("上限 1 量子比特", "Cap of 1 qubit"),
        say("平均 1 量子比特", "Mean of 1 qubit"),
        say("上限 2 量子比特", "Cap of 2 qubits"),
        say("平均 2 量子比特", "Mean of 2 qubits"),
        say("完整保存", "Full storage"),
    ]
    rows = [r for r in read("repeats") if r["s"] == "0" and r["r"] not in ("3", "5")]
    f = plt.figure(figsize=(7.2, 3.11))
    a = f.add_axes([0.202, 0.205, 0.76, 0.765])
    a.grid(axis="x")
    for j, r in enumerate(rows):
        n = int(r["n"])
        c = RUST if "/" in r["r"] else TEAL
        a.barh(5 - j, n, height=0.57, color=c, zorder=2)
        a.text(
            n + 45, 5 - j, str(n), color=c, va="center", ha="left", weight="bold", fontsize=10.65
        )
    a.set(ylim=(-0.48, 5.53), xlim=(0, 2800))
    a.set_yticks(range(6), names[::-1])
    a.set_xticks(range(0, 2600, 500))
    a.set_xlabel(say("最少需要多少对", "Minimum number of pairs"))
    finish(f, "storage")


def trace():
    rows = read("trace", HERE)
    x = np.arange(1, 1 + len(rows))
    p = np.array([int(r["diagonal_numerator"]) for r in rows]) / 2**22
    f, a = plot(2.68)
    a.fill_between(x, 0, p, color=MINT)
    a.plot(x, p, color=TEAL, lw=1.45)
    a.set(xlim=(1, len(rows)), ylim=(0, 0.605))
    a.set_yticks([0, 0.2, 0.4, 0.6], ["0", "20%", "40%", "60%"])
    a.set_xticks([1, 200, 400, 600, 800, 1000, 1281])
    a.set_xlabel(say("轮次", "Trial number"))
    a.set_ylabel(say("抽到对角格的概率", "Chance of a diagonal"))
    a.annotate(
        say("最后 65 轮只问另两格", "Last 65 trials all off-diagonal"),
        xy=(1249, 0.003),
        xytext=(1262, 0.461),
        ha="right",
        color=RUST,
        fontsize=10.2,
        arrowprops={"arrowstyle": "->", "color": RUST, "connectionstyle": "arc3,rad=-.25"},
    )
    finish(f, "trace")


def power():
    from math import exp, lgamma, log, log1p

    from memory import accuracy

    f, a = plot(3.31)
    n = 4106
    x = np.arange(3680, 3881)
    for d, c in [(5, RUST), (6, TEAL)]:
        p = accuracy(d, 0.5)
        y = np.array(
            [
                exp(
                    lgamma(n + 1)
                    - lgamma(k + 1)
                    - lgamma(n - k + 1)
                    + k * log(p)
                    + (n - k) * log1p(-p)
                )
                for k in x
            ]
        )
        a.plot(x, y, lw=2.25, c=c, label=f"d = {d}")
        a.fill_between(x, 0, y, where=(x >= 3778 if d == 5 else x <= 3778), color=c, alpha=0.31)
    a.axvline(3778, color=MUTED, ls="--", lw=1.2)
    a.set(xlim=(3682, 3878), ylim=(0, 0.027))
    a.set_yticks([0, 0.01, 0.02], ["0", "0.01", "0.02"])
    a.set_xticks([3700, 3740, 3778, 3820, 3860])
    a.set_xlabel(say("4106 次里答对几次", "Correct answers in 4,106 trials"))
    a.set_ylabel(say("概率", "Probability"))
    a.legend(loc="upper left")
    finish(f, "power")


if __name__ == "__main__":
    for tag in ("zh", "en"):
        lang(tag)
        for draw in (
            draws,
            spin,
            pairs,
            efficiency,
            scaling,
            tree,
            gain,
            questions,
            region,
            sectors,
            joint,
            dimensions,
            power,
            profiles,
            trace,
            twins,
            curve,
            subset,
            swaps,
            storage,
            branch,
            distances,
            rates,
            betting,
            overlap,
            floor,
            tails,
        ):
            draw()

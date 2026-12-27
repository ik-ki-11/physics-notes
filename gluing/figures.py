"""Bilingual figures from checked tables. Fonts are outlined in the SVGs."""

import os

import matplotlib as mpl
import numpy as np

mpl.use("Agg")
from matplotlib import font_manager as fm
from matplotlib import pyplot as plt
from matplotlib.patches import Circle, Polygon

from model import HERE, read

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
            "svg.hashsalt": "gluing",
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


def base(height):
    f = plt.figure(figsize=(7.2, height))
    ax = f.add_axes([0, 0, 1, 1])
    ax.set(xlim=(0, 7.2), ylim=(0, height), aspect="equal")
    ax.axis("off")
    return f, ax


def label(ax, x, y, s, colour=INK, size=11, bold=False, **kw):
    ax.text(
        x,
        y,
        s,
        ha="center",
        va="center",
        color=colour,
        fontsize=size,
        fontweight="bold" if bold else "normal",
        **kw,
    )


def cycle():
    f, ax = base(3.5)
    loc = np.array([[1.28, 0.64], [3.6, 2.83], [5.92, 0.64]])
    for i, j, desc, word, count, x, y, colour in [
        (0, 1, "01", "012345687", 10, 1.13, 2.39, TEAL),
        (1, 2, "12", "021354687", 10, 6.07, 2.39, TEAL),
        (2, 0, "20", "012354687", 6, 3.6, 0.76, RUST),
    ]:
        flip = i == 2
        ax.plot(*loc[[i, j]].T, color=colour, lw=2.8, ls="--" if flip else "-")
        tag = say("相反", "opposite") if flip else say("相同", "equal")
        label(
            ax,
            x,
            y + 0.18,
            tag,
            colour,
            12,
            True,
            bbox={"facecolor": "white", "edgecolor": "none", "pad": 1.2},
        )
        label(
            ax,
            x,
            y - 0.13,
            word,
            MUTED,
            10.6,
            bbox={"facecolor": "white", "edgecolor": "none", "pad": 1.7},
        )
        if not flip:
            label(ax, x, y - 0.44, say(f"{count} 张图", f"{count} maps"), MUTED, 9)
    for i, (x, y) in enumerate(loc):
        ax.add_patch(Circle((x, y), 0.426, facecolor=INK, edgecolor="white", lw=2, zorder=3))
        label(ax, x, y + 0.142, f"P{i}", COLD, 9.5, True, zorder=4)
        label(ax, x, y - 0.116, str([40, 0, 40][i]), "white", 16, True, zorder=4)
    label(ax, 3.6, 1.64, say("共同地图  0", "Shared maps  0"), INK, 12.6, True)
    label(ax, 3.6, 0.26, say("6 张图", "6 maps"), MUTED, 9)
    finish(f, "cycle")


def paths():
    f, ax = base(2.75)
    for t, colour, score in [(0, TEAL, "+79"), (1, RUST, "−119")]:
        x = 0.27 + 3.7 * t
        ys = [1.89, 1.89, 0.89] if not t else [0.89, 0.89, 1.89]
        for y in (0.89, 1.89):
            ax.plot([x, x + 2.92], [y, y], color=GRID, lw=2)
        for j, v in enumerate(["A", "B"]):
            label(ax, x, 1.89 - j, v, MUTED, 9, True)
        for j in range(2):
            x0 = x + 0.36 + 1.2 * j
            if j:
                ax.plot([x0, x0], [ys[1], ys[2]], color=colour, lw=2, ls=":")
            ax.annotate(
                "",
                (x0 + 1.2, ys[j + 1]),
                (x0, ys[j + 1]),
                arrowprops={"arrowstyle": "-|>", "mutation_scale": 13, "lw": 2.1, "color": colour},
            )
            ax.scatter([x0], [ys[j]], s=29, color=colour, zorder=3)
        label(
            ax,
            x + 1.54,
            2.4,
            say("先走上环", "Upper first") if not t else say("先走下环", "Lower first"),
            INK,
            11.5,
            True,
        )
        label(ax, x + 1.55, 0.32, score, colour, 14, True)
        for j in (0, 2):
            label(ax, x + 0.36 + 1.2 * j, 0.32, "i" if j == 0 else "j", MUTED, 11)
    finish(f, "paths")


def degrees():
    f, ax = plt.subplots(figsize=(7.2, 2.8))
    f.subplots_adjust(bottom=0.22, top=0.92, left=0.11, right=0.965)
    rows = read("degrees")
    ax.grid(axis="y")
    for key, col, lab in [
        ("real_left", BLUE, say("实系数等式", "Real equations")),
        ("integer_left", RUST, say("整数同余", "Congruences")),
    ]:
        a = [int(r[key]) for r in rows]
        ax.plot(range(1, 11), a, marker="o", lw=2.2, label=lab, color=col)
        for i in [0, 3, 4, 5, 6, 8] if col == RUST else [0, 9]:
            ax.annotate(
                str(a[i]),
                (i + 1, a[i]),
                xytext=(0, 9),
                textcoords="offset points",
                ha="center",
                color=col,
                fontsize=9.5,
            )
    ax.set(
        xticks=range(1, 11),
        yticks=[0, 100, 200, 300],
        ylim=(-15, 420),
        xlabel=say("最高总次数", "Maximum total degree"),
        ylabel=say("漏过的假记录", "Undetected triples"),
    )
    ax.legend(loc="center", bbox_to_anchor=(0.61, 0.54), ncol=2)
    finish(f, "degrees")


def boxes():
    f, ax = base(3.32)
    for t in range(2):
        loc = {}
        from itertools import product

        for i, j, k in product((0, 1), repeat=3):
            loc[i, j, k] = (0.56 + 3.62 * t + 1.73 * i + 0.7 * k, 0.45 + 1.61 * j + 0.53 * k)
        for u, p in loc.items():
            for v, q in loc.items():
                if sum(a != b for a, b in zip(u, v)) == 1 and u < v:
                    ax.plot(*zip(p, q), lw=1.8, color=GRID if sum(u) > 0 else MUTED)
        for u, (x, y) in loc.items():
            col = RUST if (sum(u) + t) % 2 == 0 else TEAL
            sign = "−" if col == RUST else "+"
            hole = t == 0 and sum(u) == 0
            ax.add_patch(
                Circle(
                    (x, y),
                    0.185,
                    facecolor="white" if hole else col,
                    edgecolor=INK if hole else "white",
                    lw=1.3,
                    zorder=3,
                )
            )
            label(ax, x, y, "?" if hole else sign, INK if hole else "white", 12.6, True, zorder=4)
            label(ax, x, y - 0.30, "".join(map(str, u)), MUTED, 8.1)
        label(
            ax,
            1.8 + 3.62 * t,
            3.085,
            [
                say("七个角补一洞", "Seven corners fill one hole"),
                say("八个角藏一维", "Eight corners hide one direction"),
            ][t],
            INK,
            11.4,
            True,
        )
    finish(f, "boxes")


def fibre():
    f, (a, b) = plt.subplots(1, 2, figsize=(7.2, 3.45))
    f.subplots_adjust(left=0.095, right=0.97, bottom=0.18, top=0.82, wspace=0.4)
    for ax in (a, b):
        ax.set_aspect("equal")
        ax.set_xlabel("m")
        ax.set_ylabel("n", rotation=0)
    a.scatter(
        *zip(*[(m, n) for m in range(53) for n in range(52) if m + n <= 91]),
        color=TEAL,
        s=1.35,
        lw=0,
    )
    a.add_patch(
        Polygon([[0, 0], [52, 0], [52, 39], [40, 51], [0, 51]], fill=False, color=TEAL, lw=1.3)
    )
    a.plot([40, 52, 52], [51, 51, 39], ls=":", color=RUST)
    a.set(xticks=[0, 20, 40, 52], yticks=[0, 20, 40, 51], xlim=(-2, 54), ylim=(-2, 54))
    a.set_title(
        say("同一份表内", "One set of tables") + "   ·   2 678",
        pad=13,
        fontsize=11,
        fontweight="bold",
    )
    for radius, colour, alpha in [(400, COLD, 1), (200, BLUE, 0.78)]:
        v = radius / 4
        w = radius / 7
        # Equal signs give straight edges, opposite signs give two slopes.
        b.add_patch(
            Polygon([(v, 0), (0, v), (-w, w), (-v, 0), (0, -v), (w, -w)], color=colour, alpha=alpha)
        )
    b.axhline(0, color=MUTED, lw=0.6)
    b.axvline(0, color=MUTED, lw=0.6)
    b.set(xticks=[-100, 0, 100], yticks=[-100, 0, 100], xlim=(-110, 110), ylim=(-110, 110))
    b.set_title(
        say("所有表间的检验", "Universal test") + "   ·   5 423",
        pad=13,
        fontsize=11,
        fontweight="bold",
    )
    for v, w in [(-80, 27), (-30, 78), (50, 51)]:
        b.scatter([v, -v], [w, -w], s=26, zorder=4, color=RUST, edgecolor="white", linewidth=0.8)
    finish(f, "fibre")


def waveplots():
    rows = read("wave_ranks")
    f, ax = plt.subplots(figsize=(7.2, 2.96))
    f.subplots_adjust(left=0.10, bottom=0.21, right=0.965, top=0.935)
    for L in range(1, 19):
        v = [int(r["h1"]) for r in rows if int(r["length"]) == L]
        val, counts = np.unique(v, return_counts=True)
        ax.scatter([L] * len(val), val, s=counts * 0.19 + 7, color=BLUE, alpha=0.84, linewidth=0)
    ax.axvspan(11.66, 12.34, color=WARM, zorder=0)
    ax.set(
        xticks=[1, 3, 5, 7, 9, 12, 14, 16, 18],
        yticks=[0, 2, 4, 6, 8, 10, 12, 14, 16],
        xlabel=say("每站从第 0 拍起听的长度", "Frames per station starting at tick 0"),
        ylabel=r"$\dim H^1$",
        ylim=(-1, 17),
        xlim=(0.45, 18.55),
    )
    ax.grid(axis="y")
    finish(f, "history")


def pattern():
    from matplotlib.patches import Rectangle

    f, ax = base(1.77)
    for k in range(12):
        label(ax, 0.77 + 0.55 * k, 1.57, str(k), MUTED, 10)
    for j in range(3):
        label(ax, 0.23, 1.16 - 0.45 * j, "P" + str(j), INK, 10, True)
    for row in read("wave_witness"):
        j, k = int(row["port"]), int(row["tick"])
        x, y = 0.77 + 0.55 * k, 1.16 - 0.45 * j
        missing = not int(row["used"])
        hot = row["report"] == "1"
        ax.add_patch(
            Rectangle(
                (x - 0.25, y - 0.19),
                0.50,
                0.38,
                lw=1,
                linestyle="--" if missing else "-",
                ec=MUTED if missing else "white",
                fc="white" if missing else RUST if hot else COLD,
            )
        )
        label(ax, x, y, "?" if missing else row["report"], "white" if hot else MUTED, 11, hot)
    finish(f, "pattern")


def run():
    for tag in ("zh", "en"):
        lang(tag)
        cycle()
        paths()
        degrees()
        boxes()
        fibre()
        waveplots()
        pattern()


if __name__ == "__main__":
    run()

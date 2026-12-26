"""One fresh two-number report per map. Results illustrate the rules only."""

from math import floor, hypot, sqrt
from random import Random

from apparatus import NAMES, TABLES, save
from quick import denom, push

SEED = 20261226


def quantise(x):
    return min(32767, max(0, floor((x + 1024) * 16)))


def generate():
    # Run forwards once, then draw directly from the proven marginal law.
    # Integer launch and nominal r,theta. Same normal variances on all 720 maps.
    means = {}
    for code in NAMES:
        v = push(code, (-1160, 2320, -1798), 6, 2)
        means[code] = tuple(v[t - 1][0] * 97**t / denom(t, 2) for t in (5, 6))
    gen = Random(SEED)
    out = []
    for code in NAMES:
        x, y = (quantise(v + gen.gauss(0, sqrt(1.0064))) for v in means[code])
        q, w = ((z + 0.5) / 16 - 1024 for z in (x, y))
        d = sorted((hypot(u - q, v - w), name) for name, (u, v) in means.items())
        out.append([x, y, code, d[0][1], d[1][1], f"{d[0][0]:.9f}", f"{d[1][0]:.9f}"])
    gen.shuffle(out)
    return out


def run(folder=TABLES):
    out = generate()
    save(folder, "reports", "trial adc5 adc6", ([i + 1, *r[:2]] for i, r in enumerate(out)))
    save(
        folder,
        "answers",
        "trial truth chosen next first_distance second_distance",
        ([i + 1, *r[2:]] for i, r in enumerate(out)),
    )
    mistakes = [i + 1 for i, r in enumerate(out) if r[2] != r[3]]
    print("Illustration", 720 - len(mistakes), "out of 720, errors at", mistakes)


if __name__ == "__main__":
    run()

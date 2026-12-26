"""Independent, standard-library cross-check, including all dyadic square witnesses.

No imports from the study. Forward signed waves and explicit four-corner tests.
The probability cross-check here is numerical. gaussian.py and practical.py
provide the error enclosures.
"""

import csv
import gzip
import math
from itertools import combinations, permutations, product
from pathlib import Path
from statistics import NormalDist

ROOT = Path(__file__).resolve().parent / "tables"
LABELS = [f"0{a}{b}3{c}{d}6{e}{f}" for a, b, c, d, e, f in permutations([1, 2, 4, 5, 7, 8])]
TRIPLE = [489, 659, 26]
ENERGY = 8349627
R = 1.0064**0.5


def read(name):
    with (ROOT / (name + ".csv")).open(encoding="utf8") as f:
        return list(csv.DictReader(f))


def push(label, launch, end, double, start=0):
    # State coordinates on the two *separate* tracks. Lower amplitudes
    # are stored in physical lower-track order, not upper site order.
    p = [int(c) for c in label]
    v = []
    for a in launch:
        v.extend([a, 0, 0])
    waves = [[v[:], v[:]] for _ in range(2)]
    output = []
    for k in range(start + 1, end + 1):
        c, s = (9401, 3960) if k == double else (99, 20)
        for i, (u, w) in enumerate(waves):
            for x, y in enumerate(p):
                u[x], w[y] = c * u[x] - s * w[y], s * u[x] + c * w[y]
            for track in (u, w):
                if i == 0:
                    track.insert(0, track.pop())
                else:
                    track.append(track.pop(0))
        output.append(tuple(sum(u[x] + w[x] for u, w in waves) for x in (0, 3, 6)))
    return output


def denom(k, double):
    return 4 * 100**k * 101 ** (k + int(1 <= double <= k))


def basic():
    x = (1, -2, -1)
    data = read("code")
    display = read("integer")
    got = []
    for label, row, integer in zip(LABELS, data, display, strict=True):
        assert label == row["pairing"] == integer["pairing"]
        y = push(label, x, 12, 2)
        z = push(label, x, 6, 2, 1)[-1][0]
        got.append(tuple(t[0] for t in y))
        c = [y[4][0] * 97**5 * 10100, y[5][0] * 97**6]
        assert c == [int(row["five"]), int(row["six"])]
        assert int(row["stored_sum"]) == sum(c)
        assert int(row["two_pulses"]) == c[1] + z * 97**5 * 10100
        for k in (8, 12):
            assert int(row["eight" if k == 8 else "twelve"]) == y[k - 1][0] * 97**k
        h = push(label, (-1160, 2320, -1798), 6, 2)
        assert (h[4][0] * 97**5 * 10100, h[5][0] * 97**6) == (
            int(integer["num5"]),
            int(integer["num6"]),
        )
    counts = [len(set(v)) for v in zip(*got)]
    assert counts == list(map(int, [r["symbols"] for r in read("alphabet")]))
    assert counts[7] == 685 and counts[11] == 714
    assert len({v[4:6] for v in got}) == 720
    for key in ("stored_sum", "two_pulses"):
        assert len({r[key] for r in data}) == 720
    print("720 forward runs, separate track coordinates. Alphabet:", counts)


def masks():
    checked = set()
    for r in read("masks"):
        t, k, l, p = map(int, (r["switch"], r["k"], r["t"], r["other"]))
        checked.add((t, k, l, p))
        if r["reason"] == "cover":
            assert t in (2, 3, 5, 6) and (k, l) == (5, 6)
            continue
        a, b = r["first"], r["second"]
        assert a in LABELS and b in LABELS and a != b
        for u in [(1, 0, 0), (0, 1, 0), (0, 0, 1)]:
            first, second = [push(code, u, l, t) for code in (a, b)]
            assert first[k - 1][0] == second[k - 1][0] and first[l - 1][p] == second[l - 1][p]
        if r["reason"] == "affinity":
            assert k == 1 and l == 6
            for code in (a, b):
                v = push(code, (1, 0, 0), l, t, k)[-1][p]
                assert abs(v) * 97**5 * 100 < 16 * denom(5, t - 1)
        elif k < l:
            assert push(a, (1, 0, 0), l, t, k)[-1][p] == push(b, (1, 0, 0), l, t, k)[-1][p]
    assert checked == {
        (s, k, t, p)
        for s, k, t, p in product(range(7), range(1, 7), range(1, 7), range(2))
        if k < t or (k == t and p == 1)
    }
    print("All 252 fixed masks accounted for")


def matrix(s, p):
    mats = []
    for code in LABELS:
        banks = [push(code, v, 6, s) for v in [(1, 0, 0), (0, 1, 0), (0, 0, 1)]]
        mats.append(
            (
                [b[4][0] * 97**5 * (denom(6, s) // denom(5, s)) for b in banks],
                [b[5][p] * 97**6 for b in banks],
            )
        )
    return mats


def check_boxes(coin=False):
    raw = gzip.decompress((ROOT / ("coin.bin.gz" if coin else "squares.bin.gz")).read_bytes())
    budget = 5409774 if coin else 8349626
    offset = npair = ntri = 0
    for s, p in product((2, 3, 5, 6), (0, 1)):
        mat = matrix(s, p)
        for axis in range(3):
            # Unit square in each of four quadrants, covered as a single root.
            # Intervals are [a/m, b/m] and [c/m, d/m], split at their midpoints.
            def parse(a, b, c, d, m, mat=mat, axis=axis, s=s):
                nonlocal offset, npair, ntri
                assert offset + 3 <= len(raw) and m <= 2**45
                tag = int.from_bytes(raw[offset : offset + 3], "big")
                offset += 3
                if not tag:
                    for l, h in ((2 * a, a + b), (a + b, 2 * b)):
                        for L, H in ((2 * c, c + d), (c + d, 2 * d)):
                            parse(l, h, L, H, m * 2)
                    return
                if tag == 1:
                    assert not coin
                    ntri += 1
                    pairs = [
                        (489, 659, 32897340000),
                        (659, 26, 67980000000),
                        (26, 489, 62340000000),
                    ]
                else:
                    npair += 1
                    i, j = divmod(tag - 2, 720)
                    assert 0 <= i < j < 720
                    cut = 29264051924 if 659 in (i, j) else 25631031310
                    pairs = [(i, j, cut if coin else 32897072539)]
                norm = m * m + max(a, -b, 0) ** 2 + max(c, -d, 0) ** 2
                for i, j, bound in pairs:
                    v = [x - y for x, y in zip(mat[i][0], mat[j][0])]
                    w = [x - y for x, y in zip(mat[i][1], mat[j][1])]
                    for L, H in product((a, b), (c, d)):
                        t = (m, L, H)
                        x, y, z = t[-axis:] + t[:-axis]
                        gap = (v[0] * x + v[1] * y + v[2] * z) ** 2 + (
                            w[0] * x + w[1] * y + w[2] * z
                        ) ** 2
                        assert (
                            gap * budget * 625 * 10**20 <= bound**2 * 629 * norm * denom(6, s) ** 2
                        )

            parse(-1, 1, -1, 1, 1)
    assert offset == len(raw)
    print("Four-corner checks:", npair, "pair leaves,", ntri, "triangle leaves")


def tail(t):
    return math.erfc(t / math.sqrt(2)) / 2


def intersect(x, y, r):
    # Conditional one-dimensional integral, independent of Plackett integration.
    n = 3200
    step = (12 - x) / n

    def f(i):
        t = x + step * i
        return math.exp(-t * t / 2) * tail((y - r * t) / math.sqrt(1 - r * r))

    return (
        step
        * (f(0) + f(n) + sum((2 + 2 * (i % 2)) * f(i) for i in range(1, n)))
        / (3 * math.sqrt(2 * math.pi))
    )


def risk():
    # Reconstruct the design from the stated direction and the forward paths.
    u = (-499539147318850, 10**15, -774109428231194)
    factor = math.sqrt(ENERGY / sum(t * t for t in u)) / R
    means = []
    for label in LABELS:
        y = push(label, u, 6, 2)
        means.append(tuple(y[k - 1][0] * 97**k / denom(k, 2) * factor for k in (5, 6)))
    b = [0.0] * 720
    b[25] = b[320] = 10
    b[254] = b[315] = 18
    b[489], b[659], b[26] = 17, 17 - 0.0000313268, 17 - 8.93677813
    err = [0.0] * 720
    for i, j in combinations(range(720), 2):
        d = math.dist(means[i], means[j])
        err[i] += tail(d / 2 + (b[i] - b[j]) / d)
        err[j] += tail(d / 2 + (b[j] - b[i]) / d)
    for i in TRIPLE:
        j, k = [j for j in TRIPLE if j != i]
        x, y = [math.dist(means[i], means[l]) for l in (j, k)]
        rho = sum((u - v) * (w - v) for u, v, w in zip(means[j], means[i], means[k])) / (x * y)
        err[i] -= intersect(x / 2 + (b[i] - b[j]) / x, y / 2 + (b[i] - b[k]) / y, rho)
    assert 0.0499999991 < max(err) < 0.0499999995
    assert max(abs(t - float(r["error_bound"])) for t, r in zip(err, read("decoder"))) < 2e-12
    sides = [3.289734, 6.798, 6.234]
    w = [math.exp(b[i] - 17) for i in TRIPLE]
    risk = 0.0
    for n in range(3):
        x, opp, y = sides[n:] + sides[:n]
        r = (x * x + y * y - opp * opp) / (2 * x * y)
        i, j, k = TRIPLE[n:] + TRIPLE[:n]
        a = x / 2 + (b[i] - b[j]) / x
        c = y / 2 + (b[i] - b[k]) / y
        risk += w[n] * (tail(a) + tail(c) - intersect(a, c, r)) / sum(w)
    assert risk > 0.0500000276 and tail(3.2897072539 / 2) > 0.05
    print("Numerical probability cross-check:", risk, max(err))


def coin():
    v = (-5011624, 10000000, -7748061)
    scale = math.sqrt(5430000 / sum(q * q for q in v)) / R
    cut = {(r["first"], r["second"]): int(r["threshold_x10000"]) / 10000 for r in read("coin_cuts")}
    table = read("coin")
    for key, port, u in (("heads", 0, v), ("tails", 2, (v[1], v[2], v[0]))):
        means = []
        labels = []
        for row in table:
            code = row["pairing"]
            labels.append(code if key == "heads" else row["rotated"])
            y = push(code, u, 6, 2)
            means.append(tuple(y[k - 1][port] * 97**k / denom(k, 2) * scale for k in (5, 6)))
        assert sorted(labels) == LABELS
        err = [0.0] * 720
        for i, j in combinations(range(720), 2):
            d = math.dist(means[i], means[j])
            x, y = labels[i], labels[j]
            a = cut.get((x, y), d - cut.get((y, x), d / 2))
            err[i] += tail(a)
            err[j] += tail(d - a)
        assert all(abs(e - float(row[key])) < 2e-12 for e, row in zip(err, table, strict=True))
        if key == "heads":
            first = err
        else:
            peak = max((x + y) / 2 for x, y in zip(first, err))
            assert peak < 0.049957
            print("Two branches, independently propagated:", peak)


def line():
    # Forward, including both signs and the physical 1/2 at each port.
    for label, sign in [("012345678", 0), ("012345687", 1), ("021345678", -1)]:
        y = push(label, (0, 1, -1), 2, 2)[1][0] * 97**2
        assert y == 1490385600 * sign and denom(2, 2) == 41212040000
    z = NormalDist().inv_cdf(0.95)
    data = read("line")
    for m, row in enumerate(data, 86):
        d = 1490385600 * m / 41212040000 / R
        assert m == int(row["amplitude"])
        assert abs(float(row["binary"]) - tail(d / 2)) < 1e-13
        assert abs(float(row["centre"]) - 2 * tail(d - z)) < 1e-13
    assert len(data) == 25
    print(
        "Three maps: first sufficient integer amplitude",
        next(row["amplitude"] for row in data if float(row["centre"]) < 0.05),
    )


def twin():
    a, b = "012378645", "015372648"
    u = (-1, 1, 0)
    results = [push(code, u, 95, 0) for code in (a, b)]
    gaps = [
        abs(x[1] - y[1]) * 97**k / denom(k, 0) / math.sqrt(2)
        for k, (x, y) in enumerate(zip(*results), 1)
    ]
    assert gaps.index(max(gaps)) + 1 == 21 and 2 * 0.97**95 < max(gaps)
    cost = (2 * R * NormalDist().inv_cdf(0.95) / max(gaps)) ** 2
    assert abs(cost - 441.35056401284) < 1e-9
    print("Two-map pulse cost:", cost)


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Keep assertions enabled")
    basic()
    masks()
    check_boxes()
    check_boxes(coin=True)
    coin()
    risk()
    line()
    twin()

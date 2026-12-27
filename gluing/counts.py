"""Integer histograms with exact pair counts and one extra signed cubic sum."""

from collections import Counter
from fractions import Fraction
from itertools import product
from math import gcd

from model import TABLES, records, save, scale
from population import CUBES


def tensor(box):
    return {
        tuple(pair[i] for pair, i in zip(box, bits, strict=True)): (-1) ** sum(bits)
        for bits in product(range(2), repeat=3)
    }


def marginal(h, j):
    out = Counter()
    for point, v in h.items():
        out[point[:j] + point[j + 1 :]] += v
    return +out


def moment(h, order=1):
    return sum(x**order * y * z * v for (x, y, z), v in h.items())


def cost(m, n):
    return (7 * (abs(m) + abs(n)) + abs(m + n)) // 2


def split(h, k, m, n):
    diff = Counter({t: m * h.get(t, 0) + n * k.get(t, 0) for t in h.keys() | k.keys()})
    a, b = +diff, -diff
    assert a.total() == b.total() == cost(m, n)
    assert all(marginal(a, i) == marginal(b, i) for i in range(3))
    return a, b


def run(folder=TABLES):
    h, k = map(tensor, CUBES)
    assert (h.keys() | k.keys()) <= set(records(3))
    assert h.keys() & k.keys() == {(0, 92139201, 92139201)}
    d, e = moment(h), moment(k)
    assert d < 0 < e
    assert all(moment(v, 2) == box[0][0] * moment(v) for v, box in zip((h, k), CUBES))
    g = gcd(d, e)
    a, b = -d // g, e // g
    assert (g, a, b) == (176757602000, 22515409399, 2682625199)
    pos, neg = split(h, k, b, a)
    assert pos.total() == 100792138392 and moment(pos) == moment(neg)
    save(
        folder,
        "collision",
        "x y z h1 h2 positive negative",
        [(*t, h.get(t, 0), k.get(t, 0), pos[t], neg[t]) for t in sorted(h.keys() | k.keys())],
    )
    size = 400
    bound = 2 * size // 7
    pairs = sorted(
        (abs(-a * m + b * n), m, n)
        for m in range(bound + 1)
        for n in range(-bound, bound + 1)
        if (m or n > 0) and cost(m, n) <= size
    )
    rows = []
    for bits in range(6):
        distance, m, n = next(row for row in pairs if row[0] % (1 << bits) == 0)
        pos, neg = split(h, k, m, n)
        assert abs(moment(pos) - moment(neg)) == g * distance
        assert (moment(pos) // g - moment(neg) // g) % (1 << bits) == 0
        radius = Fraction(distance * g, 2 * size) * scale(3) ** 3
        rows.append((size, bits, distance, m, n, cost(m, n), str(radius), float(radius)))
    assert [r[2] for r in rows] == [
        93211363,
        186422726,
        667020948,
        1628217392,
        1628217392,
        3256434784,
    ]
    save(folder, "precision", "N bits gap_over_g m n mass radius_physical_mean approx", rows)
    print("Cubic sums", d, e, "gcd", g, "threshold", cost(b, a))


if __name__ == "__main__":
    run()

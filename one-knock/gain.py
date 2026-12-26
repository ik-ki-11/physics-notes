"""Calibrating two population correlations. Rational certificates, no log rounding.

Run with python3 -S gain.py. The 720-map source check works on signed integer
one-step operators. All scalar data use the common denominator of design().
"""

from fractions import Fraction as Q
from itertools import combinations

from apparatus import (
    MAPS,
    NAMES,
    ORDINARY,
    SIMPLE,
    TABLES,
    TWICE,
    design,
    matrix,
    points,
    ports,
    save,
)

BASE = Q(6965, 6964)
LOW, HIGH = Q(99, 100), Q(101, 100)
SAMPLE = Q(716, 1000)
FOUR = [302, 264, 14, 358]


def transpose(a):
    return list(zip(*a, strict=True))


def product(a, b):
    # The nonzero column list is short for a one-step matrix.
    sparse = [[(i, x) for i, x in enumerate(col) if x] for col in transpose(b)]
    return [[sum(row[i] * x for i, x in col) for col in sparse] for row in a]


def scale(a, k):
    return [[v * k for v in row] for row in a]


def sources():
    # D = 2 C; K9 = 9 K. The 18-by-18 skew block is constant on track pairs.
    d = ports()
    j = [[int((col - i) % 36 == 18) for col in range(36)] for i in range(36)]
    x = [[b // 9 - a // 9 for b in range(18)] for a in range(18)]
    k9 = [[0] * 18 + v for v in x] + [[-a for a in v] + [0] * 18 for v in x]
    assert k9 == [list(row) for row in transpose(k9)]
    assert product(product(k9, k9), k9) == scale(k9, 81)
    assert product(j, transpose(d)) == [list(row) for row in transpose(d)]
    # The range of K C^T lies in the two-dimensional dark uniform subspace.
    dark = [[(1 if i < 18 else -1) * int((i // 9) % 2 == a) for a in (0, 1)] for i in range(36)]
    assert product(k9, transpose(d)) == [[(a - b)] * 3 for a, b in dark]
    assert product(d, dark) == [[0, 0]] * 3
    r2 = Q(97, 100) ** 2
    assert Q(1, 2) + Q(1, 100) * (1 + r2) / (1 - r2) < Q(83, 100)
    assert max(Q(1, 18), Q(1, 100) / (1 - r2)) < Q(18, 100)
    for p in MAPS:
        ordinary = matrix(p)
        shifted = None
        for c, s, h in (ORDINARY, TWICE):
            # Integer form of h U. Check both turns with a common W.
            value = {0: 0, 99: c, 20: s, -20: -s}
            u = [[value[v] for v in row] for row in ordinary]
            assert product(u, dark) == product(dark, [[c, -s], [s, c]])
            assert product(product(u, k9), transpose(u)) == scale(k9, h**2)
            v = product(product(u, j), transpose(u))
            assert all(sum(row) == h**2 and set(row) == {0, h**2} for row in v)
            idx = [row.index(h**2) for row in v]
            assert all(a != b and not j[a][b] and not k9[a][b] for a, b in enumerate(idx))
            assert shifted is None or idx == shifted
            shifted = idx
    print("Two source parameters, 720 maps and both turns, integer identities passed")


def bin_index(g):
    assert LOW <= g <= HIGH
    x, n = LOW, 0
    while x * BASE <= g:
        x *= BASE
        n += 1
    return n


def check_gap(i, j, h):
    # Separate the rays g*i/h, g'*j/h in sup norm by more than 25 micro-units.
    # The determinant kills one of the two unknown gains. Also check each axis.
    (x, y), (z, t) = i, j
    d = abs(x * t - y * z)
    den = min(abs(x) + abs(y), abs(z) + abs(t))
    return (
        99 * d * 400 > h * den
        or (100 * abs(x - z) - abs(x) - abs(z)) * 400 > h
        or (100 * abs(y - t) - abs(y) - abs(t)) * 400 > h
    )


def run(folder=TABLES):
    if not __debug__:
        raise SystemExit("Keep assertions enabled")
    sources()
    m, h = design()
    v = points(m, SIMPLE)
    assert len(set(v)) == 720 and (0, 0) not in v
    col = sorted((-t, i) for i, (x, t) in enumerate(v) if not x)
    assert len(col) == 37 and 0 < col[0][0]
    ties = [(x, i, y, j) for (x, i), (y, j) in combinations(col, 2) if 99 * y <= 101 * x]
    assert len(ties) == 22 and all(y < h for x, i, y, j in ties)
    conflicts = {tuple(sorted((i, j))) for x, i, y, j in ties}
    for i, j in combinations(range(720), 2):
        if (i, j) not in conflicts:
            assert check_gap(v[i], v[j], h)
    q = min(Q(y, x) for x, i, y, j in ties)
    assert q == Q(230913238293547, 230874664977297)
    assert q**119 < HIGH / LOW < q**120
    assert 120 * LOW * (q - 1) < HIGH - LOW < 121 * LOW * (q - 1)
    # Adversarial errors up to eps in each of (gain, covariance 5, covariance 6).
    # Restrict the reported gain to the inner range so both error signs fit.
    eps = Q(1, 10**6)
    a, i, b, j = min(ties, key=lambda r: Q(r[2], r[0]))
    assert (NAMES[i], NAMES[j]) == ("015372648", "075348612")
    s, t = Q(a, h), Q(b, h)
    max_ratio = q - eps * (2 + s + t) / (s * (HIGH - eps))
    assert max_ratio**122 < (HIGH - eps) / (LOW + eps)
    ordered = Q(10001627, 10000000)
    assert LOW * ordered**122 < HIGH < LOW * ordered**123
    assert all(LOW * (y - ordered * x) > eps * (2 * h + x + y) for x, i, y, j in ties)
    # At most four segments contain any shared point. The left endpoints suffice.
    assert max(sum(x <= y and 99 * y <= 101 * x for y, _ in col) for x, _ in col) == 4
    assert (
        max(sum(x <= y and 99 * y <= 101 * x + 200 * eps * h for y, _ in col) for x, _ in col) == 4
    )
    chosen = [(i, SAMPLE * h / x) for x, i in col if LOW <= SAMPLE * h / x <= HIGH]
    assert [i for i, _ in chosen] == FOUR
    assert [bin_index(g) for i, g in chosen] == [131, 119, 77, 8]
    # A full phase of any finer log grid fits inside the common overlap.
    assert Q(v[FOUR[-1]][1], v[FOUR[0]][1]) * q < HIGH / LOW
    ratios = [Q(v[i][1], v[FOUR[0]][1]) for i in FOUR[1:3]]
    assert ratios[0] != ratios[1] and ratios[0].denominator == ratios[1].denominator > 1
    assert bin_index(HIGH) == 139
    data = []
    for x, i, y, j in sorted(ties, key=lambda v: Q(v[2], v[0])):
        r = Q(y, x)
        t = bin_index(LOW * r)
        first = 8 * (t // 8)
        assert t % 8 in range(1, 7)
        l, u = BASE ** (first + 1), BASE ** (first + 7)
        assert l < r < u
        # Same residue forces the *reported gain ratio* outside (l,u).
        # This separates even closed gain cells. Column entries are both <1.
        gap = LOW * Q(x, h) * min(r - l, u - r)
        assert gap > Q(41, 10**7)
        data.append([NAMES[i], NAMES[j], x, y, t, t % 8, (t + 1) % 8, f"{float(gap):.12g}"])
    save(folder, "gain", "smaller larger x y floor_log residue_1 residue_2 gap", data)
    # Independent repetitions, uncentred products of centred Gaussian readings.
    variance = HIGH + Q(4, 625)
    assert 26 * variance**2 * 10**12 / (54 * 10**13) < Q(1, 20)
    print("Gain calibration, 22 conflicts. At 1e-6: 123 ordered cells, 3 fixed bits, 2 shared")
    for i, g in chosen:
        print(NAMES[i], f"{float(g):.10f}", bin_index(g), bin_index(g) % 8)


if __name__ == "__main__":
    run()

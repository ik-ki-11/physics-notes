"""Exact three-outcome tests for the essay on what it means to repeat.

The outcomes in every vector are +, outside, -. In the six-dimensional
example P0 is the distribution for two independent maximally mixed systems.
The alternative has swap mean 0, 1/2 or 1. The score is the likelihood
ratio with a common factor removed. No logarithms enter the comparisons.
"""

from bisect import bisect_left
from fractions import Fraction as F
from itertools import combinations_with_replacement
from math import comb

from common import TABLES, table

# r is the *dimension* of storage. Two noninteger values below denote
# optimal randomised use at a conditional mean budget of 1 or 2 qubits.
RESOURCES = (1, 2, F(8, 3), 3, 4, F(13, 3), 5, 6)
RATIO = {0: (5, 6, 7), F(1, 2): (15, 11, 7), 1: (2, 1, 0)}
COIN = 10**8
# Search hints only: (horizon, boundary counts of + and - at n-1 and at n).
# Every boundary, the two exact optimal powers and a simpler tie rule
# are checked from scratch below. Padding covers all shorter horizons.
HINT = {
    0: [
        (2494, (385, 0), (385, 0)),
        (1192, (277, 110), (278, 111)),
        (884, (248, 132), (260, 146)),
        (783, (251, 154), (236, 136)),
        (583, (221, 155), (222, 156)),
        (537, (224, 167), (236, 181)),
        (464, (222, 178), (218, 173)),
        (386, (209, 176), (209, 177)),
    ],
    F(1, 2): [
        (734, (139, 0), (139, 0)),
        (292, (83, 19), (86, 21)),
        (208, (70, 21), (73, 23)),
        (182, (68, 23), (71, 25)),
        (132, (60, 24), (63, 26)),
        (121, (58, 24), (61, 26)),
        (104, (59, 27), (62, 29)),
        (86, (57, 28), (58, 28)),
    ],
    1: [
        (132, (29, 0), (29, 0)),
        (27, (7, 0), (7, 0)),
        (17, (5, 0), (5, 0)),
        (15, (5, 0), (5, 0)),
        (10, (4, 0), (4, 0)),
        (9, (4, 0), (3, 0)),
        (7, (4, 0), (4, 0)),
        (6, (5, 0), (6, 0)),
    ],
}


def law(d, r, s):
    """The universal three-outcome experiment (r may stand for a mixture)."""
    r, s = F(r), F(s)
    assert d >= 2 and 1 <= r <= d and -1 <= s <= 1
    result = (
        (r + 1) * (1 + s) / (2 * (d + 1)),
        (d - r) * (d - s) / (d * d - 1),
        (r - 1) * (1 - s) / (2 * (d - 1)),
    )
    assert sum(result) == 1 and min(result) >= 0
    return result


def bases():
    # All 21 unordered pairs have distinct labels, the cancellation
    # criterion for the seven tilted Fourier bases and the standard basis.
    q = [pow(3, j, 7) for j in range(6)]
    assert q == [1, 3, 2, 6, 4, 5]
    tags = set()
    for a, b in combinations_with_replacement(range(6), 2):
        code = (a + b) % 6, (q[a] + q[b]) % 7
        assert code not in tags
        tags.add(code)
    assert len(tags) == 21


def counts(r, s):
    a, b = F(r).as_integer_ratio()
    p = (a + b, 2 * (6 * b - a), a - b)
    q = tuple(x * y for x, y in zip(p, RATIO[s]))
    for u, z in ((p, F(1, 6)), (q, s)):
        assert tuple(F(i, sum(u)) for i in u) == law(6, r, z)
    return p, q


def boundary(n, ratio, tie):
    """For every plus count, locate the first minus count reaching the tie.

    The first h counts are below the tie if up, above if not up. On a
    lattice point of equality, mass there is handled separately.
    """
    a, b, c = ratio
    i, j = tie
    assert 0 <= i and 0 <= j and i + j <= n
    target = a**i * b ** (n - i - j) * c**j
    assert target > 0 and (a < b < c or a > b > c)
    up = c > b
    direction = 1 if up else -1
    powers = [[x**i for i in range(n + 1)] for x in ratio]
    rows = []
    for i in range(n + 1):
        m = n - i

        def score(t, i=i, m=m):
            return direction * powers[0][i] * powers[1][m - t] * powers[2][t]

        h = bisect_left(range(m + 1), direction * target, key=score)
        rows.append((h, h <= m and score(h) == direction * target))
    return up, rows


def masses(weights, up, rows):
    """Sum integer multinomial weights strictly above and exactly at a tie.

    Within row i let m=n-i, T_m(c)=binom(m,c) z^c w^(m-c) and
    H_m(h)=sum_{c<h} T_m(c). Pascal gives
    H_(m+1)(h)=(w+z) H_m(h)-z T_m(h-1).
    Reuse the previous prefix, then move the boundary. No tail is discarded.
    """
    x, w, z = weights
    n = len(rows) - 1
    strict = tied = prefix = last = 0
    for i, (h, equal) in enumerate(rows):
        m = n - i

        def term(t, m=m):
            if not 0 <= t <= m:
                return 0
            return comb(m, t) * z**t * w ** (m - t)

        total = (w + z) ** m
        if h == 0:
            prefix = 0
        elif h == m + 1:
            prefix = total
        else:
            if i and w + z:
                prefix, rem = divmod(prefix + z * term(last - 1), w + z)
                assert rem == 0
            elif not w + z:
                prefix = 0
                last = 0
            for t in range(last, h):
                prefix += term(t)
            for t in range(h, last):
                prefix -= term(t)
        last = h
        mid = term(h) if equal else 0
        assert 0 <= prefix <= total - mid
        factor = comb(n, i) * x**i
        strict += factor * (total - prefix - mid if up else prefix)
        tied += factor * mid
    return strict, tied, sum(weights) ** n


def certificate(r, s, n, tie):
    p, q = counts(r, s)
    rows = boundary(n, RATIO[s], tie)
    a, b, c = masses(p, *rows)
    u, v, w = masses(q, *rows)
    # Optimal size-1/20 score threshold. Stop early if power is already 1.
    assert 20 * a <= c and b > 0 and v > 0
    num, den = c - 20 * a, 20 * b
    assert num <= den or u + v == w
    num = min(num, den)
    best = F(den * u + num * v, den * w)
    # A smaller rational coin, only needed on the achievable side.
    coin = COIN * num // den
    size = F(COIN * a + coin * b, COIN * c)
    power = F(COIN * u + coin * v, COIN * w)
    assert size <= F(1, 20) and 0 <= power <= best <= 1
    return best, coin, size, power


def directed(x, up):
    n, d = x.as_integer_ratio()
    k = (10**12 * n + (d - 1 if up else 0)) // d
    return f"{k // 10**12}.{k % 10**12:012d}"


def zero_error(r):
    # Under a pure repeated input, minus is impossible. Orthogonal
    # preparations miss this outcome with the following probability.
    prob = 1 - law(6, r, 0)[2]
    if prob == 1:
        return "impossible"
    n = 1
    while prob**n > F(1, 20):
        n += 1
    assert prob ** (n - 1) > F(1, 20) >= prob**n
    return n


def run(folder=TABLES):
    bases()
    results, meters = [], []
    for j, r in enumerate(RESOURCES):
        gap = (F(r) + 1) / 84
        assert gap == law(6, r, F(1, 6))[0] - law(6, r, 0)[0]
        meters.append((r, *law(6, r, F(1, 6)), *law(6, r, 0), gap, gap / 2, zero_error(r)))
        for s in HINT:
            n, prev, tie = HINT[s][j]
            old = certificate(r, s, n - 1, prev)[0]
            new, coin, size, power = certificate(r, s, n, tie)
            assert old < F(19, 20) <= power <= new
            assert F(directed(old, True)) < F(19, 20) <= F(directed(power, False))
            results.append(
                (
                    r,
                    s,
                    n,
                    *prev,
                    directed(old, True),
                    *tie,
                    coin,
                    directed(size, True),
                    directed(power, False),
                )
            )
    table(
        folder,
        "repeats",
        "r s n prev_plus prev_minus prev_power_upper plus minus tie_num_1e8 size_upper power_lower",
        results,
    )
    table(
        folder,
        "meter",
        "r null_plus null_out null_minus orth_plus orth_out orth_minus gap noise pure_zero_error_n",
        meters,
    )


if __name__ == "__main__":
    run()

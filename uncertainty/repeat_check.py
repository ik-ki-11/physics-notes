"""Independent checks of the storage result. See also matrix_check.py.

For --full enumerate every admissible count triple with integer weights.
This does not use the prefix recursion, row cutoffs or search hints.
"""

from fractions import Fraction as F
from itertools import product
from math import comb

import repeat
from common import read


def direct(n, p, q, weights, tie):
    g, h, j = weights
    a, c = tie
    cut = g**a * h ** (n - a - c) * j**c
    sums = [[0, 0, 0], [0, 0, 0]]
    for a in range(n + 1):
        m = n - a
        if p[1] == 0:
            score = g**a * j**m
            for i, v in enumerate((p, q)):
                sums[i][(score > cut) - (score < cut)] += comb(n, a) * v[0] ** a * v[2] ** m
            continue
        left, right = [comb(n, a) * v[0] ** a * v[1] ** m for v in (p, q)]
        score = g**a * h**m
        for c in range((m + 1) if p[2] else 1):
            idx = (score > cut) - (score < cut)
            sums[0][idx] += left
            sums[1][idx] += right
            if c < m:
                left = left * ((m - c) * p[2]) // ((c + 1) * p[1])
                right = right * ((m - c) * q[2]) // ((c + 1) * q[1])
                score = score * j // h
    assert sum(sums[0]) == sum(p) ** n and sum(sums[1]) == sum(q) ** n
    return sums


def small():
    # Model-free collision scores, including a mixture that fools every
    # one-shot bound. Verify exact values on a grid of ternary laws.
    laws = [tuple(F(i, 5) for i in v) for v in product(range(6), repeat=3) if sum(v) == 5]
    for p, q in product(laws, repeat=2):
        val = 0
        for i, j in product(range(3), repeat=2):
            f = (1 + int(i == j) - p[i] - p[j]) / 2
            assert 0 <= f <= 1
            val += (q[i] * q[j] - p[i] * p[j]) * f
        assert 2 * val == sum((x - y) ** 2 for x, y in zip(q, p))

    for r, s in product(repeat.RESOURCES, repeat.RATIO):
        p, q = repeat.counts(r, s)
        ratio = repeat.RATIO[s]
        for n in (1, 3, 8):
            for tag in ((n, 0), (n // 2, 0), (0, 0)):
                result = direct(n, p, q, ratio, tag)
                rows = repeat.boundary(n, ratio, tag)
                for bins, u in zip(result, (p, q)):
                    assert repeat.masses(u, *rows) == (bins[1], bins[0], sum(bins))

    for d in range(2, 15):
        for k in range(1, d + 1):
            for s in (-1, 0, F(1, d), F(1, 2), 1):
                h = F(k - 1, d - 1)
                separate = repeat.law(d, 1, s)
                joint = repeat.law(d, d, s)
                actual = repeat.law(d, k, s)
                assert actual == tuple((1 - h) * x + h * y for x, y in zip(separate, joint))

    for r in range(1, 7):
        # The linear upper hull of (whole qubits, dimension).
        assert r <= 1 + F(5, 3) * (r - 1).bit_length()
    print("Repeats: score identities, finite bases, integer sums and storage tradeoff verified")


def exhaustive():
    for row in read("repeats"):
        r, s, n = F(row["r"]), F(row["s"]), int(row["n"])
        p, q = repeat.counts(r, s)
        for m, pref in ((n - 1, "prev_"), (n, "")):
            tie = tuple(int(row[pref + col]) for col in ("plus", "minus"))
            A, B = direct(m, p, q, repeat.RATIO[s], tie)
            assert A[1] * 20 <= sum(A) and A[0] > 0
            if m == n:
                f = F(int(row["tie_num_1e8"]), 10**8)
                assert (A[1] + f * A[0]) / sum(A) <= F(row["size_upper"]) <= F(1, 20)
                assert (B[1] + f * B[0]) / sum(B) >= F(row["power_lower"]) >= F(19, 20)
            else:
                f = F(sum(A) - A[1] * 20, A[0] * 20)
                assert 0 <= f <= 1
                assert (B[1] + f * B[0]) / sum(B) <= F(row["prev_power_upper"]) < F(19, 20)
    print("All 48 multinomial boundaries independently verified by integer enumeration")


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Run with assertions enabled")
    small()
    exhaustive()

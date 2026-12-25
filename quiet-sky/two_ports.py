"""A two-sensor population certificate and a finite-data countercheck.

A single scalar ratio is enough at the specified turn and retention. Its
time averages are deliberately compared with a much less compressed fit.
All claims of separation use integer arithmetic and rational tail bounds.
"""
from fractions import Fraction as Q
from concurrent.futures import ProcessPoolExecutor
import numpy as np
from store import TAB, emit, read
from certificate import trajectory, evolution, lab, all_p, sensor

R = Q(97, 100)
J = 240


def bounds(p):
    # Clear denominators in each sensor row: the entry below is for
    # 2 * 101**j * C U**j. Independent innovations for the two travelling
    # directions are crucial to the cubic contraction.
    C = sensor()
    H = trajectory(evolution(p), C, J + 3)
    a = H.tolist()
    X = [[int(v) for v in a[3 * k]] for k in range(J + 3)]
    Y = [[int(v) for v in a[3 * k + 1]] for k in range(J + 3)]
    q = R / 101
    m, n = q.numerator**3, q.denominator**3
    first, second, den, d = 0, 0, 0, 1
    for k in reversed(range(J)):
        F = G = D = 0
        for v, w, s, t in zip(X[k], Y[k + 1], X[k + 3], Y[k + 3]):
            if v:
                F += v * v * w
                G += v * s * t
                D += v * v * v
        first, second, den = m * first + F * d, m * second + G * d, m * den + D * d
        d *= n
    unit = Q(1, 8 * (d // n))
    f, g, h = first * unit * q, second * unit * q**6, den * unit
    # Each contraction is bounded by 1 using a unit row norm. The input
    # skewness and (1-r^2)^(3/2) have already been cancelled.
    tail = R ** (3 * J) / (1 - R**3)
    assert h > tail
    err = tail * (R + R**6)
    box = [(f - g + i * err) / (h + j * tail) for i in (-1, 1) for j in (-1, 1)]
    return lab(p), min(box), max(box), f, g, h


def reflect(p, a=0):
    return tuple((2 * a - p[(2 * a - x) % 9]) % 9 for x in range(9))


def prove(out=TAB, workers=2):
    P = list(all_p())
    index = set(P)
    for a in (0, 3, 6):
        assert all(reflect(p, a) in index for p in P)
        assert any(reflect(p, a) != p for p in P)
    with ProcessPoolExecutor(max_workers=workers) as pool:
        rows = sorted(pool.map(bounds, P, chunksize=5), key=lambda r: r[1])
    gaps = [b[1] - a[2] for a, b in zip(rows, rows[1:])]
    assert len(rows) == 720 and min(gaps) > Q(35, 10**7)
    assert max(hi - lo for _, lo, hi, *_ in rows) < Q(1, 10**7)
    k = gaps.index(min(gaps))

    # Round the displayed endpoints *outwards*. The separation test above
    # is performed on exact rational endpoints, not their decimal display.
    def outward(x, s):
        m = 10**12
        i = (s * x * m).__floor__()
        return f"{s*i/m:.12f}"

    emit(
        out,
        "two_ports",
        "pairing lower upper first second denominator mirror",
        [
            [
                p,
                outward(lo, 1),
                outward(hi, -1),
                *map(float, (a, b, c)),
                lab(reflect(tuple(map(int, p)))),
            ]
            for p, lo, hi, a, b, c in rows
        ],
    )
    print(
        "720 disjoint intervals. Nearest neighbours:",
        rows[k][0],
        rows[k + 1][0],
        float(gaps[k]),
    )


def empirical(y):
    x = y[:, 0]
    z = y[:, 1]
    return np.mean(x[:-3] ** 2 * z[1:-2] - x[:-3] * x[3:] * z[3:]) / np.mean(x[:-3] ** 3)


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Assertions required")
    prove()

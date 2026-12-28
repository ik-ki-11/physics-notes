"""Full-record testing of a synthetic table against quantum correlators.

The referee may correlate the settings, independently of the devices
conditional on the public past. All finite-horizon guarantees here can be
checked with integers. The stopping rule only declares a rejection.
"""

from fractions import Fraction as F
from math import comb, isqrt, log, sqrt

from common import TABLES, table
from memory import outward, parts

# Use x = tan(angle/2) so all comparison points on the circle are rational.
LEFT = F("0.05898284508")
RIGHT = F("0.05898284509")
DIAG = F(290, 289)
WIN = F(29, 27)
LOSS = F(29, 32)
WEIGHT = F(17, 29)


def bounds(x, n=14):
    """Enclose log(x) by a convergent series. Scale 19 and 20 by powers of two separately."""
    assert F(1, 2) <= x <= 2
    y = (x - 1) / (x + 1)
    s = 2 * sum(y ** (2 * i + 1) / (2 * i + 1) for i in range(n))
    rest = 2 * abs(y) ** (2 * n + 1) / ((2 * n + 1) * (1 - y * y))
    return s - rest, s + rest


def logs(x):
    if x == 19 or x == 20:
        return tuple(4 * a + b for a, b in zip(bounds(F(2)), bounds(F(x, 16)), strict=True))
    return bounds(x)


def point(x):
    return (1 - x * x) / (1 + x * x), 2 * x / (1 + x * x)


def cost(x):
    d, h = point(x)
    j = logs(2 / (1 + d))
    k = tuple(
        (3 * a + 2 * b) / 5
        for a, b in zip(logs(F(6, 5) / (1 + h)), logs(F(4, 5) / (1 - h)), strict=True)
    )
    return j, k


def enclose():
    d, h = point(F(1, 17))
    assert DIAG * (1 + d) == 2 and WIN * (1 + h) == F(6, 5) and LOSS * (1 - h) == F(4, 5)
    assert WEIGHT * DIAG * h == (1 - WEIGHT) * (WIN - LOSS) * d
    (j0, j1), (k0, k1) = cost(LEFT)
    (J0, J1), (K0, K1) = cost(RIGHT)
    assert j1 < k0 and K1 < J0
    cap0, cap1 = max(j0, K0), min(J1, k1)
    assert F("0.00347293837") < cap0 < cap1 < F("0.00347293839")
    loglo, loghi = logs(20)
    p, q = cost(F(1, 17))
    speed = [WEIGHT * a + (1 - WEIGHT) * b for a, b in zip(p, q, strict=True)]
    lo = loglo / cap1
    hi = (loghi + logs(WIN)[1]) / speed[0]
    steps = F(9, 10) * logs(19)[0] / cap1
    assert lo > F("862.59") and hi < F("883.18") and steps > 763
    return [
        ("kappa", cap0, cap1),
        ("rational_rate", *speed),
        ("lower_expected", lo, loghi / cap0),
        ("upper_expected", (loglo + logs(WIN)[0]) / speed[1], hi),
        ("fixed_lower", steps, F(9, 10) * logs(19)[1] / cap0),
    ]


def powers(n=2000):
    """Power at time n under the split table. Threshold crossing earlier only helps."""
    total = 0
    t = 0
    inner = 1
    # For m off-diagonal settings, the cutoff t is nondecreasing by 0 or 1.
    # a/b is the likelihood product for t wins at the current m.
    a, b = 290**n, 289**n
    assert a >= 20 * b
    for m in range(n + 1):
        if m:
            a, b = a * 289 * 29, b * 290 * 32
            if a < 20 * b:
                a, b = a * 32, b * 27
                inner = 5 * inner - 2 * comb(m - 1, t) * 3**t * 2 ** (m - 1 - t)
                t += 1
            else:
                inner = 5 * inner + (
                    3 * comb(m - 1, t - 1) * 3 ** (t - 1) * 2 ** (m - t) if t else 0
                )
        assert a >= 20 * b and (t == 0 or a * 27 < 20 * b * 32)
        assert 0 <= inner <= 5**m and 0 <= t <= m
        total += comb(n, m) * 85 ** (n - m) * 12**m * inner
    return total, 145**n


def scores():
    # Rational enclosure of the tangent rule for the best one-trial difference.
    # For both score probabilities, use 1/sqrt(34) with a common denominator.
    b = 10**16
    a = isqrt(b * b // 34)
    assert 34 * a * a < b * b < 34 * (a + 1) ** 2
    # w_Q = 1/2 + 5/(2 sqrt(34)), w_B = 4/5 + 4/(5 sqrt(34)).
    ub = b // 2 + ((5 * (a + 1) + 1) // 2)
    lb = 4 * b // 5 + 4 * a // 5
    n, k = 10000, 9331
    X, Y, D = parts(n, k, ub, b)
    I, J, L = parts(n, k, lb, b)
    prob, den = powers()
    assert 20 * (X + Y) < D and 20 * (I + J) > 19 * L and 20 * prob > 19 * den
    return [
        ("score", n, k, outward(X + Y, D, False), outward(I + J, L, True)),
        ("product", 2000, 20, "0.050000000000", outward(prob, den, True)),
    ]


def run(folder=TABLES):
    table(
        folder,
        "lograte",
        "quantity lower upper",
        (
            (
                name,
                outward(x.numerator, x.denominator, True),
                outward(y.numerator, y.denominator, False),
            )
            for name, x, y in enclose()
        ),
    )
    table(folder, "tests", "test n threshold size_upper power_lower", scores())
    curve = []
    for i in range(201):
        h = i / 1000
        d = sqrt(1 - h * h)
        j = log(2 / (1 + d))
        k = 0.6 * log(1.2 / (1 + h)) + 0.4 * log(0.8 / (1 - h))
        mix = (1 + d) * (0.2 - h) / ((1 + d) * (0.2 - h) + d * h)
        curve.append((h, d, j, k, mix))
    table(folder, "growth", "off diagonal diag_kl off_kl diag_weight", curve)


if __name__ == "__main__":
    run()

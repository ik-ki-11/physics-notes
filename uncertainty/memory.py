"""A trusted four-input source, a d-dimensional bottleneck, and one binary reply.

A private switch sends a readable tag (probability p) or a qubit on one of
two axes. Only u, v, the requested coordinate and the reply are public.
"""

from math import hypot, isqrt

from common import TABLES, table


def parameters(d, p):
    """Optimal offset and the two coefficients of cos(phi),sin(phi)."""
    assert 0 <= p <= 1 and 1 <= d <= 6
    return [
        (0, 0, 0),
        (0, 1, 1),
        (p / 2, 1, 1 - p / 2),
        (p, 1, 1 - p),
        (3 * p / 2, 1 - p / 2, 1 - p),
        (2 * p, 1 - p, 1 - p),
    ][d - 1]


def accuracy(d, p):
    base, a, b = parameters(d, p)
    return 0.5 + (base + hypot(a, b)) / 4


def bracket(d, scale=10**16):
    """Adjacent rational bounds for the exact best success at p=1/2."""
    x, y, z = {5: (11, 13, 16), 6: (6, 2, 8)}[d]
    a = (x * scale + isqrt(y * scale**2)) // z
    assert (z * a - x * scale) ** 2 < y * scale**2 < (z * (a + 1) - x * scale) ** 2
    return a, a + 1, scale


def parts(n, k, a, b):
    """Strict tail, mass at k and common denominator for Bin(n,a/b).

    Descend from n successes, maintaining integer numerators throughout.
    """
    term = a**n
    tail = 0
    for j in range(n, k, -1):
        tail += term
        term, rem = divmod(term * j * (b - a), (n - j + 1) * a)
        assert rem == 0
    return tail, term, b**n


def outward(x, y, lower, digits=12):
    """Bound x/y by a decimal, rounding outwards using integer division."""
    s = 10**digits
    w = x * s // y if lower else -((-x * s) // y)
    return f"{w // s}.{w % s:0{digits}d}"


def decision():
    """The 4105 upper power, 4106 witness and a simpler 5000-round test."""
    a, A, b = bracket(5)
    c, C, e = bracket(6)
    assert b == e and A < c
    rows = []
    for n, k, k1, k2, drift in [
        (4105, 3777, None, None, 0),
        (4106, 3778, 171, 200, 0),
        (5000, 4598, 1, 1, 0),
        (5000, 4600, 1, 1, b // 2000),
    ]:
        # To bound power from above, relax the simple null and increase the alternative.
        relax = k1 is None
        X, Y, z = parts(n, k, a if relax else A + drift, b)
        S, T, w = parts(n, k, C if relax else c - drift, b)
        if relax:
            k1, k2 = z - 20 * X, 20 * Y
        assert 0 <= k1 <= k2
        xn, sn = X * k2 + Y * k1, S * k2 + T * k1
        assert 20 * xn <= z * k2
        if relax:
            assert 20 * xn == z * k2 and 20 * sn < 19 * w * k2
        else:
            assert 20 * sn > 19 * w * k2
        rows.append(
            (
                n,
                k,
                "relaxed" if relax else "sufficient",
                drift / b,
                outward(k1, k2, True),
                outward(k1, k2, False),
                outward(xn, z * k2, False),
                outward(sn, w * k2, not relax),
            )
        )
    return rows


def run(folder=TABLES):
    table(
        folder,
        "memory",
        "p d offset cos_coeff sin_coeff best",
        (
            (p, d, *parameters(d, p), accuracy(d, p))
            for j in range(101)
            for p in (j / 100,)
            for d in range(1, 7)
        ),
    )
    table(
        folder, "horizon", "n k case drift tie_lower tie_upper size_upper power_bound", decision()
    )


if __name__ == "__main__":
    run()

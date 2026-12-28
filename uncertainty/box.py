"""Exact formulae evaluated numerically. See the second essay for the proofs."""

from math import hypot, sqrt

from common import TABLES, table

ROOT = sqrt(2)
PSTAR = (1 + 1 / ROOT) / 2


def error_limit(a, b):
    """Upper limit on the third optimal error, before clipping at one half."""
    return a + b + sqrt(2 * a * b)


def triple_record(a, b, c):
    """The inputs a,b,c are sorted binary error floors. The tag reveals both signs."""
    assert 0 <= a <= b <= c <= 0.5
    u, v = (1 - a / c, 1 - b / c) if c else (0, 0)
    inside = hypot(u, v) <= 1 + 1e-13
    sharp = c <= a + b + 1e-13
    return (
        a,
        b,
        c,
        int(sharp),
        int(inside),
        1 - 2 * c,
        u if inside else "",
        v if inside else "",
        error_limit(a, b),
    )


def gmin_avg(p):
    """Smallest optimal pair success compatible with mean single success p."""
    assert 0.5 <= p <= 1
    return max(
        p / 2,
        (4 * p - 2 + (2 * ROOT - 2)) / (6 * ROOT - 4),
        (4 * p - 2 - (2 * ROOT - 2)) / (4 - 2 * ROOT),
    )


def disk(G):
    """Offset and radius in the positive quadrant for an upper cap G on pair success."""
    if G <= 1 / 3:
        return 4 * G - 1, 0
    if G <= 1 / 2:
        return 1 - 2 * G, 6 * G - 2
    return 2 * G - 1, 2 * (1 - G)


def allowed(x, y, G, quantum=True):
    """Can the two biases be achieved with pair success no higher than G?"""
    base, radius = disk(G)
    dx, dy = max(x - base, 0), max(y - base, 0)
    return (hypot(dx, dy) if quantum else dx + dy) <= radius + 1e-14


def gmin(a, b, quantum=True):
    """Binary search for the minimum pair success, with no specified parity floor."""
    if min(a, b) == 0:
        # At a tangency, comparing a nearly unit norm loses half the digits.
        return 1 - max(a, b)
    x, y = 1 - 2 * a, 1 - 2 * b
    lo, hi = 0.25, 1.0
    for _ in range(56):
        mid = (lo + hi) / 2
        if allowed(x, y, mid, quantum):
            hi = mid
        else:
            lo = mid
    return hi


def pair_hidden(x, y):
    """Exact interval of optimal joint success when the parity is perfectly hidden."""
    assert min(x, y) >= 0 and hypot(x, y) <= 1 + 1e-14
    return (1 + hypot(x, y)) / 4, min(0.5, (1 + x + y) / 4)


def dimension(a, b, c):
    """Sufficient test for dimension >=6. An optimal model must first exist."""
    p = 1 - 2 * c
    delta = ROOT + (2 - ROOT) * p - (2 - 2 * (a + b))
    return p, delta, 0.49 <= p <= 0.51 and -1e-12 <= delta <= 0.01


def stability_numbers():
    """Coefficients for six-dimensionality, taking the central cut at 2/3."""
    lo, hi = sqrt(2 / 3), sqrt(10 / 3)
    fee = ROOT - (lo + hi) / 2
    return [
        ("parity", 3 / (2 - ROOT)),
        ("low_overlap", 2 / fee),
        ("central_excess", 4 / (2 - hi)),
        ("wrong_side", 4 / (2 - lo)),
        ("central_sign", 2 / lo),
        ("outer_sign", 2 / hi),
        ("sqrt_coefficient", 2 / sqrt(lo)),
        ("max_missing_at_0.01", 23 * 0.01 + 2.25 * 0.1),
        ("central_mass_at_0.01", 1 - 0.51 - 0.01 / fee),
    ]


def run(folder=TABLES):
    a0 = (1 - PSTAR) / 2
    examples = [
        ("classical", 0.10, 0.15, 0.25),
        ("forbidden", 0.10, 0.10, 0.40),
        ("edge_unequal", 0.05, 0.10, 0.25),
        ("spin", 1 - PSTAR, 1 - PSTAR, 0.5),
        ("six", a0, a0, 0.25),
        ("same_three", 0.25, 0.25, 0.5),
        ("nothing", 0.5, 0.5, 0.5),
        ("all", 0.0, 0.0, 0.0),
    ]
    table(
        folder,
        "triples",
        "example a b c classical quantum tag_mass u v F",
        ((title, *triple_record(a, b, c)) for title, a, b, c in examples),
    )
    table(
        folder,
        "circle",
        "i a b c u v tag_mass joint_success min_dimension",
        (
            (
                k,
                c * (1 - (1 - t * t) / (1 + t * t)),
                c * (1 - 2 * t / (1 + t * t)),
                c,
                (1 - t * t) / (1 + t * t),
                2 * t / (1 + t * t),
                1 - 2 * c,
                1 - c,
                2 if c == 0.5 else 6,
            )
            for c in [0.25, 0.5]
            for k in range(1, 42)
            for t in [k / 100]
        ),
    )
    table(
        folder,
        "joint",
        "a b min_classical min_quantum max_both",
        (
            (a, b, gmin(a, b, False), gmin(a, b), 1 - b)
            for i in range(51)
            for j in range(i, 51)
            for a, b in [(i / 100, j / 100)]
        ),
    )
    table(
        folder,
        "hidden",
        "x y min_pair max_pair",
        (
            (i / 40, j / 40, *pair_hidden(i / 40, j / 40))
            for i in range(41)
            for j in range(41)
            if i * i + j * j <= 1600
        ),
    )
    table(
        folder,
        "mean",
        "single min_classical min_quantum",
        (
            (p, max(p / 2, 2 * p - 1), gmin_avg(p))
            for p in sorted({i / 400 for i in range(200, 401)} | {2 / 3, PSTAR, 0.851929})
        ),
    )
    table(folder, "stability", "coefficient value", stability_numbers())
    table(
        folder,
        "resolution",
        "error_radius p_low p_high delta_upper dim6_sufficient",
        (
            (
                t,
                0.5 - 2 * t,
                0.5 + 2 * t,
                4 * t + 2 * t * (2 - ROOT),
                int(2 * t <= 0.01 and (8 - 2 * ROOT) * t <= 0.01),
            )
            for t in (i / 10000 for i in range(61))
        ),
    )


if __name__ == "__main__":
    run()

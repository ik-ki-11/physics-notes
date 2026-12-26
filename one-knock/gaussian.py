"""Certified Gaussian tests. Python-flint balls, no empirical error estimates."""

import heapq
from itertools import combinations

from flint import acb, arb, ctx
from flint import fmpq as Q

from apparatus import NAMES, TABLES, VAR, design, dot, points, rows, save
from settings import ABOVE, BELOW, LOG, PAIR, PAIRWISE, PULSE, SIDES, TRI, UNIT


def tail(x):
    return (arb(x) / arb(2).sqrt()).erfc() / 2


def three_on_a_line(folder):
    """A two-tick subexperiment with an elementary sharp 5% guarantee."""
    bank, den = rows(2, 2)
    gain = Q(97, 100) ** 2 * Q(20, 101) * Q(3960, 10201) / 2
    assert den * gain == 1490385600
    for label, r in (
        ("012345678", (0, 0, 0)),
        ("012345687", (0, 0, -1)),
        ("021345678", (0, -1, 0)),
    ):
        assert bank[NAMES.index(label)] == tuple(int(den * gain) * x for x in r)
    sigma = arb(Q(*VAR)).sqrt()
    z = arb("0.9").erfinv() * arb(2).sqrt()
    w = arb("0.95").erfinv() * arb(2).sqrt()
    budget = 2 * ((z + w) * sigma / gain) ** 2
    assert arb("19999.45448") < budget < arb("19999.45450")
    cases = []
    for m in range(86, 111):
        d = m * arb(gain) / sigma
        binary = tail(d / 2)
        centre = 2 * tail(d - z)
        assert (binary < Q(1, 20)) == (m >= 92)
        assert (centre < Q(1, 20)) == (m >= 100)
        cases.append([m, 2 * m * m, *map(fmt, (d, binary, 4 * binary / 3, centre))])
    save(folder, "line", "amplitude energy gap_sigma binary equal_prior centre", cases)
    print("Three on a line, sharp cost", budget)


def joint(a, b, rho):
    """P(X >= a, Y >= b) by integrating Plackett's identity in rho."""
    assert abs(rho) < 1

    def density(t, analytic):
        s = 1 - t * t
        return (-(a * a + b * b - 2 * a * b * t) / (2 * s)).exp() / s.sqrt(analytic=analytic)

    val = acb.integral(density, 0, rho, abs_tol=1e-27, rel_tol=1e-25)
    assert val.imag.contains(0)
    return tail(a) * tail(b) + val.real / (2 * arb.pi())


def three(sides, offsets):
    """Exact three-way Gaussian risks for a fixed score correction."""
    out = []
    for i in range(3):
        x, opposite, y = sides[i:] + sides[:i]
        corr = (x * x + y * y - opposite * opposite) / (2 * x * y)
        a = x / 2 + (offsets[i] - offsets[(i + 1) % 3]) / x
        b = y / 2 + (offsets[i] - offsets[(i + 2) % 3]) / y
        ab = joint(a, b, corr)
        out.append((a, b, corr, ab, tail(a) + tail(b) - ab))
    return out


def certify_thresholds():
    assert tail(arb(PAIR) / (2 * UNIT)) > Q(1, 20)
    sides = [arb(x) / UNIT for x in SIDES]
    b = list(map(arb, LOG))
    w = [t.exp() for t in b]
    probs = three(sides, b)
    risk = sum(u * v[-1] for u, v in zip(w, probs)) / sum(w)
    assert risk > arb("0.0500000276")
    return probs, risk


def adjustments():
    offset = [arb(0) for _ in NAMES]
    for i, b in zip(TRI, LOG):
        offset[i] = 17 + arb(b)
    for i in (25, 320):
        offset[i] = arb(10)
    for i in (254, 315):
        offset[i] = arb(18)
    return offset


def distance2(a, b):
    return (a[0] - b[0]) ** 2 + (a[1] - b[1]) ** 2


def pairwise(folder):
    # A single design makes *every* two-label problem pass at BELOW.
    bank, h = design()
    y = points(bank, PAIRWISE)
    q = Q(BELOW * VAR[1], h * h * dot(PAIRWISE, PAIRWISE) * VAR[0])
    ordered = [(distance2(y[i], y[j]), i, j) for i, j in combinations(range(720), 2)]
    close = heapq.nsmallest(12, ordered)
    assert len(ordered) == 258840 and close[0][1:] == TRI[:2]
    assert tail(arb(q * close[0][0]).sqrt() / 2) < Q(1, 20)
    for k, i in enumerate(TRI):
        s2 = q * distance2(y[i], y[TRI[(k + 1) % 3]])
        assert s2 <= Q(SIDES[k] ** 2, UNIT**2)
    save(
        folder,
        "binary",
        "i j gap2_num distance risk",
        (
            [NAMES[i], NAMES[j], g, fmt(arb(q * g).sqrt()), fmt(tail(arb(q * g).sqrt() / 2))]
            for g, i, j in close
        ),
    )


def upper(folder):
    # All coordinates are integers until division by the common scale.
    t, den = design()
    coords = points(t, PULSE)
    bottom = den**2 * dot(PULSE, PULSE) * VAR[0]
    top = ABOVE * VAR[1]
    factor = arb(Q(top, bottom)).sqrt()
    offsets = adjustments()
    assert all(-1 < b < 19 for b in offsets)
    # At d > 20, both thresholds are above 9. One additive allowance per row.
    residual = 719 * tail(9)
    bounds = [residual] * len(NAMES)
    nearest = [None] * len(NAMES)
    counted = 0
    for i, j in combinations(range(len(NAMES)), 2):
        q = top * distance2(coords[i], coords[j])
        assert q > 0
        for u, v in ((i, j), (j, i)):
            if nearest[u] is None or (q, v) < nearest[u]:
                nearest[u] = (q, v)
        if q > 400 * bottom:
            continue
        counted += 1
        d = arb(Q(q, bottom)).sqrt()
        correction = (offsets[i] - offsets[j]) / d
        bounds[i] = bounds[i] + tail(d / 2 + correction)
        bounds[j] = bounds[j] + tail(d / 2 - correction)
    ds = [
        arb(distance2(coords[i], coords[j])).sqrt() * factor for i, j in zip(TRI, TRI[1:] + TRI[:1])
    ]
    assert all(d < 20 for d in ds)
    probs = three(ds, [offsets[i] for i in TRI])
    for i, row in zip(TRI, probs):
        # These two losing half-planes were both counted. Subtract their
        # intersection exactly once. All other competitors use a union bound.
        bounds[i] = bounds[i] - row[3]
    assert all(0 < bound < Q(1, 20) for bound in bounds)
    worst = max(range(len(NAMES)), key=lambda i: float(bounds[i]))
    assert counted == 472 and NAMES[worst] == "084327651"
    assert all(x < arb("0.04999999928") for x in bounds)
    records = []
    for i, (x, y) in enumerate(coords):
        dist, k = nearest[i]
        records.append(
            [
                NAMES[i],
                fmt(x * factor),
                fmt(y * factor),
                fmt(offsets[i]),
                NAMES[k],
                fmt(arb(Q(dist, bottom)).sqrt()),
                fmt(bounds[i]),
            ]
        )
    save(folder, "decoder", "pairing x_sigma y_sigma offset closest distance error_bound", records)
    print("Upper", ABOVE, NAMES[worst], bounds[worst], counted, "pairs within 20 sigma")
    return ds, probs


def fmt(x):
    return format(float(x), ".14g")


def run(folder=TABLES):
    with ctx.workprec(144):
        three_on_a_line(folder)
        small, risk = certify_thresholds()
        pairwise(folder)
        print("Lower triangle, Bayes risk", risk)
        ds, large = upper(folder)
        rows = []
        for name, d, risks in (
            ("comparison", [arb(x) / UNIT for x in SIDES], small),
            ("constructed", ds, large),
        ):
            for i in range(3):
                rows.append([name, NAMES[TRI[i]], fmt(d[i]), LOG[i], *map(fmt, risks[i])])
        save(
            folder,
            "triangle",
            "case pairing side_to_next log_weight a b corr joint three_error",
            rows,
        )


if __name__ == "__main__":
    run()

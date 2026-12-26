"""A fixed integer launch, a finite ADC and perturbations of the propagation law."""

from itertools import combinations

from flint import arb, ctx

from apparatus import NAMES, TABLES, design, dot, points, save
from gaussian import distance2, fmt, tail

U = (-1160, 2320, -1798)


def run(folder=TABLES):
    with ctx.workprec(128):
        bank, h = design()
        y = points(bank, U)
        e = dot(U, U)
        assert e == 9960804
        assert max(abs(x) for pair in y for x in pair) < 1007 * h
        # Constant true r, isotropic bath adjusted to it, fixed unknown angles.
        # ||delta(r U_t)|| <= |delta r| + |delta theta_t| <= 2e-6.
        motion = arb(61 * e).sqrt() / 500000
        sigma = arb("1.0064").sqrt()
        # Two 15-bit mid-rise quantisers on [-1024,1024), saturating outside.
        # On the no-overflow event roundoff per component is at most 1/32.
        rounding = arb(2).sqrt() / 32
        margin = motion + rounding
        assert margin < arb("0.094") and 1024 - 1007 - motion > 16 * sigma
        extra = 4 * tail(16) + 719 * tail(9)
        err = [extra] * len(y)
        nearest = [None] * len(y)
        for i, j in combinations(range(720), 2):
            d2 = distance2(y[i], y[j])
            for a, b in ((i, j), (j, i)):
                if nearest[a] is None or (d2, b) < nearest[a]:
                    nearest[a] = d2, b
            if d2 > 400 * h * h:
                continue
            fail = tail((arb(d2).sqrt() / (2 * h) - margin) / sigma)
            err[i] = err[i] + fail
            err[j] = err[j] + fail
        assert (10 - margin) / sigma > 9
        assert all(r < arb("0.048023") for r in err)
        records = []
        for i, (x, z) in enumerate(y):
            d, other = nearest[i]
            records.append(
                [
                    NAMES[i],
                    x,
                    z,
                    fmt(x / h),
                    fmt(z / h),
                    NAMES[other],
                    fmt(arb(d).sqrt() / h),
                    fmt(err[i]),
                ]
            )
        save(folder, "integer", "pairing num5 num6 five six closest distance error_bound", records)
        print(
            "Integer pulse",
            e,
            "drift",
            fmt(motion),
            "rounding",
            fmt(rounding),
            "worst upper",
            fmt(max(err, key=float)),
        )


if __name__ == "__main__":
    run()

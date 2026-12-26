"""One fair design bit. A common hard cap on both branches, hidden truth fixed before the toss."""

from itertools import combinations

from flint import arb, ctx
from flint import fmpq as Q

from apparatus import MAPS, NAMES, TABLES, VAR, design, dot, points, rows, save
from gaussian import distance2, fmt, tail
from settings import (
    CUTS,
    FIXED_LABEL,
    FLIP_HIGH,
    FLIP_NORMAL,
    FLIP_PULSE,
    FLIP_SPECIAL,
    UNIT,
)


def cycle(p, shift=3, sign=1):
    """Reindex both tracks by x -> sign*x + shift."""
    return tuple((sign * p[sign * (i - shift) % 9] + shift) % 9 for i in range(9))


def run(folder=TABLES):
    with ctx.workprec(144):
        special = MAPS[FIXED_LABEL]
        assert NAMES[FIXED_LABEL] == "084327651"
        assert all(cycle(special, j, r) == special for j in (0, 3, 6) for r in (1, -1))
        z90, z95 = (arb(x).erfinv() * arb(2).sqrt() for x in ("0.8", "0.9"))
        assert arb(FLIP_NORMAL) / UNIT < 2 * z90 and arb(FLIP_SPECIAL) / UNIT < z90 + z95

        # Branch 0 reads P0, branch 1 reads P2 after cycling the launch weights.
        m, h = design()
        v = FLIP_PULSE
        y = points(m, v)
        shift = [MAPS.index(cycle(p)) for p in MAPS]
        assert sorted(shift) == list(range(720))
        for k in (5, 6):
            bank, den = rows(k, 2, 2)
            assert all(
                dot(row, v[1:] + v[:1]) * h == y[shift[i]][k - 5] * den
                for i, row in enumerate(bank)
            )

        top = FLIP_HIGH * VAR[1]
        bottom = dot(v, v) * h**2 * VAR[0]
        factor = arb(Q(top, bottom)).sqrt()
        errors = [719 * tail(10)] * len(y)
        near, overrides = 0, []
        for i, j in combinations(range(720), 2):
            D = top * distance2(y[i], y[j])
            assert D > 0
            if D > 400 * bottom:
                assert (i, j) not in CUTS and (j, i) not in CUTS
                continue
            near += 1
            d = arb(Q(D, bottom)).sqrt()
            a = d / 2
            if (i, j) in CUTS or (j, i) in CUTS:
                u, w = (i, j) if (i, j) in CUTS else (j, i)
                cut = arb(CUTS[u, w]) / 10000
                assert 0 < cut < d
                overrides.append(
                    [NAMES[u], NAMES[w], CUTS[u, w], fmt(d), fmt(tail(cut)), fmt(tail(d - cut))]
                )
                a = cut if u == i else d - cut
            errors[i] += tail(a)
            errors[j] += tail(d - a)
        assert len(overrides) == len(CUTS) == 13
        mix = [(errors[i] + errors[shift[i]]) / 2 for i in range(720)]
        assert all(e < arb("0.049957") for e in mix)
        save(
            folder,
            "coin_cuts",
            "first second threshold_x10000 gap_sigma error_first error_second",
            overrides,
        )
        save(
            folder,
            "coin",
            "pairing rotated x_sigma y_sigma heads tails average",
            (
                [
                    NAMES[i],
                    NAMES[shift[i]],
                    fmt(x * factor),
                    fmt(t * factor),
                    fmt(errors[i]),
                    fmt(errors[shift[i]]),
                    fmt(mix[i]),
                ]
                for i, (x, t) in enumerate(y)
            ),
        )
        print("Fair coin", FLIP_HIGH, max(mix, key=float), near, "pairs within 20 sigma")


if __name__ == "__main__":
    run()

"""Two-input, two-output Bell correlators. No raw event order is assumed.

In each context we retain the probability of a wrong PRODUCT, with the
appropriate target sign. Exposure to the four contexts is standardised to
one quarter for the geometry. The separate count test uses actual counts.
"""

from fractions import Fraction as Q
from math import comb, fsum, sqrt

from common import HERE, TABLES, read, table

CELLS = ("00", "01", "10", "11")
TAGS = ("2015_minus", "2016_minus", "2016_plus")
EVEN = tuple(j for j in range(16) if j.bit_count() % 2 == 0)
ODD = tuple(j for j in range(16) if j.bit_count() % 2)
FACETS = (*CELLS, "even", "odd")
SYNTHETIC = {
    "flat": (Q(1, 5),) * 4,
    "split": (Q(0), Q(2, 5), Q(2, 5), Q(0)),
    "symmetric_spin": ((2 - sqrt(2)) / 4,) * 4,
    "local_edge": (Q(1, 4),) * 4,
}


def sign(i, plus=False):
    return -1 if i == (2 if plus else 3) else 1


def counts():
    rows = read("readings", HERE)
    assert len(rows) == 12
    for block, name in enumerate(TAGS):
        for i, r in enumerate(rows[4 * block : 4 * block + 4]):
            assert r["run"] + "_" + r["herald"] == name
            assert r["u"] + r["v"] == CELLS[i]
            same, opposite = int(r["same"]), int(r["opposite"])
            target = sign(i, r["herald"] == "plus")
            n = same + opposite
            k = same if target > 0 else opposite
            yield name, CELLS[i], target, n, k, n - k, Q(n - k, n)


def samples():
    data = list(counts())
    return SYNTHETIC | {tag: tuple(r[-1] for r in data if r[0] == tag) for tag in TAGS}


def signs_adjusted(loss):
    """+ herald has already been reduced to standard CHSH by Alice's local relabelling."""
    return [sign(j) * (1 - 2 * l) for j, l in enumerate(loss)]


def quantum_intervals(loss):
    """Possible inner products of Bob's two unit vectors, one interval per Alice input."""
    c = signs_adjusted(loss)
    out = []
    for a, b in (c[:2], c[2:]):
        half = sqrt(max(0.0, (1 - a * a) * (1 - b * b)))
        out.append((a * b - half, a * b + half))
    return out


def intersection(loss):
    (l1, r1), (l2, r2) = quantum_intervals(loss)
    return max(l1, l2), min(r1, r2)


def weights(t):
    """The six normalised weight vectors. Works with Fraction as well as float."""
    q = 1 - t
    m = (q * q, t * q, t * q, t * t)
    return [tuple(m[j ^ i] for j in range(4)) for i in range(4)] + [
        (q / 2, t / 2, t / 2, q / 2),
        (t / 2, q / 2, q / 2, t / 2),
    ]


def channel(t, z):
    """Setting law conditional on least likely pair z."""
    q = 1 - t
    return tuple((t * t, t * q, t * q, q * q)[j ^ z] for j in range(4))


def flip(loss, mask):
    return tuple(1 - p if mask >> i & 1 else p for i, p in enumerate(loss))


def margins(loss, t):
    """Return the 48 signed margins and their labels. All must be nonnegative."""
    return [
        (sum(x * y for x, y in zip(w, q, strict=True)) - t * t, j, m)
        for m in EVEN
        for q in (flip(loss, m),)
        for j, w in enumerate(weights(t))
    ]


def bottleneck(loss, t):
    if max(loss) <= 0.5:
        return min(
            (sum(x * y for x, y in zip(w, loss, strict=True)) - t * t, j, 0)
            for j, w in enumerate(weights(t))
        )
    return min(margins(loss, t))


def threshold(loss):
    """All exact empirical/synthetic rational rows retain rational enclosing endpoints."""
    zero = Q() if all(isinstance(x, Q) for x in loss) else 0.0
    lo, hi = zero, (1 + zero) / 2
    if bottleneck(loss, hi)[0] >= 0:
        return hi, hi
    for _ in range(55):
        mid = (lo + hi) / 2
        if bottleneck(loss, mid)[0] >= 0:
            lo = mid
        else:
            hi = mid
    return lo, hi


def plans(name, loss, t, focus):
    """Rows z are conditional probabilities to lose exactly cell i.

    For a tight corner inequality, allocate the mass at the closest available
    input first. The antipode receives the remainder. The two checkerboards
    use the construction in the text. The routine covers the named examples.
    """
    assert 0 < t <= 0.5 and max(loss) <= 0.5
    out = [[0.0] * 4 for _ in range(4)]
    if name == "split":
        for z in (0, 3):
            out[z][1] = out[z][2] = 0.5
        for z in (1, 2):
            out[z][z] = 1.0
    elif name in ("flat", "symmetric_spin", "local_edge"):
        for z in range(4):
            out[z][z] = 1.0
    else:
        assert focus < 4
        z = focus
        out[z][z] = loss[z] / (t * t)
        for j in (z ^ 1, z ^ 2):
            out[j][j] = min(1.0, loss[j] / (t * t))
            out[j][z ^ 3] = 1 - out[j][j]
            out[z][j] = max(0.0, (loss[j] - t * t) / (t * (1 - t)))
        out[z][z ^ 3] = 1 - sum(out[z])
        out[z ^ 3][z ^ 3] = 1.0
    assert min(min(r) for r in out) > -1.0e-12
    for i, l in enumerate(loss):
        assert abs(sum(out[z][i] * channel(t, z)[i] for z in range(4)) - l) < 1.0e-12
    return out


def upper_tail(n, k, p):
    """Pr[at least k wins]. Only used for 245, 300 and 545 trials."""
    return fsum(comb(n, j) * p**j * (1 - p) ** (n - j) for j in range(k, n + 1))


def exact_local(n, k):
    return Q(sum(comb(n, j) * 3**j for j in range(k, n + 1)), 4**n)


def limit_t(n, k, alpha=0.05):
    """One-sided inversion under the stated fixed horizon and conditional input floor."""
    if exact_local(n, k) >= alpha:
        return 0.5
    lo, hi = 0.0, 0.5
    for _ in range(55):
        mid = (lo + hi) / 2
        if upper_tail(n, k, 1 - mid * mid) < alpha:
            hi = mid
        else:
            lo = mid
    return hi


def score_rows():
    rows = list(counts())
    for run in ("2015", "2016", "pooled"):
        selected = [r for r in rows if run == "pooled" or r[0].startswith(run)]
        n = sum(r[3] for r in selected)
        k = sum(r[4] for r in selected)
        yield run, n, k, k / n, 8 * k / n - 4, float(exact_local(n, k)), limit_t(n, k)


def run(folder=TABLES):
    table(folder, "losses", "group cell target n wins losses loss_fraction", counts())
    table(folder, "trials", "run n wins frequency game_statistic ideal_p t_upper_95", score_rows())
    fits, channels, states, limits, dist = [], [], [], [], []
    for name, raw in samples().items():
        L = list(map(float, raw))
        coeffs = signs_adjusted(L)
        inter = quantum_intervals(L)
        l, h = intersection(L)
        # Maximal minimum input probability under conditional independence.
        lo, hi = threshold(raw)
        t = (float(lo) + float(hi)) / 2
        _, focus, mask = bottleneck(L, t)
        assert mask == 0
        if max(L) == min(L):
            focus = 0
        threshold_ordinary = sqrt(sum(L) / 4)
        fits.append(
            (
                name,
                *L,
                1 - sum(L) / 4,
                4 - 2 * sum(L),
                *inter[0],
                *inter[1],
                int(l <= h + 1e-13),
                threshold_ordinary,
                t,
                FACETS[focus],
            )
        )
        if name != "symmetric_spin":
            limits.append((name, str(lo), str(hi), FACETS[focus]))
        for z, row in enumerate(plans(name, L, t, focus)):
            channels.append((name, t, CELLS[z], *channel(t, z), *row))
        if l <= 0 + 1e-12 and h >= -1e-12:
            for i in range(2):
                x, y = coeffs[2 * i : 2 * i + 2]
                states.append((name, i, -x, -y, sqrt(max(0, 1 - x * x - y * y))))
        total = sum(L)
        assert total <= 1 + 1e-14
        dist.append((name, (1 - total) / 4, *(l + (1 - total) / 4 for l in L)))
    table(
        folder,
        "models",
        "group loss00 loss01 loss10 loss11 win_uniform S low0 high0 low1 high1 quantum avg_bound t_star tight",
        fits,
    )
    table(folder, "brackets", "group left right tight", limits)
    table(folder, "sources", "group t z p00 p01 p10 p11 lose00 lose01 lose10 lose11", channels)
    table(folder, "singlet", "group u ax ay az", states)
    table(folder, "repair", "group distance_tv mix00 mix01 mix10 mix11", dist)
    table(
        folder,
        "settings",
        "t flat_margin split_margin split_score_margin",
        (
            (
                t,
                float(bottleneck(SYNTHETIC["flat"], t)[0]),
                float(bottleneck(SYNTHETIC["split"], t)[0]),
                0.2 - t * t,
            )
            for i in range(101)
            for t in [i / 200]
        ),
    )


if __name__ == "__main__":
    run()

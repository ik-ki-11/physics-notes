"""Station-zero signed echoes. Exact integer numerators, all sign gauges."""

from collections import Counter, defaultdict
from math import gcd

import numpy as np

from model import MAPS, TABLES, edges, letters, name, save

# Fix the signs on upper edges A through H to +1. The other ten signs run freely.
IDS = np.arange(1024, dtype=np.int64)
SIGNS = 1 - 2 * ((IDS[:, None] >> np.arange(10)) & 1)
UPPER = SIGNS[:, 0]
LOWER = SIGNS[:, 1:].prod(axis=1)
TARGET = UPPER * LOWER
PAIRS = tuple(
    (a, total - a) for total in range(2, 8) for a in range(1, total // 2 + 1) if gcd(a, total) == 1
)


def adjacency(p, a=1, b=1):
    out = np.zeros((1024, 9, 9), dtype=np.int64)
    for i, (u, v) in enumerate(edges(p)):
        weight = (a if i < 9 else b) * (1 if i < 8 else SIGNS[:, i - 8])
        out[:, u, v] += weight
        out[:, v, u] += weight
    return out


def traces(p, a=1, b=1, T=17):
    # Row sums of absolute values are <=2(a+b). Even intermediate sums fit.
    assert (2 * (a + b)) ** T < 2**63
    matrices = adjacency(p, a, b)
    wave = np.zeros((1024, 9, 1), dtype=np.int64)
    wave[:, 0, 0] = 1
    out = np.empty((1024, T + 1), dtype=np.int64)
    for t in range(T + 1):
        out[:, t] = wave[:, 0, 0]
        if t < T:
            wave = matrices @ wave
    return out


def separating_time(trace):
    """A pair agreeing through tick 17 agrees forever by Cayley-Hamilton."""
    cells = [list(range(1024))]
    for t in range(1, 18):
        i = cells[0][0]
        j = next(z for z in cells[0] if TARGET[z] != TARGET[i])
        next_cells = []
        for indices in cells:
            groups = defaultdict(list)
            for z in indices:
                groups[int(trace[z, t])].append(z)
            next_cells.extend(
                g
                for g in groups.values()
                if len(g) > 1 and any(TARGET[z] != TARGET[g[0]] for z in g)
            )
        if not next_cells:
            return t, i, j
        cells = next_cells
    i = cells[0][0]
    return -1, i, next(z for z in cells[0] if TARGET[z] != TARGET[i])


def fwht(data):
    """Walsh coefficients count words with each closed-walk support."""
    values = data.copy()
    for j in range(10):
        pairs = values.reshape(-1, 2, 1 << j, values.shape[-1])
        a = pairs[:, 0].copy()
        b = pairs[:, 1].copy()
        pairs[:, 0] = a + b
        pairs[:, 1] = a - b
    assert np.all(values % 1024 == 0)
    assert np.all(values >= 0)
    return values // 1024


def echoes(folder):
    rows = []
    lasts = Counter()
    hist = []
    for p in MAPS:
        a = traces(p)
        coeff = fwht(a[:, :10])
        assert np.all(coeff.sum(axis=0) == a[0, :10])
        for t in range(1, 10):
            hist.append(
                (name(p), t, int(a[0, t]), int(np.count_nonzero(coeff[:, : t + 1].sum(axis=1))))
            )
        first, i, j = separating_time(a)
        lasts[first] += 1
        if TARGET[i] < 0:
            i, j = j, i
        stop = 18 if first < 0 else first
        assert np.array_equal(a[i, :stop], a[j, :stop])
        if first > 0:
            assert a[i, first] != a[j, first]
        rows.append((name(p), first, i, j, letters(i << 8), letters(j << 8), *a[i], *a[j]))
    assert lasts == {-1: 248, 5: 16, 6: 128, 7: 92, 8: 188, 9: 4, 10: 24, 12: 8, 13: 4, 14: 8}
    fields = " ".join(f"{tag}{j}" for tag in ("plus", "minus") for j in range(18))
    save(
        folder, "echoes", "map first id_plus id_minus negative_plus negative_minus " + fields, rows
    )
    save(folder, "fourier", "map T closed_walks returns", hist)
    print(
        "First separation from the entire equal-weight prefix",
        dict(sorted(lasts.items())),
        flush=True,
    )


def closest(pos, neg):
    """Find a nearest pair of opposite labels and count runs of equal labels."""
    together = pos.keys() & neg.keys()
    if together:
        v = min(together)
        return (0, v, pos[v], v, neg[v]), -1
    values = sorted(pos.keys() | neg.keys())
    best = None
    runs = 1
    last = values[0]
    for v in values[1:]:
        if (v in pos) != (last in pos):
            runs += 1
            vp, vn = (v, last) if v in pos else (last, v)
            choice = (v - last, vp, pos[vp], vn, neg[vn])
            if best is None or choice < best:
                best = choice
        last = v
    return best, runs


def uniform_adc(pos, neg, denominator):
    """Dyadic bins on [-1,1), with a boundary at zero. Use Python integers."""
    for bits in range(27, 34):

        def quantise(centres, bits=bits):
            bins = {}
            for z in sorted(centres):
                i = (z + denominator) * (1 << (bits - 1)) // denominator
                assert 0 <= i < (1 << bits)
                bins.setdefault(i, z)
            return bins

        p, n = quantise(pos), quantise(neg)
        common = p.keys() & n.keys()
        if bits == 32:
            assert len(common) == 36
        assert bool(common) == (bits < 33)
        if common:
            i = min(common)
            u, v = p[i], n[i]
            yield bits, len(common), i, *pos[u], u, *neg[v], v
        else:
            yield bits, 0, *[""] * 7


def ratio(a, b, folder):
    total_pos, total_neg = {}, {}
    D = (2 * (a + b)) ** 9
    failures = 0
    worst = None
    for p in MAPS:
        z = traces(p, a, b, 9)[:, 9]
        if a >= 2:
            assert np.all((z[0] - z) % 4 == 0)
            flip = (z[0] - z) // 4
            assert np.array_equal(flip % b != 0, UPPER < 0)
            assert np.array_equal(flip % a != 0, LOWER < 0)
        if a >= 3:
            assert np.all(z % 2 == 0)
            assert np.all((z // 2 - UPPER * a**9) % b == 0)
            assert np.all((z // 2 - LOWER * b**9) % a == 0)
        pos, neg = {}, {}
        label = name(p)
        for i, v in enumerate(z.tolist()):
            if TARGET[i] > 0:
                pos.setdefault(v, (label, i))
            else:
                neg.setdefault(v, (label, i))
        pair, _ = closest(pos, neg)
        if pair[0] == 0:
            failures += 1
        if worst is None or pair < worst:
            worst = pair
        for x, y in ((pos, total_pos), (neg, total_neg)):
            for value, w in x.items():
                y.setdefault(value, w)
    if (a, b) == (3, 4):
        assert (len(total_pos), len(total_neg)) == (172234, 172208)
        save(
            folder,
            "adc",
            "bits mixed_bins bin_id map_plus id_plus value_plus map_minus id_minus value_minus",
            uniform_adc(total_pos, total_neg, D),
        )
    answer, runs = closest(total_pos, total_neg)
    for case, pair, run_count in (("given", worst, None), ("unknown", answer, runs)):
        gap, vp, (mp, ip), vn, (mn, ineg) = pair
        yield (a, b, case, D, failures, gap, run_count, mp, ip, vp, mn, ineg, vn)


def run(folder=TABLES):
    echoes(folder)
    summary = []
    for a, b in PAIRS:
        known, unknown = ratio(a, b, folder)
        summary.extend([known, unknown])
        print(f"{a}/{b}", "ambiguous maps", known[4], "min gaps", known[5], unknown[5], flush=True)
        assert (known[5] > 0) == (a >= 2)
        assert (unknown[5] > 0) == (a >= 3)
        if (a, b) == (2, 3):
            assert known[5] == 8
        if (a, b) == (3, 4):
            assert (known[5], unknown[5]) == (12, 8)
    save(
        folder,
        "ratios",
        "upper lower map_status denominator ambiguous_maps gap runs map_plus id_plus value_plus map_minus id_minus value_minus",
        summary,
    )


if __name__ == "__main__":
    run()

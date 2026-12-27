"""Worst-case drift of the adjustable common splitting ratio in the 3:4 echo.

P(u) is the integer-coefficient polynomial 14^9 times the signed amplitude
with upper share 3/7+u. The exhaustive bound is on the interval |u| <= H.
"""

from fractions import Fraction as Q

import numpy as np

from model import MAPS, TABLES, edges, name, save
from station import TARGET, adjacency

N = 14**9
H = Q(253, 10**11)
C = 288 * N
S = 3162282158
EXTREME = ((-53684506, -53684498), (53684498, 53684506))


def values_slopes(p):
    M = adjacency(p, 3, 4)
    J = adjacency(p, 7, -7)
    a = np.zeros((1024, 9, 1), dtype=np.int64)
    a[:, 0, 0] = 1
    b = np.zeros_like(a)
    for _ in range(9):
        a, b = M @ a, J @ a + M @ b
    # ||M|| <= 14 and ||J|| <= 28, also in absolute row sum norm.
    assert 9 * 2 * N < 2**63
    return a[:, 0, 0], b[:, 0, 0]


def polynomial(p, idx):
    """Recompute one complete trace polynomial from edge-by-edge propagation."""
    v = [[0] for _ in range(9)]
    v[0] = [1]
    for length in range(1, 10):
        out = [[0] * (length + 1) for _ in range(9)]
        for k, (a, b) in enumerate(edges(p)):
            x, y = (3, 7) if k < 9 else (4, -7)
            s = (-1) ** ((idx << 8) >> k & 1)
            for src, dst in ((a, b), (b, a)):
                for i, amp in enumerate(v[src]):
                    out[dst][i] += s * x * amp
                    out[dst][i + 1] += s * y * amp
        v = out
    return tuple(v[0])


def ev(coeff, u):
    v = 0
    for a in reversed(coeff):
        v = u * v + a
    return v


def census():
    centres = {}
    special = {v: [] for pair in EXTREME for v in pair}
    for p in MAPS:
        values, slopes = values_slopes(p)
        for i, (z, s) in enumerate(zip(values.tolist(), slopes.tolist(), strict=True)):
            q = int(TARGET[i])
            assert z % 4 == 2
            if z in centres:
                assert q == centres[z][0]
            if z not in centres or abs(s) > centres[z][1]:
                centres[z] = (q, abs(s))
            if z in special:
                f = polynomial(p, i)
                assert f[:2] == (z, s)
                special[z].append((f, name(p), i))
    return centres, special


def run(folder=TABLES):
    centres, special = census()
    peak = max(s for q, s in centres.values())
    assert peak == 3268643084
    # d >= 20 is covered by a single derivative bound. All other d are
    # multiples of four. d=4 is impossible by the residue calculation.
    assert 20 - 8 - (2 * peak - S) * H > 2 * C * H**2
    candidates = []
    for a, (q, s) in sorted(centres.items()):
        if a + 4 in centres:
            assert centres[a + 4][0] == q
        for d in (8, 12, 16):
            b = a + d
            if b not in centres or centres[b][0] == q:
                continue
            pair_slope = s + centres[b][1]
            advantage = d - 8 - (pair_slope - S) * H
            if (a, b) in EXTREME:
                assert advantage == 0
            else:
                assert advantage > 2 * C * H**2
            candidates.append((a, b, d, pair_slope, str(advantage), float(advantage)))
    assert len(candidates) == 1596
    save(folder, "competitors", "lower upper gap slopes slack slack_approx", candidates)
    # All worlds in each extremal centre have the same complete polynomial.
    rows = []
    for z, traces in special.items():
        assert len({f for f, _, _ in traces}) == 1
        for f, p, i in traces:
            rows.append((z, p, i, int(TARGET[i]), *f))
    assert len(rows) == 20
    save(
        folder,
        "extremes",
        "centre map id target " + " ".join("c" + str(i) for i in range(10)),
        sorted(rows),
    )
    curves = []
    for a, b in EXTREME:
        f = special[a][0][0]
        g = special[b][0][0]
        assert abs(f[1]) > C * H and abs(g[1]) > C * H
        sf = 1 if f[1] > 0 else -1
        sg = -1 if g[1] > 0 else 1
        curves.append([sg**i * g[i] - sf**i * f[i] for i in range(10)])
    assert curves[0] == curves[1]
    G = curves[0]
    assert G[:2] == [8, -S] and ev(G, H) < 0 and C * 2 * H < S
    save(folder, "gap_polynomial", "degree coefficient", list(enumerate(G)))
    lo, hi = Q(0), H
    for _ in range(85):
        mid = (lo + hi) / 2
        if ev(G, mid) > 0:
            lo = mid
        else:
            hi = mid
    assert ev(G, lo) > 0 > ev(G, hi) and hi - lo < Q(1, 10**32)
    save(
        folder,
        "calibration_root",
        "side drift exact_sign approx",
        [("lower", str(lo), 1, float(lo)), ("upper", str(hi), -1, float(hi))],
    )
    grid = []
    for j in range(261):
        u = Q(j, 10**11)
        limit = max(Q(0), ev(G, u) / (2 * N)) if u <= H else Q(0)
        grid.append((str(u), float(u), str(limit), float(limit)))
    save(folder, "calibration", "drift drift_approx max_error max_error_approx", grid)
    print(
        "Extremal pair",
        EXTREME[0],
        "critical drift",
        float(lo),
        "nearby centre pairs",
        len(candidates),
    )


if __name__ == "__main__":
    run()

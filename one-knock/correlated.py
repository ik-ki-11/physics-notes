"""Unknown spatial covariance on all 720 maps. Bounds, not an exact optimum.

Integer approximations to three response matrices are enclosed by a common
Frobenius error. A right-inverse argument certifies an attainable *exact*
increase of 0.2 in both variances. See the proof and scale ledger in DATA.md.
"""

from itertools import combinations

import numpy as np
from flint import arb, ctx
from flint import fmpq as Q

from apparatus import MAPS, NAMES, TABLES, design, dot, matrix, points, ports, save
from cover import MASKS
from gaussian import fmt, tail
from settings import BELOW

S = 100_000_000
STEPS = 300
ENERGY = 15_000_000
LAUNCH = (-49868621, 10**8, -77516011)
# Tilt the separating normal of just six close pairs. Values are in tenths.
TILTS = {(258, 463): -1, (139, 608): 2, (489, 659): 2, (25, 320): -2, (200, 537): 2, (254, 315): -2}


def gram(plans, switch, other):
    """Return the off-diagonal sensitivity of (var5,var6,cov56), scale S."""
    sensor = np.array(ports(), dtype=np.int64) * (S // 2)
    reg = 97 * np.array([matrix(p) for p in plans], dtype=np.int64)
    dbl = np.where(abs(reg) == 99 * 97, 9401 * 97, np.sign(reg) * 3960 * 97)
    v = np.zeros((len(plans), 2, 36), dtype=np.int64)
    v[:, 1] = sensor[other]
    hist = np.empty((len(plans), 2, STEPS + 1, 36), dtype=np.int64)
    for i in range(STEPS + 1):
        if i == 1:
            v[:, 0] = sensor[0]
        hist[:, :, i] = v
        op, h = (dbl, 1020100) if 6 - i == switch else (reg, 10100)
        v = (v @ op + h // 2) // h
    assert abs(hist).max() <= S + 101
    a = hist[:, 0].copy()
    b = hist[:, 1].copy()
    gram_ab = a.swapaxes(1, 2) @ b
    # Symmetrise first, then scale all three sums by 591/(2*10^4*S).
    m = np.stack(
        [2 * (a.swapaxes(1, 2) @ a), 2 * (b.swapaxes(1, 2) @ b), gram_ab + gram_ab.swapaxes(1, 2)],
        axis=1,
    )
    assert abs(m).max() < 4 * 10**17
    m = ((m // 1000) * 591 + 10**9) // (2 * 10**9)
    m[:, :, np.arange(36), np.arange(36)] = 0
    assert abs(m).max() <= S
    return m.reshape(len(plans), 3, -1)


def symmetric(x):
    v = x.reshape(-1, 36, 36)
    assert (v == v.swapaxes(1, 2)).all() and not v.diagonal(axis1=1, axis2=2).any()


def inflate(a):
    # Search only. First rows of a right inverse, then clip and project.
    A = a / S
    H = np.linalg.solve(A @ A.swapaxes(1, 2), A)
    goal = np.array([1.0, 1.0, 0.0])
    x = H[:, 0] + H[:, 1]
    for _ in range(32):
        x = np.clip(x, -18 / 23, 18 / 23)
        err = goal - (A @ x[:, :, None])[:, :, 0]
        x += (H.swapaxes(1, 2) @ err[:, :, None])[:, :, 0]
    h = np.rint(10**5 * H).astype(np.int64)
    w = np.rint(2 * 10**6 * x).astype(np.int64)  # 0.2*x on scale 10^7
    # Exact checks only below. All dot products fit signed 64-bit integers.
    symmetric(h)
    symmetric(w)
    assert np.all((-13_000_000 <= h) & (h <= 13_000_000))
    assert np.all((-1_770_000 <= w) & (w <= 1_770_000))
    h2 = (h * h).sum(axis=(1, 2)).max()
    w2 = (w * w).sum(axis=1).max()
    assert h2 < (130 * 10**5) ** 2 and w2 < (2 * 10**7) ** 2
    y = w.reshape(-1, 36, 36)
    row2 = abs(y @ y).sum(axis=2).max()
    assert row2 < 81 * 10**12
    inverse = abs(a @ h.swapaxes(1, 2) - np.eye(3, dtype=np.int64) * 10**13).max()
    residual = abs(
        (a @ w[:, :, None])[:, :, 0] - np.array([2, 2, 0], dtype=np.int64) * 10**14
    ).max()
    assert inverse < 10**9 and residual < 10**9
    return np.array([h2, w2, abs(w).max(), row2, inverse, residual])


def projection(row, a, b):
    # For a unit direction proportional to (a,b), bound the absolute mass
    # using the full symmetric matrix, including BOTH off-diagonal halves.
    coeff = a * a, b * b, 2 * a * b
    m = sum(abs(x * coeff[0] + y * coeff[1] + z * coeff[2]) for x, y, z in zip(*row))
    u = Q(m, S * (a * a + b * b)) + Q(1, 5000)  # the tail/rounding correction is < 0.0002
    return (arb(Q(629, 625) + Q(9, 50) * u)).sqrt()


def tournament(A, folder):
    # A vote for i requires projecting y beyond the boundary from j to i.
    # A candidate winning every duel is unique. In a cycle return label 0.
    bank, h = design()
    y = points(bank, LAUNCH)
    scale2 = h * h * dot(LAUNCH, LAUNCH)
    unit = arb(Q(ENERGY, scale2)).sqrt()
    assert 25 / arb("7.3064").sqrt() > 9
    err = [719 * tail(9)] * 720
    near = []
    rows = A.tolist()
    for i, j in combinations(range(720), 2):
        x, y0 = y[i][0] - y[j][0], y[i][1] - y[j][1]
        d2 = x * x + y0 * y0
        if ENERGY * d2 > 2500 * scale2:
            assert (i, j) not in TILTS
            continue
        t = TILTS.get((i, j), 0)
        a, b = 10 * x + t * y0, 10 * y0 - t * x
        si, sj = (projection(rows[q], a, b) for q in (i, j))
        d = (10 * d2) * unit / arb(a * a + b * b).sqrt()
        loss = tail(d / (si + sj))
        err[i] = err[i] + loss
        err[j] = err[j] + loss
        near.append([NAMES[i], NAMES[j], t, fmt(si), fmt(sj), fmt(d), fmt(loss)])
    assert all(q < arb("0.04914") for q in err)
    assert len(near) == 1581
    save(folder, "duels", "i j tilt10 sd_i sd_j projected_gap error_bound", near)
    save(folder, "unknown", "pairing error_bound", ([n, fmt(e)] for n, e in zip(NAMES, err)))
    print("15 million, robust upper", fmt(max(err, key=float)), len(near), "near pairs")


def run(folder=TABLES):
    # Sum-of-squares norm verification, including the infinite past.
    assert Q(97, 100) ** 600 + 2 * Q(1, 10**6) + Q(1, 10**12) + Q(36 * 501, 1000 * S) < Q(23, 10**7)
    assert Q(23, 10**7) ** 2 * 3 < Q(4, 10**6) ** 2
    assert 2 * 36 * Q(23, 10**7) < Q(1, 5000)
    assert Q(BELOW * 754, 629) > Q(1_000_893_164, 100)
    out = []
    with ctx.workprec(128):
        for switch, j in MASKS:
            blocks = []
            checks = []
            for start in range(0, len(MAPS), 48):
                block = gram(MAPS[start : start + 48], switch, j)
                checks.append(inflate(block))
                if (switch, j) == (2, 0):
                    blocks.append(block)
            if blocks:
                tournament(np.concatenate(blocks), folder)
            out.append([switch, j, *np.max(checks, axis=0)])
            print("Exact noise witnesses", switch, j, len(MAPS), flush=True)
    save(
        folder,
        "extra_noise",
        "switch other h2 w2 max_entry square_norm inverse_res target_res",
        out,
    )


if __name__ == "__main__":
    run()

"""How long to tell an iid A from every capped B, with both errors <=5%?

No repeats. Test a single stationary three-port Gaussian record. The
weights are a row combination of the exact minimax constraints. All
decisions on sample-size bounds use rational arithmetic. The two long
sample paths are illustrations only and never set the bounds.
"""
from minimax import (
    Q,
    Mat,
    C,
    R,
    LAM,
    a,
    b,
    Z,
    SIGNS,
    system,
    project,
    pivots,
    take,
    equations,
    evolution,
)
from store import emit, TAB, read
from math import ceil, log
import numpy as np

C0 = C / 2
NOISE = Q(4, 625)
J = 96


def stacked(p, n):
    T = Mat(evolution(p)) * R / 101
    d = C0
    rows = []
    for _ in range(n):
        rows.extend(d.tolist())
        d = d * T
    return Mat(rows)


def trace(A):
    return sum(A[i, i] for i in range(A.ncols()))


def weights():
    E, y, _ = equations()
    s = [{"+": 1, "-": -1, ".": 0}[x] for x in SIGNS]
    B, _, rows, cols = system(E, s)
    inv = take(B, rows, cols).inv()
    z = Mat(1, E.nrows())
    for j, k in enumerate(rows):
        z[0, k] = inv[0, j]
    assert sum(abs(x) for x in (z * E).entries()) == 1
    peak = (z * y)[0, 0]
    G0 = Mat(36, 3)
    for j, k in enumerate(Z):
        for i in range(3):
            # The minimax constraints use 2C. Physical lags use C.
            G0[k, i] = 2 * z[0, 3 * j + i]
    D = project() * G0
    O = stacked(b, 18)
    I = pivots(O)
    R0 = take(O, range(54), I)
    weight = R0 * (R0.transpose() * R0).inv() * take(D, I, range(3))
    assert O.transpose() * weight == D
    assert all(not weight[i, j] or (i // 3) % 3 == 0 for i in range(54) for j in range(3))
    return peak, weight


def stationary(p, n):
    g = stacked(p, n) * C0.transpose()
    for i in range(3):
        g[i, i] += NOISE
    return g


def variance(p, weight):
    """Direct one-window Wick contraction."""
    g = stationary(p, 18)
    V = Mat(
        [
            [
                g[i // 3 * 3 - j // 3 * 3 + i % 3, j % 3]
                if i // 3 >= j // 3
                else g[j // 3 * 3 - i // 3 * 3 + j % 3, i % 3]
                for j in range(54)
            ]
            for i in range(54)
        ]
    )
    s = weight.transpose() * g
    return trace(s), trace(s * s) + (1 + NOISE) * trace(weight.transpose() * V * weight)


def wick(p, weight):
    """Lag covariance of the scalar test summands for identity driving."""
    gs = stationary(p, J * 3 + 16)
    hist = [take(gs, range(i * 9, i * 9 + 3), range(3)) for i in range(J + 6)]

    def g(k):
        return hist[k] if k >= 0 else hist[-k].transpose()

    ws = [take(weight, range(i * 9, i * 9 + 3), range(3)) for i in range(6)]

    def inner(L, V):
        return trace(L * V.transpose())

    cache = {
        i: sum((ws[j].transpose() * g(i + j) for j in range(6)), Mat(3, 3))
        for i in range(-5, J + 1)
    }

    def cv(i):
        a1 = sum((cache[i - j] * ws[j] for j in range(6)), Mat(3, 3))
        b1 = sum((g(i - j) * ws[j] for j in range(6)), Mat(3, 3))
        return inner(a1, g(i)) + inner(cache[i], b1)

    return [cv(i) for i in range(J + 1)]


def bound(p, weight):
    cs = wick(p, weight)
    mu, v = variance(p, weight)
    assert cs[0] == v
    # Quadratic correlations across a gap of 3(h-5) steps contract
    # at least as r**(6(h-5)) under the identity-driven Gaussian law.
    cap = (
        v
        + 2 * sum(max(x, 0) for x in cs[1:])
        + 2 * v * R ** (6 * (J + 1 - 5)) / (1 - R**6)
    )
    return mu, cap


def ceiling(x):
    return int((x.numerator + x.denominator - 1) // x.denominator)


def lower(peak, c):
    """Hellinger affinity. Use floating logs only to propose the integer."""
    p = c / peak
    x1 = p + (1 - p) / (1 + 2 * LAM)
    x2 = p + (1 - p) / (1 - 2 * LAM)
    e = max((x2 - 1) / (x2 + 1), (1 - x1) / (1 + x1))
    n = ceil(2 * log(0.19) / (3 * log(1 - float(e) ** 2)))
    # Outward rounding reduces the size of integers in the verification.
    scale = 10**14
    upper = Q(ceiling(e * e * scale), scale)
    assert (1 - upper) ** (3 * (n - 1)) > Q(19, 100) ** 2
    assert (1 - upper + Q(1, scale)) ** (3 * n) <= Q(19, 100) ** 2
    return n, e


def upper(peak, c, va, vb):
    """Cantelli bound for both errors, with a nearly balanced split."""
    beta = 1 + 11 * c
    sa, sb = float(va) ** 0.5, float(vb) ** 0.5 * float(beta)
    part = Q(round(sa / (sa + sb) * 100000), 100000)
    cut = peak - part * (peak - c)
    m = ceiling(19 * max(va / (peak - cut) ** 2, beta**2 * vb / (cut - c) ** 2))
    assert c < cut < peak
    for gap, v in ((peak - cut, va), (cut - c, beta**2 * vb)):
        assert v / (v + m * gap * gap) <= Q(1, 20)
    return 3 * m + 13, cut, part


def produce(out=TAB):
    peak, w = weights()
    muA, va = bound(a, w)
    muB, vb = bound(b, w)
    assert muA == peak and not muB
    rows = []
    for c in (Q(0), Q(1, 10), Q(17, 100)):
        n, eps = lower(peak, c)
        N, cut, part = upper(peak, c, va, vb)
        rows.append(
            [
                float(c),
                float(peak),
                float(cut),
                float(part),
                float(va),
                float(vb),
                float(eps),
                n,
                N,
                (N - 13) // 3,
            ]
        )
    assert rows[-1][7:9] == [3965, 16145095]
    print("Necessary and sufficient bounds at 0.17", rows[-1][7:9])
    emit(
        out,
        "length",
        "cap peak cut split var_bound_A var_bound_B_iid affinity_ratio "
        "necessary sufficient windows",
        rows,
    )
    emit(
        out,
        "contrast_weights",
        "lag later earlier weight exact_weight",
        [
            [i // 3, i % 3, j, float(w[i, j]), str(w[i, j])]
            for i in range(54)
            for j in range(3)
            if (i // 3) % 3 == 0
        ],
    )


def watch(out=TAB):
    """Two continuous stationary examples. Simulate the exact marginal
    on ticks 0,3,6,... by integrating out the unused driving vectors.
    A diagnostic, not a simulation estimate of worst-case error.
    """
    from scipy.linalg import solve_discrete_lyapunov
    from listener import dynamics, sensors

    info = read(out, "length")[-1]
    cap, peak, cut = [float(info[k]) for k in ("cap", "peak", "cut")]
    N = int(info["sufficient"])
    count = int(info["windows"])
    points = [3965, 4096, 16384, 65536, 262144, 1048576, 4194304, N]
    assert 3 * count + 13 == N and points == sorted(points)
    W = np.zeros((6, 3, 3))
    for v in read(out, "contrast_weights"):
        W[int(v["lag"]) // 3, int(v["later"]), int(v["earlier"])] = float(v["weight"])
    alt = np.eye(36)
    for v in read(out, "minimax"):
        i, j = int(v["i"]), int(v["j"])
        alt[i, j] = alt[j, i] = float(v["correlation"]) * cap / peak
    output = []
    for idx, (p, M) in enumerate(((a, np.eye(36)), (b, alt))):
        seed = 401285 + idx
        rng = np.random.default_rng(seed)
        step = dynamics(np.array(p), 2 * np.arctan(0.1))[0] * float(R)
        V = solve_discrete_lyapunov(step, (1 - float(R) ** 2) * M)
        C3 = sensors()[:, Z]
        skip = np.linalg.matrix_power(step, 3)
        A3 = skip[np.ix_(Z, Z)]
        assert abs(np.delete(skip[Z], Z, axis=1)).max() < 1.0e-13
        B3 = V[np.ix_(Z, Z)]
        new = B3 - A3 @ B3 @ A3.T
        root = np.linalg.cholesky(new)
        # Confirm the lag means use the same orientation as the proof.
        theory = 0.0
        for k in range(6):
            cov = C3 @ np.linalg.matrix_power(A3, k) @ B3 @ C3.T
            if not k:
                cov += np.eye(3) * float(NOISE)
            theory += (cov * W[k]).sum()
        assert abs(theory - (cap if idx else peak)) < 1.0e-11
        last = np.linalg.cholesky(B3) @ rng.standard_normal(12)
        history = np.empty((0, 3))
        used = 0
        total = 0.0
        todo = list(points)
        # Parallel prefix evaluation of z' = A3 z + w inside each chunk.
        # The last state and five pending readings cross every chunk boundary.
        for k in range(0, count + 5, 8192):
            n = min(8192, count + 5 - k)
            drive = rng.standard_normal((n, 12)) @ root.T
            z = drive.copy()
            z[0] += A3 @ last
            power = A3
            shift = 1
            while shift < n:
                z[shift:] += z[:-shift] @ power.T
                power = power @ power
                shift *= 2
            if k == 0:
                check = last.copy()
                for shock in drive:
                    check = A3 @ check + shock
                assert abs(check - z[-1]).max() < 1.0e-11
            last = z[-1].copy()
            chunk = z @ C3.T + 0.08 * rng.standard_normal((n, 3))
            all_y = np.concatenate((history, chunk))
            m = len(all_y) - 5
            v = sum(all_y[j : j + m] @ W[j] for j in range(6))
            sums = np.cumsum((v * all_y[:m]).sum(axis=1))
            while todo and (todo[0] - 13) // 3 <= used + m:
                nframes = todo.pop(0)
                wcount = (nframes - 13) // 3
                assert wcount > used
                avg = (total + sums[wcount - used - 1]) / wcount
                output.append(
                    [
                        "AB"[idx],
                        seed,
                        nframes,
                        wcount,
                        theory,
                        avg,
                        cut,
                        "A" if avg > cut else "B",
                    ]
                )
            total += sums[-1]
            used += m
            history = all_y[-5:].copy()
        assert not todo and used == count
        print("Illustrative stationary trace", output[-1], flush=True)
    emit(out, "watch", "truth seed frames windows expected observed cut choice", output)


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Assertions required")
    produce()
    watch()

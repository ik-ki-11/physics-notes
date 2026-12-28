"""Independent numerical checks on the unreduced spins and the setting polytope.

No call to source.strength or to the formula for a filtered overlap is used
to construct the 64-dimensional states. Numerical tests do not prove global
optimality. See the essays and intervals.py for the analytic arguments.
"""

from functools import cache, reduce
from itertools import combinations, product
from math import comb, sqrt

import numpy as np
from scipy.optimize import linprog

import bets
import box
import memory
import repeat
import source
import worlds

I = np.eye(2)
X = I[::-1]
Z = np.diag([1.0, -1.0])
SIGNS = list(product((1, -1), repeat=2))


def tensor(*args):
    return reduce(np.kron, args)


def assert_small(x, tol=2e-10):
    assert np.max(np.abs(x)) < tol, np.max(np.abs(x))


def proj(v):
    return np.outer(v, np.conjugate(v))


@cache
def block(m, theta):
    # Four explicitly prepared states |0>,|1>,|+>,|->. Same sign for the entire block.
    return sum(
        (1 + axis * theta) / 4 * tensor(*([(I + bit * P) / 2] * m))
        for axis, P in [(1, Z), (-1, X)]
        for bit in (-1, 1)
    )


def raw_state(pattern, theta):
    return tensor(*(block(int(j), theta) for j in pattern))


def instruments(p, q):
    erase, plus, minus = [
        proj(np.array(v) / sqrt(2)) for v in ((1, 0, 0, 1), (1, 0, 0, -1), (0, 1, 1, 0))
    ]
    hit = plus + minus
    root2 = np.eye(4)
    stop1 = sqrt(2 * (1 - p)) * erase
    cont1 = root2 + (sqrt(2 * p - 1) - 1) * erase
    stop2 = sqrt(2 * (1 - q)) * hit
    cont2 = root2 + (sqrt(2 * q - 1) - 1) * hit
    branches = {
        "33": tensor(cont1, root2, root2),
        "24": tensor(stop1, cont2, root2),
        "222": tensor(stop1, stop2, root2),
    }
    assert_small(sum(K.T @ K for K in branches.values()) - np.eye(64))
    return branches


def solve_observable(A, B):
    """Minimise integrated quadratic loss on this branch at its actual mass."""
    w, u = np.linalg.eigh(A)
    den = w[:, None] + w[None, :]
    H = np.zeros_like(B)
    np.divide(2 * (u.T @ B @ u), den, out=H, where=den > 1e-12)
    T = u @ H @ u.T
    assert_small((T @ A + A @ T) / 2 - B)
    assert np.max(np.abs(np.linalg.eigvalsh(T))) < 1 + 1e-10
    return T


def raw_experiment(p, q, v):
    p, q, v = map(float, (p, q, v))
    T = {}
    arms = instruments(p, q)
    for pattern, K in arms.items():
        u, w = (K @ raw_state(pattern, t) @ K.T for t in (sqrt(v), -sqrt(v)))
        T[pattern] = solve_observable((u + w) / 2, sqrt(v) * (u - w) / 2)
    ends = source.endpoints(p, q, v)
    risks = []
    for t in np.linspace(-1, 1, 101):
        masses = []
        value = 0.0
        for pattern, K in arms.items():
            state = K @ raw_state(pattern, t) @ K.T
            est = T[pattern] - t * np.eye(64)
            masses.append(np.trace(state))
            value += np.trace(est @ est @ state)
        assert_small(np.array(masses) - [p, (1 - p) * q, (1 - p) * (1 - q)])
        assert_small(value - ends[0] - (ends[1] - ends[0]) * t * t)
        risks.append(value)
    return min(risks), max(risks)


def check_groups():
    b = source.parameters(float(source.ROOT_LEFT))
    for title, p, q, v in [
        ("fixed", 1.0, 1.0, 0.5),
        ("rational", *source.DEMO),
        ("feedback", b["p"], b["q"], b["v"]),
        ("off optimum", 0.74, 0.68, 0.37),
    ]:
        lo, hi = raw_experiment(p, q, v)
        print(f"{title}: 64 by 64 matrices, risk {lo:.14f} through {hi:.14f}")
    # Greatest reduction in mean squared error under an equal binary prior.
    for m in range(1, 8):
        v = 1.0 if m == 1 else 1 / (2 * float(source.strength(m)))
        u, w = (block(m, t) for t in (sqrt(v), -sqrt(v)))
        A, B = (u + w) / 2, sqrt(v) * (u - w) / 2
        T = solve_observable(A, B)
        assert_small(v - np.trace(T @ B) - float(source.one(m)))
    for s, val in source.block_routes().items():
        row = {"four_two": "42", "six": "6", "three_three": "33", "two_two_two": "222"}.get(s)
        if not row:
            continue
        u, w = (raw_state(row, t) for t in (sqrt(0.5), -sqrt(0.5)))
        A, B = (u + w) / 2, sqrt(0.5) * (u - w) / 2
        assert_small(0.5 - np.trace(solve_observable(A, B) @ B) - float(val))


def pos(H):
    w, u = np.linalg.eigh(H)
    return (u * np.maximum(w, 0)) @ u.conj().T


def best(states, field):
    D = sum(v * r for v, r in zip(field, states, strict=True)) / 4
    w, u = np.linalg.eigh(D)
    obs = (u * np.where(w >= 0, 1, -1)) @ u.conj().T
    return np.sum(np.abs(w)), obs


def example(a, b, c):
    mass = 1 - 2 * c
    u, v = 1 - a / c, 1 - b / c
    out = []
    for k, (x, y) in enumerate(SIGNS):
        rho = np.zeros((6, 6))
        rho[:2, :2] = c * (I + x * u * X + y * v * Z)
        rho[k + 2, k + 2] = mass
        assert np.linalg.eigvalsh(rho).min() > -1e-11
        out.append(rho)
    return out


def certify_box(states, rng):
    n = states[0].shape[0]
    (x, M), (y, N), (z, _) = (
        best(states, field) for field in zip(*[(i, j, i * j) for i, j in SIGNS], strict=True)
    )
    a, b, c = (1 - x) / 2, (1 - y) / 2, (1 - z) / 2
    j = 1 - box.gmin(a, b)
    assert a + b + sqrt(2 * max(a * b, 0)) + 1e-10 >= c
    assert j >= c - 1e-10
    s, t = rng.random(2) + 0.05
    s1, t1 = 1.0, 1.0
    if min(a, b) > 1e-10:
        f = box.error_limit(a, b)
        s1, t1 = f - a, f - b
    settings = [(s, t), (s1, t1)]
    for s, t in settings:
        I0 = np.eye(n)
        h = np.hypot(s, t)
        k = 2 * h - s - t
        scores = [i * s * M + j * t * N for i, j in SIGNS]
        for shift, K in ((k, 2 * (s + t - h)), (-k, 6 * h - 2 * (s + t))):
            G = [pos(H - shift * I0) / K for H in scores]
            extra = I0 - sum(G)
            assert np.linalg.eigvalsh(extra).min() > -1e-9
            p = sum(np.trace(r @ (E + extra / 4)).real for r, E in zip(states, G, strict=True)) / 4
            assert p + 1e-9 >= (s * x + t * y - shift) / K
            assert p <= 1 - c + 1e-9
    return a, b, c


def check_boxes():
    rng = np.random.default_rng(6016)
    for n in range(2, 10):
        for _ in range(120):
            states = []
            for _ in SIGNS:
                L = rng.normal(size=(n, 2, 2))
                V = L[:, :, 0] + 1j * L[:, :, 1]
                H = V @ V.conj().T
                states.append(H / np.trace(H))
            a, b, c = certify_box(states, rng)
            if n <= 5:
                assert not box.dimension(a, b, c)[2]
    for c in [0.05, 0.172, 0.25, 0.463, 0.5]:
        for alpha in np.linspace(0.08, 0.78, 22):
            a, b = c * (1 - np.cos(alpha)), c * (1 - np.sin(alpha))
            res = certify_box(example(a, b, c), rng)
            assert_small(np.array(res) - [a, b, c])
    print("Joint measurement operators verified on 960 complex ensembles and 110 boundary points")


def check_memory():
    from scipy.linalg import block_diag
    from scipy.stats import binom

    # Use one two-dimensional block plus up to four signed one-dimensional blocks.
    # The encoder routes each tag to a highest eigenvector, retaining the qubit.
    for d in range(2, 7):
        for p in np.linspace(0, 1, 101):
            _, h, k = memory.parameters(d, p)
            phi = np.arctan2(k, h)
            m, n = np.cos(phi) * Z + np.sin(phi) * X, np.cos(phi) * Z - np.sin(phi) * X
            extras = [(1, -1), (-1, 1), (1, 1), (-1, -1)][: d - 2]
            M = block_diag(m, *[x for x, y in extras])
            N = block_diag(n, *[y for x, y in extras])
            states = []
            for u, v in SIGNS:
                rho = np.zeros((d, d))
                rho[:2, :2] = (I + (u + v) * Z / 2 + (u - v) * X / 2) / 2
                tag = proj(np.linalg.eigh(u * M + v * N)[1][:, -1])
                states.append((1 - p) * rho + p * tag)
            score = (
                0.5
                + sum(
                    np.trace(rho @ (u * M + v * N))
                    for rho, (u, v) in zip(states, SIGNS, strict=True)
                )
                / 16
            )
            assert_small(score - memory.accuracy(d, p))
    p, q = memory.accuracy(5, 0.5), memory.accuracy(6, 0.5)
    for n, k, case, drift, lo, hi, alpha, power in memory.decision():
        prob = float(lo)
        assert_small(
            binom.sf(k, n, p + drift) + prob * binom.pmf(k, n, p + drift) - float(alpha), 1e-10
        )
        assert_small(
            binom.sf(k, n, q - drift) + prob * binom.pmf(k, n, q - drift) - float(power), 1e-10
        )
    print("Memory: 505 explicit quantum constructions and binomial tail cross-checks passed")


def check_bets():
    from scipy.stats import binom

    # Condition on the number of off-diagonal settings, independently
    # recomputing the probability of crossing at the specified last trial.
    n = 2000
    m = np.arange(n + 1)
    k = np.ceil((np.log(20) - (n - m) * np.log(290 / 289) - m * np.log(29 / 32)) / np.log(32 / 27))
    via_scipy = binom.pmf(m, n, 12 / 29) @ binom.sf(k - 1, m, 0.6)
    i, j = bets.powers(n)
    assert_small(via_scipy - i / j)
    # Check the supporting inequalities for arbitrary quantum directions.
    rng = np.random.default_rng(25)
    v = rng.normal(size=(4096, 4, 3))
    v /= np.linalg.norm(v, axis=2, keepdims=True)
    cross = v[:, :2] @ np.transpose(v[:, 2:], (0, 2, 1))
    d, h = (cross[:, 0, 0] - cross[:, 1, 1]) / 2, (cross[:, 1, 0] + cross[:, 0, 1]) / 2
    assert np.max(np.hypot(d, h)) <= 1 + 1e-11
    assert (
        np.max(
            17 / 29 * (1 + d) / 2 * 290 / 289
            + 12 / 29 * ((1 + h) / 2 * 29 / 27 + (1 - h) / 2 * 29 / 32)
        )
        <= 1 + 1e-11
    )
    print("Bets: integer power agrees with conditional binomial sum and 4096 vector tests passed")


def attainable_matrix(loss, t):
    # Independent check: enumerate the two endpoint biases for each setting source
    # and all 16 local deterministic response tables. Solve only for mixing weights.
    cols = []
    for p, q in product((t, 1 - t), repeat=2):
        settings = np.array([p * q, p * (1 - q), (1 - p) * q, (1 - p) * (1 - q)])
        for a0, a1, b0, b1 in product((1.0, -1.0), repeat=4):
            wrong = (1 - np.array([a0 * b0, a0 * b1, a1 * b0, -a1 * b1])) / 2
            cols.append(np.r_[settings, settings * wrong])
    rhs = np.r_[np.ones(4), loss] / 4
    result = linprog(
        np.zeros(len(cols)),
        A_eq=np.array(cols).T,
        b_eq=rhs,
        bounds=(0, None),
        method="highs",
        options={"primal_feasibility_tolerance": 1e-9},
    )
    assert result.status in (0, 2), result.message
    if result.success:
        assert_small(np.array(cols).T @ result.x - rhs, 1e-7)
    return result.success


def check_facets():
    rng = np.random.default_rng(2026)
    inside = outside = 0
    for t in [0, 0.05, 0.20, 0.32, 0.4, 0.44, 0.49, 0.5]:
        for _ in range(70):
            L = rng.uniform(0, 1, 4)
            if rng.random() < 0.45:
                L *= 0.35
            margin, _, _ = min(worlds.margins(L, t))
            ok = attainable_matrix(L, t)
            assert ok == (margin >= -1e-12), (L, t, margin)
            inside += ok
            outside += not ok
    for case, L in worlds.samples().items():
        t = float(worlds.threshold(L)[0])
        assert attainable_matrix(list(map(float, L)), t - 1e-5)
        if t < 0.5 - 1e-5:
            assert not attainable_matrix(list(map(float, L)), t + 1e-5), case
    print(
        f"64-column linear programmes agreed on {inside} feasible and {outside} infeasible tables"
    )


def check_storage():
    d = 6
    idx = np.arange(d)
    flip = np.eye(d * d).reshape(d, d, d, d).transpose(1, 0, 2, 3).reshape(d * d, d * d)
    ident = np.eye(d * d)
    sym, anti = (ident + flip) / 2, (ident - flip) / 2
    fourier = np.exp(2j * np.pi * np.outer(idx, idx) / 6) / np.sqrt(6)
    phases = [1, 3, 2, 6, 4, 5]
    bases = [(1 / 7, np.eye(d))]
    for ell in range(7):
        vec = np.exp(2j * np.pi * ell * np.array(phases) / 7)
        bases.append((6 / 49, vec[:, None] * fourier))
    for k in range(1, d + 1):
        same = np.zeros_like(flip, dtype=complex)
        for prob, U in bases:
            assert_small(U.conj().T @ U - np.eye(d))
            for indices in combinations(range(d), k):
                P = U[:, indices] @ U[:, indices].conj().T
                same += prob * tensor(P, P) / comb(d - 1, k - 1)
        effects = [same @ sym, ident - same, same @ anti]
        for s, sector in [(1, sym), (-1, anti)]:
            assert_small(
                np.array([np.trace(a @ sector) / np.trace(sector) for a in effects])
                - np.array(repeat.law(d, k, s), float)
            )
        for i, e in enumerate(effects):
            assert_small(
                e - float(repeat.law(d, k, 1)[i]) * sym - float(repeat.law(d, k, -1)[i]) * anti
            )

    # General instruments, with random complex Kraus operators and readouts.
    # Rebuild their outcome pairs from a stochastic map on just three symbols.
    rng = np.random.default_rng(673)

    def complex_sample(n, m):
        return rng.normal(size=(n, m)) + 1j * rng.normal(size=(n, m))

    for k in range(1, d + 1):
        for _ in range(10):
            maps = np.linalg.qr(complex_sample(7 * k, d))[0].reshape(7, k, d)
            t_list, s_list = [], []
            for A in maps:
                V = tensor(A, np.eye(d))
                H = V @ flip @ V.conj().T
                sing = np.linalg.svd(A, compute_uv=False)
                assert_small(np.sum(abs(np.linalg.eigvalsh(H))) - sum(sing) ** 2)
                # Choose a random basis or one aligned to the compressed swap.
                if rng.random() < 0.5:
                    readout = np.linalg.eigh(H)[1]
                else:
                    readout = np.linalg.qr(complex_sample(d * k, d * k))[0]
                F = V.conj().T @ readout
                t_list.extend(np.sum(abs(F) ** 2, axis=0))
                s_list.extend(np.sum(F.conj() * (flip @ F), axis=0).real)
            t = np.array(t_list)
            s = np.array(s_list)
            assert_small([sum(t) - d * d, sum(s) - d])
            A = sum(abs(s))
            assert A <= d * k + 1e-10
            fraction = (d * k - A) / (d * d - A) if A < d * d - 1e-9 else 0
            h = fraction * (t - abs(s)) / 2
            pieces = [np.maximum(s, 0) + h, t - abs(s) - 2 * h, np.maximum(-s, 0) + h]
            masses = [d * (k + 1) / 2, d * (d - k), d * (k - 1) / 2]
            assert_small(np.array(list(map(sum, pieces))) - masses)
            assert min(map(min, pieces)) > -2e-10
            for x in [-1.0, 0.0, 1 / 6, 0.5, 1.0]:
                ideal = (d - x) * t / (d * (d * d - 1)) + (d * x - 1) * s / (d * (d * d - 1))
                simulated = sum(
                    float(p) * u / m for p, u, m in zip(repeat.law(d, k, x), pieces, masses) if m
                )
                assert_small(simulated - ideal)
    print("Eight bases, every rank, and 60 complex sequential instruments verified")


def run():
    if not __debug__:
        raise SystemExit("Do not turn off Python assertions")
    check_groups()
    check_boxes()
    check_memory()
    check_bets()
    check_facets()
    check_storage()


if __name__ == "__main__":
    run()

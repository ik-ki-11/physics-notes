"""Exact minimax same-time correlations for maps A and B.

All inputs are independent across time, stationary and Gaussian. A has
spatial covariance I. B has an unknown positive semidefinite covariance
with unit diagonal. Both use the same turn, retention and readout noise.
A feasible input and a linear lower bound meet exactly. In particular
the proof imposes no commutation restriction on the alternative source.
"""
from itertools import combinations, combinations_with_replacement
from flint import fmpq as Q, fmpq_mat as Mat
from certificate import evolution, sensor, trajectory, operator_relations
from dependence import a, b, signs
from store import emit, TAB, read

R = Q(97, 100)
LAM = Q(1980, 10201)
C = Mat(sensor())
U = Mat(evolution(b)) / 101
F = R * U
IDX = range(36)
GROUP = [((1 if k < 18 else -1) * (k % 9)) % 3 for k in IDX]
BLOCKS = [[j for j in IDX if GROUP[j] == g] for g in range(3)]
Z = BLOCKS[0]
PAIRS = list(combinations_with_replacement(Z, 2))
EDGES = [(i, j) for i, j in combinations(IDX, 2) if GROUP[i] == GROUP[j]]


def take(X, rows, cols):
    return Mat([[X[i, j] for j in cols] for i in rows])


def project():
    """Orthogonal projector onto the observable state subspace of B."""
    O = trajectory(evolution(b), sensor(), 18)
    I = operator_relations(O)[0]
    V = take(Mat(O), I, IDX)
    P = V.transpose() * (V * V.transpose()).inv() * V
    assert P * P == P and Mat(O) * P == Mat(O)
    assert all(P[i, j] == 0 or GROUP[i] == GROUP[j] for i in IDX for j in IDX)
    return P


def action(X, i, j, u, v):
    # (X W X^t)_ij coefficient for a symmetric coordinate W_uv.
    return X[i, u] * X[j, v] + (X[i, v] * X[j, u] if u != v else 0)


def equations():
    """E w = f on the 198 within-block off-diagonal coordinates.

    Any solution with additional cross-block correlations must satisfy
    the same equations. Setting cross-block correlations to zero makes
    these equations sufficient. The returned L maps w to the 78 upper
    entries of the excess stationary covariance in block 0.
    """
    assert len(EDGES) == 198 and len(PAIRS) == 78
    assert all(not U[i, j] or GROUP[i] == (GROUP[j] + 1) % 3 for i in IDX for j in IDX)
    assert all(not C[k, i] or i in Z for k in range(3) for i in IDX)
    P = project()
    # X = F X F^t + (1-r^2) W. Unroll three steps to return to block 0.
    powers = [F**j for j in range(4)]
    A0 = Mat(
        [
            [int((i, j) == (u, v)) - action(powers[3], i, j, u, v) for u, v in PAIRS]
            for i, j in PAIRS
        ]
    )
    G = Mat(
        [[action(powers[(-GROUP[u]) % 3], i, j, u, v) for u, v in EDGES] for i, j in PAIRS]
    )
    L = (1 - R * R) * A0.solve(G)
    # Retain only the observed part of X C^t in block 0.
    read = Mat(
        [
            [P[i, u] * C[j, v] + (P[i, v] * C[j, u] if u != v else 0) for u, v in PAIRS]
            for i in Z
            for j in range(3)
        ]
    )
    E = read * L
    H = Mat(signs())
    ref = Mat([[LAM * H[u, v]] for u, v in EDGES])
    rhs = P * (LAM * H) * C.transpose()
    y = Mat([[rhs[i, j]] for i in Z for j in range(3)])
    assert E * ref == y
    return E, y, L


def pivots(X):
    R0, r = X.rref()
    return [next(i for i in range(X.ncols()) if R0[j, i]) for j in range(r)]


def system(E, s):
    """One signed saturation vector and all unsaturated coordinates."""
    free = [i for i, x in enumerate(s) if not x]
    v = E * Mat([[x] for x in s])
    B = Mat([[v[i, 0]] + [E[i, j] for j in free] for i in range(E.nrows())])
    cols = pivots(B)
    rows = pivots(B.transpose())
    assert len(rows) == len(cols) == 27 and cols[0] == 0
    return B, free, rows, cols


# A compact candidate, not a trusted result. The exact test checks
# feasibility, positive definiteness, and an independent global lower
# bound for this saturated sign pattern and 14 free coordinates.
SIGNS = (
    "++-++.-.-++---+.++.++--.-+-+..+-+-+--.+.++-+-+++.--++++--...++-..."
    "+.-+-++--.--+-+--+..--++--+--..+++--+--.+--+--..+--+-+.-+--+.+---+"
    "...-+-..--+-.-++--..+--+---.-++-+++-+...+++-+--+-+++-+.-++++++----"
)
PINS = [
    835112778,
    -336904276,
    832106922,
    -166201131,
    -1732442091,
    1137522406,
    667390512,
    -1325829171,
    -406907560,
    -826597930,
    1796056168,
    604565672,
    1370142298,
    827431319,
]


def discover(E, y):
    """Optional numerical search, completely outside the proof.

    Minimise the maximum magnitude without positive semidefiniteness.
    Retain signed coordinates supporting the dual bound. Inside the
    resulting optimal face, push each eigenvalue above a positive
    margin, then round only the remaining free coordinates. The exact
    test below decides whether this worked. Floating solvers may return
    a different interior point.
    """
    import numpy as np
    from scipy.optimize import linprog, minimize
    from scipy.linalg import null_space

    A = np.array(E.tolist(), float)
    f = np.array(y.entries(), float)
    u, v, w = np.linalg.svd(A, full_matrices=False)
    assert sum(v > 1.0e-10) == 27
    rhs = (u[:, :27].T @ f) / v[:27]
    mat = w[:27]
    n = len(EDGES)
    I = np.eye(n)
    box = np.column_stack((np.vstack((I, -I)), -np.ones(2 * n)))
    sol = linprog(
        np.r_[np.zeros(n), 1.0],
        A_ub=box,
        b_ub=np.zeros(2 * n),
        A_eq=np.column_stack((mat, np.zeros(27))),
        b_eq=rhs,
        bounds=(None, None),
        method="highs",
        options={
            "dual_feasibility_tolerance": 1.0e-10,
            "primal_feasibility_tolerance": 1.0e-10,
        },
    )
    assert sol.success
    peak = sol.x[-1]
    shadow = sol.ineqlin.marginals
    supporting = np.abs(shadow[:n] - shadow[n:]) > 1.0e-9
    s = np.sign(sol.x[:n]).astype(int) * supporting
    B, free, rows, cols = system(E, s.tolist())
    extra = [i for i in range(B.ncols()) if i not in cols]
    mask = mat[:, free]
    x = s * peak
    x[free] = np.linalg.lstsq(mask, rhs - mat @ x, rcond=1.0e-10)[0]
    N = null_space(mask, rcond=1.0e-10)
    i, j = np.array(EDGES).T

    def loss(z):
        w = x.copy()
        w[free] += N @ z
        M = np.eye(36)
        M[i, j] = M[j, i] = w
        vals, U0 = np.linalg.eigh(M)
        low = np.minimum(vals - 0.002, 0)
        G = (U0 * low) @ U0.T
        high = 5 * np.sign(w) * np.maximum(np.abs(w) - peak, 0)
        return (low @ low + high @ high) / 2, N.T @ (2 * G[i, j] + 5 * high)[free]

    result = minimize(
        loss, np.zeros(N.shape[1]), method="BFGS", jac=True, options={"gtol": 1.0e-10}
    )
    assert result.fun < 1.0e-12
    x[free] += N @ result.x
    pins = [int(round(10**10 * x[free[i - 1]])) for i in extra]
    return s.tolist(), pins


def verify_state(L, w):
    """Independent full covariance and all initial lag checks."""
    I = U**0
    M = U**0
    for (i, j), v in zip(EDGES, w, strict=True):
        M[i, j] = M[j, i] = v
    # Exact Sylvester test on each of the three diagonal blocks.
    for J in BLOCKS:
        assert all(take(M, J[:k], J[:k]).det() > 0 for k in range(1, len(J) + 1))
    X = 0 * I
    for (i, j), v in zip(PAIRS, (L * Mat([[x] for x in w])).entries(), strict=True):
        X[i, j] = X[j, i] = v
    for J in BLOCKS[1:]:
        Y = F * X * F.transpose() + (1 - R * R) * (M - I)
        for i in J:
            for j in J:
                X[i, j] = Y[i, j]
    V = X + I
    assert F * V * F.transpose() + (1 - R * R) * M == V
    assert U * M != M * U
    A0, B0 = [Mat(trajectory(evolution(p), sensor(), 18)) for p in (a, b)]
    assert A0 * C.transpose() == B0 * V * C.transpose()
    # Common order-18 recurrence, as in dependence.gaussian.
    assert (
        take(Mat(evolution(a)), range(18), range(18)).charpoly()
        == take(Mat(evolution(b)), range(18), range(18)).charpoly()
    )


def certify(E, y, L, s, pins):
    """Eliminate exactly, then exhibit matching primal and dual values."""
    assert len(s) == len(EDGES)
    B, free, rows, cols = system(E, s)
    extra = [i for i in range(B.ncols()) if i not in cols]
    assert len(extra) == len(pins) == 14
    inv = take(B, rows, cols).inv()
    rest = Mat([[x] for x in pins]) / 10**10
    sol = inv * (take(y, rows, [0]) - take(B, rows, extra) * rest)
    t = sol[0, 0]
    w = [t * x for x in s]
    for k, j in enumerate(cols[1:], 1):
        w[free[j - 1]] = sol[k, 0]
    for k, j in enumerate(extra):
        w[free[j - 1]] = rest[k, 0]
    assert E * Mat([[x] for x in w]) == y
    assert t == max(abs(x) for x in w)
    verify_state(L, w)
    # z is the first inverse row extended by zeros. For any E w' = y
    # one has t=z y=(z E) w' <= ||z E||_1 ||w'||_infty.
    z = Mat(1, E.nrows())
    for k, j in enumerate(rows):
        z[0, j] = inv[0, k]
    g = (z * E).entries()
    assert (z * y)[0, 0] == t and sum(abs(x) for x in g) == 1
    assert sum(x * v for x, v in zip(g, w)) == t
    assert Q(1796218060276, 10**13) < t < Q(1796218060277, 10**13)
    print("Exact least peak correlation", float(t), "active", sum(bool(x) for x in g))
    return w, g


def full_check(out, E):
    """Separate floating audit of the unrestricted 36-state Lyapunov equation.

    Use the physical step constructor, infer the observable row space by
    SVD, and propagate the dual by the adjoint Lyapunov equation. Verify
    all 630 off-diagonal coefficients, including 432 implicit zeroes.
    """
    import numpy as np
    from scipy.linalg import solve_discrete_lyapunov
    from lab import paired, THETA
    from listener import dynamics, sensors

    a, b = dynamics(paired(), THETA)
    c = sensors()
    assert np.array_equal(np.array(C.tolist(), float), 2 * c)
    r = 0.97
    q = np.eye(36)
    g = np.zeros((36, 36))
    for x in read(out, "minimax"):
        i, j = int(x["i"]), int(x["j"])
        q[i, j] = q[j, i] = float(x["correlation"])
        g[i, j] = float(x["weight"])
    V = solve_discrete_lyapunov(r * b, (1 - r * r) * q)
    L = T = c
    gap = 0
    for k in range(500):
        gap = max(abs((L - T @ V) @ c.T).max(), gap)
        L = L @ (r * a)
        T = T @ (r * b)
    print(
        "independent full Lyapunov, max lag error",
        gap,
        "mineig",
        np.linalg.eigvalsh(q)[0],
        "commutator",
        abs(b @ q - q @ b).max(),
    )
    s = [{"+": 1, "-": -1, ".": 0}[k] for k in SIGNS]
    B, _, rows, cols = system(E, s)
    J = take(B, rows, cols).inv()
    alpha = np.zeros(36)
    alpha[rows] = np.array(J.tolist()[0], float)
    A0 = np.stack([c @ np.linalg.matrix_power(b, k) for k in range(18)]).reshape(-1, 36)
    P = np.linalg.pinv(A0) @ A0
    z = np.zeros_like(c.T)
    z[::3, :] = alpha.reshape(12, 3)
    # The exact equations use sensor() = 2 times the physical sensor.
    H = (P @ z) @ (2 * c)
    D = solve_discrete_lyapunov((r * b).T, (1 - r * r) * H)
    dg = np.triu(D + D.T, k=1)
    print(
        "unrestricted check of all 630 dual weights",
        abs(dg - g).max(),
        np.abs(dg).sum(),
        (H * (V - np.eye(36))).sum(),
    )
    assert gap < 2.0e-11 and abs(dg - g).max() < 2.0e-11
    assert np.linalg.eigvalsh(q)[0] > 0.00199
    assert abs((H * (V - np.eye(36))).sum() - np.max(np.abs(q - np.eye(36)))) < 2.0e-11


def produce(out=TAB, search=False):
    E, y, L = equations()
    s = [{"+": 1, "-": -1, ".": 0}[x] for x in SIGNS]
    w, g = certify(E, y, L, s, PINS)
    if search:
        other, _ = certify(E, y, L, *discover(E, y))
        assert max(map(abs, other)) == max(map(abs, w))
        print("Fresh numerical search also certified at the same exact optimum.")
    emit(
        out,
        "minimax",
        "i j peak_active correlation weight exact_correlation exact_weight",
        [
            [i, j, int(bool(v)), float(x), float(v), str(x), str(v)]
            for (i, j), x, v in zip(EDGES, w, g, strict=True)
        ],
    )

    full_check(out, E)


if __name__ == "__main__":
    import argparse

    if not __debug__:
        raise RuntimeError("Assertions required")
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--search",
        action="store_true",
        help="Rediscover the candidate numerically and certify it too.",
    )
    produce(search=parser.parse_args().search)

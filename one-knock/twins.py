"""The two maps. Exact response differences, stationary camouflage and worst sources.

The only input outside this folder is a table of rational numbers from quiet-sky.
No old generator or solver is imported. C includes both physical factors of 1/2
when used at either end of an impulse.
"""

from itertools import combinations, combinations_with_replacement

from flint import arb, ctx
from flint import fmpq as Q
from flint import fmpq_mat as Mat

from apparatus import HERE, MAPS, TABLES, A, B, matrix, ports, read, save
from gaussian import fmt, tail

R = Q(97, 100)
G = 1 - R * R
NOISE = Q(4, 625)
C = Mat(ports()) / 2
FA, FB = [R * Mat(matrix(MAPS[i])) / 101 for i in (A, B)]
I = FA**0
C0 = C.transpose()
BLOCKS = [[k for k in range(36) if ((1 if k < 18 else -1) * (k % 9)) % 3 == h] for h in range(3)]
Z = BLOCKS[0]
TRIU = list(combinations_with_replacement(range(12), 2))
EDGES = [(i, j) for i, j in combinations(range(36), 2) if any(i in g and j in g for g in BLOCKS)]
D = Mat([[0, -1, 1], [-1, 1, 0], [1, 0, -1]])


def sub(x, rows, cols):
    return Mat([[x[i, j] for j in cols] for i in rows])


def scalar(q):
    return arb(q)


def psd(x):
    assert x == x.transpose()
    for g in BLOCKS:
        for k in range(1, 13):
            assert sub(x, g[:k], g[:k]).det() > 0
        assert not any(x[i, j] for i in g for j in range(36) if j not in g)


def echoes(folder):
    assert FA * FA.transpose() == FB * FB.transpose() == R**2 * I
    assert C * C0 == Mat([[1, 0, 0], [0, 1, 0], [0, 0, 1]])
    x, y = C, C
    data, ds = [], []
    obs = [[], []]
    for k in range(96):
        for rows, cur in zip(obs, (x, y)):
            if 1 <= k <= 36:
                rows.extend(cur.tolist())
        ha, hb = x * C0, y * C0
        delta = ha - hb
        d = delta[0, 2]
        assert delta == d * D and (k % 3 == 0 or not d)
        ds.append(d)
        data.append(
            [
                k,
                fmt(d),
                fmt(abs(scalar(d)) * arb(2).sqrt()),
                fmt((ha[1, 1] - ha[1, 0]) / arb(2).sqrt()),
                fmt((hb[1, 1] - hb[1, 0]) / arb(2).sqrt()),
                str(d),
            ]
        )
        x, y = x * FA, y * FB
    assert [Mat(m).rank() for m in obs] == [30, 30]
    assert ds[3] == R**3 * Q(99, 101) * Q(20, 101) ** 2
    assert C * (FA**3) * C0 != C * (FB**3) * C0
    assert (C * (FA**3) * C0)[1, 1] == 0
    assert abs(ds[21]) > max(abs(d) for i, d in enumerate(ds) if i != 21)
    assert 2 * R**95 < abs(ds[21])
    save(folder, "echo", "k d gain mean_a mean_b exact_d", data)
    return ds


def unpack(col):
    w = Mat(12, 12)
    for q, (i, j) in enumerate(TRIU):
        w[i, j] = w[j, i] = col[q, 0]
    return w


def action(p, i, j, k, l):
    return p[i, k] * p[j, l] + (p[i, l] * p[j, k] if k != l else 0)


def operator(jump):
    # X - J X J^T, using one coordinate per symmetric pair.
    return Mat(
        [[int((i, j) == (k, l)) - action(jump, i, j, k, l) for k, l in TRIU] for i, j in TRIU]
    )


def camouflage(folder):
    witness = read("minimax", HERE.parent / "quiet-sky" / "tables")
    assert [(int(r["i"]), int(r["j"])) for r in witness] == EDGES
    x = Mat([[Q(r["exact_correlation"])] for r in witness])
    w = Mat([[Q(r["exact_weight"]) for r in witness]])
    source = Mat(I)
    for (i, j), v in zip(EDGES, x.entries()):
        source[i, j] = source[j, i] = v
    psd(source)
    # All three blocks move one place forward per step.
    for g, block in enumerate(BLOCKS):
        for k in block:
            assert all(not FB[i, k] or i in BLOCKS[(g + 1) % 3] for i in range(36))
    J = sub(FB**3, Z, Z)
    powers = [FB**n for n in range(3)]
    b = G * Mat(
        [[sum(action(p, Z[i], Z[j], k, l) for p in powers) for k, l in EDGES] for i, j in TRIU]
    )
    # Map the 198 within-block source correlations to excess covariance in block 0.
    sol = operator(J).solve(b)
    excess = unpack(sol * x)
    state = Mat(I)
    for i, u in enumerate(Z):
        for j, v in enumerate(Z):
            state[u, v] += excess[i, j]
    for group in BLOCKS[1:]:
        y = FB * state * FB.transpose() + G * source
        for i in group:
            for j in group:
                state[i, j] = y[i, j]
    assert state == FB * state * FB.transpose() + G * source
    a = b0 = C
    test = []
    for k in range(72):
        assert a * C0 == b0 * state * C0
        if k in (0, 3, 6, 9):
            for i, j in ((i, j) for i in range(3) for j in range(3)):
                test.append(
                    [
                        b0[i, Z[u]] * C[j, Z[v]] + (b0[i, Z[v]] * C[j, Z[u]] if u != v else 0)
                        for u, v in TRIU
                    ]
                )
        a, b0 = a * FA, b0 * FB
    # Any matching source must agree on these 36 entries. Cross-block
    # covariances cannot affect them. The published weight vector lies
    # in the row span and certifies the l-infinity minimum.
    m = Mat(test) * sol
    assert m.rank() == Mat(m.tolist() + w.tolist()).rank() == 27
    rho = max(map(abs, x.entries()))
    assert sum(map(abs, w.entries())) == 1 and (w * x)[0, 0] == rho < Q(18, 100)
    print("Passive witness", fmt(rho), "exact primal, dual and all lags")
    return J


def worst_sources(folder, J):
    # V = c c^T + J^T V J. One solve for all three receivers.
    rhs = Mat([[C[k, Z[i]] * C[k, Z[j]] for k in range(3)] for i, j in TRIU])
    X = operator(J.transpose()).solve(rhs)
    summary, records, signals = [], [], []
    for k in range(3):
        small = unpack(sub(X, range(78), [k]))
        V = Mat(36, 36)
        for i, u in enumerate(Z):
            for j, v in enumerate(Z):
                V[u, v] = small[i, j]
        K = sum((G * (FB**i).transpose() * V * (FB**i) for i in range(3)), Mat(36, 36))
        ck = sub(C, [k], range(36))
        assert K == FB.transpose() * K * FB + G * ck.transpose() * ck
        assert sum(K[i, i] for i in range(36)) == 1
        W = Mat(I)
        total, kept = Q(0), Q(0)
        for g, group in enumerate(BLOCKS):
            # Receiver 0 only needs a witness, not a maximiser. Omit weak entries.
            cut = Q((0, 17, 68)[g], 100000) if k == 0 else Q(0)
            for i, j in combinations(group, 2):
                t = K[i, j]
                total += 2 * abs(t)
                if abs(t) >= cut and t:
                    kept += 2 * abs(t)
                    W[i, j] = W[j, i] = Q(9 if t > 0 else -9, 50)
                records.append([k, i, j, fmt(t), str(W[i, j])])
        psd(W)
        assert K == K.transpose() and total == sum(map(abs, K.entries())) - 1
        value = 1 + Q(9, 50) * kept
        assert value == sum(u * v for u, v in zip(K.entries(), W.entries()))
        assert k == 0 or kept == total
        signals.append(value)
        summary.append(
            [
                k,
                fmt(total),
                fmt(kept),
                fmt(value),
                fmt(arb(value + NOISE).sqrt()),
                "witness" if k == 0 else "maximum",
            ]
        )
    assert signals[0] > signals[1] == signals[2]
    save(folder, "sources", "port i j k_entry witness", records)
    save(folder, "variance", "port mass retained signal_var sd status", summary)
    return signals[1]


def costs(folder, d, v):
    z = arb("0.9").erfinv() * arb(2).sqrt()
    a, b = arb(1 + NOISE).sqrt(), arb(v + NOISE).sqrt()
    g = arb(2).sqrt() * d
    s = z * (a + b)
    lo, hi = ((s - arb("1e-8")) / g) ** 2, (s / g) ** 2
    assert lo > arb("521.2804575") and hi < arb("521.2804605")
    # For any test with A error <= .05, the most powerful A acceptance
    # interval at this separation still lets > .05 of B through.
    t = s - arb("1e-8")
    h = t * a * a / (b * b - a * a)
    assert (2 * h + z * a + t) / b > 18 and tail(z - arb("1e-8") / b) - tail(18) > Q(1, 20)
    # At the implicit minimax root D in [t,s], the optimal interval lies
    # entirely above one B standard deviation from its mean. Thus B with
    # the largest attainable variance is least favourable even for that rule.
    assert (2 * h + z * a) / a > 18 and tail(2) + tail(18) < Q(1, 20)
    assert t - 2 * a > b
    rows = []
    u, v0 = C * (FA**21) * C0, C * (FB**21) * C0
    for e in (1, 441, 442, 500, 521, 522):
        factor = (arb(e) / 2).sqrt()
        ma = (u[1, 1] - u[1, 0]) * factor
        mb = (v0[1, 1] - v0[1, 0]) * factor
        assert abs(ma - mb - g * arb(e).sqrt()).contains(0)
        rows.append(
            [
                e,
                *map(
                    fmt,
                    (
                        ma,
                        mb,
                        (ma + mb) / 2,
                        tail((ma - mb) / (2 * a)),
                        (b * ma + a * mb) / (a + b),
                        tail((ma - mb) / (a + b)),
                    ),
                ),
            ]
        )
    save(folder, "pair", "energy mu_a mu_b mid equal_risk threshold robust_threshold_risk", rows)
    print("A/B", fmt((2 * z * a / g) ** 2), "robust", fmt(lo), fmt(hi))


def run(folder=TABLES):
    with ctx.workprec(144):
        ds = echoes(folder)
        v = worst_sources(folder, camouflage(folder))
        costs(folder, ds[21], v)


if __name__ == "__main__":
    run()

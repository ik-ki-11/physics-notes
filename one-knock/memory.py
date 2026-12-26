"""What is a passive prefix worth if its entire distribution is identical?

The matched pair has the same observed law, so use A as a predictive
representation, including when the true hidden system is B.
"""

from flint import arb, ctx
from flint import arb_mat as Ball

from apparatus import TABLES, save
from gaussian import fmt
from twins import C0, FA, FB, NOISE, C, R, Z, sub


def diag(n, x=1):
    return Ball([[x if i == j else 0 for j in range(n)] for i in range(n)])


def run(folder=TABLES):
    with ctx.workprec(640):
        z = arb("0.9").erfinv() * arb(2).sqrt()
        J = Ball(sub(FA**3, Z, Z))
        K = Ball(sub(C, range(3), Z))
        var = 1 + NOISE
        # At all positive delays other than multiples of 3 the shift is zero.
        # For k >= 96 even full knowledge of the time-0 state cannot win.
        assert (2 * z) ** 2 * arb(var - R**192) / (4 * R**192) > 900
        cost = {}
        obs = {}
        h = {}
        j = K
        for k in range(0, 96, 3):
            obs[k] = j
            j = j * J
            ha = C * (FA**k) * C0
            h[k] = ha
            if k:
                d = (ha - C * (FB**k) * C0)[0, 2]
                cost[k] = (2 * z) ** 2 / (2 * d**2)

        def update(V):
            p = J * V * J.transpose() + diag(12, 1 - R**6)
            m = K * p
            return p - m.transpose() * (m * K.transpose() + diag(3, NOISE)).solve(m)

        def candidates(V):
            ans = {}
            for k, multiplier in cost.items():
                a = obs[k]
                s = a * V * a.transpose()
                for port in range(3):
                    ans[k, port] = multiplier * (s[port, port] + (var - R ** (2 * k)))
            return ans

        # If a longer history helps at all, its posterior covariance is
        # squeezed between these two recursions started n blocks earlier.
        low, high = diag(12, 0), diag(12)
        records = []
        for n in range(65):
            oracle, feasible = candidates(low), candidates(high)
            best = (21, 2) if n < 2 else (12, 2)
            if n == 0:
                assert all(feasible[best] < v for (k, j), v in feasible.items() if k != 21)
            else:
                assert all(feasible[best] < v for x, v in feasible.items() if x != best)
            lower = min(oracle.values(), key=float)
            assert all(v >= lower or v.overlaps(lower) for v in oracle.values())
            records.append(
                [
                    n,
                    max(0, 3 * n - 2),
                    best[0],
                    "any" if not n else 2,
                    *map(fmt, (feasible[21, 2], feasible[12, 2], feasible[best], lower)),
                ]
            )
            if n != 64:
                low, high = update(low), update(high)
        assert all(feasible[best] < v for x, v in oracle.items() if x != best)
        assert all(v > arb("352.75509279") for v in oracle.values())
        assert feasible[best] < arb("352.75509281")
        save(folder, "memory", "useful_frames full_frames tick port e21 e12 best oracle", records)
        # Pay for exactly one old scalar at any nonpositive time. Its covariance
        # with the target is H_(k+m). All longer lags obey ||H|| <= r^96.
        singles = []
        winner = cost[21] * (var - h[33][2, 2] ** 2 / var)
        for k, multiplier in cost.items():
            assert multiplier * (var - R**192 / var) > winner
            for lag in range(k, 96, 3):
                for i in range(3):
                    for j in range(3):
                        e = multiplier * (var - h[lag][j, i] ** 2 / var)
                        if (k, lag, i, j) != (21, 33, 2, 2):
                            assert e > winner
                        singles.append(
                            (float(e), [lag - k, i, k, j, fmt(h[lag][j, i] / var), fmt(e)])
                        )
        save(
            folder,
            "single",
            "age prior_port tick port coefficient energy",
            [r for _, r in sorted(singles)[:12]],
        )
        print(
            "Passive history",
            records[0][6],
            records[1][6],
            records[2][6],
            "limit",
            fmt(feasible[best]),
            "best single prefix",
            fmt(winner),
        )


if __name__ == "__main__":
    run()

"""Held-out forecasts and deliberately unidentifiable counterexamples."""
import numpy as np
from store import emit, read, RAW, TAB
import listener as obs
import source
from rain import gamma

A = "012378645"
B = "015372648"
THETA = 2 * np.arctan(0.1)


def paired():
    return np.array([list(map(int, p)) for p in (A, B)])


def geometry(p):
    q = list(map(int, p))
    rev = [q.index(i) for i in range(len(q))]
    edges = set()
    for path in (list(range(9)), rev):
        for u, v in zip(path, path[1:] + path[:1]):
            edges.add((min(u, v), max(u, v)))
    return sorted(edges)


def episode(folder, out):
    p, v = source.case()
    y = obs.read(folder / "first.csv")
    ans = obs.solve(y)
    # Only the three port columns in first.csv have entered the fit.
    P = obs.pairings()
    i = ans["order"][0]
    q = P[i]
    angle = ans["angles"][0]
    assert np.array_equal(q, p) and abs(angle - THETA) < 1e-11
    assert ans["rank"][i] == 34 and ans["residual"][ans["order"][1]] > 0.5
    forecast = obs.march(y, ans["poly"], 160)
    g = (obs.design(q, angle, len(y) + 160)[0] @ ans["initial"][i]).reshape(-1, 3)[len(y) :]
    future = np.loadtxt(folder / "future.csv", delimiter=",", skiprows=1)
    assert np.array_equal(future[:, 0], np.arange(21, 181))
    truth = future[:, 1:]
    assert abs(forecast - truth).max() < 2.0e-10 and abs(g - truth).max() < 2.0e-10
    emit(
        out,
        "forecast",
        "tick port truth recurrence map",
        [
            [t + 21, j, truth[t, j], forecast[t, j], g[t, j]]
            for t in range(160)
            for j in range(3)
        ],
    )
    emit(
        out,
        "turn",
        "pairing degrees radians root_radial_drift condition rank min_energy actual_energy "
        "recurrence_max map_max recurrence_rmse map_rmse",
        [
            [
                obs.label(q),
                np.rad2deg(angle),
                angle,
                ans["drift"],
                ans["condition"],
                ans["rank"][i],
                np.sum(ans["initial"][i] ** 2),
                sum(v * v) / 10000,
                abs(forecast - truth).max(),
                abs(g - truth).max(),
                np.mean((forecast - truth) ** 2) ** 0.5,
                np.mean((g - truth) ** 2) ** 0.5,
            ]
        ],
    )
    emit(
        out,
        "roots",
        "index coefficient phase_if_first_nine",
        [[k, c, ans["angles"][k] if k < 9 else ""] for k, c in enumerate(ans["poly"])],
    )
    emit(
        out,
        "map_fits",
        "pairing rank residual minimum_energy",
        [
            [
                obs.label(P[j]),
                ans["rank"][j],
                ans["residual"][j],
                np.sum(ans["initial"][j] ** 2),
            ]
            for j in range(720)
        ],
    )
    # The following conditioning study fixes the angle at its true value.
    rows = []
    imposter = []
    for t in (12, 13, 16, 21, 24, 36, 48, 72):
        part = np.vstack([y, truth])[:t]
        err, d, z = obs.fits(P, THETA, part)
        j = err.argsort()[1]
        other = (obs.design(P[j], THETA, t)[0] @ z[j]).reshape(-1, 3)
        assert err.argsort()[0] == i
        rows.append(
            [
                t,
                obs.label(P[j]),
                err[j],
                err[j] / 2,
                np.max(abs(other - part)) / 2,
                np.sum(z[j] ** 2),
            ]
        )
        if t == 12:
            for step in range(12):
                for channel in range(3):
                    a, b = part[step, channel], other[step, channel]
                    imposter.append([step, channel, a, b, (a + b) / 2, (a - b) / 2])
    emit(
        out,
        "separation",
        "frames alternate l2_distance half_l2 midpoint_sup alternate_energy",
        rows,
    )
    emit(out, "nearby", "tick port actual alternative midpoint shift", imposter)
    # Track exchange maps rho to its inverse and reverses the rotation.
    q = np.argsort(p)
    swapped = source.local(p, v / 100)[:, ::-1, :].copy()
    # Track two is now the site coordinate. Its local partner on the
    # other track is q[x], so relabel the swapped second lane.
    swapped[:, 1] = swapped[:, 1, q]
    yneg = source.record(q, swapped.reshape(-1), -THETA, len(y))
    assert abs(yneg - y).max() < 2e-12
    # Spatially uniform waves have no information on the matching.
    flat = np.repeat([1.0, 0.25, -0.6, 0.4], 9)
    H = obs.design(P, THETA, 24)
    assert abs((H @ flat) - (H[0] @ flat)).max() < 1e-12
    return y


def equivalence(out):
    p, q = paired()
    rng = np.random.default_rng(302)
    z = rng.normal(size=36)
    yy = source.record(p, z, THETA, 150)
    zz = obs.fits(q, THETA, yy[:17])[2][0]
    other = source.record(q, zz, THETA, 150)
    assert np.max(abs(yy - other)) < 1e-11
    assert len(geometry(A)) == 13 and len(geometry(B)) == 16
    emit(
        out,
        "edges",
        "example pairing i j",
        [[label, s, *e] for label, s in [("A", A), ("B", B)] for e in geometry(s)],
    )
    emit(
        out,
        "two_states",
        "slot index first second",
        [[k % 9, k, z[k], zz[k]] for k in range(36)],
    )
    emit(
        out,
        "twins",
        "tick P0 P1 P2 largest_gap",
        [[k, *yy[k], np.max(abs(yy[k] - other[k]))] for k in range(len(yy))],
    )
    # Gaussian laws for a free wave, restricted to the common support.
    # KL divergence and Hellinger affinity do not accumulate once the
    # entire noiseless future is a function of the prefix.
    results = []
    for n in (3, 6, 9, 12, 17, 36, 72, 150):
        H = obs.design(np.array([p, q]), THETA, n)
        u, s, _ = np.linalg.svd(H[0], full_matrices=False)
        r = (s > 1e-10).sum()
        W = u[:, :r].T / s[:r, None]
        D = W @ H[1]
        w = np.linalg.eigvalsh(D @ D.T)
        assert min(w) > 0
        affinity = np.prod(np.sqrt(2 * np.sqrt(w) / (1 + w)))
        if abs(affinity - 1) < 5.0e-14:
            affinity = 1.0
        # For equal priors Pe=(1-TV)/2, 1-affinity <= TV <= sqrt(1-affinity^2).
        results.append(
            [
                n,
                r,
                0.5 * np.sum(w - 1 - np.log(w)),
                affinity,
                0.5 * (1 - np.sqrt(max(0, 1 - affinity**2))),
                affinity / 2,
            ]
        )
    assert np.ptp([z[3] for z in results[3:]]) < 1.0e-11
    emit(out, "affinity", "frames rank KL_BA affinity error_lower error_upper", results)


if __name__ == "__main__":
    episode(RAW, TAB)
    equivalence(TAB)

"""Finite passive experiments. Replicates check the observer, never feed it."""
import numpy as np
from store import read, emit, RAW, TAB
from lab import A, B, paired, THETA
import source
import listener
from rain import Screen, gamma, moments


def fit_stream(folder, out):
    y = listener.read(folder / "rain.csv")
    model = Screen()
    growth = []
    choices = []
    for n in (128, 256, 512, 1024, 2048, 4096, 8192, 16384, 32768):
        rows, score = model.estimate(y[:n], leading=720 if n in (128, 32768) else 40)
        for k, (loss, i, theta, rho, grid) in enumerate(rows[:8]):
            choices.append(
                [n, k + 1, listener.label(model.P[i]), np.rad2deg(theta), rho, loss, grid]
            )
        e, i, t, a, _ = rows[0]
        growth.append(
            [
                n,
                listener.label(model.P[i]),
                np.rad2deg(t),
                a,
                e,
                rows[1][0] - e,
                int(np.where(np.argsort(score) == 16)[0][0]) + 1,
                len(rows),
            ]
        )
    assert listener.label(model.P[i]) == A
    emit(
        out,
        "rain_fit",
        "frames pairing degrees retention loss gap true_grid_rank refined",
        growth,
    )
    emit(out, "rain_top", "frames rank pairing degrees retention loss grid_loss", choices)
    # No held-out rows enter the fits above.
    future = np.loadtxt(folder / "later.csv", delimiter=",", skiprows=1)
    assert np.array_equal(future[:, 0], np.arange(len(y), len(y) + len(future)))
    test = moments(future[:, 1:], end=36)
    fits = []
    for k, (e, i, t, a, _) in enumerate(rows[:2]):
        prediction = gamma(model.P[i], t, a, 36)[0, 1:]
        for lo, hi in [(0, 18), (18, 36), (0, 36)]:
            gap = prediction[lo:hi] - test[lo:hi]
            fits.append(
                [
                    k + 1,
                    listener.label(model.P[i]),
                    lo + 1,
                    hi,
                    gap.size,
                    np.sqrt(np.mean(gap**2)),
                    np.max(abs(gap)),
                ]
            )
    emit(out, "rain_test", "rank pairing lag_min lag_max terms rmse max_gap", fits)
    theory = gamma(paired(), THETA, 0.97, 36)[:, 1:]
    fit = gamma(model.P[rows[0][1]], rows[0][2], rows[0][3], 36)[0, 1:]
    observed = moments(y, end=36)
    emit(
        out,
        "lags",
        "lag later earlier first second observed predicted holdout",
        [
            [
                k + 1,
                i,
                j,
                *theory[:, k, i, j],
                observed[k, i, j],
                fit[k, i, j],
                test[k, i, j],
            ]
            for k in range(36)
            for i in range(3)
            for j in range(3)
        ],
    )
    return y


def exact_variance(p, n, rho, sigma=0.08, lag=12):
    """Wick contractions for the average of X_t = A_{t+lag} B_t.
    The integer n counts readings, so the mean contains n-lag products.
    """
    T = listener.dynamics(p, THETA)[0]
    H = listener.sensors()
    A = H[0]
    B = H[2] - H[1]
    v = np.array([A, B])
    d = v.copy()
    cov = np.empty((n, 2, 2))
    for j in range(n):
        cov[j] = d @ v.T
        d = (rho * d) @ T
    cov[0] += sigma**2 * np.diag([1.0, 2.0])
    m = n - lag
    t = np.arange(m)
    h = t - lag
    reverse = np.where(h >= 0, cov[h, 1, 0], cov[-h, 0, 1])
    cx = cov[t, 0, 0] * cov[t, 1, 1] + cov[t + lag, 0, 1] * reverse
    var = (m * cx[0] + 2 * ((m - t[1:]) @ cx[1:])) / m**2
    return cov[lag, 0, 1], var, cx[0] / m


def finite_pair(out, y):
    rows = []
    a, b = paired()
    x = y[12:, 0] * (y[:-12, 2] - y[:-12, 1])
    for rho in [1.0, 0.97]:
        for n in [32, 64, 128, 256, 512, 1024, 2048, 4096, 8192, 16384, 32768]:
            w = np.array([exact_variance(p, n, rho) for p in (a, b)])
            assert np.abs(w[1, 0]) < 1.0e-12 and w[0, 0] > 0.1
            threshold = w[:, 0].mean()
            bound = np.mean(w[:, 1] / (w[:, 1] + threshold**2))
            rows.append(
                [
                    rho,
                    n,
                    w[0, 0],
                    0,
                    threshold,
                    *np.sqrt(w[:, 1]),
                    *np.sqrt(w[:, 2]),
                    bound if bound < 0.5 else 0.5,
                    x[: n - 12].mean() if rho < 1 else "",
                ]
            )
    emit(
        out,
        "contrast",
        "retention frames mean_A mean_B threshold sd_A sd_B "
        "iid_A iid_B avg_error_upper observed",
        rows,
    )


def validation(out, trials=96):
    """Independent artificial skies, a separate estimator call for each prefix."""
    data = read(out, "families")
    model = Screen()
    gen = np.random.default_rng(39061)
    widths = (128, 512, 2048, 8192)
    samples = []
    for rep, q in enumerate(gen.integers(720, size=trials)):
        y = source.soaked(model.P[q], THETA, 0.97, 0.08, max(widths), 80500 + rep)
        for L in widths:
            top, loss = model.estimate(y[:L])
            _, i, t, r, _ = top[0]
            samples.append(
                [
                    rep,
                    int(q),
                    L,
                    listener.label(model.P[q]),
                    listener.label(model.P[i]),
                    int(data[q]["bath_class"] == data[i]["bath_class"]),
                    np.rad2deg(t - THETA),
                    r - 0.97,
                    int(loss[q] <= np.partition(loss, 39)[39] + 1.0e-12),
                ]
            )
    emit(
        out,
        "stream_trials",
        "trial index frames true fitted right_class delta_degrees "
        "delta_retention in_shortlist",
        samples,
    )
    summary = []
    for L in widths:
        r = np.array([row[5:] for row in samples if row[2] == L])
        summary.append(
            [
                L,
                len(r),
                int(r[:, 0].sum()),
                int(r[:, 3].sum()),
                *np.median(np.abs(r[:, 1:3]), axis=0),
                *np.quantile(np.abs(r[:, 1:3]), 0.9, axis=0),
            ]
        )
    emit(
        out,
        "stream_score",
        "frames trials right_class shortlisted median_turn "
        "median_retention p90_turn p90_retention",
        summary,
    )


def validate_variance(out, trials=512):
    """Check the finite Wick formula with direct Gaussian simulations."""
    rows = []
    gen = np.random.default_rng(4726)
    for ig, p in enumerate(paired()):
        for rho in [1.0, 0.97]:
            U = listener.dynamics(p, THETA)[0]
            C = listener.sensors()
            x = gen.normal(size=(trials, 36))
            history = np.zeros((12, trials))
            sums = np.zeros(trials)
            for t in range(4096):
                y = x @ C.T + 0.08 * gen.normal(size=(trials, 3))
                sums += y[:, 0] * history[t % 12]
                history[t % 12] = y[:, 2] - y[:, 1]
                k = t + 1
                if k in (128, 512, 2048, 4096):
                    s = sums / (k - 12)
                    mu, var, _ = exact_variance(p, k, rho)
                    threshold = exact_variance(paired()[0], k, rho)[0] / 2
                    err = np.sum(s <= threshold) if ig == 0 else np.sum(s > threshold)
                    assert abs(s.mean() - mu) < 5 * np.sqrt(var / trials)
                    assert 0.65 < s.var(ddof=1) / var < 1.4
                    rows.append(
                        [
                            ig,
                            rho,
                            k,
                            trials,
                            mu,
                            s.mean(),
                            np.sqrt(var),
                            s.std(ddof=1),
                            int(err),
                        ]
                    )
                x = rho * (x @ U.T)
                if rho < 1:
                    x += np.sqrt(1 - rho * rho) * gen.normal(size=x.shape)
    emit(
        out,
        "contrast_trials",
        "map retention frames trials theory_mean mean theory_sd sd errors",
        rows,
    )


def produce(folder, out):
    y = fit_stream(folder, out)
    finite_pair(out, y)
    validate_variance(out)
    validation(out)


if __name__ == "__main__":
    produce(RAW, TAB)

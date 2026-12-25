"""BOSS DR12. Stress tests, conditional prediction and local uncertainty checks.

The tests operate on the published pre-reconstruction multipoles. Fits
use sky.Region, one redshift slice at a time. Artificial Gaussian draws
here are independent diagnostics, not new observations or mock catalogues.
"""
import numpy as np
from scipy.linalg import solve
from store import TAB, emit
from sky import Region, KEYS, LOW, HIGH, START


def summary(region, v, run):
    s = np.sqrt(v.cov.diagonal())
    r = region
    a, g, F, bn, bs, d, nn, ns, t, c = v.x
    corr = v.cov[1, 2] / (s[1] * s[2]) if s[1] * s[2] else ""
    active = (
        " ".join(KEYS[j] for j in v.active if min(v.x[j] - LOW[j], HIGH[j] - v.x[j]) < 1e-5)
        or "-"
    )
    dlog = np.array([0, 0, 1 / bn, -F / bn**2, 0, 0, 0, 0, 0, 0])
    return [
        r.z,
        run,
        r.lo / 100,
        r.hi / 100,
        len(r.y),
        v.df,
        v.chi,
        r.fid,
        g * r.fid,
        s[1] * r.fid,
        F,
        s[2],
        corr,
        a * g ** (1 / 3),
        a * g ** (-2 / 3),
        F / bn,
        np.sqrt(dlog @ v.cov @ dlog),
        active,
        *v.x,
        *s,
    ]


def stability(sl, res):
    base = Region(sl)
    alt = Region(sl, nmu=48)
    x = res.x.copy()
    val, J = base.predict(x, jac=True)
    eps = 2.0e-6
    jac = np.stack(
        [
            (base.predict(x + u) - base.predict(x - u)) / (2 * eps)
            for u in eps * np.eye(len(x))
        ],
        axis=1,
    )
    err = np.linalg.norm(base.B @ (J - jac), axis=0) / np.linalg.norm(base.B @ J, axis=0)
    quadrature = abs(base.B @ (val - alt.predict(x))).max()
    assert max(err) < 1.0e-6 and quadrature < 2.0e-4
    # Find local minima by re-running with 15 disparate (a,g) starts.
    records = []
    for a in (0.86, 0.95, 1.0, 1.05, 1.14):
        for g in (0.84, 1.0, 1.16):
            y = START.copy()
            y[:2] = a, g
            ans = base.fit(initial=y)
            records.append([base.z, a, g, ans.chi, *ans.x[:3], max(err), quadrature])
    assert min(t[3] for t in records) > res.chi - 1.0e-6
    return records


def holdout(sl):
    r = Region(sl)
    train = Region(sl, ells=(0, 2))
    ids = np.arange(60).reshape(2, 3, 10)
    T = ids[:, :2, :].ravel()
    H = ids[:, 2, :].ravel()
    assert np.array_equal(r.y[T], train.y)
    assert np.array_equal(r.C[np.ix_(T, T)], train.C)
    val = train.fit()
    mu, J = r.predict(val.x, True)
    assert abs(train.B @ (mu[T] - val.pred)).max() < 1.0e-8
    # Unscaled covariance for conditioning, local parameter error from
    # the fit including the training-vector Hartlap correction.
    K = solve(train.C, r.C[np.ix_(T, H)], assume_a="pos").T
    S = r.C[np.ix_(H, H)] - K @ r.C[np.ix_(T, H)]
    pred = mu[H] + K @ (r.y[T] - mu[T])
    Jc = J[H] - K @ J[T]
    V = S + Jc @ val.cov @ Jc.T
    for M in (S, V):
        np.linalg.cholesky(M)
    delta = r.y[H] - pred
    quad = lambda M: delta @ solve(M, delta, assume_a="pos")
    score = [
        r.z,
        len(T),
        len(H),
        val.chi,
        val.df,
        r.fid * val.x[1],
        val.x[2],
        quad(S),
        quad(V),
        max(abs(delta) / np.sqrt(V.diagonal())),
        int(np.sum(abs(delta) < np.sqrt(V.diagonal()))),
    ]
    rows = [
        [
            r.z,
            r.tags[i // 10],
            0.025 + 0.010 * (i % 10),
            r.y[h],
            mu[h],
            pred[i],
            S[i, i] ** 0.5,
            V[i, i] ** 0.5,
        ]
        for i, h in enumerate(H)
    ]
    return score, rows


def draws(r, v, trials):
    gen = np.random.default_rng(6427 + r.slice_id)
    rows = []
    for trial in range(trials):
        fake = v.pred + r.L @ gen.standard_normal(len(v.pred))
        f = r.fit(y=fake, initial=v.x)
        rows.append(
            [
                r.z,
                trial,
                f.chi,
                r.fid * f.x[1],
                f.x[2],
                f.x[0],
                f.x[5],
                int(f.x[5] < 1.0e-5),
            ]
        )
    q = np.array(rows)
    cols = q[:, 3:5]
    hit = np.mean(
        abs(cols - [r.fid * v.x[1], v.x[2]]) < np.sqrt(v.cov.diagonal()[1:3]) * [r.fid, 1],
        axis=0,
    )
    score = [
        r.z,
        trials,
        int(q[:, -1].sum()),
        *np.mean(cols, axis=0),
        *np.std(cols, axis=0, ddof=1),
        np.corrcoef(cols.T)[0, 1],
        *hit,
        *np.quantile(cols, [0.16, 0.84], axis=0).ravel(),
    ]
    return score, rows


def profile(r, v):
    rows = []
    for j in (1, 2):
        delta = np.sqrt(v.cov[j, j])
        for k in range(-16, 17):
            u = v.x[j] + k * 0.25 * delta
            assert LOW[j] < u < HIGH[j]
            # Refit the other seven parameters. Restart at the unconstrained fit.
            w = r.fit(initial=v.x, fix={KEYS[j]: u})
            assert w.chi > v.chi - 1.0e-6
            rows.append(
                [r.z, KEYS[j], k / 4, w.x[1] * r.fid, w.x[2], w.chi - v.chi, w.x[0], w.x[5]]
            )
    return rows


def produce(out=TAB, trials=256):
    fits = []
    params = []
    cov = []
    pred = []
    starts = []
    pp = []
    ppv = []
    sim = []
    summary_sim = []
    prof = []
    for sl in (1, 3):
        r = Region(sl)
        v = r.fit()
        fits.append(summary(r, v, "base"))
        starts.extend(stability(sl, v))
        cov.extend(
            [[r.z, KEYS[i], KEYS[j], v.cov[i, j]] for i in v.active for j in v.active]
        )
        for k, tag in enumerate(r.tags):
            for j in range(r.ncap):
                i = k * r.ncap + j
                pred.append(
                    [
                        r.z,
                        tag,
                        2 * (j // 10),
                        0.025 + 0.01 * (j % 10),
                        r.y[i],
                        v.pred[i],
                        r.C[i, i] ** 0.5,
                        (r.y[i] - v.pred[i]) / r.C[i, i] ** 0.5,
                    ]
                )
        for run, kw, fit in [
            ("short", dict(hi=10), {}),
            ("extended", dict(hi=15), {}),
            ("lower_cut", dict(lo=3), {}),
            ("diagonal", dict(diagonal=True), {}),
            ("no_damping", {}, dict(fix={"d": 0.0})),
            ("tilted", {}, dict(flex=True)),
            ("fixed_g", {}, dict(fix={"g": 1.0})),
            ("zero_F", {}, dict(fix={"F": 0.0})),
            ("no_p4", dict(ells=(0, 2)), {}),
            ("nmu48", dict(nmu=48), {}),
        ]:
            obj = Region(sl, **kw)
            best = min([obj.fit(**fit), obj.fit(**fit, initial=v.x)], key=lambda a: a.chi)
            fits.append(summary(obj, best, run))
        a, b = holdout(sl)
        pp.append(a)
        ppv.extend(b)
        prof.extend(profile(r, v))
        d, e = draws(r, v, trials)
        summary_sim.append(d)
        sim.extend(e)
        print("z", r.z, "P4 conditional scores", a, "draws", d, flush=True)
    emit(
        out,
        "survey_fits",
        "z run kmin kmax data df chi fid AP sd_AP growth sd_growth corr aperp apar beta "
        "sd_beta bound " + " ".join(KEYS) + " " + " ".join("sd_" + k for k in KEYS),
        fits,
    )
    emit(out, "survey_cov", "z first second covariance", cov)
    emit(out, "survey_pred", "z tag ell k power model sigma marginal_residual", pred)
    emit(out, "survey_starts", "z a0 g0 chi alpha g F derivative quadrature", starts)
    emit(
        out,
        "p4",
        "z train test chi_train df_train AP growth quad_S quad_V max_z within_one",
        pp,
    )
    emit(
        out,
        "p4_points",
        "z tag k measured unconditional conditional sd_fixed sd_predict",
        ppv,
    )
    emit(out, "survey_draws", "z trial chi AP growth alpha damping on_floor", sim)
    emit(
        out,
        "survey_scatter",
        "z trials floor mean_AP mean_F sd_AP sd_F corr inside_AP inside_F AP16 F16 AP84 F84",
        summary_sim,
    )
    emit(out, "profiles", "z vary offset AP growth delta_chi alpha damping", prof)


if __name__ == "__main__":
    produce()

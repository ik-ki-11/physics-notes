"""One-sided kinematic inequalities in the native DESI Gaussian summary model."""
from itertools import combinations

import numpy as np
from scipy.optimize import brentq, nnls
from scipy.stats import norm, chi2, beta
from scipy.linalg import null_space

from observations import load, save

SEED = 20261224
NSIM = 100_000


def rows(d):
    M, H, V = map(d.index, ("DM", "DH", "DV"))
    X = np.log1p(d.z)
    eye = np.eye(len(d.z))
    j = V[0]
    # Normalize so these entries all have the same mean under coasting in flat space.
    v = eye[j] * ((1 + d.z[j]) / (d.z[j] * X[j] ** 2)) ** (1 / 3)
    g = (1 + d.z[H, None]) * eye[H]
    return X[M], X[j], v, g, eye[M]


def fieller(a, b, C, y, cutoff):
    """Lower confidence endpoint for E[a.Y] / E[b.Y] with positive true means."""
    def score(r):
        c = a - r*b
        return (c @ y) / np.sqrt(c @ C @ c)
    assert a @ y > 0 and b @ y > 0 and abs(a @ C @ b) < 1e-14
    assert score(0) > cutoff
    end = (a @ y)/(b @ y)
    r = end if cutoff == 0 else brentq(lambda r: score(r) - cutoff, 0, end)
    return score(1.), r


def trace(d):
    x, t, v, g, _ = rows(d)
    A = np.vstack([v, g])
    z = np.expm1(np.r_[t, x])
    meas = A @ d.y
    err = np.sqrt(np.diag(A @ d.C @ A.T))
    save("clock.csv", "z statistic mean sigma", [
        (zz, "V" if not i else "g", m, e) for i, (zz, m, e) in enumerate(zip(z, meas, err))])
    pairs = list(combinations(range(len(A)), 2))
    # All six low-z V -> g comparisons and all fifteen g -> g comparisons.
    critical = norm.isf(0.05 / len(pairs))
    out = []
    for i, j in pairs:
        if i == 0:
            a, b = A[j], A[0]
        else:
            a, b = A[i], A[j]
        Z, r = fieller(a, b, d.C, d.y, critical)
        prob = norm.sf(Z)
        if i == 0:
            # If q>=Q over [0,x_j] then g_j/V <= R_j(Q), a decreasing function.
            def log_R(Q):
                f = 1 if Q == 0 else np.expm1(-Q*t)/(-Q*t)
                return Q*(t/3 - x[j-1]) - (2/3)*np.log(f)
            target = brentq(lambda Q: log_R(Q)-np.log(r), -80, 80)
        else:
            target = np.log(r) / (x[j-1]-x[i-1])
        out.append(("accel" if i == 0 else "decel", z[i], z[j], a @ d.y, b @ d.y,
                    Z, prob, min(1., prob*len(pairs)), r, np.log(r), target))
    save("pairs.csv", "test z1 z2 numerator denominator Z p_one p_bonf21 ratio_lower95 "
         "log_lower95 q_extreme_limit95", out)
    for row in out:
        if row[2] == z[3] and row[1] == z[0] or row[1] == z[3] and row[2] == z[-1]:
            print(row[0], np.round(row[1:6], 6), f"p21={row[7]:.6g}",
                  f"ratio>={row[8]:.7f}, log>={row[9]:.7f}, q limit {row[10]:.7f}")


def ordering(d, use_v):
    """Matrix from the observed vector into the interlacing necessary conditions."""
    x, t, v, g, m = rows(d)
    if use_v:
        first = [(m[0] - (x[0]-t)*g[0])/t, v, g[0]]
    else:
        first = [m[0]/x[0], g[0]]
    A = np.vstack(first + [r for i in range(1, len(x))
                          for r in ((m[i]-m[i-1])/(x[i]-x[i-1]), g[i])])
    assert np.linalg.matrix_rank(A) == len(A)
    return A


def order_test(d, use_v, nsim, rng):
    A = ordering(d, use_v)
    n = len(A)
    L = np.linalg.cholesky(A @ d.C @ A.T)
    W = np.linalg.solve(L, np.eye(n))
    # First remove the unknown constant level, then project nonnegative jumps.
    B = null_space((W @ np.ones(n))[None, :]).T
    P = B @ W
    K = P @ np.triu(np.ones((n, n)))[:, :-1]
    assert np.linalg.norm(P @ np.ones(n)) < 1e-11
    h = P @ A @ d.y
    result = []
    sim = None
    for sense, title in [(1, "no_accel"), (-1, "no_decel")]:
        steps, residual = nnls(K, sense*h)
        e = sense*h - K @ steps
        # Projection and its polar are orthogonal (KKT).
        assert np.max(e @ K) < 1e-8 and abs(e @ K @ steps) < 1e-8
        val = residual**2
        # Under either sign, the coasting curve is least favourable, giving
        # an analytic upper bound by a chi-squared tail with n-1 df.
        bound = chi2.sf(val, n-1)
        if bound >= 1e-7:
            if sim is None:
                sim = np.array([nnls(K, noise)[1]**2
                                for noise in rng.standard_normal((nsim, n-1))])
            hits = np.count_nonzero(sim >= val)
            lo = beta.ppf(.025, hits, nsim-hits+1) if hits else 0.
            hi = beta.ppf(.975, hits+1, nsim-hits) if hits < nsim else 1.
            mc = [nsim, hits, (hits+1)/(nsim+1), lo, hi]
        else:
            mc = [0, "", "", "", ""]
        result.append((n, title, val, bound, *mc))
        print(n, title, f"T={val:.6f}  p<={bound:.6g}", *mc)
    return result


def run(d):
    trace(d)
    rng = np.random.default_rng(SEED)
    res = [row for v in [False, True] for row in order_test(d, v, NSIM, rng)]
    save("order.csv", "n null T p_upper sims exceed p_mc_plus1 mc95_lo mc95_hi", res)


if __name__ == "__main__":
    run(load())

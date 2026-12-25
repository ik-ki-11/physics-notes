"""Two-epoch passive anisotropy fit. The two slices are always fit separately.

Press no cosmological model for a distance-redshift law or f(z) history into
the fit. The transfer shape, linear redshift-space ansatz and nuisance terms
are explicit modelling assumptions. Units are h/Mpc and (Mpc/h)^3.
"""
from dataclasses import dataclass
from functools import lru_cache
import numpy as np
from numpy.polynomial.legendre import leggauss, legval
from scipy.integrate import quad
from scipy.linalg import block_diag, solve_triangular
from scipy.optimize import least_squares
from scipy.interpolate import CubicSpline
from store import RAW

K = (np.arange(400) + 0.5) / 1000
BANDS = np.arange(1, 18)
Z = {1: 0.38, 3: 0.61}
KEYS = ("alpha", "g", "F", "BN", "BS", "d", "NN", "NS", "tilt", "bend")
START = np.array([1, 1, 0.46, 1.25, 1.23, 0.14, 0, 0, 0.0, 0.0])
LOW = np.array([0.75, 0.65, 0.0, 0.3, 0.3, 0.0, -25.0, -25.0, -0.6, -0.4])
HIGH = np.array([1.25, 1.35, 1.7, 3.0, 3.0, 1.0, 25.0, 25.0, 0.6, 0.4])


def fid(z):
    ez = lambda t: np.sqrt(0.31 * (1 + t) ** 3 + 0.69)
    return ez(z) * quad(lambda t: 1 / ez(t), 0, z, epsabs=1.0e-13)[0]


@lru_cache(None)
def template():
    a = np.loadtxt(RAW / "shape.csv", delimiter=",", skiprows=1)
    return CubicSpline(np.log(a[:, 0]), np.log(a[:, 1]), extrapolate=False)


@lru_cache(None)
def survey():
    with np.load(RAW / "survey.npz", allow_pickle=False) as f:
        return {k: f[k] for k in f}


def data(tag, lo, hi, ells):
    bands = np.flatnonzero((BANDS >= lo) & (BANDS < hi))
    sel = np.concatenate([bands + 17 * (l // 2) for l in ells])
    R = survey()
    W = R[tag + "_WM"][sel]
    C = R[tag + "_cov"][np.ix_(sel, sel)]
    return W, C, R[tag + "_P"][sel]


@lru_cache(None)
def angles(n):
    mu, w = leggauss(n)
    mu = (mu + 1) / 2
    mat = np.array([w * (2 * l + 1) * legval(mu, [0] * l + [1]) / 2 for l in (0, 2, 4)])
    return mu**2, mat


def spectra(x, nmu=20, need_jac=True):
    """Analytic Jacobian, common geometry and growth, cap-specific bias/noise."""
    alpha, g, F, bn, bs, d, nn, ns, tilt, bend = x
    u, W = angles(nmu)
    q = 1 + (g * g - 1) * u
    m = g * g * u / q
    k2 = K[:, None] * np.sqrt(q) / (alpha * g ** (1 / 3))
    par2 = m * k2**2
    damp = d * 100 * par2
    logk = np.log(k2)
    t = logk - np.log(0.08)
    P = template()
    shape = np.exp(P(logk) - 3 * np.log(alpha) - damp + tilt * t + bend * t * t)
    if need_jac:
        slope = P(logk, 1) + tilt + 2 * bend * t
        da = (-3 - slope + 2 * damp) / alpha
        dg = ((m - 1 / 3) * slope - 4 * damp / 3) / g

    def project(a):
        return (W @ a.T).ravel()

    for j, (b, N) in enumerate(((bn, nn), (bs, ns))):
        v = b + F * m
        y = shape * v * v
        vec = project(y)
        vec[:400] += 1000 * N
        if not need_jac:
            yield vec, None
            continue
        J = np.zeros((1200, len(x)))
        dy = 2 * shape * v
        J[:, 0] = project(y * da)
        J[:, 1] = project(y * dg + dy * F * 2 * m * (1 - m) / g)
        J[:, 2] = project(dy * m)
        J[:, 3 + j] = project(dy)
        J[:, 5] = project(-100 * par2 * y)
        J[:400, 6 + j] = 1000.0
        J[:, 8] = project(y * t)
        J[:, 9] = project(y * t * t)
        yield vec, J


@dataclass
class Result:
    x: np.ndarray
    chi: float
    df: int
    cov: np.ndarray
    pred: np.ndarray
    J: np.ndarray
    active: np.ndarray
    steps: int


class Region:
    """Whiten each cap with its own marginal covariance, then concatenate."""

    def __init__(self, slice_id, lo=2, hi=12, ells=(0, 2, 4), nmu=20, diagonal=False):
        self.slice_id = slice_id
        self.z = Z[slice_id]
        self.fid = fid(self.z)
        self.nmu = nmu
        self.lo, self.hi, self.ells = lo, hi, ells
        self.tags = [c + "_z" + str(slice_id) for c in ("NGC", "SGC")]
        (W, C, y) = zip(*(data(tag, lo, hi, ells) for tag in self.tags))
        self.W = W
        self.y = np.concatenate(y)
        self.ncap = len(y[0])
        self.C = block_diag(*C)
        if diagonal:
            self.C = np.diag(np.diag(self.C))
        self.L = np.linalg.cholesky(self.C)
        self.B = solve_triangular(self.L, np.eye(len(self.y)), lower=True)
        # A Hartlap factor for the dimension used in one cap.
        self.hartlap = (2048 - self.ncap - 2) / 2047
        self.B *= np.sqrt(self.hartlap)
        self.WB = [
            self.B[i * self.ncap : (i + 1) * self.ncap, i * self.ncap : (i + 1) * self.ncap]
            @ w
            for i, w in enumerate(W)
        ]

    def predict(self, x, jac=False, whiten=False):
        vv = []
        jj = []
        for w, (a, b) in zip(self.WB if whiten else self.W, spectra(x, self.nmu, jac)):
            vv.append(w @ a)
            if jac:
                jj.append(w @ b)
        return (np.concatenate(vv), np.vstack(jj)) if jac else np.concatenate(vv)

    def fit(self, y=None, initial=None, fix=None, flex=False):
        obs = self.B @ (self.y if y is None else y)
        x = START.copy() if initial is None else np.copy(initial).astype(float)
        fixed = {} if flex else {"tilt": 0.0, "bend": 0.0}
        fixed.update(fix or {})
        for k, v in fixed.items():
            x[KEYS.index(k)] = v
        active = np.asarray([i for i, k in enumerate(KEYS) if k not in fixed])
        prev = None

        def evaluate(u):
            nonlocal prev
            if prev is None or not np.array_equal(u, prev[0]):
                x[active] = u
                val, J = self.predict(x, True, True)
                prev = (u.copy(), val - obs, J[:, active])
            return prev

        sol = least_squares(
            lambda u: evaluate(u)[1],
            x[active],
            jac=lambda u: evaluate(u)[2],
            bounds=(LOW[active], HIGH[active]),
            max_nfev=160,
            x_scale="jac",
            ftol=2.0e-10,
            xtol=2.0e-10,
            gtol=1.0e-9,
        )
        if not sol.success:
            raise ValueError(sol.message)
        x[active] = sol.x
        pred, J = self.predict(x, True)
        cov = np.zeros((len(x), len(x)))
        cov[np.ix_(active, active)] = np.linalg.inv(sol.jac.T @ sol.jac)
        return Result(
            x, float(2 * sol.cost), len(obs) - len(active), cov, pred, J, active, sol.nfev
        )


if __name__ == "__main__":
    for sl in (1, 3):
        for hi in (10, 12, 15):
            R = Region(sl, hi=hi)
            res = R.fit()
            print("z, F_AP fid", R.z, R.fid, hi, "params", np.round(res.x[:8], 5))
            print(
                "se",
                np.round(np.sqrt(res.cov.diagonal())[:8], 4),
                "chi2",
                res.chi,
                res.df,
                "n",
                res.steps,
            )

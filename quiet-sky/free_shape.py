"""Release the calibrated spectrum and its amplitude.

Only the four survey products, fiducial geometry and the angular model
are needed. This estimator never reads the CAMB template or a fit to it.
The log spectrum is a cubic spline in log k with fixed tail slopes.
The arbitrary transverse length scale and north bias are set to 1.
"""
from functools import lru_cache
import numpy as np
from scipy.interpolate import CubicSpline
from scipy.optimize import least_squares
from sky import Region, K, angles
from store import TAB, emit


@lru_cache(None)
def basis(knots):
    x = np.log(knots)
    n = len(x)
    eye = np.eye(n + 1)
    # Last coordinate is a fixed 1, supplying the clamped tail derivatives.
    return CubicSpline(x, eye[:n], bc_type=((1, eye[-1]), (1, -2 * eye[-1])))


def evaluate(knots, logk):
    lo, hi = np.log([knots[0], knots[-1]])
    spline = basis(knots)
    k = np.clip(logk, lo, hi)
    mat = spline(k)
    mat[..., -1] += np.minimum(logk - lo, 0) - 2 * np.maximum(logk - hi, 0)
    return mat, spline(k, 1)


class Flexible:
    def __init__(self, sl, n=8, tail=(0.015, 0.155), nmu=20, noise=25.0):
        self.r = Region(sl, nmu=nmu)
        self.knots = tuple(np.linspace(*tail, n))
        # g, beta_n, b_s/b_n, damping, residual north/south Poisson powers,
        # and n log values for the north transverse clustering spectrum.
        self.x0 = np.r_[
            1.0, 0.33, 1.0, 0.10, 0.0, 0.0, np.log(32000 * (0.06 / np.array(self.knots)))
        ]
        self.lo = np.r_[0.65, 0.0, 0.5, 0.0, -noise, -noise, np.full(n, np.log(200.0))]
        self.hi = np.r_[1.35, 1.5, 1.5, 1.0, noise, noise, np.full(n, np.log(300000.0))]

    def predict(self, x):
        g, beta, ratio, d, n1, n2 = x[:6]
        u, W = angles(self.r.nmu)
        q = 1 + (g * g - 1) * u
        m = g * g * u / q
        k2 = K[:, None] * np.sqrt(q)
        damp = 100 * K[:, None] ** 2 * u
        M, slope = evaluate(self.knots, np.log(k2))
        coeff = np.r_[x[6:], 1.0]
        shape = np.exp(M @ coeff - d * damp)
        dlog = (slope @ coeff) * m / g

        def project(a):
            return (W @ a.T).ravel()

        pred = []
        jac = []
        for j, (b, N) in enumerate(((1.0, n1), (ratio, n2))):
            v = b + beta * m
            y = shape * v * v
            vec = project(y)
            vec[:400] += 1000 * N
            J = np.zeros((1200, len(x)))
            dy = 2 * shape * v
            J[:, 0] = project(y * dlog + dy * beta * 2 * m * (1 - m) / g)
            J[:, 1] = project(dy * m)
            if j == 1:
                J[:, 2] = project(dy)
            J[:, 3] = -project(y * damp)
            J[:400, 4 + j] = 1000
            J[:, 6:] = np.einsum("kuv,lu->lkv", M[:, :, :-1] * y[:, :, None], W).reshape(
                1200, -1
            )
            pred.append(self.r.WB[j] @ vec)
            jac.append(self.r.WB[j] @ J)
        return np.concatenate(pred), np.vstack(jac)

    def fit(self, init=None, fix=None):
        x = self.x0.copy() if init is None else init.copy()
        obs = self.r.B @ self.r.y
        free = np.ones(len(x), bool)
        for k, w in (fix or {}).items():
            free[k] = False
            x[k] = w
        prev = None

        def evaluate_u(u):
            nonlocal prev
            if prev is None or not np.array_equal(prev[0], u):
                x[free] = u
                a, b = self.predict(x)
                prev = (u.copy(), a - obs, b[:, free])
            return prev

        sol = least_squares(
            lambda u: evaluate_u(u)[1],
            x[free],
            jac=lambda u: evaluate_u(u)[2],
            bounds=(self.lo[free], self.hi[free]),
            max_nfev=350,
            x_scale="jac",
            ftol=1.0e-9,
            xtol=1.0e-10,
            gtol=1.0e-9,
        )
        x[free] = sol.x
        cov = np.zeros((len(x), len(x)))
        cov[np.ix_(free, free)] = np.linalg.inv(sol.jac.T @ sol.jac)
        active = np.flatnonzero(free & (np.minimum(x - self.lo, self.hi - x) < 2.0e-5))
        if not sol.success:
            raise ValueError(sol.message)
        return 2 * sol.cost, x, cov, active, sol.nfev

    def starts(self, fix=None, gs=(0.74, 0.87, 1.0, 1.13, 1.26)):
        result = []
        for g in gs:
            x = self.x0.copy()
            x[0] = g
            result.append((g, *self.fit(x, fix)))
        return sorted(result, key=lambda v: v[1])


def produce(out=TAB):
    rows = []
    starts = []
    knots = []
    profiles = []
    for sl in (1, 3):
        for n, version, tails, noise in [
            (6, "main", (0.015, 0.155), 25.0),
            (8, "dense", (0.015, 0.155), 25.0),
            (10, "denser", (0.015, 0.155), 25.0),
            (12, "densest", (0.015, 0.155), 25.0),
            (6, "compact", (0.019, 0.129), 3.0),
            (12, "compact12", (0.019, 0.129), 3.0),
        ]:
            method = Flexible(sl, n, tails, noise=noise)
            obs = method.r
            t = method.starts()
            _, chi, x, C, a, k = t[0]
            for g, score, y, _, _, steps in t:
                starts.append([obs.z, version, g, score, obs.fid * y[0], y[1], steps])
            for j, (q, l) in enumerate(zip(method.knots, x[6:])):
                knots.append([obs.z, version, j, q, np.exp(l)])
            rows.append(
                [
                    obs.z,
                    version,
                    n,
                    *tails,
                    noise,
                    60 - len(x),
                    chi,
                    obs.fid * x[0],
                    x[1],
                    *x[:1],
                    *x[2:6],
                    obs.fid * C[0, 0] ** 0.5,
                    C[1, 1] ** 0.5,
                    " ".join(str(int(j)) for j in a) or "-",
                ]
            )
            if version == "main":
                # Derivative check away from bounds. Quadrature check at best fit.
                y = method.x0
                jac = method.predict(y)[1]
                u = 2.0e-6
                fd = np.column_stack(
                    [
                        (method.predict(y + e)[0] - method.predict(y - e)[0]) / (2 * u)
                        for e in u * np.eye(len(y))
                    ]
                )
                assert (
                    np.max(np.linalg.norm(jac - fd, axis=0) / np.linalg.norm(jac, axis=0))
                    < 1.0e-6
                )
                ref = Flexible(sl, n, nmu=48)
                assert abs(method.predict(x)[0] - ref.predict(x)[0]).max() < 1.0e-4
                # Uncertainty diagnostic only. At each fixed value try the
                # best fit plus two widely separated initial conditions.
                for j, grid in [
                    (0, np.arange(13, 28) * 0.05),
                    (1, np.arange(0, 15) * 0.05),
                ]:
                    for v in grid:
                        trials = method.starts({j: v}, gs=(0.8, 1.2))
                        w, b, c, h, k = min(
                            [method.fit(x, {j: v})] + [row[1:] for row in trials],
                            key=lambda row: row[0],
                        )
                        assert w > chi - 1.0e-5
                        profiles.append(
                            [
                                obs.z,
                                ("g", "beta")[j],
                                v,
                                obs.fid * b[0],
                                b[1],
                                w - chi,
                                b[3],
                                b[4],
                                b[5],
                            ]
                        )
        print("Free shape finished for z", obs.z, flush=True)
    emit(
        out,
        "free_fits",
        "z version knots low high max_noise df chi AP beta g ratio damping NNorth NSouth "
        "curvature_AP curvature_beta bound_index",
        rows,
    )
    emit(out, "free_starts", "z version start_g chi AP beta steps", starts)
    emit(out, "free_nodes", "z version index k S", knots)
    emit(
        out,
        "free_profiles",
        "z vary value AP beta delta_chi damping NNorth NSouth",
        profiles,
    )


if __name__ == "__main__":
    produce()

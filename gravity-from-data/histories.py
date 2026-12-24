"""Expansion histories and light propagation. No matter parameters enter this module."""
from dataclasses import dataclass
from functools import lru_cache
import numpy as np
from scipy.special import exprel
from scipy.optimize import least_squares
from observations import load

X = np.log1p(2.33)


def logh(x, p, n, T):
    """Log H(x)/H(0), T=log H(X)/H(0); works for either sign and both log limits."""
    x = np.asarray(x)
    w = (x * exprel(n*x)) / (X * exprel(n*X))
    if abs(p*T) < 0.1:
        if p == 0:
            return w*T
        return np.log1p(w*np.expm1(p*T))/p
    if p > 0:
        return np.log1p(w*np.expm1(p*T))/p
    # A separately evaluated complement avoids subtractive loss near x = X.
    wbar = np.exp(n*x)*(X-x)*exprel(n*(X-x))/(X*exprel(n*X))
    return np.log(wbar + w*np.exp(p*T))/p


def b0(p, n, T):
    return T*exprel(p*T)/(X*exprel(n*X))


def slope(x, p, n, T):
    return b0(p, n, T)*np.exp(n*x - p*logh(x, p, n, T))


def distance(J, k):
    """Positive k denotes closed space. J is the dimensionless line integral."""
    if k > 0:
        return J*np.sinc(np.sqrt(k)*J/np.pi)
    if k < 0:
        return np.sinh(np.sqrt(-k)*J)/np.sqrt(-k)
    return J


@lru_cache(None)
def nodes(order):
    return np.polynomial.legendre.leggauss(order)


def los(x, theta, order=64):
    """J(x)=integral from 0 to x of exp(t)/[H(t)/H(0)] dt."""
    a, w = nodes(order)
    m = np.asarray(x)[..., None]/2
    t = m*(a+1)
    return np.sum(m*w*np.exp(t-logh(t, *theta)), axis=-1)


def predict(z, kind, theta, L=1., k=0., order=64):
    x = np.log1p(z)
    u = np.exp(-logh(x, *theta))
    d = distance(los(x, theta, order), k)
    return L*np.select([kind == "DM", kind == "DH"], [d, u], np.cbrt(z*d*d*u))


@dataclass
class Fit:
    p: float
    n: float
    T: float
    L: float
    k: float
    chi: float
    coord: np.ndarray
    rank: int

    @property
    def theta(self):
        return self.p, self.n, self.T

    @property
    def b(self):
        return b0(*self.theta)

    def __repr__(self):
        return " ".join(f"{s}={getattr(self,s):.7g}" for s in ("p","n","T","L","k","chi","b"))


class Problem:
    def __init__(self, d, sample="all", order=64):
        assert np.log1p(max(d.z)) == X and sample in ("all", "twelve", "radial", "curved")
        self.name = sample
        self.d = d.subset(d.index("DH")) if sample == "radial" else (
            d.subset(np.flatnonzero(d.kind != "DV")) if sample == "twelve" else d)
        self.curved = sample == "curved"
        self.order = order
        self.W = np.linalg.inv(np.linalg.cholesky(self.d.C))
        self.obs = self.W @ self.d.y
        self.x = np.log1p(self.d.z)
        self.has_dist = sample != "radial"
        if self.has_dist:
            a, w = nodes(order)
            self.grid = self.x[:, None]*(a+1)/2
            self.quad = self.x[:, None]*w/2*np.exp(self.grid)
            self.M = self.d.kind == "DM"
            self.R = self.d.kind == "DH"

    def project(self, pars, info=False):
        p, n, T = pars[:3]
        u = np.exp(-logh(self.x, p, n, T))
        k = 0.
        if self.has_dist:
            J = np.sum(self.quad*np.exp(-logh(self.grid, p, n, T)), axis=1)
            if self.curved:
                # Signed squared radial angle to the last point.
                k = pars[3]/J[-1]**2
            d = distance(J, k)
            v = np.select([self.M, self.R], [d, u], np.cbrt(self.d.z*d*d*u))
        else:
            v = u
        w = self.W @ v
        L = (w @ self.obs)/(w @ w)
        resid = L*w - self.obs
        if info:
            return Fit(p,n,T,L,k,resid@resid,np.array(pars),0)
        return resid

    def fit(self, p=None, n=None, pure=False, scale=50., starts=None):
        """Constrained local multistart/profile search. No probability measure on parameters."""
        if starts is None:
            starts = [[2,3,1.2,0], [0,1,1.2,0], [9,10,1.2,0], [-4,-3,1.2,0]]
        base = np.array([p or 0., n or 0., 1.2, 0.])
        mask = np.array([p is None and not pure, n is None and not pure, True, self.curved])
        if pure:
            base[:2] = 0.
        lo = np.array([-scale, -scale, .08, -9.])[mask]
        hi = np.array([scale, scale, 3., (np.pi/2)**2])[mask]

        def unpack(v):
            t = base.copy()
            t[mask] = v
            return t

        def residual(v):
            return self.project(unpack(v))

        best = None
        for start in starts:
            init = np.clip(np.array(start)[mask], lo, hi)
            opt = least_squares(residual, init, bounds=(lo,hi), x_scale="jac", ftol=5e-13,
                                xtol=1e-12, gtol=1e-10, max_nfev=1200)
            out = self.project(unpack(opt.x), True)
            out.rank = int(mask.sum()) + 1
            if opt.success and (best is None or out.chi < best.chi):
                best = out
        if best is None:
            raise RuntimeError((self.name, p, n, pure, starts))
        return best


if __name__ == "__main__":
    for sn in ("radial","twelve","all","curved"):
        t = Problem(load(), sn)
        print(sn)
        for kw in [{},{"p":2,"n":3},{"p":2},{"n":3},{"pure":True},{"p":0},{"n":0}]:
            print(kw, t.fit(**kw))

"""Single-channel line-shape model. Energies in GeV, cross sections in nb.

Reference expressions: OPAL hep-ex/0012018, Eqs. (37)-(47),
Liu, Zhang and Zhou arXiv:2405.09432, Eqs. (3),(4).
This reduced ISR model does not implement ZFITTER or S-matrix electroweak fits.
"""
from dataclasses import dataclass
from functools import lru_cache
import math
import numpy as np
from scipy.linalg import cholesky, solve_triangular
from scipy.optimize import least_squares
from scipy.special import roots_legendre, roots_hermitenorm
from common import read, column, INPUTS, matrix

ALPHA = 1/137.035999177
ME = 0.00051099895069
UNIT = 0.1973269804**2 * 1e7  # 1 GeV^-2 in nb
C = 4*math.pi/3 * ALPHA**2 * UNIT
GAMMA_TERM = (1/128.886/ALPHA)**2
LABELS = ["M", "Gamma", "r", "j"]
START = np.array([91., 2.6, .14, 0.])
LOW = np.array([89., .55, .025, -1.5])
HIGH = np.array([93., 6., .45, 1.5])
SCALES = np.array([.1,.1,.01,.1])


def pole(p):
    M, G = p[:2]
    k = np.sqrt(1+(G/M)**2)
    return M/k, G/k


def born(s, p, gamma=GAMMA_TERM):
    m, w = pole(p)
    d = s-m*m
    return C*(gamma/s + (p[2]*s+p[3]*d)/(d*d+(m*w)**2))


@lru_cache(None)
def rule(order):
    # Resolve the direct peak, the return shoulder and the continuum endpoint.
    t, a = roots_legendre(order)
    edges = np.array([0,.4,.58,.72,.81,.9,.967,.993,.999,1])
    half = np.diff(edges)/2
    y = edges[:-1,None]+(t[None,:]+1)*half[:,None]
    return y.ravel(), (a[None,:]*half[:,None]).ravel()


def kernel(E, mode="kf", order=14, xcut=.99, gamma=GAMMA_TERM):
    """Rows of a positive quadrature grid. The variable x is the lost s fraction."""
    E = np.asarray(E).reshape(-1,1)
    if mode=="bare":
        return E**2, np.ones_like(E), gamma
    y, quadrature = rule(order)
    beta = 2*ALPHA/math.pi*(2*np.log(E/ME)-1)
    x = xcut*y**(1/beta)
    dx = x/(beta*y)
    pi = math.pi
    delta = .75*beta + ALPHA/pi*(pi*pi/3-.5)
    hard = -beta*(1-x*.5)
    if mode=="kf":
        delta += beta**2*(9/32-pi*pi/12)
        hard += beta**2/8*(-4*(2-x)*np.log(x)
                    -(1+3*(1-x)**2)*np.log1p(-x)/x-6+x)
    elif mode=="soft":
        hard = 0
    elif mode!="first":
        raise ValueError(mode)
    weight = (xcut**beta*(1+delta)+dx*hard)*quadrature
    assert np.all(weight>0)
    return E**2*(1-x), weight, gamma


class Fold:
    """Average over a Gaussian beam profile and ISR once per new set of energies."""
    def __init__(self, E, spread=None, *, mode="kf", order=14, hermite=5,
                 xcut=.99, gamma=GAMMA_TERM):
        E = np.asarray(E,dtype=float)
        if spread is None or not np.any(spread):
            self.s, self.weight, self.g = kernel(E,mode,order,xcut,gamma)
        else:
            h,w = roots_hermitenorm(hermite)
            energies = E[:,None]+np.asarray(spread)[:,None]*h[None,:]
            s, k, self.g = kernel(energies.ravel(),mode,order,xcut,gamma)
            self.s = s.reshape(len(E), -1)
            self.weight = (k.reshape(len(E), -1, k.shape[1]) *
                           w[None,:,None]/np.sqrt(2*np.pi)).reshape(len(E), -1)
        self.qed = C*self.g*(self.weight/self.s).sum(1)

    def __call__(self, p):
        m,w = pole(p)
        d = self.s-m*m
        return self.qed + C*(self.weight*(p[2]*self.s+p[3]*d)/
                              (d*d+(m*w)**2)).sum(1)

    def jac(self,p):
        # Derivatives with respect to conventional LEP running-width parameters.
        M,G,r,j = p
        k = np.sqrt(1+(G/M)**2)
        m,w = M/k,G/k
        u = m*m
        v = m*w
        d = self.s-u
        f = 1/(d*d+v*v)
        z = (r*self.s+j*d)*f
        kw = self.weight*f*C
        du = (kw*(2*d*z-j)).sum(1)
        dv = (kw*(-2*v*z)).sum(1)
        a = (G/M)**2
        du_M = 2*u/M*(1+2*a)/(1+a)
        du_G = -2*u/G*a/(1+a)
        dv_M = v/M*(1+3*a)/(1+a)
        dv_G = v/G*(1-a)/(1+a)
        return np.column_stack([du*du_M+dv*dv_M, du*du_G+dv*dv_G,
                                 (kw*self.s).sum(1), (kw*d).sum(1)])


@lru_cache(None)
def opal():
    rows = read("scan", INPUTS)
    return (rows, *(column(rows,k) for k in
                    ("E","rms","measured","stat","corrected","opal_fit")))


def signed_sq(a):
    return a*abs(a)


def sub(a, idx):
    return a[np.ix_(idx,idx)]


def systematic_matrices(index):
    rows = opal()[0]
    groups = np.array([int(rows[i]["group"]) for i in index])
    spread, lumi, sel = [sub(signed_sq(matrix(n)),groups)
                         for n in (15,16,19)]
    energy = np.zeros((25,25))
    energy[:15,:15] = signed_sq(matrix(13))
    energy[15,15] = 18.**2
    late = np.array([0,1,2,3,3,3,4,5,6])
    energy[16:,16:] = sub(signed_sq(matrix(14)),late)
    energy = sub(energy,index)
    if min(index)<7:
        # Only for the optional stress test using 1990. Replace its rounded
        # energy block by one common scale mode. Do not alter 1991 onwards.
        ii = np.where(index<7)[0]
        sd = np.sqrt(np.diag(energy))[ii]
        energy[ii,:] = 0.
        energy[:,ii] = 0.
        energy[np.ix_(ii,ii)] = np.outer(sd,sd)
    return energy*1.e-6, spread*1.e-6, lumi*1.e-8, sel*1.e-8


class Experiment:
    def __init__(self, index=None, **opts):
        index = np.arange(7,25) if index is None else np.asarray(index)
        self.index = index
        _, E, rms, obs, stat, corr, reference = opal()
        self.E, self.rms, self.y, self.stat, self.corrected, self.reference = (
            item[index] for item in (E,rms,obs,stat,corr,reference))
        self.opts = opts
        self.fold = Fold(self.E,self.rms,**opts)
        self.systematic = systematic_matrices(index)
        self.statcov = np.diag(self.stat**2)

    def components(self, p):
        ve, vw, vl, vs = self.systematic
        f = self.fold(p)
        h = .0002
        slope = (Fold(self.E+h,self.rms,**self.opts)(p)-
                 Fold(self.E-h,self.rms,**self.opts)(p))/(2*h)+2*f/self.E
        change = (Fold(self.E,self.rms+h,**self.opts)(p)-
                  Fold(self.E,self.rms-h,**self.opts)(p))/(2*h)
        return dict(stat=self.statcov, energy=ve*np.outer(slope,slope),
                    spread=vw*np.outer(change,change), lumi=vl*np.outer(f,f),
                    selection=vs*np.outer(f,f))

    def response(self, statonly=False, fix=None):
        cov = self.statcov.copy()
        p = START.copy()
        for it in range(15):
            f = solve(self.fold,self.y,cov,p,fix=fix)
            new = self.statcov if statonly else sum(self.components(f.p).values())
            if np.max(abs((p-f.p)/SCALES))<2e-7:
                return solve(self.fold,self.y,new,f.p,fix=fix)
            p,cov = f.p,new
        raise RuntimeError("GLS iteration failed")


@dataclass
class Fit:
    p: np.ndarray
    value: float
    cov: np.ndarray
    pcov: np.ndarray
    delta: np.ndarray
    @property
    def errors(self):
        return np.sqrt(np.diag(self.pcov))


def solve(model, y, cov, start=START, fix=None, idx=None):
    """Fixed covariance at each step. fix maps parameter indices to exact values."""
    fix = {} if fix is None else fix
    j = [i for i in range(4) if i not in fix]
    trial = np.array(start, dtype=float)
    for k,v in fix.items():
        trial[k]=v
    if idx is None:
        idx=np.arange(len(y))
    V = sub(cov,idx)
    L = cholesky(V,lower=True)
    W = solve_triangular(L,np.eye(len(idx)),lower=True)
    def unpack(x):
        p=trial.copy()
        p[j]=x
        return p
    def fun(x):
        return W@(model(unpack(x))[idx]-y[idx])
    def jac(x):
        return W@model.jac(unpack(x))[idx][:,j]
    ans = least_squares(fun,trial[j],jac=jac,bounds=(LOW[j],HIGH[j]),
                        ftol=1.e-12,xtol=1.e-12,gtol=1.e-12,x_scale=SCALES[j])
    if not ans.success:
        raise RuntimeError(ans.message)
    pcov = np.zeros((4,4))
    pcov[np.ix_(j,j)] = np.linalg.inv(ans.jac.T@ans.jac)
    return Fit(unpack(ans.x), ans.fun@ans.fun, V, pcov, ans.fun)

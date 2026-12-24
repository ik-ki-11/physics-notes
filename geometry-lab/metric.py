"""Small metric cells for intrinsic tensor prices and a conformal three-sphere.

Radii in units of the background radius. The ray test uses no spherical
law of cosines to infer its perturbed edge lengths.
"""
import math
import numpy as np
from scipy.integrate import solve_ivp
from scipy.optimize import root


def cap_ratio(x, n=None):
    """Sharp distortion on an even regular ring, or the whole cap when n=None."""
    x = np.asarray(x, float)
    if np.any(x < 0) or np.any(x > math.pi):
        raise ValueError("Cap radius must lie in [0, pi].")
    if n is None:
        return 1/np.sinc(np.minimum(x, math.pi/2)/math.pi)
    if n < 4 or n % 2 or np.any(x > math.pi/2):
        raise ValueError("Ring requires even n>=4 and x<=pi/2.")
    t = math.sin(math.pi/n)
    return np.divide(x*t, np.arcsin(t*np.sin(x)), out=np.ones_like(x), where=x != 0)


def edge(K, r, n):
    """Space-form side with central angle 2*pi/n."""
    t = math.sin(math.pi/n)
    r = np.asarray(r, float)
    if n < 3 or np.any(r <= 0):
        raise ValueError("Need n>=3 and positive radii.")
    if K == 0:
        return 2*t*r
    k = math.sqrt(abs(K))
    if K > 0:
        if np.any(k*r > math.pi/2):
            raise ValueError("Stay inside a hemisphere.")
        return 2*np.arcsin(t*np.sin(k*r))/k
    return 2*np.arcsinh(t*np.sinh(k*r))/k


def cells(K, r):
    """Envelope costs and defects for a cross and a centered triangle."""
    r = np.asarray(r, float)
    s4, s3 = edge(K, r, 4), edge(K, r, 3)
    joint4 = np.minimum(4*r, 2*np.sqrt(2)*s4)
    joint3 = 3*np.minimum(s3, np.sqrt(3)*r)
    dp = 4*r-joint4
    dn = 3*s3-joint3
    curvature = (3*dp - 8*dn/np.sqrt(3))/r**3
    return np.stack([s4, s3, joint4, joint3, dp, dn, curvature], axis=-1)


def flux_gap(p):
    """Cut-price gap on 1 direct-sum wire, normalized by active cut mass."""
    return (1-p) + p*math.log2(3) - np.log2(1+2**p)


def tracefree_axes():
    # Anisotropic l=2 perturbation Y=dot(x, A x). Gradient vanishes at e0.
    return np.array([1., -2., 1.5, -0.5])


def launch(x, velocity, amp):
    """End of a unit affine-time geodesic of exp(-2 Psi) g_round on S^2.
    The coordinates are ambient in R^3. The plane is fixed by a reflection
    in S^3, so this is also the ambient geodesic near the pole.
    """
    def rhs(_, state):
        y, v = state[:3], state[3:]
        grad = 2*amp*y
        grad -= (y @ grad)*y
        return np.concatenate([v, -(v@v)*(y + grad) + 2*(v@grad)*v])
    sol = solve_ivp(rhs, (0., 1.), np.concatenate([x, velocity]), method="DOP853",
                    rtol=1e-13, atol=2e-15)
    if not sol.success:
        raise RuntimeError(sol.message)
    y, v = sol.y[:3, -1], sol.y[3:, -1]
    start = np.linalg.norm(velocity)*np.exp(-amp@(x*x))
    end = np.linalg.norm(v)*np.exp(-amp@(y*y))
    return y, max(abs(y@y-1), abs(y@v), abs(start-end))


def tangents(x):
    a = np.eye(3)[np.argmin(abs(x))]
    a = a - (x@a)*x
    a = a/np.linalg.norm(a)
    return np.stack([a, np.cross(x, a)])


def shoot(x, y, amp):
    """Local two-point shooting, starting from the logarithm of the round metric."""
    Tx, Ty = tangents(x), tangents(y)
    v = y - x*(x@y)
    start = (Tx@v)*np.arctan2(np.linalg.norm(v), x@y)/np.linalg.norm(v)
    def residual(a):
        z, _ = launch(x, a@Tx, amp)
        return Ty@(z-y)
    opt = root(residual, start, method="hybr", options={"xtol": 2e-11})
    z, drift = launch(x, opt.x@Tx, amp)
    err = max(drift, np.linalg.norm(z-y))
    if err > 2e-11:
        raise RuntimeError(f"Shooting failed, {err} ({opt.message}).")
    return np.linalg.norm(opt.x)*np.exp(-amp@(x*x)), err


def cross_ray(amp, r):
    """Use exchange of ray signs, not exchange of the two unequal axes."""
    x = np.array([1., 0., 0.])
    q, err1 = launch(x, np.array([0., r*np.exp(amp[0]), 0.]), amp)
    s, err2 = launch(x, np.array([0., 0., r*np.exp(amp[0])]), amp)
    side, err3 = shoot(q, s, amp)
    target = np.exp(2*amp[0]) * (1+2*(amp[1]+amp[2]-2*amp[0]))
    joint = min(4*r, 2*math.sqrt(2)*side)
    estimate = 3*(4*r-joint)/r**3
    return target, estimate, side, max(err1, err2, err3)


def reconstruct(eps, r, axes=None):
    """Exact scalar curvature at e0 versus three two-wire measurements."""
    if axes is None:
        axes = tracefree_axes()
    if abs(sum(axes)) > 1e-12:
        raise ValueError("Need a traceless diagonal quadrupole.")
    amp = np.asarray(axes)*eps
    out = np.array([cross_ray(amp[[0, i, j]], r) for i,j in ((1,2), (2,3), (3,1))])
    exact = np.exp(2*amp[0])*(6-32*amp[0])
    return exact, 2*np.sum(out[:, 1]), out

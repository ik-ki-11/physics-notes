"""Divergence-free vector and transverse-traceless metric contributions.

Use the unit 3-sphere, scalar field energy lambda_j, and the scaling in gravity.py.
All components are traces over the output degeneracy, including both handednesses.
"""
import math
import numpy as np
import gravity as g


def rules(i, j, ell, s):
    return (abs(i-j)+s <= ell) & (ell <= i+j-s) & ((i+j-ell-s) % 2 == 0)


def links(i, j, t):
    """Summed spin matrix elements between total spins t-1 and t, t>0."""
    return (((i+j+2)*0.5)**2-t*t) * (t*t-((i-j)*0.5)**2)/(4*t)


def angular(i, j, ell, s):
    """Raw squared angular overlap, summed over both inputs and all outputs.
    s=1: vector projection of Y_i grad Y_j
    s=2: TT projection of grad Y_i grad Y_j
    """
    if s not in (1, 2) or np.any(np.asarray(ell) < s):
        raise ValueError("Invalid spin or harmonic index.")
    i, j = np.asarray(i, float), np.asarray(j, float)
    t = (ell+s)/2
    a = 8*(i+1)*(j+1)*links(i, j, t)
    if s == 2:
        a *= 4*links(i, j, t-1)/(2*t-1)
    return np.where(rules(i, j, ell, s), a, 0.)


def line(i, j, ell, s, mu, sign):
    """Raw coefficients C,T,B per squared angular overlap. TT amplitude is
    4/(sqrt(u*v)*(L-nu^2)). Vector shift uses zero free fluid vorticity.
    """
    if sign not in (1, -1) or mu < 1 or s not in (1, 2):
        raise ValueError("Invalid parameters.")
    L, d, _ = g.spectrum(ell)
    u, v = g.shell(i, mu), g.shell(j, mu)
    delta = (np.asarray(i, float)-j)*(np.asarray(i, float)+j+2)/(u+v)
    nu, other = (delta, u+v) if sign == 1 else (u+v, delta)
    if s == 1:
        T = -2 * other**2/(d*u*v)
        return nu, np.stack([np.zeros_like(T), T, T], -1)
    if np.any(np.abs(L-nu**2) < 1e-12):
        raise ArithmeticError("A TT wave denominator vanished. Check the triangle rules.")
    factor = -4/(u*v*(L-nu**2)**2)
    return nu, np.stack([L*factor, nu**2*factor, nu**2*factor], -1)


def states(k, ell, s):
    return np.arange(abs(k-ell)+s if k >= s and ell >= s else 1,
                     k+ell-s+1 if k >= s and ell >= s else 1, 2)


def transitions(k, ell, s, mu, sign=1):
    j = states(k, ell, s)
    nu, a = line(k, j, ell, s, mu, sign)
    w = angular(k, j, ell, s)/(k+1)**2
    return j, nu, a*w[:, None]


def zero(ell, k, mu, s):
    if not rules(k, k, ell, s):
        return np.zeros(3)
    _, a = line(k, k, ell, s, mu, 1)
    return a*angular(k, k, ell, s)/(k+1)**2


def total_zero(k, mu, N=1, cat_cos=None):
    """Separated scalar, vector and tensor rows. ell=0,1 always excluded."""
    result = [g.zero_band(k, mu, N, cat_cos)]
    for s in (1, 2):
        result.append(N*sum((zero(l, k, mu, s) for l in range(2, 2*k+1)), np.zeros(3)))
    return np.stack(result)


def components(ell, k, mu, widths, s, cutoff=None):
    """Number transitions, stimulated pairs, and vacuum pairs. One zonal quantum."""
    widths = np.atleast_1d(widths)
    low = float(np.min(widths))
    if low <= 0 or mu < 1 or s not in (1, 2):
        raise ValueError("Invalid filter, mass or sector.")
    if cutoff is None:
        cutoff = math.ceil(max(8/low, mu, ell))
    bound = g.tail_bound(ell, mu, low, cutoff)
    def filtered(nu, a):
        return np.exp(-np.square(widths[:, None]*nu)) @ a
    parts = [filtered(*transitions(k, ell, s, mu, sign)[1:]) for sign in (1, -1)]
    vac = np.zeros_like(parts[0])
    for shift in range((ell-s) % 2, ell-s+1, 2):
        i = np.arange((ell+s-shift)//2, cutoff+1, dtype=float)
        j = i+shift
        nu, val = line(i, j, ell, s, mu, -1)
        w = angular(i, j, ell, s) * (1. if shift else .5)
        vac += filtered(nu, val*w[:, None])
    return np.stack(parts + [vac]), bound


def band(ell, k, mu, widths):
    """Returns [S,V,T] x [number,stimulated,vacuum] x [tau] x [C,T,B]."""
    scalars, _ = g.components(ell, k, mu, widths)
    return np.stack([g.geometry(ell, scalars)] +
                    [components(ell, k, mu, widths, s)[0] for s in (1, 2)])


def diagnostics(rows):
    """Convert any (...,3) stack of C,T,B to 16 pi G R^2 / zeta^2 times
    (energy density, isotropic pressure diagnostic, active combination).
    """
    C, T, B = np.moveaxis(np.asarray(rows), -1, 0)
    rho, active = -C-T, -4*B
    return np.stack([rho, (active-rho)/3, active], -1)

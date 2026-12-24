"""Finite cross, averaged over orientations on a unit three-sphere.

The transfer is linear in a scalar metric perturbation. It is a filter of
the measured geometry. It never enters the Einstein equations as a source.
"""
import math

import numpy as np
from scipy.integrate import quad, solve_ivp
from scipy.optimize import brentq, newton
from scipy.special import eval_chebyu, eval_gegenbauer, roots_legendre

import metric as mt

# Sign change enclosed independently in certificate.py.
BLIND = 1.376689376359502


def transfer(ell, radius, order=64):
    """Signed amplitude ratio for the rotationally averaged, calibrated cross.

    Quadrature for low degrees, including all the k=4 stationary outputs.
    r=0 and r=pi/2 denote limits. Degree one has zero scalar curvature
    response so there is no ratio. This routine is not a high-ell solver.
    """
    if not isinstance(ell, (int, np.integer)) or not 0 <= ell <= 32 or ell == 1:
        raise ValueError("Use degree 0 or 2 through 32.")
    r = np.asarray(radius, float)
    if np.any(~np.isfinite(r)) or np.any((r < 0) | (r > math.pi/2)):
        raise ValueError("Radius outside the closed hemisphere.")
    L = ell*(ell+2)
    # Suppress the leading cancellation only at very small radii.
    small = r < 0.0002
    t = np.where(small, 0.3, r)
    c = np.cos(t)
    s = 2*np.arcsin(np.sin(t)/math.sqrt(2))
    ds = 2*c/np.sqrt(1+c*c)
    x, w = roots_legendre(order)
    def zonal(v):
        return eval_chebyu(ell, v)/(ell+1)
    radial = t/2*(zonal(np.cos(t[..., None]*x))@w)
    side = s/2*(zonal((c/np.cos(s/2))[..., None]*np.cos(s[..., None]*x/2))@w)
    result = 3*(side-ds*radial)/((L-3)*(t*ds-s))
    return np.where(small, 1-L*r*r/25, result)


def quadrupole(radius):
    """Closed quadrupole formula used as a second check of the integrals."""
    r = np.asarray(radius, float)
    if np.any(r <= 0) or np.any(r > np.pi/2):
        raise ValueError("Need 0 < r <= pi/2.")
    c = np.cos(r)
    s = mt.edge(1., r, 4)
    ds = 2*c/np.sqrt(1+c*c)
    return (2*s*np.sin(r)**2/((1+c*c)*(s-r*ds))-1)/5


def calibrated(ell, radius, eps):
    """Direct, nonlinear geodesic calculation for a zonal conformal metric.

    The metric on a great 2-sphere is exp(-2 eps Z(t)) times the unit
    round metric in polar coordinates t, phi. Endpoints are fixed at
    polar angle radius and differ by pi/2 in longitude. Shoot from the
    symmetry midpoint. The affine arc length is accumulated independently.
    """
    if not 0.1 <= radius <= 1.5 or abs(eps) > .001 or ell not in (2,4,6,8):
        raise ValueError("Use the small-amplitude test domain.")
    def potential(t):
        return eps*eval_chebyu(ell, math.cos(t))/(ell+1)
    def polar(_, params):
        t, v, _length = params
        sn, cs = math.sin(t), math.cos(t)
        dP = -2*eps*sn*eval_gegenbauer(ell-1, 2, cs)/(ell+1)
        return (v, sn*cs+2*cs/sn*v*v-dP*(sn*sn+v*v),
                math.exp(-potential(t))*math.hypot(sn,v))
    def trace(t0):
        path = solve_ivp(polar,(0.,math.pi/4),(t0,0.,0.),method="DOP853",
                         atol=2e-15,rtol=8e-14)
        if not path.success:
            raise ArithmeticError(path.message)
        return path.y[:, -1]
    start = math.atan(math.tan(radius)/math.sqrt(2))
    t0 = newton(lambda t: trace(t)[0]-radius, start, tol=1e-12)
    end, _, half = trace(t0)
    if abs(end-radius) > 5e-12:
        raise ArithmeticError("Side endpoint residual.")
    rho = quad(lambda t: math.exp(-potential(t)), 0., radius,
               epsabs=3e-14,epsrel=3e-14)[0]
    side = 2*half
    if not side < math.sqrt(2)*rho:
        raise ArithmeticError("The active constraint has changed.")
    # For the zonal test the four sides are equal exactly.
    joint = 2*math.sqrt(2)*side
    upper = min(1.6, (math.pi/(2*rho))**2*(1-1e-13))
    return brentq(lambda K: 2*math.sqrt(2)*mt.edge(K,rho,4)-joint,
                  .5,upper,xtol=1e-14)


def shooting_transfer(ell, radius, step=.0004):
    """Fourth-order centered difference with no analytic transfer supplied."""
    def derivative(h):
        return (calibrated(ell,radius,h)-calibrated(ell,radius,-h))/(2*h)
    # For the normalized zonal mode Z(0)=1, true dR3/deps=-4(L-3).
    return -1.5*(4*derivative(step/2)-derivative(step))/(3*(ell*(ell+2)-3))


def tensor_two(r):
    """Response to a homogeneous spin-two mode of degree two. Keep the normal."""
    return (15*quadrupole(r)+1)/16


def berger_price(r, eps):
    """Nonlinear TT test, without assuming that round arcs remain geodesic.

    Unit quaternions with a left-invariant metric 1+eps*diag(-1/2,-1/2,1).
    The symmetric cross at the identity has normal e3. Four equal sides
    reduce the independent-wire optimum to a square with radial slack.
    """
    from scipy.optimize import root
    if not .2 <= r <= 1.5 or abs(eps) > .002:
        raise ValueError("Use the tested neighbourhood of the round sphere.")
    c,s = math.cos(r),math.sin(r)
    # Relative endpoint of a side is (c-s i)(c+s j).
    d = np.array([c*c,-c*s,c*s,-s*s])
    M = 1+eps*np.array([-.5,-.5,1.])
    def rhs(t,state):
        a,y,v = state[0],state[1:4],state[4:]
        # q'=q*v, d(Mv)/dt = 2 (Mv) cross v
        return np.r_[-y@v, a*v+np.cross(y,v), 2*np.cross(M*v,v)/M]
    def shoot(v):
        sol = solve_ivp(rhs,(0.,1.),np.r_[1.,0.,0.,0.,v],
                        method="DOP853",rtol=1.e-13,atol=2.e-15)
        if not sol.success:
            raise ArithmeticError(sol.message)
        return sol.y[:,-1]
    def misfit(v):
        z = shoot(v)
        return d[0]*z[1:4]-z[0]*d[1:]-np.cross(d[1:],z[1:4])
    guess = d[1:]*math.acos(d[0])/np.linalg.norm(d[1:])
    v = root(misfit,guess,tol=2e-11).x
    end = shoot(v)
    side = math.sqrt((v*M)@v)
    if np.linalg.norm(end[:4]-d)>1e-11 or abs(side**2-(end[4:]*M)@end[4:])>1e-11:
        raise ArithmeticError("Berger shooting residual.")
    rho = math.sqrt(M[0])*r
    J = 2*math.sqrt(2)*side
    if J >= 4*rho:
        raise ArithmeticError("Lost strict radial slack.")
    return brentq(lambda K: 2*math.sqrt(2)*mt.edge(K,rho,4)-J,.97,1.03,xtol=1e-14)


def berger_transfer(r, step=.001):
    """For the chosen tensor the actual sectional curvature derivative is -4."""
    def slope(h):
        return (berger_price(r,h)-berger_price(r,-h))/(2*h)
    return -(4*slope(step/2)-slope(step))/12

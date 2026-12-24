"""Fully coupled axisymmetric Bianchi IX + radiation + occupied KG multiplet.

No response kernel or harmonic code is used by solve_branch.  The independent
quadratic prediction is imported only by compare().  R=1; a prime here is a
conformal-time derivative.  Variables (u,b,Y,u',b',Y') include Y=|u y|.
"""
from dataclasses import dataclass

import numpy as np
from scipy.integrate import solve_ivp
from scipy.optimize import brentq, root


def geometry(b,K,axial):
    """Scalar curvature times u^2/6, its b derivative and KG eigenvalue data."""
    e = np.exp(b)
    curv = (4*e-e**4)/3
    grad = 4*(e-e**4)/3
    lam = K*e if axial else K+0*b
    return curv,grad,lam,(lam if axial else 0*b)


def matter(state,n,axial,mu=1.):
    u,b,Y,du,db,dY = state
    C,Cb,lam,lb = geometry(b,n*n-mu*mu,axial)
    kin = (dY-du*Y/u)**2+(n/Y)**2
    den = 2*n*n*u**4
    rho = (kin+(mu*mu*u*u+lam)*Y*Y)/den
    pre = (kin-(mu*mu*u*u+lam/3)*Y*Y)/den
    return C,Cb,lam,lb,rho,pre


def flow(state,n,eps,axial,mu=1.):
    u,b,Y,du,db,dY = state
    C,Cb,lam,lb,rho,pre = matter(state,n,axial,mu)
    U = u*u-C-db*db/4+eps*u*u*(rho-3*pre)/2
    return np.array([du,db,dY,u*U,
                     2*Cb-eps*lb*(Y/(n*u))**2-2*du*db/u,
                     (U-mu*mu*u*u-lam)*Y+n*n/Y**3])


def static(n,eps,axial,mu=1.):
    def equations(q):
        u,b = q
        C,Cb,lam,lb = geometry(b,n*n-mu*mu,axial)
        q0 = eps/(n*u*u*np.sqrt(mu*mu*u*u+lam))
        return [C/(u*u)-1-mu*mu*q0/2,2*Cb-q0*lb]
    guess = [1-eps*mu*mu/(4*n*n), -eps*(n*n-mu*mu)/(8*n*n) if axial else 0.]
    sol = root(equations,guess,tol=1.e-13)
    if max(np.abs(sol.fun))>2e-13:
        raise RuntimeError(sol.message)
    u,b = sol.x
    lam = geometry(b,n*n-mu*mu,axial)[2]
    Y = np.sqrt(n/np.sqrt(mu*mu*u*u+lam))
    st = np.array([u,b,Y,0.,0.,0.])
    rho,p = matter(st,n,axial,mu)[-2:]
    rad = u**4*(1-eps*(rho+3*p))
    if rad<=0 or u<=0:
        raise ValueError("The selected static branch requires positive radiation and radius.")
    return st,rad


def observables(st,n,eps,axial,rad,mu=1.):
    u,b,Y,du,db,dY = st
    C,Cb,lam,lb,rho,p = matter(st,n,axial,mu)
    radterm = rad/(2*u**4)
    H2 = .5+radterm+eps*rho+(db**2/4-C)/u**2
    accel = .5-radterm-eps*(rho+3*p)/2-db**2/(2*u**2)
    return H2,(-2*accel-H2)/3,H2-(du/u**2)**2


@dataclass
class Result:
    past: np.ndarray
    radiation: float
    exponent: float
    state: np.ndarray
    hubble2: np.ndarray
    pressure: np.ndarray
    constraint: float
    start_error: float


def solve_branch(k,eps,us,axial=True,start=1.e-7,rtol=8e-14,mu=1.):
    """Integrate out of the past equilibrium along the unique growing direction."""
    n = np.sqrt(k*(k+2)+mu*mu)
    us = np.atleast_1d(np.asarray(us,float))
    if k<2 or k%2 or eps<=0 or mu<=0 or not np.isfinite(us).all():
        raise ValueError("Use even k>=2, eps>0, mu>0, and finite target radii.")
    st,rad = static(n,eps,axial,mu)
    rhs = lambda t,q: flow(q,n,eps,axial,mu)
    J = np.array([rhs(0,st+1.e-24j*v).imag/1.e-24 for v in np.eye(6)]).T
    vals,vec = np.linalg.eig(J)
    ix = np.flatnonzero(vals.real>1.e-7)
    if len(ix)!=1 or abs(vals[ix[0]].imag)>1.e-10:
        raise ArithmeticError("There must be exactly one unstable direction.")
    j = ix[0]
    start_state = st+start*(vec[:,j]/vec[0,j]).real
    if min(us)<start_state[0]:
        raise ValueError("Requested radius precedes the start of integration.")
    first_error = abs(observables(start_state,n,eps,axial,rad,mu)[2])

    def stop(t,q):
        return q[0]-1.01*max(us)
    stop.terminal = True
    sol = solve_ivp(rhs,[0,60.],start_state,method='DOP853',events=stop,
                    dense_output=True,rtol=rtol,atol=rtol/30)
    if not sol.success or not sol.t_events[0].size or min(sol.y[3])<=0:
        raise ArithmeticError("Growing branch did not reach the requested radii monotonically.")
    ts = [brentq(lambda t: sol.sol(t)[0]-u,0.,sol.t[-1],xtol=1.e-14) for u in us]
    traces = sol.sol(ts)
    hs,pe,err = observables(traces,n,eps,axial,rad,mu)
    cerr = np.max(np.abs(observables(sol.y,n,eps,axial,rad,mu)[2]))
    return Result(st,rad,float(vals[j].real),traces,hs,pe,max(cerr,max(abs(err))),first_error)


def compare(k,eps,us,**settings):
    """Compare two finite positive occupation calculations at the SAME radii."""
    from response import tensor_coeff, evaluate, densities
    n = k+1
    us = np.array(us,float)
    an = solve_branch(k,eps,us,True,**settings)
    iso = solve_branch(k,eps,us,False,**settings)
    axial = np.column_stack((an.hubble2-iso.hubble2, an.pressure-iso.pressure))/eps**2
    if settings.get("mu",1.)!=1.:
        from masses import Mass
        m = Mass(settings['mu'],k).solve(end=max(10.,np.log(max(us))+1))
        theory = np.stack([m.total(np.log(u)) for u in us])
        return axial,theory,an,iso
    s = 1/np.r_[1.,us]
    profiles = evaluate(tensor_coeff(n,[2]),s)
    summed = densities(n,np.array([2]),s[:,None],2,profiles).sum(0)[1:,0]
    ratio = (n*n-1)**2/(16*n*n)
    theory = ratio*summed/us[:,None]**2
    return axial,theory,an,iso

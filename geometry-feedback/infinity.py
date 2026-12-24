"""Compactify the fully nonlinear mR=1 expanding branch, axial versus isotropic.

This is a second check of the order of limits, independent of the mode series.
Integrate the complex KG field from u=2 with the phase fixed there, using s=1/u
as time coordinate. At the end use one Taylor correction, not a fit to H^2.
"""
import numpy as np
from scipy.integrate import solve_ivp

from closed import geometry,solve_branch


def boundary(n,eps,axial,branch,cutoff=1.e-7,rtol=8e-14):
    u,b,r,du,db,dr = branch.state[:,0]
    if abs(u-2)>1e-9:
        raise ValueError("The initial slice must be u=2.")
    y0 = np.array([b,u*db,r,0.,dr,-n/r])
    rad = branch.radiation
    def eq(s,y):
        b,V,a,c,d,e = y
        C,Cb,lam,lb = geometry(b,n*n-1,axial)
        A,P,T = a*a+c*c,d*d+e*e,a*d+c*e
        L = eps*s*s/(2*n*n)
        alpha = 1-L*A
        beta = L*s*T
        rhs = .5+(.5*rad+V*V/4)*s**4-C*s*s+L*(s*s*P+(1+lam*s*s)*A)
        h = (np.sqrt(beta*beta+alpha*rhs)-beta)/alpha
        force = 2*Cb-eps*lb*s*s*A/(n*n)
        trace = ((2+lam*s*s)*A-((s*d-h*a)**2+(s*e-h*c)**2))/(n*n)
        W = C+lam+s*s*V*V/4-eps*trace/2
        return np.array([-s*V/h,(V-force/h)/s,-d/h,-e/h,W*a/h,W*c/h])
    res = solve_ivp(eq,[.5,cutoff],y0,method="DOP853",rtol=rtol,atol=rtol/30)
    if not res.success:
        raise ArithmeticError(res.message)
    y = res.y[:,-1]
    b,V,a,c,d,e = y-cutoff*eq(cutoff,y)
    C = geometry(b,n*n-1,axial)[0]
    A = a+1j*c
    B = -np.sqrt(2.)*(d+1j*e)
    geom = 1-C
    field = eps*3*abs(A)**2/(4*n*n)
    dust = eps*2*(A.conjugate()*B).real/(n*n)
    return np.array([geom,field,dust]),abs(a*e-c*d+n)


def coefficients(eps,k=2,cutoff=1.e-7):
    rows = []
    err = []
    for axial in (True,False):
        q = solve_branch(k,eps,[2.],axial)
        row,w = boundary(k+1,eps,axial,q,cutoff)
        rows.append(row)
        err.append(w)
    return (rows[0]-rows[1])/eps**2, max(err)

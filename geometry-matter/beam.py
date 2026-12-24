"""The same finite stress projection measured with a wire network and a beam.

Geometry checks use a continuous family of spatial metrics and a geodesic
boundary-value problem. No distance series is used inside the shooting code.
Set the spatial wavenumber of the stress, 2q, to one in that test.
"""
from math import sqrt,cos,sin
import numpy as np
from scipy.integrate import solve_ivp
from scipy.optimize import root
from scipy.special import spherical_jn
from scipy import constants as si

from common import save,dump
from geometry import projection

LP=sqrt(si.hbar*si.G/si.c**3)


def window(u):
    u=np.asarray(u,dtype=float)
    x=np.where(abs(u)<.01,1.,u)
    return np.where(abs(u)<.01,1-u*u/20+u**4/840-u**6/60480,6*(1-np.sin(x)/x)/x**2)


def metric_shot(u,eps,phase):
    """Spatial metric dz^2 + [1+eps*cos(z+phase)](dx^2+dy^2).

    First shoot the transverse arms. Then shoot the remaining geodesics
    between their ends and those of the two longitudinal arms.
    """
    def A(z):
        return 1+eps*cos(z+phase)
    def end(z,p,v):
        def rhs(t,state):
            _,w,s=state
            a=A(w)
            return [p/a,s,-p*p*eps*sin(w+phase)/(2*a*a)]
        sol=solve_ivp(rhs,[0.,1.],[0.,z,v],method='DOP853',rtol=3.e-13,atol=2.e-15)
        if not sol.success:
            raise ArithmeticError(sol.message)
        return sol.y[:2,-1]
    x,z=end(0.,u*sqrt(A(0)),0.)
    def length(dx,Z):
        def diff(y):
            return end(z,*y)-[dx,Z]
        sol=root(diff,[dx,Z-z],tol=2.e-12)
        if np.linalg.norm(diff(sol.x))>1.e-11:
            raise ArithmeticError(sol.message)
        p,v=sol.x
        return sqrt(p*p/A(z)+v*v)
    dxy=length(sqrt(2)*x,z)
    dxp=length(x,u)
    dxm=length(x,-u)
    return (dxy+dxp+dxm)/(3*sqrt(2)*u)


def optical(ricci,affine=1.):
    """One nonzero screen eigenvalue. Return angular distance / affine length."""
    sol=solve_ivp(lambda t,y:[y[1],-ricci*y[0]],[0.,affine],[0.,1.],method='DOP853',
                  rtol=1e-13,atol=1e-15)
    assert sol.success
    return np.sqrt(sol.y[0,-1]/affine)


def derivative(f,step):
    return (f(step)-f(-step))/(2*step)


def main():
    rows=[]
    for r in (.5,1.,2.,np.pi,4.493409457909064,2*np.pi,8.):
        for phase in (0.,.7,1.7):
            def curvature(e):
                return 72*(1-metric_shot(r,e,phase))/r**2
            coarse=derivative(curvature,.0004)
            fine=derivative(curvature,.0002)
            extrap=(4*fine-coarse)/3
            truth=2*cos(phase)*window(r)
            rows.append([r,phase,truth,coarse,fine,extrap,abs(extrap-truth)])
    save('beam_shots','u phase analytic coarse fine extrapolated abs_error',rows)
    u=np.linspace(0.,14.,401)
    w=[3*spherical_jn(1,x)/x if x else 1. for x in u]
    save('windows','u wire ball',zip(u,window(u),w))
    by_mass=[]
    for mu in (0.,.5,1.,10.):
        for theta in (0.,np.pi/2,np.pi):
            for qz in (0.,np.pi/8,np.pi/4):
                # Example L_box = 1 metre, one wavelength, D=r=L_box/8.
                # All dimensionful quantities here are restored in SI units.
                length=1.
                q=2*np.pi/length
                freq=si.c*q*np.sqrt(1+mu**2)
                rho=2*si.hbar*freq/length**3
                D=length/8
                _,_,raw_density,raw_null,_=projection(theta,qz,mu)
                null=np.hypot(np.cos(2*qz),np.sin(2*qz)*np.cos(theta/2))
                if qz==np.pi/4 and theta==np.pi:
                    null=0.
                density=null*mu**2/(mu**2+1)
                np.testing.assert_allclose([density,null],[raw_density,raw_null],atol=2e-15)
                sd_R=16*np.pi*si.G/si.c**4*rho*density
                sd_K=8*np.pi*si.G/si.c**4*rho*null
                sd_A=sd_K*D**2/12
                sd_wire=sd_R*float(window(2*q*D))*D**2/72
                by_mass.append([mu,theta,qz,rho,sd_R,sd_K,sd_wire,sd_A])
    save('local_signals','m_q phase qz rho_J_m3 R3_sd_m2 Rkk_sd_m2 wire_rel_sd DA_rel_sd',by_mass)
    dump('beam_checks',dict(Planck_m=LP,step=.0001,DA_slope=derivative(optical,.0001),
                             expected=-1/12,max_wire_error=max(row[-1] for row in rows)))
    print('Maximum absolute error of the extrapolated curvature derivative:',max(row[-1] for row in rows))


if __name__=='__main__':
    main()

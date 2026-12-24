"""A local ADM measurement and a finite, number-preserving stress projection.

This module does not replace a renormalised noise kernel. The two-oscillator
experiment compares source components in a local orthonormal frame.
"""
import numpy as np
from scipy.integrate import quad
from scipy.special import spherical_jn
from common import save

RODS=np.array([[1.,0.,0.],[0.,1.,0.],[0.,0.,1.],[1.,1.,0.],[0.,1.,1.],[1.,0.,1.]])
RODS/=np.linalg.norm(RODS,axis=1)[:,None]


def sine(t,k):
    if k==0:
        return t
    f=np.sqrt(abs(k))
    return (np.sin(t*f) if k>0 else np.sinh(t*f))/f


def volume(r,k):
    """Volume ratio for constant sectional curvature k, via radial shells."""
    return 3*quad(lambda u:(sine(r*u,k)/r)**2,0.,1.,epsabs=2e-15)[0]


def cross(r,k):
    # On the constant-curvature slice take the short geodesics.
    # The side s satisfies S_k(s/2) = S_k(r)/sqrt(2).
    if k==0:
        return 1.
    f=np.sqrt(abs(k))
    v=sine(r,k)*f/np.sqrt(2)
    side=2*(np.arcsin(v) if k>0 else np.arcsinh(v))/f
    return min(1.,side/np.sqrt(2)/r)


def expansion(rates):
    """Invert six directional fractional length rates to a symmetric tensor."""
    xx,yy,zz,xy,yz,xz=rates
    xy-=(xx+yy)/2
    xz-=(xx+zz)/2
    yz-=(yy+zz)/2
    return np.array([[xx,xy,xz],[xy,yy,yz],[xz,yz,zz]])


def read_density(r,k,theta,omega_lambda,rods=RODS):
    rates=np.einsum('ij,jk,ik->i',rods,theta,rods)
    m=expansion(rates)
    estimator=lambda t:30*(1.-volume(t,k))/t**2
    scalar=estimator(r)
    extrap=(4*estimator(r/2)-scalar)/3
    # H_ref = 1. Lambda enters as 3 Omega_Lambda.
    time=((np.trace(m)**2-np.trace(m@m))/6-omega_lambda)
    exact=(np.trace(theta)**2-np.trace(theta@theta))/6-omega_lambda+k
    return [volume(r,k),cross(r,k),scalar,extrap,time+scalar/6,
            time+extrap/6,exact,np.linalg.norm(m-theta)]


def projection(theta,qz,m_over_q,rq=0.):
    """Two occupied standing modes. theta in radians. Return normalised means,
    standard deviations and symmetrised covariance using explicit 3x3 matrices.
    Ranges over |2,0>, |1,1>, |0,2> in that order. q=1.
    """
    state=np.array([1.,0.,np.exp(1j*theta)])/np.sqrt(2.)
    one=np.eye(3)
    aa=np.diag([2.,1.,0.])
    ab=np.diag([np.sqrt(2.)]*2,1)
    pair=np.array([[aa,ab],[ab.T,2*one-aa]])
    m=m_over_q
    w2=m*m+1.
    W=np.sqrt(2.)*np.array([np.cos(qz),np.sin(qz)])
    G=np.sqrt(2.)*np.array([-np.sin(qz),np.cos(qz)])
    light=np.outer(W,W)
    energy=((w2+m*m)*light+np.outer(G,G))/(2*w2)
    radius=2*rq
    window=3*spherical_jn(1,radius)/radius if radius else 1.
    def measure(M):
        A=np.einsum('ij,ijkl->kl',M,pair)/2
        A=one+window*(A-one)
        avg=np.vdot(state,A@state).real
        diff=(A-avg*one)@state
        return avg,diff
    rho,a=measure(energy)
    ric,b=measure(light)
    return [rho,ric,np.linalg.norm(a),np.linalg.norm(b),np.vdot(a,b).real]


def main():
    rows=[]
    theta=np.array([[1.1,.2,-.1],[.2,.8,.05],[-.1,.05,1.1]])
    for k in (-.12,0.,.12):
        for s in (0,1):
            for r in (.4,.2,.1,.05,.025,.0125):
                rows.append([k,s,r,*read_density(r,k,theta if s else np.eye(3),.68)])
    save('rulers','kappa shear_case radius volume_ratio cross_ratio curvature extrapolated '
         'omega omega_extrap omega_exact rate_error',rows)
    rows=[]
    for theta in np.linspace(0.,np.pi,13):
        for qz in (0.,np.pi/8,np.pi/4):
            for mu in (0.,.5,1.,10.):
                for rq in (0.,.5,1.):
                    rows.append([theta,qz,mu,rq,*projection(theta,qz,mu,rq)])
    save('two_modes','phase qz m_q rq mean_density mean_null sd_density sd_null covariance',rows)


if __name__=='__main__':
    main()

"""Local null focusing and finite angular distances in the axial solution.

All quantities are dimensionless in units R=1. The sky is uniform in
observer solid angle. There is no source-count or flux weighting. Both
the emitting volume and the observed redshift can be used as endpoints.
"""
from functools import lru_cache
import numpy as np
from numpy.polynomial.legendre import leggauss
from scipy.integrate import solve_ivp

import closed
import response


def focus(u,eps,k=2,mu=1.):
    """R^2/3 times the change in the angular mean of R_ab k^a k^b, divided by eps^2.

    Null vectors have unit local energy. The last columns compare the exact
    geometric deficit to the expansion-based prediction minus Ricci focusing.
    """
    u = np.atleast_1d(np.asarray(u,float))
    n=np.sqrt(k*(k+2)+mu*mu)
    ax = closed.solve_branch(k,eps,u,True,mu=mu)
    iso = closed.solve_branch(k,eps,u,False,mu=mu)
    def local(solution,axial):
        *_,D,J = closed.matter(solution.state,n,axial,mu)
        return eps*(D+J)+2*solution.radiation/(3*u**4)
    F=(ax.hubble2-iso.hubble2)/eps**2
    P=(ax.pressure-iso.pressure)/eps**2
    Q=(local(ax,True)-local(iso,False))/eps**2
    b,db=ax.state[1],ax.state[4]
    # 3(1-K) = (exp b - 1)^2 (exp(2b) + 2exp b + 3).
    curvature=np.expm1(b)**2*(np.exp(2*b)+2*np.exp(b)+3)/3
    deficit=(db*db/2+2*curvature/3)/(u*eps)**2
    return np.column_stack((F,P,Q,deficit,F+P-Q-deficit))


def fit_curvature(eps):
    """One constant curvature in a round fit to two finite-coupling epochs.

    The expansion history and the homogeneous reference are held fixed.
    We locate a pressure zero in each bracket, without claiming to count
    all zeros of the finite-coupling problem. All increments are scaled
    by eps**2. Relative errors use the actual Ricci increment as denominator.
    """
    from scipy.optimize import brentq
    def pressure(u):
        return focus([u],eps)[0,1]
    u=np.array([brentq(pressure,a,b,xtol=1e-9) for a,b in [(1.8,2.3),(5.7,7.3)]])
    F,P,Q,deficit,res=focus(u,eps).T
    if min(Q)<=0 or max(abs(P/F))>2e-7:
        raise ArithmeticError('Pressure-root resolution or nonpositive increment')
    shifts=1.5*u**2*deficit
    weights=1.5*u**2*Q
    gamma=shifts@weights[::-1]/weights.sum()
    # Test the fitted value with the expansion and matter sides directly.
    signed_errors=(F+P-2*gamma/(3*u**2)-Q)/Q
    if abs(signed_errors.sum())>1e-6:
        raise ArithmeticError('Unbalanced relative errors')
    return [eps,*u,*shifts,gamma,*signed_errors,max(abs(P/F)),max(abs(res))]


def focus_limit(u,k=2):
    """Independent analytic quadratic response at mR=1."""
    u = np.atleast_1d(np.asarray(u,float))
    n=k+1
    s=1/np.r_[1.,u]
    profiles=response.evaluate(response.tensor_coeff(n,[2]),s)
    data=response.densities(n,np.array([2]),s[:,None],2,profiles)[:,1:,0,:]
    data*=((n*n-1)**2/(16*n*n*u**2))[None,:,None]
    F,P=data.sum(0).T
    return np.column_stack((F,P,data[1:].sum((0,2)),data[0].sum(1)))


@lru_cache(maxsize=8)
def nodes(n):
    x,w=leggauss(n)
    return (x+1)/2,w/2


class LightCone:
    """Small, caustic-free part of the past cone of a comoving observer."""
    def __init__(self,eps,axial=True,uo=2.,floor=1.14,k=2,mu=1.):
        self.uo,self.floor=uo,floor
        self.n=np.sqrt(k*(k+2)+mu*mu)
        self.eps,self.axial,self.mu=eps,axial,mu
        y0=closed.solve_branch(k,eps,[uo],axial,mu=mu).state[:,0]
        self.bo=y0[1]

        def ode(u,y):
            return closed.flow(y,self.n,eps,axial,mu)/y[3]
        history=solve_ivp(ode,[uo,floor],y0,method='DOP853',rtol=4e-14,
                          atol=1e-15,dense_output=True)
        if not history.success or np.min(history.y[3])<=0:
            raise ArithmeticError('Past cone outside monotone branch.')
        self.at=history.sol

    def angles(self,xi):
        """Convert observed cosine xi to a constant body-momentum cosine c."""
        z=self.bo
        p=np.exp(z)*np.asarray(xi)
        norm=np.sqrt(np.exp(-z)*(1-xi*xi)+p*p)
        return p/norm,1/norm

    def endpoint(self,z,c,do):
        """Solve for u_e at observed redshift z by a contracting fixed point."""
        ue=np.zeros_like(c)+self.uo/(1+z)
        for _ in range(15):
            if np.any(ue<self.floor) or np.any(ue>self.uo):
                raise ValueError('Emission outside this cone.')
            be=self.at(ue)[1]
            de=np.sqrt(np.exp(be)*(1-c*c)+np.exp(-2*be)*c*c)
            step=self.uo/(1+z)*de/do
            if np.max(abs(step-ue))<2.e-14:
                return step
            ue=step
        raise ArithmeticError("Redshift inversion")

    def round_at(self,ue,nq=48):
        """Round comparator with exactly the same volume expansion history."""
        if not self.floor<=ue<self.uo:
            raise ValueError('Radius outside the tabulated cone.')
        t,w=nodes(nq)
        dchi=(self.uo-ue)*(w@(1/self.at(ue+(self.uo-ue)*t)[3]))
        return ue*np.sin(dchi)

    def distance(self,xi,*,z=None,u=None,nq=48):
        """Return D_A, emitting u, and 1+z by two analytic path integrals."""
        xi=np.atleast_1d(np.asarray(xi,float))
        if (z is None)==(u is None) or np.any(abs(xi)>1):
            raise ValueError('Specify one endpoint and physical direction cosines.')
        c,do=self.angles(xi)
        ue=self.endpoint(z,c,do) if z is not None else u+np.zeros_like(xi)
        if np.min(ue)<self.floor or np.max(ue)>=self.uo:
            raise ValueError('Invalid emission radius.')
        be=self.at(ue)[1]
        de=np.sqrt(np.exp(be)*(1-c*c)+np.exp(-2*be)*c*c)
        factor=(self.uo/ue)*de/do
        t,w=nodes(nq)
        delta=self.uo-ue
        grid=ue[:,None]+t[None,:]*delta[:,None]
        trace=self.at(grid.ravel())
        b=trace[1].reshape(grid.shape)
        dt=delta[:,None]/trace[3].reshape(grid.shape)
        a=np.exp(b)
        j=np.exp(-2*b)-a
        d=np.sqrt(a+j*c[:,None]**2)
        phase=((dt*a/d)@w)
        twist=((dt*a*j/d**3)@w)
        transverse=np.sin(phase)+(1-c*c)*twist*np.cos(phase)
        if np.any(phase>=np.pi) or np.any(transverse<=0):
            raise ArithmeticError('Outside the tested pre-caustic regime.')
        distance=ue*np.sqrt(de*do**3*np.sin(phase)*transverse)
        return distance,ue,factor

    def bundle(self,xi,ue,step=.001):
        """Independent numerical beam. Solve the full group ODE for nine rays.

        Differentiate their positions in the two orthogonal sky directions.
        At fixed emission time the projection onto the source screen also
        removes any longitudinal endpoint shift for a redshift-selected beam.
        """
        if abs(xi)>1 or not self.floor<=ue<self.uo:
            raise ValueError('Invalid ray.')
        l=np.sqrt(1-xi*xi)
        n=np.array([l,0,xi])
        dirs=[n]
        for axis in (np.array([xi,0.,-l]),np.array([0.,1.,0.])):
            for t in [-2*step,-step,step,2*step]:
                dirs.append(n*np.cos(t)+axis*np.sin(t))
        p0=np.array(dirs)*np.exp([-self.bo/2,-self.bo/2,self.bo])
        start=np.column_stack((np.ones(9),np.zeros((9,3)),p0))

        def ode(u,rays):
            r=rays.reshape(-1,7)
            _,b,_,up,_,_=self.at(u)
            y,x,p=r[:,0:1],r[:,1:4],r[:,4:]
            v=p*np.exp([b,b,-2*b])
            v/=np.sqrt((p*v).sum(axis=1,keepdims=True))
            return np.column_stack((-(x*v).sum(axis=1),y*v+np.cross(x,v),
                                    2*np.cross(p,v))).ravel()/up
        sol=solve_ivp(ode,[self.uo,ue],start.ravel(),method='DOP853',rtol=6.e-14,atol=1.e-15)
        if not sol.success:
            raise ArithmeticError(sol.message)
        final=sol.y[:,-1].reshape(-1,7)
        h=final[:,:4]
        def deriv(i):
            z=(h[i]-8*h[i+1]+8*h[i+2]-h[i+3])/(12*step)
            return h[0,0]*z[1:]-z[0]*h[0,1:]-np.cross(h[0,1:],z[1:])
        be=self.at(ue)[1]
        p=final[0,4:]
        v=p*np.exp([be,be,-2*be])
        unit=v/np.sqrt(p@v)
        # det of the spatial conformal metric is one in the body frame.
        return ue*np.sqrt(abs(unit@np.cross(deriv(1),deriv(5))))


def compare_distance(eps,z=.6,nq=48,sky=48):
    """Mean D_A (not mean area or flux), at fixed observed redshift."""
    ref=LightCone(eps,False)
    ax=LightCone(eps,True)
    xi,w=nodes(sky)
    u=ax.uo/(1+z)
    baseline=ref.round_at(u,nq)
    match=ax.round_at(u,nq)
    d,ue,red=ax.distance(xi,z=z,nq=nq)
    avg=w@d
    return np.array([baseline,match,avg,(match/baseline-1)/eps**2,
                     (avg/baseline-1)/eps**2,(avg-match)/baseline/eps**2,
                     np.sqrt(w@(d-avg)**2)/baseline/eps,
                     np.max(abs(red-1-z))])

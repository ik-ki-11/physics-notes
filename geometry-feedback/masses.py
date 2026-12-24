"""Change the mass in the *same* axial-minus-isotropic calculation.

Integrate the second variation directly. No use of the tuned covariance.
Two charts: conformal time through u=2, then log(u) with scaled amplitudes.
"""
from dataclasses import dataclass
import numpy as np
from scipy.integrate import solve_ivp

SQ = np.sqrt(2.)


@dataclass
class Mass:
    mu: float = 1.
    k: int = 2

    def __post_init__(self):
        if self.mu<=0 or self.k<2 or self.k%2:
            raise ValueError("Use positive mass and even k>=2.")
        self.K = self.k*(self.k+2)
        self.n2 = self.K+self.mu**2
        self.c = self.K/(8*self.n2)
        self.p = 1.5-np.sqrt(max(0.,2.25-2*self.mu**2))
        self.freq = np.sqrt(max(0.,2*self.mu**2-2.25))

    def early(self,t,state):
        u = -1/np.tanh(t/SQ)
        H = (u-1/u)/SQ
        A,Ap,Z,Zp,B,Bp = state
        L = self.n2+(self.mu**2-1)*(u*u-1)
        return [Ap,self.n2/A**3-L*A,
                Zp,-(L+3*self.n2/A**4)*Z-self.K*B*A,
                Bp,-2*H*Bp-8*B-self.K*A*A/(self.n2*u*u)]

    def chart(self,N,state):
        X,D,Y,E,B,V = state
        u = np.exp(N)
        H = (u-1/u)/SQ
        p = self.p
        return [u**(p-1)*X,u**(p-1)*((p-1)*X+D/H),
                u**(p-1)*Y,u**(p-1)*((p-1)*Y+E/H),B,u*u*V/H]

    def late(self,N,state):
        X,D,Y,E,B,V = state
        a = np.exp(-2*N)
        h2 = .5*(1-a)**2
        j = 2*a/(1-a)
        p = self.p
        # The constant part is exactly zero in the light regime.
        W = self.freq**2-p*j+(self.K*a+self.mu**2*a*(2-a))/h2
        T = self.n2*np.exp((4*p-6)*N)/h2
        return [D,-(3+j-2*p)*D-W*X+T/X**3,
                E,-(3+j-2*p)*E-W*Y-3*T*Y/X**4-self.K*a*B*X/h2,
                a*V,-(1+j)*V-8*B/h2-self.K*np.exp(-2*p*N)*X*X/(self.n2*h2)]

    def solve(self,end=30.,rtol=1e-12,start=-23.):
        ini = [1.,0.,2*self.c**2,0.,-self.c,0.]
        t0 = -SQ*np.arctanh(.5)
        sol = solve_ivp(self.early,[start,t0],ini,method='DOP853',dense_output=True,
                        rtol=rtol,atol=rtol/100)
        if not sol.success:
            raise ArithmeticError(sol.message)
        branch = solve_ivp(self.late,[np.log(2.),end],self.chart(np.log(2.),sol.y[:,-1]),
                           method='DOP853',dense_output=True,rtol=rtol,atol=rtol/100)
        if not branch.success:
            raise ArithmeticError(branch.message)
        self.past,self.future = sol,branch
        return self

    def at(self,N):
        """Return u^(2p) times (field E,P), u^2 times (geometry E,P),
        u^4 times (radiation E,P), and u^(2p) (first-order field E,P)."""
        if N<np.log(2):
            t = -SQ*np.arctanh(np.exp(-N))
            state = self.chart(N,self.past.sol(t))
        else:
            state = self.future.sol(N)
        X,D,Y,E,B,V = state
        p,n2 = self.p,self.n2
        a = np.exp(-2*N)
        h2 = .5*(1-a)**2
        kin = h2*(D-p*X)*(E-p*Y)-n2*np.exp((4*p-6)*N)*Y/X**3
        mass = self.mu**2*X*Y
        grad = self.K*a*(X*Y+B*X*X/2)
        shear = h2*a*V*V/4
        first = .5*(h2*(D-p*X)**2+n2*np.exp((4*p-6)*N)/X**2)
        return np.array([[(kin+mass+grad)/n2,(kin-mass-grad/3)/n2],
                         [2*B*B+shear,-2*B*B/3+shear],
                         [2*self.c**2,2*self.c**2/3],
                         [(first+.5*(self.mu**2+self.K*a)*X**2)/n2,
                          (first-.5*(self.mu**2+self.K*a/3)*X**2)/n2]])

    def total(self,N):
        return np.exp(-N*np.array([2*self.p,2.,4.]))@self.at(N)[:3]

    def asymptotic(self,N=24.):
        """Extract (scaled field E,P, geometry E, direct E). Heavy: log-cycle means."""
        if N>self.future.t[-1] or N<np.log(2) or self.mu**2==1.125:
            raise ValueError('Use a noncritical mass and a time within the late integration.')
        if self.freq==0:
            f,g,_,first = self.at(N)
            return np.r_[f,g[0],first[0]]
        if N-np.pi/self.freq<np.log(2):
            raise ValueError("Need a full late log cycle.")
        from scipy.integrate import quad_vec
        avg = quad_vec(lambda t:self.at(N-t*np.pi/self.freq),0.,1.,
                       epsabs=1e-14,epsrel=1e-12)[0]
        f,g,_,first = avg
        return np.r_[f,g[0],first[0]]

"""A pure two-particle superposition with commuting axial number contrast.

Use the mean prescription and the conditional (then averaged) prescription
separately. The Fock calculation below builds all nine same-mode pair
amplitudes. The triaxial degeneracy in the transverse plane leaves two
radial amplitudes whose nonlinear evolution can be solved independently.
"""
from dataclasses import dataclass

import numpy as np
from scipy.integrate import solve_ivp
from scipy.optimize import brentq,root


def fock(theta):
    """Basis order: left index a rows, right index i columns. |2_ai> is normalized."""
    Z,T = np.zeros((3,3)),np.zeros((3,3))
    Z[:,2] = 1/np.sqrt(3.)
    T[:,:2] = 1/np.sqrt(6.)
    plus,minus = (Z+T)/np.sqrt(2.),(Z-T)/np.sqrt(2.)
    state = (plus+np.exp(1j*theta)*minus)/np.sqrt(2.)
    prob = abs(state)**2
    q = np.array([-.5,-.5,1.])
    mean = np.sum(prob*q)
    variance = np.sum(prob*(q-mean)**2)
    return prob.sum(axis=0),mean,variance


@dataclass
class AxialPair:
    eps: float
    probability: float
    mu: float = 1.

    def __post_init__(self):
        if self.eps<=0 or self.mu<=0 or not 0<=self.probability<=1:
            raise ValueError("Use positive amplitude and mass, and a valid probability.")
        self.n = np.sqrt(8+self.mu**2)
        self.weights = np.array([self.probability,1-self.probability])

    @staticmethod
    def eigen(b):
        g,v = np.exp(b),np.exp(-2*b)
        C = (4*g-g**4)/3
        Cb = 4*(g-g**4)/3
        return C,Cb,np.array([8*g,4*(g+v)]),np.array([8*g,4*(g-2*v)])

    def fluids(self,state):
        u,b,A,Z,du,db,dA,dZ = state
        C,Cb,lam,lb = self.eigen(b)
        Y = np.array([A,Z])
        dY = np.array([dA,dZ])
        kin = (dY-Y*du/u)**2+(self.n/Y)**2
        m2 = (self.mu*u)**2
        D = self.weights@(kin+(m2+lam)*Y*Y)/(2*self.n**2*u**4)
        P = self.weights@(kin-(m2+lam/3)*Y*Y)/(2*self.n**2*u**4)
        return C,Cb,lam,lb,Y,D,P

    def equilibrium(self):
        def residual(p):
            u,b = p
            C,Cb,lam,lb = self.eigen(b)
            scale = self.eps/(self.n*u*u*np.sqrt((self.mu*u)**2+lam))
            return [C/u**2-1-.5*self.mu**2*(self.weights@scale),
                    2*Cb-self.weights@(lb*scale)]
        sol = root(residual,[1.,0.],tol=1e-13)
        if max(abs(sol.fun))>1e-13:
            raise ArithmeticError('Equilibrium not found.')
        u,b = sol.x
        lam = self.eigen(b)[2]
        Y = np.sqrt(self.n/np.sqrt((self.mu*u)**2+lam))
        q = np.r_[u,b,Y,np.zeros(4)]
        D,P = self.fluids(q)[-2:]
        rad = u**4*(1-self.eps*(D+3*P))
        if rad<=0:
            raise ArithmeticError('Nonpositive compensating radiation.')
        return q,rad

    def rhs(self,t,q):
        u,b,A,Z,du,db,dA,dZ = q
        C,Cb,lam,lb,Y,D,P = self.fluids(q)
        U = u*u-C-db*db/4+self.eps*u*u*(D-3*P)/2
        force = self.eps*(self.weights@(lb*Y*Y))/(self.n*u)**2
        ddY = (U-(self.mu*u)**2-lam)*Y+self.n**2/Y**3
        return np.r_[q[4:],u*U,2*Cb-force-2*du*db/u,ddY]

    def at(self,us,start=1.e-7):
        q,rad = self.equilibrium()
        J = np.array([self.rhs(0,q+1e-25j*r).imag*1e25 for r in np.eye(8)]).T
        lam,V = np.linalg.eig(J)
        j, = np.flatnonzero(lam.real>1e-7)
        q0 = q+start*(V[:,j]/V[0,j]).real
        if min(us)<=q0[0]:
            raise ValueError('Radius precedes the initial slice.')
        def stop(t,y):
            return y[0]-max(us)*1.01
        stop.terminal = True
        sol = solve_ivp(self.rhs,[0,60],q0,method="DOP853",dense_output=True,
                        events=stop,atol=2e-15,rtol=8e-14)
        if not sol.success or not sol.t_events[0].size:
            raise RuntimeError('Could not reach end radius.')
        ts = [brentq(lambda t: sol.sol(t)[0]-u,0.,sol.t[-1],xtol=1e-14) for u in us]
        self.state = sol.sol(ts)
        self.radiation = rad
        u,b,A,Z,du,db,dA,dZ = self.state
        C,_,_,_,_,D,P = self.fluids(self.state)
        acc = .5-rad/(2*u**4)-self.eps*(D+3*P)/2-db**2/(2*u**2)
        H2 = .5+rad/(2*u**4)+self.eps*D+(db**2/4-C)/u**2
        self.constraint = max(abs((du/u**2)**2-H2))
        return np.column_stack([H2,(-2*acc-H2)/3])


def phase_comparison(eps,us,theta,mu=1.):
    """Use a common volume radius. Each static branch fixes its own entropy."""
    w,mean,var = fock(theta)
    p = min(1.,max(0.,w[2]))
    ref = AxialPair(eps,1/3,mu).at(us)
    m = (AxialPair(eps,p,mu).at(us)-ref)/eps**2
    z = (AxialPair(eps,1,mu).at(us)-ref)/eps**2
    t = (AxialPair(eps,0,mu).at(us)-ref)/eps**2
    cond = p*z+(1-p)*t
    return m,cond-m,z,mean**2,var

"""Cross terms for several independently populated wavevectors at one mass.

Quadratures remove spatial pressure fringes. A single real scalar with
arbitrary coherent Fourier phases need not satisfy this closure.
"""
import numpy as np
from scipy.integrate import solve_ivp

from common import WD,save
from hot import action,am,WR,FNU

NODES=np.array([.1,.3,.5,.7,.8,.9,1.,1.1,1.2,1.5,2.,3.,4.,6.,8.])


def matrix(beta=NODES,free=0.,cuts=(24.,32.,48.,64.),tol=5e-11):
    """Matrix entry (i,j) measures the change of i due to shape induced by j."""
    n=len(beta)
    g=beta**2
    def rhs(x,arr):
        v,p,b,t=arr[:4*n].reshape(4,n)
        z,e=arr[4*n:].reshape(2,n,n)
        w2=x*x+g
        dv=np.stack([p,-w2*v,t/x**2 if x else 0*t,2*g*v*v/3-1.6*free*b])
        dz=np.stack([e,-w2[:,None]*z+2*np.outer(g*v,b)])
        return np.r_[dv.ravel(),dz.ravel()]
    ini=np.zeros((4+2*n)*n)
    ini[n:2*n]=1.
    tolvec=np.repeat(np.r_[.01,.01,1e-8,1e-8,np.full(2*n,1e-10)],n)
    sol=solve_ivp(rhs,[0.,max(cuts)],ini,method='DOP853',rtol=tol,atol=tol*tolvec,t_eval=cuts)
    if not sol.success:
        raise ArithmeticError(sol.message)
    I=action(beta)
    out=[]
    for x,row in zip(sol.t,sol.y.T):
        v,p,b,t=row[:4*n].reshape(4,n)
        z,e=row[4*n:].reshape(2,n,n)
        w=np.sqrt(x*x+g)
        y=np.sqrt(w)*v
        yp=(p+x*v/(2*w*w))/np.sqrt(w)
        d=np.sqrt(w[:,None])*z
        dp=(e+(x/(2*w*w))[:,None]*z)/np.sqrt(w[:,None])
        r=(3*x*x-2*g)/(4*w**6)
        J=((1+r)*y)[:,None]*d+yp[:,None]*dp-np.outer(g*(y*y-I)/w**2,b)
        M=J/np.outer(I,I)
        out.append([x,J,(M+M.T)/2])
    return out


def optimise(a,b,c):
    """Global maximum of a f^2+2c f(1-f)+b(1-f)^2 on the unit interval."""
    nodes=[0.,1.]
    if a+b<2*c:
        nodes.append(np.clip((b-c)/(a+b-2*c),0.,1.))
    return max((a*f*f+2*c*f*(1-f)+b*(1-f)**2,f) for f in nodes)


def main():
    rows=[]
    pairs=[]
    c0=3*WD*am(1.e-19)/WR
    for free in (0.,FNU):
        results=matrix(free=free)
        for x,j,M in results:
            for i,bi in enumerate(NODES):
                for l,bl in enumerate(NODES):
                    rows.append([free,x,bi,bl,j[i,l],M[i,l]])
        opts=[]
        for i,bi in enumerate(NODES):
            for l,bl in enumerate(NODES[:i]):
                for p2 in (1.,-.5):
                    peak,f=optimise(M[i,i],M[l,l],p2*M[i,l])
                    half=(M[i,i]+M[l,l]+2*p2*M[i,l])/4
                    pairs.append([free,bi,bl,p2,f,peak,half,c0*peak])
                    opts.append((peak,f,bi,bl,p2))
        print('Free radiation fraction, grid pair maximum and share:',free,max(opts),c0*max(opts)[0])
    save('cross_terms','free cut target source J symmetric',rows)
    save('mixtures','free beta1 beta2 P2 fraction1 best half best_share_1e19',pairs)


if __name__=='__main__':
    main()

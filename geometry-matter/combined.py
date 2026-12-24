"""A two-wavelength falsification check of the sign reversal.

Both wave pairs see the same evolving metric. The density difference is
measured against a solution in which each wavelength is populated isotropically,
with exactly the same initial amplitudes. No regression to the kernel is used.
"""
from math import sqrt,exp
import numpy as np
from scipy.integrate import solve_ivp

from common import WB,WD,save,read
from hot import am,action,WR,FNU
from finite import to_today,bath

SLOW=1.2
FAST=4.
WEIGHT=.25
BETA=np.array([SLOW,FAST])
MIXMASS=(1e-22,1e-21,1e-20,1e-19)


def pair(beta,alpha,baryons,align,free,cuts,tol):
    """P=1 for a longitudinal pair, -1/2 for equal x,y, 0 for isotropic
    triads in the comparison solution where b is identically zero.
    """
    h1,h2=map(float,alpha)
    d1,d2=map(float,beta**2)
    u1,u2=map(float,align)
    def evalg(x,y,p,v,s,b,t):
        a=d1*exp(-2*b*u1)
        c=d2*exp(-2*b*u2)
        xx=x*x
        u,d=bath(b) if free else (1.,0.)
        g=sqrt(1+baryons*x+free*(u-1)+(.25*t*t+(h1*p*p+h2*s*s)/6)/xx+
               xx/6*(h1*(xx+a)*y*y+h2*(xx+c)*v*v))
        return g,a,c,d
    def rhs(x,st):
        if x==0:
            return [0.]*6
        y,p,v,s,b,t=st
        g,a,c,d=evalg(x,y,p,v,s,b,t)
        xx=x*x
        return [p/(xx*g),-xx*(xx+a)*y/g,s/(xx*g),-xx*(xx+c)*v/g,t/(xx*g),
                (2./3*xx*(h1*u1*a*y*y+h2*u2*c*v*v)-2*free*d)/g]
    sol=solve_ivp(rhs,[0.,max(cuts)],[1.,0.,1.,0.,0.,0.],method='DOP853',t_eval=cuts,
                  rtol=tol,atol=tol*np.array([1e-4,1e-4,1e-4,1e-4,1e-11,1e-11]))
    if not sol.success:
        raise ArithmeticError(sol.message)
    rows=[]
    for x,(y,p,v,s,b,t) in zip(sol.t,sol.y.T):
        g,a,c,_=evalg(x,y,p,v,s,b,t)
        def I(y,p,q,u):
            w=sqrt(x*x+q)
            wp=(x*g-u*q*t/x**2)/w
            # identical adiabatic prescription to the single-mode check
            r=(3*x*x-2*q)*g*g/(4*w**6)
            return ((1+r)*w*(x*y)**2+(g*y+p/x+wp*x*y/(2*w))**2/w)/2
        rows.append([x,np.array([I(y,p,a,u1),I(v,s,c,u2)]),b,t])
    return rows


def shoot(m,f=WEIGHT,align=(1.,1.),free=FNU,cuts=(24.,32.,40.,48.),tol=5e-12):
    a=am(m)
    target=3*WD*a/WR
    alpha=target*np.array([1-f,f])/action(BETA)
    align=np.array(align)
    for _ in range(10):
        ax=pair(BETA,alpha,WB/WR*a,align,free,cuts,tol)
        ratio=alpha@ax[-1][1]/target
        if abs(ratio-1)<2e-10:
            break
        alpha/=ratio
    else:
        raise ArithmeticError('No convergence on the abundance')
    iso=pair(BETA,alpha,WB/WR*a,[0.,0.],free,cuts,tol)
    rows=[]
    for left,right in zip(iso,ax):
        now=to_today(m,BETA,alpha,right,free,alignment=align)
        actual=alpha*right[1]*WR/(3*a)
        comp=alpha*left[1]*WR/(3*a)
        total=sum(actual)
        rows.append([m,f,*align,free,right[0],*np.sqrt(alpha),total,sum(comp),
                     *actual,*((actual-comp)/total),1-sum(comp)/total,actual[1]/total,
                     right[2],*now])
    return rows


def main():
    rows=[]
    for m in MIXMASS:
        choices=[(WEIGHT,(1.,1.),FNU)]
        if m==MIXMASS[-1]:
            choices+=[(w,(1.,1.),FNU) for w in (0.,.50,1.)]
            choices+=[(WEIGHT,(1.,-.5),FNU),(WEIGHT,(1.,1.),0.)]
        for f,p,free in choices:
            result=shoot(m,f,p,free)
            rows+=result
            print(m,f,p,free,result[-1][14:16],result[-1][-1],flush=True)
    save('combined','mass_eV fast_fraction align1 align2 free cut phi1 phi2 total_h2 iso_h2 '
         'part1 part2 share1 share2 share fast_today b_cut b_star b_today quad rms_signed_uK',rows)


if __name__=='__main__':
    main()

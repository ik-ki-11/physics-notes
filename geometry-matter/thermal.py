"""Thermal-history sensitivity and finite-amplitude cancellation.

Approximations: equilibrium e+e- with zero chemical potential, instantaneous
free streaming at an adjustable photon temperature, massless relics normalised
to their late effective abundance. No kinetic calculation of neutrino reheating.
The reference cold transfer and the structure proxy use standard CAMB.
"""
from functools import lru_cache
from math import exp,log,sqrt
import numpy as np
from scipy import constants as si
from scipy.integrate import solve_ivp
from scipy.interpolate import CubicSpline
from scipy.special import roots_legendre

from common import TCMB,WB,WD,save,read
from hot import am,action,WR,FNU
from combined import BETA
from finite import bath,to_today
from balance import BETAS,FRACTIONS,AXES

ME=si.m_e*si.c**2/si.eV
TEMP=si.k*TCMB/si.eV
PAIR=np.array([.75,.25])


@lru_cache
def plasma(nq=192,nz=1201):
    """Energy and pressure of the two charge states relative to photon energy."""
    z=np.geomspace(1.e-4,60.,nz)
    u,w=roots_legendre(nq)
    p=(1+u)*25
    E=np.hypot(z[:,None],p[None,:])
    m=p**2*25*w/(1+np.exp(E))
    r=30/np.pi**4*np.sum(E*m,axis=1)
    P=10/np.pi**4*np.sum(p**2*m/E,axis=1)
    g=1+.75*(r+P)
    a=z*TEMP/ME*g**(-1./3)
    R=(1.+r)*g**(-4./3)
    assert np.all(np.diff(a)>0)
    assert abs(R[0]-(11./4)**(-1/3))<2.e-9 and abs(R[-1]-1.)<1.e-12
    return z,a,r,P,g,R


def history(m,temperature=0.,fine=False):
    if not temperature:
        return 0.,lambda x:1.
    z,a,r,P,g,R=plasma(320,2401) if fine else plasma()
    x=a/am(m)
    xd=float(np.exp(CubicSpline(np.log(z),np.log(x))(log(ME/temperature))))
    var=CubicSpline(np.log(x),R)
    def actual(u):
        if u<=x[0]:
            return (11./4)**(-1/3)
        if u>=x[-1]:
            return 1.
        return float(var(log(u)))
    return xd,actual


def integrate(m,beta,alpha,axes,epoch,cuts,tol):
    """Same x equations as combined.py but for an arbitrary axisymmetric mixture."""
    xd,r=epoch
    a0=am(m)
    n=len(alpha)
    coeff=list(zip(alpha.tolist(),(beta**2).tolist(),axes.tolist()))
    bary=WB/WR*a0
    ini=[1.,0.]*n+[0.,0.]
    def features(x,state,dec):
        b,t=state[-2:]
        u,d=bath(b-dec) if dec is not None else (1.,0.)
        xx=x*x
        g2=(1.-FNU)*r(x)+FNU*u+bary*x+(t/x)**2/4
        driver=-2*FNU*d
        terms=[]
        for i,(w,bb,c) in enumerate(coeff):
            y,p=state[2*i:2*i+2]
            q=bb*exp(-2*c*b)
            Y=xx*(xx+q)*y
            g2+=w*(p*p/xx+Y*y)/6
            driver+=2*w*c*q*xx*y*y/3
            terms.append((y,p,q,Y,c))
        return sqrt(g2),driver,terms
    def part(x1,x2,st,dec,sample):
        def rhs(x,u):
            if x==0.:
                return [0.]*len(st)
            g,driver,terms=features(x,u,dec)
            out=[]
            for y,p,q,Y,c in terms:
                out.extend((p/(x*x*g),-Y/g))
            return out+[u[-1]/(x*x*g),driver/g]
        val=solve_ivp(rhs,[x1,x2],st,method='DOP853',t_eval=sample,rtol=tol,
                      atol=tol*np.array([1e-4,1e-4]*n+[1.e-11,1.e-11]))
        if not val.success:
            raise ArithmeticError(val.message)
        return val.y.T
    if xd:
        ini=part(0.,xd,ini,None,[xd])[-1]
    dec=ini[-2]
    rows=[]
    for x,state in zip(cuts,part(xd,max(cuts),ini,dec,cuts)):
        b,t=state[-2:]
        g,_,terms=features(x,state,dec)
        actions=[]
        for y,p,q,Y,c in terms:
            w=sqrt(x*x+q)
            dw=(x*g-c*q*t/x**2)/w
            corr=(3*x*x-2*q)*g*g/(4*w**6)
            actions.append(((1+corr)*w*(x*y)**2+(g*y+p/x+dw*x*y/(2*w))**2/w)/2)
        rows.append([x,np.array(actions),b,t,dec])
    return rows


def solve(m,balanced,temperature,cuts=(32.,48.,64.),fine=False):
    """Tune target and physical second moment together. See the companion text."""
    epoch=history(m,temperature,fine)
    if balanced:
        beta,d,c=BETAS,FRACTIONS,AXES
    else:
        beta,d,c=BETA,PAIR,np.ones(2)
    target=3*WD*am(m)/WR
    alpha=target*d/action(beta)
    tol=2.e-12 if fine else 6.e-12
    # In the two-wavelength test keep the original ratio of initial amplitudes.
    # The three-wavelength counterexample fixes all late weights (including
    # the small redshift correction to physical momenta) instead.
    for _ in range(9):
        folds=integrate(m,beta,alpha,c,epoch,cuts,tol)
        now=to_today(m,beta,alpha,folds[-1],FNU,alignment=c,relic_ref=folds[-1][-1])
        f=alpha*folds[-1][1]/target
        r=d*np.exp(2*c*now[1])
        factor=r/r.sum()/f if balanced else np.array([1./f.sum()])
        if max(abs(factor-1))<2.e-10:
            break
        alpha*=factor
    else:
        raise ArithmeticError('moment match did not converge')
    iso=integrate(m,beta,alpha,0*c,epoch,cuts,tol)
    def pad(a):
        return list(a)+[0.]*(3-len(a))
    out=[]
    for t,ref in zip(folds,iso):
        x,I,b,T,dec=t
        bs,b0,quad,rms=to_today(m,beta,alpha,t,FNU,alignment=c,relic_ref=dec)
        omega=alpha*I*WR/(3*am(m))
        total=sum(omega)
        other=(alpha@ref[1])*WR/(3*am(m))
        f=omega/total
        vel=f*beta**2*np.exp(-2*c*b0)
        out.append(['three' if balanced else 'two',m,temperature,epoch[0],int(fine),x,*pad(np.sqrt(alpha)),
                    total,other,1-other/total,*pad(f),dec,bs,b0,rms,vel.sum(),np.dot(c,vel)/vel.sum()])
    return out


def main():
    z,a,r,p,g,R=plasma()
    save('plasma','me_over_T a rho_pair pressure_pair g_entropy comoving_energy',zip(z,a,r,p,g,R))
    rows=[]
    for three,m in [(False,1e-19),(True,1e-19),(True,1e-18)]:
        for dec in (0.,2e6,1.e6,3.e6):
            d=solve(m,three,dec)
            rows.extend(d)
            print(d[-1],flush=True)
        rows.extend(solve(m,three,2.e6,fine=True))
    save('thermal','case mass_eV dec_eV xdec refined cut phi1 phi2 phi3 total_h2 iso_h2 share '
         'f1 f2 f3 b_dec b_star b_today rms_signed_uK trace moment',rows)


if __name__=='__main__':
    main()

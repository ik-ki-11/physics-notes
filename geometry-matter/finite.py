"""Finite amplitude Bianchi I checks and a homogeneous photon quadrupole.

The radiation bath may contain an initially isotropic, collisionless massless
component. This calculation is distinct from the isotropic transfer solver.
Vacuum energy is negligible before the action is matched.
"""
from math import sqrt, exp
import numpy as np
from numpy.polynomial.legendre import leggauss
from scipy.integrate import solve_ivp

from common import save,read,WD,WB,h,TCMB,INV_MPC_EV,OUT
from hot import am,WR,FNU,input_amplitude,action,variation

ZSTAR=1089.95
ASTAR=1/(1+ZSTAR)
AXES=(.9,1.2)
TRIAL=(1e-24,1e-23,1e-22,1e-21,1e-20,1e-19)
# Expansion of integral_0^1 sqrt(exp(b)*(1-t^2)+exp(-2b)*t^2) dt.
UCOEFF=(1.,0.,2/5,-2/21,1/70,1/462,283/128700,-83/60060,-31781/122522400,
        1569223/5866372512,653659/12534984000,-20135483/355069915200,-45793639/4448128608000)
ABSCISSA,WEIGHT=leggauss(32)


def bath(b):
    if abs(b)>.06:
        u=(1+ABSCISSA)**2/4
        p=exp(b)*(1-u)
        q=exp(-2*b)*u
        root=np.sqrt(p+q)
        return WEIGHT@root/2,WEIGHT@((p-2*q)/root)/4
    u=d=0.
    for c in reversed(UCOEFF):
        d=b*d+u
        u=b*u+c
    return u,d


def solve(beta,alpha,baryons,axial=True,free=0.,cuts=(16.,24.,32.,40.),tol=4e-12):
    """Conformal time tau, independent variable x. State y,x^2 y_tau,b,x^2 b_tau."""
    q=beta*beta
    def hubble(x,y,p,b,t):
        L=exp(-2*b)
        g2=1+baryons*x+(alpha/6)*(p*p/(x*x)+x*x*(x*x+q*L)*y*y)+.25*(t/x)**2
        u,d=bath(b) if free and axial else (1.,0.)
        return sqrt(g2+free*(u-1)),L,d
    def rhs(x,state):
        if x==0:
            return (0.,0.,0.,0.)
        y,p,b,t=state
        g,L,d=hubble(x,y,p,b,t)
        return [p/(x*x*g),-x*x*(x*x+q*L)*y/g,t/(x*x*g),
                ((2/3)*alpha*q*L*x*x*y*y-2*free*d)/g if axial else 0.]
    sol=solve_ivp(rhs,[0.,max(cuts)],[1.,0.,0.,0.],method='DOP853',rtol=tol,
                  atol=tol*np.array([.0001,.0001,1e-12,1.e-12]),t_eval=cuts)
    if not sol.success:
        raise ArithmeticError(sol.message)
    rows=[]
    for x,(y,p,b,t) in zip(sol.t,sol.y.T):
        g,L,_=hubble(x,y,p,b,t)
        v=x*y
        vp=g*y+p/x
        w=sqrt(x*x+q*L)
        wp=(x*g-q*L*t/(x*x))/w
        u=sqrt(w)*v
        du=(vp+wp*v/(2*w))/sqrt(w)
        r=(3*x*x-2*q*L)*g*g/(4*w**6)
        # The leading action and one adiabatic correction. The finite cut
        # remains an approximation. Changing the cut tests its effect.
        I=((1+r)*u*u+du*du)/2
        rows.append([x,I,b,t,g,y,p])
    return np.array(rows)


def to_today(m,beta,alpha,last,free,photons=True,alignment=1.,relic_ref=0.):
    """After the cut hold the comoving action fixed. Relics are massless here.
    Photons decouple instantaneously. No reionization or intrinsic quadrupole.
    """
    a0=am(m)
    x0,I,b0,t0,*_=last
    xstar=ASTAR/a0
    assert xstar>x0
    dark=np.sum(alpha*I)*WR/(3*a0)
    vac=(h*h-WB-dark-WR)/WR
    def advance(x1,x2,ini,emit=None):
        def rhs(n,st):
            b,t=st
            x=exp(n)
            u,d=bath(b-relic_ref) if free else (1.,0.)
            up,dp=bath(b-emit) if emit is not None and photons else (1.,0.)
            q=beta**2*np.exp(-2*b*alignment)
            w=np.sqrt(x*x+q)
            g=sqrt(1+free*(u-1)+(1-FNU)*(up-1)+WB/WR*x*a0+np.sum(alpha*I*w)/3
                   +.25*(t/x)**2+vac*(a0*x)**4)
            return [t/(x*g),x/g*(np.sum(2*alpha*alignment*q*I/(3*w))-2*free*d-2*(1-FNU)*dp)]
        sol=solve_ivp(rhs,[np.log(x1),np.log(x2)],ini,method='DOP853',
                      rtol=1e-11,atol=[1e-18,1e-18])
        if not sol.success:
            raise ArithmeticError(sol.message)
        return sol.y[:,-1]
    bs,ts=advance(x0,xstar,[b0,t0])
    bn,tn=advance(xstar,1/a0,[bs,ts],bs)
    # E_em/E_now, after removing monopole expansion, for a fixed observed angle.
    mu=ABSCISSA
    z1=(exp(bs-bn)*(1-mu**2)+exp(2*(bn-bs))*mu**2)**.5
    contrast=1/z1
    value=5/2*(WEIGHT@((contrast/(WEIGHT@contrast/2)-1)*(.5*(3*mu**2-1))))
    return bs,bn,value,1.e6*TCMB*value/np.sqrt(5)


def shoot(m,beta,free=FNU,cuts=(16.,24.,32.,40.),tol=4e-12):
    """Find alpha giving the target direct + response abundance on the axial branch."""
    a0=am(m)
    target=3*WD*a0/WR
    alpha=target/action(beta)
    for _ in range(9):
        ax=solve(beta,alpha,WB/WR*a0,True,free,cuts,tol)
        ratio=alpha*ax[-1,1]/target
        if abs(ratio-1)<1e-9:
            break
        alpha/=ratio
    else:
        raise ArithmeticError('Amplitude iteration failed')
    iso=solve(beta,alpha,WB/WR*a0,False,free,cuts,tol)
    result=[]
    for left,right in zip(iso,ax):
        x,I,b,t,g,*_=right
        final=to_today(m,beta,alpha,right,free)
        total=alpha*I*WR/(3*a0)
        same=alpha*left[1]*WR/(3*a0)
        result.append([m,beta,free,x,sqrt(alpha),total,same,total-same,1-same/total,b,t,
                       *final,beta*a0*m/INV_MPC_EV])
    return np.array(result)


COLUMNS=('mass_eV beta free cut phi total_h2 iso_h2 difference_h2 share b_cut T_cut '
         'b_star b_today quad rms_signed_uK q_Mpc')


def main():
    tests=[]
    for free in (0.,FNU):
        for beta in AXES:
            exact=variation(beta,free=free)[-1,2]
            for alpha in (.01,.001,.0001):
                cuts=[24.,32.]
                a=solve(beta,alpha,0.,True,free,cuts)
                b=solve(beta,alpha,0.,False,free,cuts)
                tests.append([free,beta,alpha,exact,*((a[:,1]-b[:,1])/alpha)])
    save('weak_limit','free beta alpha J J24 J32',tests)
    rows=[]
    ctrl=[]
    for m in TRIAL:
        for beta in AXES:
            for f in (0.,FNU):
                v=shoot(m,beta,free=f)
                rows.extend(v)
                print('%8.1e %.1f %.3f phi=%.8g s=%.8g rms=%.5g uK'%(
                    m,beta,f,v[-1,4],v[-1,8],v[-1,14]),flush=True)
        # Compare a zero-momentum shooting integration to the external solver.
        zero=shoot(m,0.,free=0.,cuts=[32.])[-1]
        if (OUT/'control.csv').exists():
            tab=read('control')
            phi=tab['phi'][tab['mass_eV']==m][0]
            ctrl.append([m,phi,zero[4],sqrt(input_amplitude(m,0.)),zero[4]/phi-1])
    save('finite',COLUMNS,rows)
    if ctrl:
        save('shooting','mass_eV AxiECAMB phi_full phi_RD rel_to_AxiECAMB',ctrl)


if __name__=='__main__':
    main()

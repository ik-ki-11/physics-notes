"""Static past test and an independent scattering calculation for Part II, §§24–25.

The scalar mode obeys Y''+[n^2+(mu^2-1)csch^2(eta/sqrt(2))]Y=0.
Incoming Wronskian is fixed. The perturbation of the squared frequency
is K B, with B sourced by the unperturbed Y. No time integration at
astronomical frequencies is attempted.
"""
import numpy as np
from scipy.integrate import solve_ivp
from scipy.special import loggamma
from scipy.constants import G,c,hbar,eV

from common import H_EV,h,WPHOTON,TCMB,OL_TABLE,MPC,WD,WB,save,dump

SQ=np.sqrt(2.)
CRIT=3/np.sqrt(8.)
M_UNIT=H_EV*np.sqrt(2*OL_TABLE)        # 1/R in eV
ZSTAR=1089.95


def thermal():
    R=hbar*c/eV/M_UNIT
    limit=(OL_TABLE*h*h/WPHOTON)**.25
    X=1025*np.sqrt(G*hbar/c**3)/R
    return dict(photon_h2=WPHOTON,omega_gamma=WPHOTON/h**2,omega_lambda=OL_TABLE,
                R_Mpc=R/MPC,unit_eV=M_UNIT,old_1p6_eV=1.6*M_UNIT,
                expansion_upper=limit,T_upper=limit*TCMB,
                recombination_ratio=((1+ZSTAR)/limit)**4,T_star=TCMB*(1+ZSTAR),
                old_X=X,old_dust_ratio_upper=.005652*X*X,old_full_ratio_upper=2.559*X*X,
                dark_per_baryon=WD/WB)


def coeff(mu,k=2):
    """A_+, A_- for u^(3/2) y = A_+ u^(i omega) + A_- u^(-i omega)."""
    if mu<=CRIT:
        raise ValueError('Oscillatory regime required')
    n=np.sqrt(k*(k+2)+mu**2)
    w=np.sqrt(2*mu**2-2.25)
    a=-1j*n/SQ
    def connection(b):
        return np.exp(b*np.log(2)+loggamma(1+2*a)+loggamma(1-2*b)
                      -loggamma(1+2*a-b)-loggamma(1-b))
    return connection(.5-1j*w),connection(.5+1j*w)


def log_amplitude_ratio(mu,k=2):
    """Log |A_+/A_-| without forming huge coshes or subtracting nearby roots."""
    k2=k*(k+2)
    nu=SQ*np.sqrt(k2+mu**2)
    w=np.sqrt(2*mu**2-2.25)
    delta=(2*k2+2.25)/(nu+w)
    return (-np.pi*w+.5*(np.log1p(np.exp(-2*np.pi*delta))
                          -np.log1p(np.exp(-2*np.pi*(nu+w)))))


def log_bound(mu,k=None):
    """Natural logarithm of the upper bound on |D2/D1|. k=None covers all even k."""
    if mu<=CRIT:
        raise ValueError('Oscillatory regime required')
    f=2*np.log(2)+9./8+9*np.pi/(16*SQ)*np.sqrt(mu**2-1.)
    if k is None:
        v=np.log(2*SQ)-np.pi*np.sqrt(2*mu**2-2.25)
        return np.log(f)+min(0.,v)
    r=k*(k+2)/(k*(k+2)+mu**2)
    q=log_amplitude_ratio(mu,k)
    return np.log(f)+2*np.log(r)+np.log(2.)+q-np.log1p(np.exp(2*q))


def scatter(mu,k=2,start=-23.,end=19.,tol=1e-12):
    """Abel integral and late coefficients using two nonsingular time charts."""
    K=k*(k+2)
    n2=K+mu*mu
    n=np.sqrt(n2)
    omega=np.sqrt(2*mu**2-2.25)
    r=K/n2
    bs=-r/8
    y0=np.exp(-1j*n*start)

    def early(eta,st):
        y,v,b,p,I=st
        u=-1/np.tanh(eta/SQ)
        H=(u-1/u)/SQ
        return [v,-(n2+(mu**2-1)*(u**2-1))*y,p,
                -2*H*p-8*b-r*abs(y)**2/u**2,b*y*y]

    def late(t,st):
        x,v,b,p,I=st
        a=np.exp(-2*t)
        h2=.5*(1-a)**2
        j=2*a/(1-a)
        W=omega**2-1.5*j+(K*a+mu**2*a*(2-a))/h2
        return [v,-j*v-W*x,p,-(3+j)*p-(8*a*b+r*a**2.5*abs(x)**2)/h2,
                b*x*x*a/np.sqrt(h2)]

    def solve(fun,span,ini):
        sol=solve_ivp(fun,span,ini,method='DOP853',rtol=tol,atol=tol*.01)
        if not sol.success:
            raise ArithmeticError(sol.message)
        return sol.y[:,-1]

    y,v,b,p,I=solve(early,[start,-SQ*np.arctanh(.5)],
                    [y0,-1j*n*y0,bs,0.,-bs*y0*y0/(2j*n)])
    H=1.5/SQ
    x,v,b,p,I=solve(late,[np.log(2.),end],[SQ*y,SQ*(v/H+y/2),b,p/H,I])
    ap,am=coeff(mu,k)
    plus=.5*(x+v/(1j*omega))*np.exp(-1j*omega*end)
    minus=.5*(x-v/(1j*omega))*np.exp(1j*omega*end)
    mix=1j*K*I/(2*n)
    direct=mu**2/n2*(abs(ap)**2+abs(am)**2)
    delta=4*mu**2/n2*(mix*np.conj(ap*am)).real
    return np.array([direct,delta,delta/direct,2*b.real**2,abs(I),
                     abs(plus-ap),abs(minus-am),abs(ap/am),np.exp(log_bound(mu,k))])


def main():
    info=thermal()
    info['scatter_columns']='D1 D2 ratio geometry modulus_I err_plus err_minus refl bound'
    rows=[]
    for k in (2,4,16):
        for mu in (1.08,1.2,1.509732,1.509734,1.6,2.,3.,5.,8.,12.):
            x=scatter(mu,k)
            rows.append([k,mu,*x])
    save('scattering','k mu '+info['scatter_columns'],rows)
    save('heavy_bound','mass_eV mu log10_abs_ratio_max log10_abs_ratio_k2',
         [[m,m/M_UNIT,log_bound(m/M_UNIT)/np.log(10),log_bound(m/M_UNIT,2)/np.log(10)]
          for m in [1.6*M_UNIT,5*M_UNIT,1e-31,1e-30,1e-28,1e-26,1e-24,1e-22,1e-20]])
    dump('past',info)
    print(info)


if __name__=='__main__':
    main()

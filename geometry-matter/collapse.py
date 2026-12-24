"""Pre-crossing collapse of a compensated perturbation and its thin lens.

Choose the initial filter once per radius and starting time using the
cold calculation. Apply the same primordial filter to the monopole of
the mixed field. Only the monopole enters this pressureless experiment.
This is a synthetic object, not a model fit to a galaxy.
"""
from math import pi
import numpy as np
from scipy.integrate import simpson,solve_ivp
from scipy.interpolate import CubicSpline
from scipy.optimize import brentq
from scipy.special import spherical_jn
import camb

from common import h,C,MPC,WB,WD,RHO_H2,si,SOLAR,read,save,dump
from streams import Grid,response
from standard import parameters
from combined import BETA,WEIGHT
from hot import am

ZL,ZS=.51,2.
AL=1/(1+ZL)
X_L=np.log(AL)
MASSES=(1.e-19,1.e-20)
RHOM=RHO_H2*(WB+WD)*MPC**3/SOLAR   # Msun / Mpc^3 today
FILTER=.4                            # comoving h^-1 Mpc


def angular(bg):
    lens,src=bg.comoving_radial_distance(np.array([ZL,ZS]))
    ds=src/(1+ZS)
    dls=(src-lens)/(1+ZS)
    dl=lens*AL
    sigma=si.c**2/(4*pi*si.G)*ds/(dl*dls)*MPC/SOLAR  # Msun / Mpc^2
    return dl,ds,dls,sigma


def background(b):
    t=np.linspace(-np.log(110.),X_L,901)
    hbg=CubicSpline(t,np.log(b.h_of_z(np.expm1(-t))))
    def coeff(n):
        return 2+hbg(n,1),.5*(WB+WD)*(100/C)**2*np.exp(-3*n-2*hbg(n))
    return coeff


def fall(initial,velocity,ni,coef,order=2,series=False):
    """y=R/(a r_L), dy/dln a, with growing-mode initial conditions."""
    s=1. if order==2 else 0.
    y=1-initial/3-s*initial**2/21
    v=-velocity*(1/3+2*s*initial/21)
    n=len(y)
    def rhs(t,state):
        f,g=coef(t)
        a,p=state.reshape(2,n)
        return np.r_[p,-f*p-g*(a**-2-a)]
    def stop(t,state):
        return state[0]-.055
    stop.terminal=True
    sol=solve_ivp(rhs,[ni,X_L],np.r_[y,v],events=stop,method='DOP853',
                  atol=1.e-12,rtol=3.e-10,dense_output=series)
    if not sol.success:
        raise ArithmeticError(sol.message)
    if series:
        assert sol.status==0
        return sol
    return sol.y[0,-1]


def initial_shapes(g,responses,zi,R,rl,nk=1201):
    """Fourier monopole. The reference enclosed *linear* contrast is Gaussian."""
    ni=-np.log1p(zi)
    u=np.linspace(0.,min(9.,R*g.kh[-1]),nk)
    k=(u/R).clip(g.kh[0],g.kh[-1])
    x=rl[:,None]*u[None,:]
    filt=3*spherical_jn(1,x)/np.where(x==0.,1.,x)
    filt[x==0]=1.
    weight=(np.sqrt(2/pi)/3)*u**4*np.exp(-.5*u*u)
    cold=WD*g.cold[::2]+WB*g.baryon[::2]
    func=CubicSpline(g.ln[::2],cold,axis=0)
    ci=func(ni)
    smooth=lambda ratio:CubicSpline(np.log(g.kh),ratio)(np.log(k))
    take=lambda ratio:simpson(filt*(weight*smooth(ratio))[None,:],x=u,axis=-1)
    profile=np.exp(-rl**2/2)
    result=[(0.,profile,take(func(ni,1)/ci))]
    for m,change in responses.items():
        delta=CubicSpline(g.ln[::2],change,axis=0)
        result.append((m,profile+take(delta(ni)/ci),take((func(ni,1)+delta(ni,1))/ci)))
    return result


def project(rl,y,R,angular_d,bkpc):
    """Use the enclosed contrast. A boundary term cancels for a compensated lens.
    Truncate the outer tail with a smooth taper covering the last tenth in radius.
    """
    dl,_,_,crit=angular_d
    r=AL*R/h*rl*y
    mean=y**-3-1.
    smooth=np.clip((r/r[-1]-.9)*10.,0.,1.)
    prof=CubicSpline(r,mean*(1-smooth**2*(3-2*smooth)),bc_type='clamped')
    b=bkpc[:,None]/1.e3
    t=np.linspace(0,1,1801)
    z=np.sqrt(r[-1]**2-b*b)*t**2
    a=np.sqrt(b*b+z*z)
    norm=4/3*RHOM/AL**3/crit
    kmean=norm*simpson(prof(a),x=z,axis=1)
    gamma=-norm/2*simpson(prof(a,1)*b*b/a,x=z,axis=1)
    kappa=kmean-gamma
    # Independent thin-shell projection of local density from mass conservation.
    direct=2*RHOM/AL**3/crit*simpson(prof(a)+a*prof(a,1)/3,x=z,axis=1)
    reduced=gamma/(1.-kappa)
    arc=b[:,0]/dl*kmean*180/pi*3600*1000  # milliarcseconds
    enclosed=pi*b[:,0]**2*kmean*crit
    return np.column_stack([bkpc,kmean,kappa,gamma,reduced,enclosed,arc,direct]),mean[-1]


def run(g,responses,b,zi=49.,R=FILTER,n=801,limit=8.,order=2):
    ang=angular(b)
    coef=background(b)
    ni=-np.log1p(zi)
    rl=limit*np.linspace(0.,1.,n)**1.7
    initial=initial_shapes(g,responses,zi,R,rl)
    v0=initial[0][2][0]
    def target(d):
        return fall(np.array([d]),np.array([v0*d]),ni,coef,order)-200.**(-1/3)
    amp=brentq(target,.2/(1+zi),6./(1+zi),xtol=1e-13)
    radii=np.unique(np.r_[np.geomspace(2.,600.,121),10.,30.,50.,100.,200.])
    info,curves,profiles=[],[],[]
    for m,base,speed in initial:
        sol=fall(base*amp,speed*amp,ni,coef,order,True)
        samples=np.linspace(ni,X_L,101)
        yh=sol.sol(samples)[:n]
        sep=np.min(np.diff(yh*rl[:,None],axis=0)/np.diff(rl)[:,None])
        assert sep>0. and yh.min()>.055
        y=yh[:,-1]
        tab,tail=project(rl,y,R,ang,radii)
        prof=CubicSpline(rl,y)
        local=(y*y*(y+rl*prof(rl,1)))**-1
        pick=lambda r:tab[radii==r][0]
        check=max(abs(tab[:,2]-tab[:,-1]))
        info.append([zi,R,n,limit,order,m,amp,amp*base[0],amp*speed[0],y[0]**-3,
                     sep,tail,check,*pick(30.)[1:7],*pick(100.)[1:7]])
        curves.extend([[m,*row] for row in tab])
        profiles.extend(zip([m]*len(rl),rl,AL*R/h*rl*y*1e3,amp*base,y**-3,local))
    return info,curves,profiles


COLS=('zi R n outer order mass_eV cold_amplitude central_initial central_rate central_final '
      'minimum_separation outer_delta lens_check '+' '.join(k+str(b) for b in [30,100] for k in
      ['mean_k','kappa','shear','reduced','excess','mas']))


def main():
    g=Grid()
    b=camb.get_background(parameters())
    a=read('combined')
    cases={}
    for m in MASSES:
        f=a[(a['cut']==48)&(a['mass_eV']==m)&(a['free']>0)&
            (a['fast_fraction']==WEIGHT)&(a['align2']==1)]['fast_today'][0]
        cases[m]=response(g,m,BETA,fractions=[1-f,f])[0]
    first,lens,profiles=run(g,cases,b)
    save('peak_lens','mass_eV b_kpc mean_k kappa shear reduced excess_Msun angle_mas kappa_direct',lens)
    save('peak_profiles','mass_eV r_L_over_R r_phys_kpc mean_initial mean_final local_final',profiles)
    rows=first.copy()
    for kw in [dict(n=1601),dict(limit=12.),dict(zi=29.),dict(zi=99.),dict(order=1),dict(R=.8)]:
        rows.extend(run(g,cases,b,**kw)[0])
    save('collapse',COLS,rows)
    # Separate sensitivity to the subhorizon matching surface from numerical precision.
    alt=[['primary',*row] for row in first]
    for name,options in [('entry1',dict(entry=1.)),('entry10',dict(entry=10.)),
                         ('isotropic',dict(shell=True))]:
        variants={}
        for m in MASSES:
            f=a[(a['cut']==48)&(a['mass_eV']==m)&(a['free']>0)&
                (a['fast_fraction']==WEIGHT)&(a['align2']==1)]['fast_today'][0]
            variants[m]=response(g,m,BETA,fractions=[1-f,f],**options)[0]
        alt.extend([[name,*row] for row in run(g,variants,b)[0]])
    save('peak_matching','variant '+COLS,alt)
    print(np.array(first)[:,[5,7,9,11,12,13,15,17,18]],flush=True)
    dl,ds,dls,sc=angular(b)
    a0=1/50
    dump('peak',dict(lens=ZL,source=ZS,dl=dl,ds=ds,dls=dls,critical_Msun_Mpc2=sc,
                      scale_mass_Msun=4*pi/3*RHOM*(FILTER/h)**3,
                      angular_scale_arcsec=180/pi*3600*.03/dl,
                      fast_to_hubble_initial=[BETA[-1]*am(m)/a0/(a0*b.h_of_z(49.)*FILTER/h)
                                              for m in MASSES]))


if __name__=='__main__':
    main()

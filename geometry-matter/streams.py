"""Finite-q structure test. Subhorizon response with an external radiation source.

This is deliberately not a finite-momentum Einstein-Boltzmann code. It evolves
the difference from a cold CAMB transfer function. The two counterstreams
gravitate together. Photon, neutrino and pre-drag baryon *responses* to that
difference are omitted. A cold matching surface and its variation are explicit.
"""
import numpy as np
import camb
from numpy.polynomial.legendre import leggauss
from scipy.interpolate import CubicSpline
from scipy.integrate import simpson

from common import (h,WB,WD,WNU,AS,NS,C,INV_MPC_EV,save,read,load,dump)
from hot import am,WR
from standard import parameters
from survey import controls,stats,vector,STATS,screen,FLAGS,topower
from waves import ZGRID,index,sample

MASS=(1.e-22,1.e-21,1.e-20,1.e-19)
SHELL=(0.,.9,1.2)
ZDRAG=1059.93
W=WB+WD+WNU


class Grid:
    """Transfer functions at knots and midpoints of a uniform log(a) mesh."""
    def __init__(self,nstep=720,nk=320,nang=10,planes=480):
        p=parameters()
        b=camb.get_background(p)
        self.ctrl=controls()
        ln=np.linspace(np.log(5.e-8),0.,2*nstep+1)
        self.ln=ln
        z=np.expm1(-ln)
        self.step=ln[2]-ln[0]
        # Densify the wiggles, avoid counting nearly duplicate knots.
        kh=np.unique(np.round(np.r_[np.geomspace(1.1e-4,18.,nk),
                      np.linspace(.035,.32,nk//3)],12))
        k=kh*h
        self.k=k
        self.kh=kh
        a=np.exp(ln)
        self.a=a
        Hz=b.h_of_z(z)                  # H/c in inverse Mpc, physical
        self.ah=a*Hz
        self.freq=1/(a**2*Hz)
        self.drag=(z<ZDRAG).astype(float)
        self.G=2+CubicSpline(ln,np.log(Hz))(ln,1)
        self.grav=1.5*(100/C)**2/(a**3*Hz**2)
        self.pois=-1.5*(100/C)**2/a
        vals=b.get_redshift_evolution(k,z,['delta_cdm','delta_tot','Weyl','delta_baryon'],lAccuracyBoost=2)
        self.cold,self.total,self.weyl,self.baryon=vals.transpose(2,1,0).copy()
        self.velocity=CubicSpline(ln,self.cold,axis=0)(ln,1)
        self.ct=load('reference')['cold']
        self.ng=nang
        # Average over mu in [0,1]. The last two rays are diagnostics only.
        roots,weights=leggauss(nang)
        self.mu=np.r_[(1+roots)/2,0.,1.]
        self.wt=weights/2
        self.prepare_projection(b,planes)
        self.D0=self.at_z(self.total[::2])**2*AS*(k/.05)**(NS-1)
        self.L0=self.project(self.weyl[::2]**2)

    def at_z(self,y):
        return CubicSpline(self.ln[::2],y,axis=0)(-np.log1p(ZGRID))

    def prepare_projection(self,b,planes):
        """Bilinear interpolation for L=2..2500, trapezoid rule in log chi."""
        cs=self.ct['chi_star']
        chi=np.geomspace(.1,cs,planes)
        n=-np.log1p(b.redshift_at_comoving_radial_distance(chi))
        l=np.arange(2,2501)[None,:]
        k=(l+.5)/chi[:,None]
        valid=(k>=self.k[0])&(k<=self.k[-1])
        x=np.log(k.clip(self.k[0],self.k[-1]))
        y=np.log(self.k)
        j=np.searchsorted(y,x,side='right').clip(1,len(y)-1)
        u=(x-y[j-1])/(y[j]-y[j-1])
        yi=self.ln[::2]
        i=np.searchsorted(yi,n,side='right').clip(1,len(yi)-1)[:,None]
        f=(n[:,None]-yi[i-1])/(yi[i]-yi[i-1])
        w=(4*np.pi*AS*(l*(l+1))**2*(k/.05)**(NS-1)/k**7*
           ((1-chi/cs)**2/chi**3)[:,None]*np.log(chi[1]/chi[0])*valid)
        w[[0,-1]]/=2
        self.proj=(i,j,u,f,w)

    def project(self,delta_weyl2):
        i,j,u,f,w=self.proj
        p=delta_weyl2
        q=((1-f)*((1-u)*p[i-1,j-1]+u*p[i-1,j])
            +f*((1-u)*p[i,j-1]+u*p[i,j]))
        return np.r_[0.,0.,np.sum(q*w,axis=0)]


def response(grid,m,beta,entry=3.,cut=8.,shell=False,quantum=True,fractions=None,directional_cosines=None):
    """Solve for (d_+, U_+, d_b, U_b). The negative stream is its conjugate.

    D_+ = D_c + d_+, (d/d ln a + i lambda)D_+ = D_c' + U_+.
    The external force is defined to reproduce D_c exactly for cold particles.
    For shell=True all velocity directions, rather than each pair separately,
    source the same potential. This tests an isotropic ensemble.
    """
    g=grid
    carrier=np.atleast_1d(beta)
    frac=np.ones(1) if fractions is None else np.asarray(fractions)
    assert len(carrier)==len(frac) and min(frac)>=0 and abs(frac.sum()-1.)<1e-10
    nr=carrier*am(m)
    if directional_cosines is None:
        q0=nr[:,None,None]*g.k[None,:,None]*g.mu[None,None,:]
    else:
        angles=np.asarray(directional_cosines)
        assert angles.shape==(len(nr),len(g.mu))
        assert np.max(abs(angles))<=1.+1e-14
        q0=nr[:,None,None]*g.k[None,:,None]*angles[:,None,:]
    de=1j*q0
    q2=(g.k**2*INV_MPC_EV/(2*m))[:,None]**2 if quantum else 0.
    st=np.zeros((2*len(frac)+2,*q0.shape[1:]),complex)
    nsteps=(len(g.ln)-1)//2
    mean=np.empty((nsteps+1,len(g.k)))
    power=np.empty_like(mean)
    rays=np.empty((*mean.shape,2))
    quadrupole=np.empty_like(mean)
    active=(g.a[:,None]>=cut*am(m)) & (g.k[None,:]>=entry*g.ah[:,None])
    # Never reset a mode if it leaves the Hubble radius at late times.
    active=np.maximum.accumulate(active,axis=0)
    def avg(y):
        return y[:,:g.ng]@g.wt
    def source(d,db):
        total=d[0].real if len(frac)==1 else np.sum(frac[:,None,None]*d.real,axis=0)
        x=WD*total+WB*db.real
        return avg(x)[:,None] if shell else x
    def record(n):
        x=source(st[:-2:2],st[-2])
        if shell:
            x=np.broadcast_to(x,q0.shape[1:])
        mean[n]=avg(x)
        power[n]=avg(x**2)
        rays[n]=x[:,-2:]
        dw=2*g.total[2*n,:,None]*x/W+(x/W)**2
        quadrupole[n]=5*avg(dw*(1.5*g.mu**2-.5))
    def rhs(i,y,on):
        d,u,db,v=y[:-2:2],y[1:-2:2],y[-2],y[-1]
        S=g.grav[i]*source(d,db)
        h=g.freq[i]
        L=h*de
        D=g.cold[i,:,None]
        F=g.velocity[i,:,None]
        G=g.G[i]
        out=np.empty_like(y)
        out[:-2:2]=u-L*(D+d)
        out[1:-2:2]=-G*u-L*(F+u)+S-h*h*q2*(D+d)
        out[-2]=g.drag[i]*v
        out[-1]=g.drag[i]*(S-G*v)
        return out*on
    record(0)
    dt=g.step
    for n in range(nsteps):
        i=2*n
        on=active[i+1,:,None]
        if on.any():
            a=rhs(i,st,on)
            b=rhs(i+1,st+dt/2*a,on)
            c=rhs(i+1,st+dt/2*b,on)
            d=rhs(i+2,st+dt*c,on)
            st+=dt/6*(a+2*b+2*c+d)
        record(n+1)
    if not np.isfinite(power).all():
        raise ArithmeticError('Unstable integration')
    return mean,power,rays,quadrupole


def evaluate(grid,m,beta,**params):
    g=grid
    A,B,rays,P2=response(g,m,beta,**params)
    # Power is averaged after squaring each real, conjugate-pair density.
    D=g.D0+AS*(g.k/.05)**(NS-1)*g.at_z(2*g.total[::2]*A/W+B/W**2)
    potential_change=(2*g.weyl[::2]*g.pois[::2,None]*A+g.pois[::2,None]**2*B)
    dpp=g.project(potential_change)
    pp=g.ctrl['pp']+dpp
    j=index(3.)
    pk=topower(g.kh,D[j])
    ratio=pk/sample(g.ctrl['k'],g.ctrl['P3'],g.kh)
    relative=D[j]/g.D0[j]
    total=g.at_z(g.total[::2])[j]
    poles=(1+g.at_z(rays)[j]/(W*total[:,None]))**2
    quad=g.at_z(P2)[j]/total**2
    vals=stats(g.ctrl,g.kh,D,pp,g.ct['rd'])
    xb=[.1,1.,10.]
    dirs=sample(g.kh,np.vstack([poles.T,quad,relative]),xb).T
    vals['angular']=dirs
    r=dpp[8:401]/g.ctrl['pp'][8:401]
    vals['max_pp']=max(abs(r))
    vals['pp400']=r[-1]
    brms=np.sqrt(np.dot(np.atleast_1d(beta)**2,params.get('fractions',[1.])))
    vals['q']=brms*am(m)*m/INV_MPC_EV
    vals['slope10']=10*h*am(m)*INV_MPC_EV/(m*am(m)**2)
    vals['wavelength10']=10*h*brms*am(m)*C/(100*np.sqrt(WR))
    vals['ratio']=ratio
    vals['rel']=relative
    vals['dirs']=poles
    vals['quad']=quad
    vals['dp']=dpp
    return vals


def describe(m,beta,c):
    flags=screen(c)
    return [m,beta,c['q'],c['slope10'],c['wavelength10'],*vector(c),
            c['max_pp'],c['pp400'],*c['angular'][-1],*flags,int(all(flags))]


RECORD=('mass_eV beta q_Mpc k10_km phase10 '+STATS+
        ' lens_max lens400 transverse10 parallel10 P2_10 P0_10 '+FLAGS)


def main():
    g=Grid()
    rows,points,curves,directions,variations=[],[],[],[],[]
    ref=g.ctrl['pp']
    save('limber','L CAMB Limber',zip(np.arange(2,len(ref)),ref[2:],g.L0[2:]))
    for m in MASS:
        for beta in SHELL:
            c=evaluate(g,m,beta)
            rows.append(describe(m,beta,c))
            points.append([m,beta,*c['boss'],*c['lens']])
            print('%.1e  %.2f   s8 %.6f  chi %.5f %.5f  band %.6f  dPP %.6g  dir'%(
                m,beta,c['sigma8'],c['boss_chi2'],c['lens_chi2'],c['ratios'][-1],c['max_pp']),
                  c['angular'][-1],flush=True)
            for i,k in enumerate(g.kh):
                curves.append([m,beta,k,c['ratio'][i],c['rel'][i],*c['dirs'][i],c['quad'][i]])
            for k,v in zip([.1,1.,10.],c['angular']):
                directions.append([m,beta,k,*v])
            if beta==.9:
                variations.append(['primary',*describe(m,beta,c)])
                for name,d in [('entry1',dict(entry=1.)),('entry10',dict(entry=10.)),
                               ('cut16',dict(cut=16.)),('isotropic',dict(shell=True))]:
                    v=evaluate(g,m,beta,**d)
                    variations.append([name,*describe(m,beta,v)])
    save('streams',RECORD,rows)
    save('stream_points','mass_eV beta '+' '.join([f'B{i+1}' for i in range(9)]+
                                                 [f'L{i+1}' for i in range(9)]),points)
    save('stream_power','mass_eV beta k_h ratio rel transverse parallel quadrupole',curves)
    save('directions','mass_eV beta k_h transverse parallel quadrupole monopole',directions)
    check=evaluate(g,MASS[-1],0.,quantum=False)
    assert check['max_pp']==0. and max(abs(check['rel']-1))==0.
    # Compare the mixed model with a cold case using the same integration,
    # finite-difference growth estimator, units, and window operations.
    save('matched_cold',STATS+' '+' '.join(f'{q}{i+1}' for q in ['B','L'] for i in range(9)),
         [[*vector(check),*check['boss'],*check['lens']]])
    print('Refining the grid',flush=True)
    g=Grid(1440,480,16,720)
    for m in MASS:
        v=evaluate(g,m,.9)
        variations.append(['refined',*describe(m,.9,v)])
    save('stream_checks','variant '+RECORD,variations)


if __name__=='__main__':
    main()

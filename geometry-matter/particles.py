"""Independent collisionless check of the streaming scale, using CLASS.

This control follows an isotropic *particle* distribution, not the coherent
Klein-Gordon transition or a Bianchi I perturbation. The input mass of the
proxy has no interpretation as the scalar mass. The rms momentum/mass is
fixed to beta*a_m in every width test.
"""
from pathlib import Path
import tempfile
import numpy as np
from scipy.integrate import simpson
from scipy import constants as si
from classy import Class

from common import (WB,WD,WNU,h,TCMB,C,MEAS_Z,AS,NS,TAU,HELIUM,save,CACHE)
from hot import am
from observations import Spectroscopic,Lensing,metrics

K=np.geomspace(0.015,16.,321)
BAND=np.geomspace(8.,12.,201)


def trial(velocity=0.,width=.12,nq=36,method=3,fractions=None):
    q=np.linspace(0,2.5,2501)
    f=np.exp(-.5*((q-1.)/width)**2)
    rms=np.sqrt(simpson(q**4*f,x=q)/simpson(q*q*f,x=q))
    pars={'output':'mPk,lCl','P_k_max_h/Mpc':18.,'z_max_pk':3.5,'l_max_scalars':2500,
          'h':h,'omega_b':WB,'N_ur':2.0308,'T_cmb':TCMB,'YHe':HELIUM,
          'A_s':AS,'n_s':NS,'tau_reio':TAU,'N_ncdm':1,'m_ncdm':'0.06','omega_ncdm':WNU,
          'omega_cdm':WD}
    c=Class()
    CACHE.mkdir(parents=True,exist_ok=True)
    # CLASS filenames are parsed as a comma-separated list.
    with tempfile.TemporaryDirectory() as tmp:
        velocities=np.atleast_1d(velocity)
        if velocities[0]>0:
            fn=Path(tmp)/'psd.dat'
            np.savetxt(fn,np.c_[q,f])
            ms=si.k*TCMB/si.eV*rms/velocities
            n=len(ms)
            f=np.ones(1) if fractions is None else np.array(fractions)
            assert len(f)==n and abs(f.sum()-1)<1.e-10 and min(f)>0
            join=lambda v: ','.join(map(str,v))
            pars.update({'omega_cdm':1e-8,'N_ncdm':n+1,'m_ncdm':join([.06,*ms]),
                'omega_ncdm':join([WNU,*((WD-1.e-8)*f)]),'T_ncdm':'0.71611'+',1.0'*n,
                'use_ncdm_psd_files':'0'+',1'*n,'ncdm_psd_filenames':join([fn]*n),
                'ncdm_quadrature_strategy':'0'+',3'*n,'ncdm_maximum_q':'15.'+',2.0'*n,
                'ncdm_N_momentum_bins':'10'+f',{nq}'*n,'ncdm_fluid_approximation':method})
        c.set(pars)
        c.compute()
        def sigma(z):
            return c.sigma(8./h,z)
        st=.012
        fs=[]
        for z in MEAS_Z:
            vals=[sigma((1+z)*np.exp(-i*st)-1) for i in (-2,-1,1,2)]
            fs.append(np.dot(vals,[1.,-8.,8.,-1.])/(12*st))
        dm=np.array([c.comoving_distance(float(z)) for z in MEAS_Z])
        hz=np.array([c.Hubble(float(z))*C for z in MEAS_Z])
        ell=np.arange(2501)
        dp=c.raw_cl(2500)['pp']*(ell*(ell+1))**2/(2*np.pi)
        rd=c.rs_drag()
        info=metrics(Spectroscopic(),Lensing(),dm,hz,rd,fs,dp)
        info.update(sigma8=c.sigma8(),rd=rd,
                    P=c.get_pk_all(K*h,3.,nonlinear=False)*h**3,
                    band=c.get_pk_all(BAND*h,3.,nonlinear=False)*h**3)
        c.struct_cleanup()
        c.empty()
        return info


def main():
    rows=[]
    shape=[]
    cold=trial()
    def record(m,beta,tag,velocity,w,nq,method,c):
        band=simpson(c['band']/cold['band'],x=np.log(BAND))/np.log(1.5)
        row=[tag,m,beta,velocity,w,nq,method,c['rd'],c['sigma8'],*c['fs'],
             c['growth_chi2'],c['boss_chi2'],c['lens_chi2'],band]
        print(tag,m,w,nq,method,'sigma8, chiB, chiL, band:',c['sigma8'],*row[-3:],flush=True)
        rows.append(row)
        shape.extend([[tag,m,k,t] for k,t in zip(K,c['P']/cold['P'])])
        save('relic','variant mass_eV beta q_over_m width nq method rd sigma8 fs038 fs051 fs061 '
             'chi3 boss9 planck9 band',rows)
        save('relic_power','variant mass_eV k_h rel',shape)
    record(0.,0.,'cold',0.,0.,0,0,cold)
    for m in (1e-19,1e-20,1e-21,1e-22):
        v=.9*am(m)
        for tag,w,nq,method in [('primary',.12,36,3),('fluid',.12,36,2)]:
            record(m,.9,tag,v,w,nq,method,trial(v,w,nq,method))
    for m in (1e-19,1e-20):
        v=.9*am(m)
        for tag,w,nq in [('narrow',.065,64),('refined',.12,60)]:
            record(m,.9,tag,v,w,nq,3,trial(v,w,nq,3))
    v=.9*am(1e-19)/50
    record(0.,0.,'slow',v,.12,36,3,trial(v))


if __name__=='__main__':
    main()

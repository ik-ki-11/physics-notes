"""Run the upstream linear Klein-Gordon + Einstein-Boltzmann solver.

No source modifications. Each case has its own working folder and a
content-derived cache key. The same primordial spectrum is used in all runs.
"""
import argparse
from hashlib import sha256
import os
from pathlib import Path
import re
import shutil
import subprocess

import numpy as np
from scipy.integrate import simpson
from scipy.special import spherical_jn
from scipy.interpolate import PchipInterpolator

from common import CACHE,AS,NS,TAU,H0,h,WB,WD,WNU,HELIUM,MEAS_Z,TCMB
from inputs import AXDIR,AX

# Symmetric steps in ln(a), not in z. At z=0.38 the neighbours do not overlap z=0.51.
STEP=.012
SHELLS=(1.e-28,3.e-28,1.e-27,3.e-27,1.e-26,3.e-26,1.e-25,3.e-25,
        1.e-24,3.e-24,1.e-23,3.e-23,1.e-22,3.e-22,1.e-21,1.e-20,1.e-19)
ZGRID=np.array(sorted([0.,1.,2.,3.,4.,5.,7.,10.,15.,20.,30.,50.,80.,100.]
                      +[(1+z)*np.exp(-i*STEP)-1 for z in MEAS_Z for i in range(-2,3)],reverse=True))


def config(mass,accuracy=1.,switch=10.,fraction=1.):
    """The zero-scalar limit is evaluated independently with CAMB in standard.py."""
    if mass<=0 or not 0<fraction<=1:
        raise ValueError("Use a positive scalar mass and a nonzero fraction.")
    base=(AXDIR/'params.ini').read_text()
    entries=dict(output_root='model',ombh2=WB,omch2=WD,omdah2=WD,omnuh2=WNU,
                 omk=0.,hubble=H0,temp_cmb=TCMB,helium_fraction=HELIUM,
                 use_axfrac='T',axfrac=fraction,m_ax=mass,movH_switch=switch,
                 do_nonlinear=0,number_of_threads=1,feedback_level=1,
                 re_optical_depth=TAU,k_eta_max_scalar=12000,l_max_scalar=2800,
                 transfer_high_precision='T',transfer_kmax=18.,
                 transfer_k_per_logint=round(36*accuracy),transfer_num_redshifts=len(ZGRID),
                 accuracy_boost=accuracy,l_accuracy_boost=accuracy,l_sample_boost=accuracy)
    entries.update({'scalar_amp(1)':AS,'scalar_spectral_index(1)':NS})
    base=re.sub(r'(?im)^\s*transfer_(?:redshift|filename|matterpower)\(\d+\)\s*=.*$','',base)
    for key,value in entries.items():
        base,count=re.subn(r'(?im)^ *'+re.escape(key)+r' *=.*$',key+' = '+str(value),base)
        if count>1:
            raise ValueError(key)
        if count==0:
            base+='\n'+key+' = '+str(value)+'\n'
    for i,z in enumerate(ZGRID,1):
        base+=f'\ntransfer_redshift({i}) = {z:.14g}\ntransfer_filename({i}) = T{i}.dat\n'
        base+=f'transfer_matterpower({i}) = P{i}.dat\n'
    return base


def run(mass,accuracy=1.,switch=10.,fraction=1.,redo=False):
    source=config(mass,accuracy,switch,fraction)
    binary=AXDIR/'camb'
    ident=sha256((AX+source).encode()+binary.read_bytes()).hexdigest()[:20]
    work=CACHE/'models'/ident
    work.mkdir(parents=True,exist_ok=True)
    marker=work/'complete'
    if redo or not marker.exists():
        print('Run AxiECAMB:',mass,'fraction',fraction,'accuracy',accuracy,'m/H',switch,flush=True)
        marker.unlink(missing_ok=True)
        (work/'model.ini').write_text(source)
        template='HighLExtrapTemplate_lenspotentialCls.dat'
        shutil.copyfile(AXDIR/template,work/template)
        with (work/'run.log').open('w') as stream:
            subprocess.run([str(binary),'model.ini'],cwd=work,stdout=stream,stderr=subprocess.STDOUT,
                           check=True,env=dict(os.environ,OMP_NUM_THREADS='1'))
        if not (work/'model_lenspotentialCls.dat').exists() or 'sigma8' not in (work/'run.log').read_text():
            raise RuntimeError((work/'run.log').read_text()[-950:])
        load_run(work)
        marker.write_text(ident)
    return work


def load_run(work):
    log=(work/'run.log').read_text()
    def scalar(key,default=None):
        v=re.search(re.escape(key)+r'\s*=\s*([-+0-9.Ee]+)',log)
        if not v and default is None:
            raise ValueError((key,log[:450]))
        return float(v.group(1)) if v else default
    table=np.loadtxt(work/'model_lenspotentialCls.dat')
    if (table[-1,0]<2500 or not np.all(np.diff(table[:,0])==1)
            or not np.isfinite(table).all()):
        raise ValueError('Unusable lens potential')
    pp=np.zeros(2501)
    pp[2:]=table[:2499,5]
    transfers=np.stack([np.loadtxt(work/f'model_T{i}.dat') for i in range(1,len(ZGRID)+1)])
    k=transfers[0,:,0]
    if (not np.isfinite(transfers).all() or not np.all(np.diff(k)>0)
            or not np.allclose(transfers[:,:,0],k) or k[-1]<10.):
        raise ValueError('Incomplete transfer functions')
    sigmas=np.array([float(v) for v in re.findall(r'sigma8 \(all matter\)=\s*([+\-0-9.Ee]+)',log)])
    if len(sigmas)!=len(ZGRID):
        raise ValueError('Redshift count mismatch')
    mass=scalar('Om_ax h^2',0.)
    return dict(k=k,T=transfers,pp=pp,sigmas=sigmas,rd=scalar('r_s(zdrag)/Mpc'),
                phi=scalar('axion phi_ini/Mpl',0.),switch=scalar('movH_switch used',0.),
                omega_ax_h2=mass,omega_c_h2=scalar('Om_c h^2'),
                theta=scalar('100*theta'),zstar=scalar('zstar'))


def get(*args,**kwargs):
    return load_run(run(*args,**kwargs))


def index(z):
    i=np.argmin(abs(ZGRID-z))
    if abs(ZGRID[i]-z)>1e-8:
        raise ValueError(z)
    return i


def spectrum(model,component='total'):
    """Dimensionless power per log wavenumber. k is tabulated in h/Mpc."""
    k=model['k']*h
    T=model['T']
    if component=='total':
        d=T[:,:,8]
    elif component=='clustering':
        d=(WB*T[:,:,2]+model['omega_c_h2']*T[:,:,1]+model['omega_ax_h2']*T[:,:,6])/(WB+WD)
    elif component=='field':
        d=T[:,:,6]
    elif component=='baryons':
        d=T[:,:,2]
    else:
        raise ValueError(component)
    return AS*(k/.05)**(NS-1)*(k*k*d)**2


def sigma(k,delta2,radius=8.):
    x=k*radius
    return np.sqrt(simpson(delta2*(3*spherical_jn(1,x)/x)**2,x=np.log(k),axis=-1))


def growth(y,step=STEP):
    """d y / d ln a at the three central redshifts, order four and order two."""
    i=np.array([index(z) for z in MEAS_Z])
    return ((y[i-2]-8*y[i-1]+8*y[i+1]-y[i+2])/(12*step),
            (y[i+1]-y[i-1])/(2*step))


def sample(k,T,requested):
    if min(requested)<k[0] or max(requested)>k[-1]:
        raise ValueError('No extrapolation')
    return PchipInterpolator(np.log(k),T,axis=-1)(np.log(requested))


if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('m',nargs='*',type=float)
    p.add_argument('--accuracy',type=float,default=1.)
    p.add_argument('--switch',type=float,default=10.)
    args=p.parse_args()
    for m in args.m or SHELLS:
        model=get(m,args.accuracy,args.switch)
        estimates=sigma(model['k'],spectrum(model))
        print(m,model['rd'],model['phi'],estimates[-1],growth(estimates)[0],
              max(abs(estimates-model['sigmas'])),flush=True)

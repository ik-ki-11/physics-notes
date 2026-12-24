"""Reference calculations with a separate, recent CAMB distribution."""
import argparse
import numpy as np
import camb

from common import (CACHE,H0,WB,WD,WNU,AS,NS,TAU,TCMB,HELIUM,MEAS_Z,
                    save,dump,OUT)
from observations import Spectroscopic,Lensing,metrics,verify_cobaya


def parameters(nonlinear=False,wd=WD,precision=1.):
    p=camb.CAMBparams()
    p.set_cosmology(H0=H0,ombh2=WB,omch2=wd,omk=0.,mnu=None,omnuh2_active=WNU,
                    nnu=3.044,YHe=HELIUM,TCMB=TCMB,tau=TAU,num_massive_neutrinos=1)
    p.InitPower.set_params(As=AS,ns=NS,pivot_scalar=.05)
    p.set_accuracy(AccuracyBoost=precision,lAccuracyBoost=precision,lSampleBoost=precision)
    p.set_for_lmax(2800,lens_potential_accuracy=1,nonlinear=nonlinear)
    if nonlinear:
        p.NonLinearModel.set_params(halofit_version='mead2020')
    p.set_matter_power(redshifts=[3.,.61,.51,.38,0.],kmax=12.,
                       nonlinear=False,k_per_logint=24,silent=True)
    p.NonLinear=camb.model.NonLinear_lens if nonlinear else camb.model.NonLinear_none
    return p


def evaluate(nonlinear=False,wd=WD,precision=1.):
    p=parameters(nonlinear,wd,precision)
    res=camb.get_results(p)
    pp=res.get_lens_potential_cls(2500)[:,0]
    pars=res.get_derived_params()
    fs=res.get_fsigma8()[-2:0:-1]
    dm=res.comoving_radial_distance(MEAS_Z)
    hz=res.hubble_parameter(MEAS_Z)
    rd=pars['rdrag']
    info=metrics(Spectroscopic(),Lensing(),dm,hz,rd,fs,pp)
    info.update(rd=rd,dm=dm,hz=hz,sigma8=res.get_sigma8_0(),zstar=pars['zstar'],
                omega_lambda=res.get_Omega('de'),omega_m=1-res.get_Omega('de')-
                res.get_Omega('photon')-res.get_Omega('neutrino'),H0=H0,wd=wd,
                tau=TAU,ns=NS,As=AS,chi_star=res.comoving_radial_distance(pars['zstar']))
    k,z,P=res.get_linear_matter_power_spectrum(hubble_units=True,k_hunit=True)
    return info,pp,k,P


def main(check=False):
    out={'camb':camb.__version__}
    spec=[]
    for label,nl,w in [('cold',False,WD),('mead',True,WD),('low',False,0.)]:
        print('Computing',label,flush=True)
        row,pp,k,pk=evaluate(nl,w)
        out[label]=row
        spec.append(pp)
        if label=='cold':
            save('reference_power','k_h P0 P038 P051 P061 P3',zip(k,*pk))
        print(row,flush=True)
    save('reference_lens','L cold mead low',zip(np.arange(2501),*spec))
    if check:
        results=verify_cobaya(spec)
        print('Official vs local:',results)
        np.testing.assert_allclose(results[:,0],results[:,1],rtol=2e-11,atol=2e-11)
    dump('reference',out)


if __name__=='__main__':
    args=argparse.ArgumentParser(description=__doc__)
    args.add_argument('--verify',action='store_true')
    main(args.parse_args().verify)

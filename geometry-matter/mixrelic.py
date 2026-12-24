"""Relativistic, isotropic particle controls for the two-wavelength experiment."""
from common import save,read
from combined import BETA,WEIGHT
from hot import am
from particles import trial,K,BAND
import numpy as np
from scipy.integrate import simpson


def main():
    cold=trial()
    table=read('combined')
    rows=[]
    curves=[]
    for m in (1e-19,1e-20):
        choose=table[(table['mass_eV']==m)&(table['fast_fraction']==WEIGHT)&
                     (table['free']>0)&(table['align2']==1)&(table['cut']==48)]
        assert len(choose)==1
        f=choose[0]['fast_today']
        for label,width,nq,scheme in [('full',.12,36,3),('fluid',.12,36,2)]+(
                [('narrow',.075,56,3)] if m==1e-19 else []):
            c=trial(BETA*am(m),width,nq,scheme,[1.-f,f])
            band=simpson(c['band']/cold['band'],x=np.log(BAND))/np.log(1.5)
            rows.append([m,f,label,width,nq,scheme,c['rd'],c['sigma8'],*c['fs'],
                         c['growth_chi2'],c['boss_chi2'],c['lens_chi2'],band])
            curves.extend([[m,label,k,t] for k,t in zip(K,c['P']/cold['P'])])
            print(m,label,band,c['boss_chi2'],c['lens_chi2'],flush=True)
            save('mixed_relic','mass_eV fast_today variant width nq method rd sigma8 fs038 '
                 'fs051 fs061 chi3 boss9 planck9 band',rows)
            save('mixed_relic_power','mass_eV variant k_h rel',curves)


if __name__=='__main__':
    main()

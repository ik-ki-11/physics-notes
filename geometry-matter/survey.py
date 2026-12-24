"""Fixed-amplitude tests of the zero-momentum scalar control.

None of the statistics below is a posterior. In particular a tiny transfer
function with oscillatory nodes invalidates a scale-independent RSD template.
"""
import argparse
import numpy as np
from scipy.integrate import simpson

from common import save,read,dump,load,WD,MEAS_Z
from waves import index,spectrum,sigma,growth,sample,get,SHELLS
from observations import (Lensing,Spectroscopic,metrics,quadratic,
                          LIMIT3,LIMIT9,MIN_SHAPE,MAX_SCALE_SPREAD)
from hot import input_amplitude

RSD_K=np.geomspace(.03,.20,101)
SHORT=np.geomspace(8.,12.,201)
PLOT_K=np.geomspace(.01,16.,240)
PRECISION=(1e-19,1e-22,1e-24,1e-26,1e-27)
BAND_LABELS='P02 P1 P5 band'


def topower(k,D):
    return 2*np.pi**2*D/k**3


def controls():
    c=load('reference')['cold']
    p=read('reference_power')
    pp=read('reference_lens')
    nl=np.ones(len(pp))
    nl[2:]=pp['mead'][2:]/pp['cold'][2:]
    return dict(dm=np.array(c['dm']),hz=np.array(c['hz']),k=p['k_h'],P3=p['P3'],
                pp=pp['cold'],nl=nl,lens=Lensing(),boss=Spectroscopic())


def shape(k,pk,ctrl):
    """Ratios of linear total-matter power at z=3. Band means use log k."""
    points=[.2,1.,5.]
    cold=lambda x:sample(ctrl['k'],ctrl['P3'],x)
    ratio=sample(k,pk,points)/cold(points)
    band=simpson(sample(k,pk,SHORT)/cold(SHORT),x=np.log(SHORT))/np.log(1.5)
    return [*ratio,band]


def stats(ctrl,k,D,pp,rd):
    """D=dimensionless total matter power on ZGRID. PP is already scaled."""
    sg=sigma(k,D)
    fs,low=growth(sg)
    p3=topower(k,D[index(3.)])
    ratios=shape(k,p3,ctrl)
    p=np.sqrt(sample(k,D,RSD_K))
    rate=growth(p)[0]/p[[index(z) for z in MEAS_Z]]
    spread=max(np.ptp(rate,axis=1)/abs(np.median(rate,axis=1)))
    b,l=ctrl['boss'],ctrl['lens']
    vals=metrics(b,l,ctrl['dm'],ctrl['hz'],rd,fs,pp)
    d=vals['lens']-l.d
    c4=quadratic(d[:4],l.cov[:4,:4])
    vals.update(sigma8=sg[-1],diff3=max(abs(fs-low)),ratios=ratios,spread=spread,
                lens_low=c4,lens_rescaled=l.test(pp*ctrl['nl'])[1])
    return vals


def screen(c):
    return [int(c['growth_chi2']<=LIMIT3),int(c['boss_chi2']<=LIMIT9),
            int(c['lens_chi2']<=LIMIT9),int(c['spread']<=MAX_SCALE_SPREAD),
            int(min(c['ratios'])>=MIN_SHAPE)]


def vector(c):
    return [c['sigma8'],*c['fs'],c['growth_chi2'],c['boss_chi2'],c['lens_chi2'],
            c['lens_low'],c['lens_rescaled'],c['A_lens'],c['A_lens_err'],
            c['spread'],*c['ratios'],c['diff3']]


STATS=('sigma8 fs038 fs051 fs061 chi3 boss9 planck9 planck4 nl9 '
       'amplitude amplitude_sd scale_spread '+BAND_LABELS+' step_diff')
FLAGS='growth_ref full_ref lens_ref scale_ref shape_ref all_ref'


def main(extra=True):
    ctrl=controls()
    b,l=ctrl['boss'],ctrl['lens']
    ref=load('reference')
    results,points,curves,diagnostics=[],[],[],[]
    for m in SHELLS:
        a=get(m)
        assert abs(a['omega_ax_h2']-WD)<1.e-6 and a['omega_c_h2']==0
        k=a['k']
        D=spectrum(a)
        c=stats(ctrl,k,D,a['pp'],a['rd'])
        cb=growth(sigma(k,spectrum(a,'clustering')))[0]
        sigma_err=max(abs(sigma(k,D)-a['sigmas']))
        flags=screen(c)
        results.append([m,a['phi'],np.sqrt(input_amplitude(m,0.)),a['omega_ax_h2'],
                        a['rd'],a['theta'],a['zstar'],*vector(c),
                        max(abs(cb-c['fs'])),sigma_err,*flags,int(all(flags))])
        points.append([m,*c['boss'],*c['lens']])
        T=sample(k,topower(k,D[index(3.)]),PLOT_K)/sample(ctrl['k'],ctrl['P3'],PLOT_K)
        curves.extend(zip(np.full_like(PLOT_K,m),PLOT_K,T))
        print('%8.1e  %7.4f  %7.3f %8.3f %9.3f  %7.4f %7.4f  %s' %
              (m,c['sigma8'],c['growth_chi2'],c['boss_chi2'],c['lens_chi2'],
               c['spread'],c['ratios'][-1],flags),flush=True)
    save('control','mass_eV phi phi_rad omega_h2 rd theta100 zstar '+STATS+
         ' cb_diff sigma_err '+FLAGS,results)
    save('predictions','mass_eV '+' '.join([f'B{i+1}' for i in range(9)]+
                                          [f'L{i+1}' for i in range(9)]),points)
    save('power_ratios','mass_eV k_h P3_ratio',curves)
    save('boss_points','z DM_scaled err_DM H_scaled err_H growth err_growth cold_DM cold_H cold_growth',
         zip(MEAS_Z,b.d[::3],np.sqrt(np.diag(b.cov))[::3],b.d[1::3],
             np.sqrt(np.diag(b.cov))[1::3],b.d[2::3],np.sqrt(np.diag(b.sub)),
             *np.array(ref['cold']['boss']).reshape(3,3).T))
    save('lens_points','ell_lo ell_hi ell_eff data sd cold mead low',
         zip(*l.bins.T,l.d,np.sqrt(np.diag(l.cov)),*[ref[j]['lens'] for j in ('cold','mead','low')]))
    dump('criteria',dict(chi3=LIMIT3,chi9=LIMIT9,max_spread=MAX_SCALE_SPREAD,min_shape=MIN_SHAPE,
                         screen_count=len(results),passing=int(sum(i[-1] for i in results))))
    if extra:
        for m in PRECISION:
            for ac,sw,fr in [(1.,10.,1.),(1.5,10.,1.),(1.,20.,1.)]+(
                    [(1.,10.,1.e-4)] if m in (1e-19,1e-22) else []):
                a=get(m,ac,sw,fr)
                c=stats(ctrl,a['k'],spectrum(a),a['pp'],a['rd'])
                diagnostics.append([m,ac,sw,a['switch'],fr,a['phi'],*vector(c)])
        save('precision','mass_eV accuracy switch_in switch_used fraction phi '+STATS,diagnostics)


if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--quick',action='store_true',help='skip alternate solver settings')
    main(not p.parse_args().quick)

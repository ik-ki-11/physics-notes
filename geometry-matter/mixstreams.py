"""Couple all counterstreams to one potential. Keep the primordial amplitude fixed."""
import numpy as np

from common import read,save,WD
from streams import Grid,describe,evaluate,RECORD
from combined import MIXMASS,BETA,WEIGHT


def main():
    t=read('combined')
    g=Grid()
    rows,curves,points,probes=[],[],[],[]
    dd=read('derivative')
    diff=dd[dd['step']==.01][0]
    assert len(t)>0
    for m in MIXMASS:
        sub=t[(t['mass_eV']==m)&(t['cut']==48)&(t['fast_fraction']==WEIGHT)&
              (t['free']>0)&(t['align2']==1)]
        assert len(sub)==1
        x=sub[0]
        s=x['share']
        f=x['fast_today']
        for name,opt in [('primary',{}),('entry1',dict(entry=1.)),('entry10',dict(entry=10.)),
                         ('cut16',dict(cut=16.)),('isotropic',dict(shell=True))]:
            c=evaluate(g,m,BETA,fractions=[1-f,f],**opt)
            rows.append([name,s,x['phi1'],x['phi2'],*describe(m,f,c)])
            if name=='primary':
                points.append([m,*c['boss'],*c['lens']])
                for i,k in enumerate(g.kh):
                    curves.append([m,k,c['ratio'][i],c['rel'][i],*c['dirs'][i],c['quad'][i]])
                probes.append([m,s,s*WD,diff['sigma8']*s,diff['norm3']*abs(s),
                               diff['norm_B']*abs(s),diff['norm_L']*abs(s)])
            print('%.1e %10s  %.6f  %.7g  %.6g  %.6g'%
                  (m,name,c['ratios'][-1],s,c['boss_chi2'],c['lens_chi2']),flush=True)
    g=Grid(1440,480,16,720)
    for m in MIXMASS[-2:]:
        x=t[(t['mass_eV']==m)&(t['cut']==48)&(t['fast_fraction']==WEIGHT)&
            (t['free']>0)&(t['align2']==1)][0]
        f=x['fast_today']
        c=evaluate(g,m,BETA,fractions=[1-f,f])
        rows.append(['refined',x['share'],x['phi1'],x['phi2'],*describe(m,f,c)])
    cols=RECORD.replace(' beta q_Mpc',' fast_today rms_q_Mpc')
    save('mixed_streams','variant share phi1 phi2 '+cols,rows)
    save('mixed_points','mass_eV '+' '.join([f'B{i+1}' for i in range(9)]+
                                             [f'L{i+1}' for i in range(9)]),points)
    save('mixed_power','mass_eV k_h ratio rel transverse parallel quadrupole',curves)
    save('mixed_budget','mass_eV share delta_h2 d_sigma8 norm3 norm_B norm_L',probes)


if __name__=='__main__':
    main()

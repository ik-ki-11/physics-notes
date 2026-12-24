"""Detectability of changing just the mass budget, in a cold transfer template.

For a *physical*, cold-like abundance shift re-compute the expansion, linear
growth and lensing together. Holding h fixed changes Lambda in the flat model.
Removing the field while retaining its quadratic response is not a solution.
"""
import numpy as np
from common import WD,read,save,load
from standard import evaluate
from observations import Spectroscopic,Lensing,quadratic


def shifts(half_step):
    plus=evaluate(wd=WD*(1+half_step))[0]
    minus=evaluate(wd=WD*(1-half_step))[0]
    def derivative(key):
        return (np.array(plus[key])-np.array(minus[key]))/(2*half_step)
    b,l=Spectroscopic(),Lensing()
    B,L=derivative('boss'),derivative('lens')
    slope=lambda x,c: np.sqrt(quadratic(x,c))
    return [half_step,derivative('sigma8'),*derivative('fs'),
            slope(B[2::3],b.sub),slope(B,b.cov),slope(L,l.cov),*B,*L]


def main():
    rows=[]
    for d in (.02,.01,.005):
        v=shifts(d)
        rows.append(v)
        print(v[:8],flush=True)
    save('derivative','step sigma8 fs038 fs051 fs061 norm3 norm_B norm_L '+
         ' '.join(f'{tag}{i+1}' for tag in ['B','L'] for i in range(9)),rows)
    a=read('finite')
    rows2=[]
    for sample in a[(a['cut']==40)&(a['free']>0)]:
        m,beta,s=sample['mass_eV'],sample['beta'],sample['share']
        d8,df1,df2,df3,ng,nb,nl=rows[1][1:8]
        rows2.append([m,beta,s,s*WD,s*d8,s*df1,s*df2,s*df3,abs(s)*ng,abs(s)*nb,abs(s)*nl])
    save('budget','mass_eV beta share delta_h2 d_sigma8 df038 df051 df061 norm3 norm_B norm_L',rows2)


if __name__=='__main__':
    main()

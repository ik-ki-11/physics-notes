"""What is identifiable in actual summary data?

One observation-only growth contrast, then a different question using fixed
Gaussian templates. No independent combination of overlapping samples.
"""
import numpy as np
from scipy.special import ndtr
from common import MEAS_Z,save,dump,read
from observations import Spectroscopic,Lensing,whiten


def main():
    b,l=Spectroscopic(),Lensing()
    contrast=np.array([1.,0.,-1.])
    measured=b.d[2::3]
    w=np.linalg.solve(b.sub,np.ones(3))
    w/=w.sum()
    growth=dict(z=MEAS_Z,observed=measured,weights=w,common=w@measured,
                common_sd=np.sqrt(w@b.sub@w),contrast=contrast@measured,
                contrast_sd=np.sqrt(contrast@b.sub@contrast),cov=b.sub)
    # Direct inversion to remove overall constant: 2 degrees of freedom.
    r=measured-growth['common']
    growth['chi2_flat']=r@np.linalg.solve(b.sub,r)
    dump('growth_contrast',growth)
    print(growth)
    observations=[(b.d[2::3],b.sub),(b.d,b.cov),(l.d,l.cov)]
    resid=[]
    for name,data in [('cold','matched_cold'),('scalar','predictions'),('wave','stream_points'),
                      ('two','mixed_points'),('three','angular_points')]:
        for v in read(data):
            p=[np.array([v[q+str(i)] for i in range(1,10)]) for q in 'BL']
            T=(p[0][2::3],*p)
            res=[whiten(t-d,C) for t,(d,C) in zip(T,observations)]
            for t,(d,C),a in zip(T,observations,res):
                np.testing.assert_allclose(a@a,(t-d)@np.linalg.solve(C,t-d),rtol=1.e-10)
            m=v['mass_eV'] if name!='cold' else 0.
            beta=v['beta'] if name=='wave' else 0.
            resid.append([name,m,beta,*np.concatenate(res)])
    save('residuals','model mass_eV beta '+' '.join(f'{q}{i+1}' for q,n in
         [('G',3),('B',9),('L',9)] for i in range(n)),resid)
    rows=[]
    for name,m,beta,*x in resid[1:]:
        for label,s in [('growth',slice(0,3)),('boss',slice(3,12)),('lens',slice(12,21))]:
            a=np.array(resid[0][3:])[s]
            z=np.array(x)[s]
            d=z-a
            distance=np.linalg.norm(d)
            # Posterior identification is not attempted. This is the optimal
            # success probability with two equally likely fixed Gaussian means.
            rows.append([name,m,beta,label,distance,d@d/(2*np.log(2.)),ndtr(distance/2),
                         z@z-a@a])
    save('separation','model mass_eV beta sample distance KL_bits correct delta_chi2',rows)


if __name__=='__main__':
    main()

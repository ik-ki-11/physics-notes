"""Small derived tables, including the terms responsible for the sign change."""
import numpy as np
from common import WD,read,save,dump,load,INV_MPC_EV
from hot import action,am,WR,FNU,variation
from combined import BETA,WEIGHT
from past import log_bound,CRIT


def kernel(free=True):
    c=read('cross_terms')
    return np.array([[c[(c['target']==i)&(c['source']==j)&(c['cut']==64.)&
                        ((c['free']>0)==free)]['J'][0]/(action(i)*action(j))
                      for j in BETA] for i in BETA])


def main():
    fine=[]
    for b in np.linspace(0.,1.5,61):
        fields=[variation(b,cuts=[36.],free=f,rtol=2e-10)[-1,2]/action(b) for f in (0.,FNU)]
        fine.append([b,*fields])
    save('sign_curve','beta perfect free',fine)
    m=1.e-19
    C=3*WD*am(m)/WR
    c=kernel()
    rows=[]
    for f in np.linspace(0.,1.,201):
        d=np.array([1-f,f])
        pieces=C*c*np.outer(d,d)
        parallel=np.sum(pieces)
        transverse=np.sum(pieces*np.outer([1.,-.5],[1.,-.5]))
        rows.append([f,parallel,transverse,*pieces.ravel()])
    save('mix_curve','fraction parallel transverse ss sf fs ff',rows)
    x=np.geomspace(.01,40.,401)
    s,t=[variation(b,cuts=x,free=FNU) for b in BETA]
    a=C*np.array([1-WEIGHT,WEIGHT])/action(BETA)
    y=[v[:,4]/(x*(x*x+b*b)**.25) for v,b in zip((s,t),BETA)]
    save('history','x y1 y2 b1 b2 rate1 rate2',zip(x,*y,s[:,8]*a[0],t[:,8]*a[1],
                                                 s[:,9]*a[0]/x,t[:,9]*a[1]/x))
    b=np.linspace(CRIT+.00001,10.,450)
    save('envelope','mu all k2',[(x,log_bound(x)/np.log(10),log_bound(x,2)/np.log(10)) for x in b])
    d=np.array([1-WEIGHT,WEIGHT])
    coeff=[]
    for free in (False,True):
        rows=load('mix_bounds')
        bracket=sum(w*np.array(r['kernel']) for w,r in zip(np.outer(d,d).flat,
                   [r for r in rows if r['free']==free]))
        mat=kernel(free)
        opt=np.poly1d([-1,1])
        f=np.poly1d([1,0])
        vals=opt**2*float(mat[0,0])+opt*f*float(mat[0,1]+mat[1,0])+f**2*float(mat[1,1])
        peak=-vals[1]/(2*vals[2])
        coeff.append(dict(free=free,matrix=mat,symmetric=(mat+mat.T)/2,bracket=bracket,
                          coefficient=d@mat@d,components=C*mat*np.outer(d,d),roots=sorted(vals.r),
                          best_fraction=peak,best_share=C*vals(peak)))
    dump('mixture',dict(mass=m,scale=C,examples=coeff,q_Mpc=BETA*m*am(m)/INV_MPC_EV,
                        direct_phi=np.sqrt(a),omega_input=WD))


if __name__=='__main__':
    main()

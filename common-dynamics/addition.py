"""Exactly one more bin, for a specified menu of observables and error rule."""
from dataclasses import replace
import numpy as np
from scipy.special import chdtrc

from study import scan,rates
import shared,blind,fit,envelope
from response import kernel,NOM


def inspect(p,c,add,other=False,params=blind.LOCKED,full=False):
    """One common data-compatibility rule applied before and after restoration."""
    wr,w=shared.raw_weights(p,c)
    t=blind.aperture(.89,params)
    y,dx=blind.scan_ref(t.params)
    exp,W=scan()
    scan_score=np.linalg.norm(dx)
    # Fixed OPAL projection (irrespective of the true mass and width).
    Q,S,*_=shared.energy_weights(exp.fold.s,exp.fold.weight,p.M,p.G,p.opt.photon).sum(1).T/1000
    shift=((W@S)@dx)*p.sd**2
    cell=[]
    total=[]
    orth=[]
    gains=[]
    score=scan_score**2
    n=18
    for block in p.blocks:
        name=block.name
        k=kernel(name,p.opt)
        x=blind.apply(blind.coefficients(t.X),k.moments(*t.params[:2]),k)
        if other:
            x+=blind.cap_change(t,name,p.opt)
        keep=block.target!=0
        a=w[name].copy()
        if not block.pol:
            keep=np.tile(np.r_[False,np.ones(8,bool),False],8)
            keep[10]=add
            if full:
                assert not p.drop and add
                keep[:]=True
            a[~keep]=0.
        else:
            yr=block.observation[keep]
            sd=block.err[keep]
            fitx=x.ravel()[keep]
            g=(fitx@(yr/sd**2))/np.sum((fitx/sd)**2)
            gains.append(1/g)
            x=g*x
            a[~keep]=0.
        delta=x.ravel()-block.observation
        q=(delta/block.err)[keep]
        n+=len(q)
        score+=q@q
        cell.append(max(abs(q)))
        if block.pol:
            total.append(abs(delta[keep].sum())/np.linalg.norm(sd))
            orth.append((a@delta)/np.linalg.norm(a*block.err))
        else:
            v=a*block.err
            orth.append((a@delta+wr*shift)/
                        np.sqrt(.98*(v@v)+.02*np.sum(abs(v))**2+(wr*p.sd)**2))
    proj=np.linalg.norm(orth)
    T=max([*cell,*total,proj,abs(shift)/p.sd])
    return [n,scan_score,shift/p.sd,*cell,*total,*orth,proj,T,score,*gains]


def produce(put):
    kw=dict(central=True,drop=1)
    plan=[]
    for i in range(8):
        for j in (0,9):
            p=shared.Problem(**kw,restore=10*i+j)
            c,u,q=shared.prepare(p)
            out=shared.design_test(p,c)
            plan.append([i+1,rates("lep").energies[i],j+1,u,q[3]/q[5],out[4]])
    pick=max(plan,key=lambda r:r[-2])
    assert pick[0]==2 and pick[2]==1
    put("restore","row E bin proposal template_gap data_gap",plan)
    p=shared.Problem(**kw,restore=10)
    c=shared.prepare(p)[0]
    samples=[]
    for row in (False,True):
        for alternate in (False,True):
            model="high" if alternate else "vector"
            res=inspect(p,c,row,alternate)
            samples.append([model,int(row),*res])
    put("one","model added n scan_norm r_pull LEP_max early_max late_max early_total "
        "late_total unpol early late projection T chi2 inverse_early inverse_late",samples)
    assert all(r[3]<8 and r[-4]<4 for r in samples[:3])
    assert samples[-1][-4]>5.5
    # Conditional Gaussian reference with fixed (not data-dependent) errors.
    # All 16 outer choices, with and without their extra bin. No independence
    # between any two tests of the same data is needed for the union bound.
    cover=[]
    for t in (3.5,4.,4.5,5.,5.5):
        scan_fail=chdtrc(18,64.)
        one=chdtrc(1,t*t)
        triple=chdtrc(3,t*t)
        single=scan_fail+124*one+triple
        both=scan_fail+124*one+2*triple
        all_masks=scan_fail+139*one+32*triple
        cover.append([t,scan_fail,one,triple,single,both,all_masks])
    put("gaussian","T scan one triple single before_after menu",cover)
    # An alternate rule omits polarised data entirely.
    weak=shared.Problem(**kw,restore=10,pol=())
    cw=shared.prepare(weak)[0]
    basic=[]
    for row in (False,True):
        for alternate in (False,True):
            t=inspect(weak,cw,row,alternate)
            basic.append(["high" if alternate else "vector",int(row),*t])
    put("fewer","model added n scan_norm r_pull LEP_max unpol projection T chi2",basic)
    put("fewer_cover","u0 u1 v0 v1 depth test bound Fmin Fmax penalty inside outside",
        envelope.run(weak,cw,8.,4.))
    cells=envelope.run(p,c,8.,5.5)
    put("one_cover","u0 u1 v0 v1 depth test bound Fmin Fmax penalty inside outside",cells)
    st=[]
    for lab,opt in (("baseline",NOM),("flip",replace(NOM,lep_flip=.005)),
                    ("no_bg",replace(NOM,sld_bg=False)),("spread",replace(NOM,sld_spread=.10)),
                    ("smear",replace(NOM,lep_width=.01,sld_width=.02)),
                    ("coarse",replace(NOM,lep_width=.03,sld_width=.03,lep_flip=.01)),
                    ("recoil_off",replace(NOM,recoil=False)),
                    ("photon_98",replace(NOM,photon=.98)),
                    ("photon_95",replace(NOM,photon=.95))):
        p=shared.Problem(**kw,restore=10,opt=opt)
        c,_,q=shared.prepare(p)
        out=shared.design_test(p,c)
        st.append([lab,q[3]/q[5],out[4]])
    put("one_stress","case template_gap data_gap",st)

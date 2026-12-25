"""Keep one direction frozen while varying the observation operator.

Only the specified convex hull of response operators is covered. No claim
about every Gaussian of intermediate width or arbitrary acceptance losses.
"""
from dataclasses import replace
import numpy as np

from response import NOM
from shared import Problem,prepare,design_test,raw_weights
from study import rates
import envelope


def detectors():
    yield "base",NOM
    yield "no_recoil",replace(NOM,recoil=False)
    yield "perfect",replace(NOM,sld_flip=0.,sld_width=0.,sld_bg=False)
    yield "migration",replace(NOM,lep_width=.01,sld_width=.02)
    yield "broad",replace(NOM,lep_width=.03,sld_width=.03)
    yield "flip",replace(NOM,lep_flip=.01,sld_flip=.01)
    yield "stack",replace(NOM,lep_width=.03,sld_width=.03,lep_flip=.01,sld_flip=.01)
    yield "Pplus",replace(NOM,pol_shifts=1.)
    yield "Pminus",replace(NOM,pol_shifts=-1.)


def constants(q,p,c):
    """Keep the original raw weights. Return extrema for the mass cover."""
    q.W=p.W
    q.offset=q.W.T@np.r_[-q.anchor,
        np.concatenate([b.photon if b.pol else b.photon-b.target for b in q.blocks])]
    _,coef=raw_weights(q,c)
    _,_,_,delta,v,rows,out=design_test(q,c)
    block=[]
    for b in q.blocks:
        a=coef[b.name]
        ph=a@b.photon
        L=(b.trans.transpose(0,2,1)@a).reshape(2,len(b.power),-1)
        lo=np.minimum(L.min(2),0.)
        hi=np.maximum(L.max(2),0.)
        block.append((lo,hi,ph))
    return delta,v,block


def produce(put):
    p=Problem(central=True,drop=1,restore=10)
    c=prepare(p)[0]
    bounds=[]
    rows=[]
    for lab,o in detectors():
        q=Problem(central=True,drop=1,restore=10,opt=o)
        delta,z,block=constants(q,p,c)
        bounds.append((delta,block))
        rows.append([lab,o.lep_width,o.sld_width,o.lep_flip,o.sld_flip,o.pol_shifts,
                     int(o.recoil),int(o.sld_bg),delta,z])
    put("hardware","case lep_width sld_width lep_flip sld_flip pol_shift recoil bg "
        "gap_at_zero min_gap",rows)
    result=envelope.run(p,c,8.,5.,bounds)
    put("hardware_cover","u0 u1 v0 v1 depth test bound Fmin Fmax penalty inside outside",result)
    # Allow adversarial additive calibration shifts, measured as fractions
    # of the published central values. Do not change the error bars or weights.
    wr,w=raw_weights(p,c)
    shifts=[]
    for b in p.blocks:
        active=(b.target!=0)
        a=w[b.name]
        v=a*b.err
        z=np.sum(abs(a*b.observation))
        if not b.pol:
            sd=np.sqrt(.98*(v@v)+.02*sum(abs(v))**2+(wr*p.sd)**2)
            count=0.
            eps=.03
        else:
            sd=np.linalg.norm(v)
            count=b.observation[active].sum()/np.linalg.norm(b.err[active])
            eps=.005
        shifts.append([b.name,eps,z,sd,sd/z,eps*count,eps*z/sd])
    assert np.linalg.norm([t[-1] for t in shifts])<1 and max(t[-2] for t in shifts)<1
    put("bias","block allowance absolute scale single_fraction total_shift projected_shift",shifts)

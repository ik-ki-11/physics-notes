"""A tensor moment test and a three-wavelength counterexample.

The exact cancellation concerns the leading nonrelativistic momentum tensor
with prescribed late matter weights, not a temperature or power quadrupole.
"""
import numpy as np
from flint import arb,ctx
from certify import enclosure
from common import dump,load

BETAS=np.array([1.2,8.,12.])
FRACTIONS=np.array([450.,225.,209.])/884
AXES=np.array([1.,1.,-.5])


def ball(bounds):
    lo,hi=bounds
    return arb(f'{lo:.11f}').union(arb(f'{hi:.11f}'))


def outer(u,precision=9):
    scale=10**precision
    return [int((u.lower()*scale).floor().unique_fmpz())/scale,
            int((u.upper()*scale).ceil().unique_fmpz())/scale]


def two():
    A,B,C,D=[ball(r['kernel']) for r in load('mix_bounds') if r['free']]
    a,c,e=-A,(B+C)/2,-D
    u,v=arb('1.44'),arb(16)
    assert a>0 and e>0 and c>0 and c*c>a*e
    K=(c*c-a*e)/(a*v*v+2*c*u*v+e*u*u)
    # A deliberately conservative lower target for the 3:1 coefficient.
    anisotropy=(arb('0.28535')/K).sqrt()/arb('5.08')
    return dict(K=outer(K),requirement=outer(anisotropy))


def triple():
    ctx.prec=260
    w=[arb(450)/884,arb(225)/884,-arb(209)/1768]
    bs=[arb(6)/5,arb(8),arb(12)]
    assert sum(x*y*y for x,y in zip(w,bs)).contains(0)
    # Check the same rational equality exactly, after multiplying by 884.
    assert 450*36 + 225*64*25 == 209*72*25
    result=[]
    for free in [False,True]:
        rows=[]
        net=arb(0)
        for i,g in enumerate(bs):
            for j,h in enumerate(bs):
                q=enclosure(g,64,32,42,h,free,sharp_free=True)
                print(free,q['beta'],q['source'],q['kernel'],flush=True)
                if i==j:
                    assert q['kernel'][1]<0
                net+=w[i]*w[j]*ball(q['kernel'])
                rows.append(q)
        assert net>0
        result.append(dict(free=free,bracket=outer(net),entries=rows))
    fourth=FRACTIONS*BETAS**4
    result=dict(two=two(),beta=BETAS,weights=FRACTIONS,directions=AXES,
                second_per_axis=FRACTIONS[-1]*72.,fourth_z=sum(fourth[:2]),
                fourth_x=fourth[-1]/2,three=result)
    dump('balance',result)
    print(result['two'],[u['bracket'] for u in result['three']])


if __name__=='__main__':
    triple()

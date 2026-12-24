"""Recover the even part of a compact velocity measure from finite probes.

This is a synthetic free-streaming thought experiment. It has no access to
individual particle velocities, and makes no use of BOSS or Planck spectra.
The inference routines only see cosine readings and the sampling interval.
"""
import math
import numpy as np
from itertools import product
from common import save,dump,read

H=np.pi/16.


def observe(V,w,s):
    return float(np.cos(V@np.asarray(s))@w)


def fixture():
    """A simulator. Make and record observations before attempting inversion."""
    from balance import FRACTIONS,BETAS
    z,v,x=BETAS
    a,b,c=FRACTIONS
    V=np.array([[0.,0.,z],[0.,0.,v],[x,0.,0.],[0.,x,0.]])
    w=np.array([a,b,c/2,c/2])
    # Each vector represents an equal mixture of the two signs.
    probes=[]
    marginal=[]
    for axis,label in zip(np.eye(3),'xyz'):
        recorded=[1.]
        for n in range(1,10):
            value=observe(V,w,n*H*axis)
            probes.append((label,n,*map(int,axis),value))
            recorded.append(value)
            if n>=3 and n%2:
                try:
                    recon=recover(np.array(recorded))
                except ValueError:
                    continue
                marginal.append(recon)
                break
        else:
            raise ArithmeticError('No calibrated axis witness by the probe budget')
    _,take=design([r['measure'] for r in marginal],min(r['orders'] for r in marginal))
    n=take[0]
    for u,v in product((1,-1),repeat=2):
        d=np.array([1,u,v])
        probes.append(('diag',n,*d,observe(V,w,n*H*d)))
    save('probes','axis n dx dy dz reading',probes)
    return V,w


def moment(g):
    """Binomial identity for sin^(2j)(phase/2). g[0]=1."""
    values=[]
    for j in range(len(g)):
        values.append(sum((2 if k else 1)*(-1)**k*math.comb(2*j,j-k)*g[k]
                          for k in range(j+1))/4**j)
    return np.array(values)


def chebmean(m,j):
    """Expectation of cos(j phase) from moments using the Chebyshev recurrence."""
    z=np.polynomial.Polynomial([1.,-2.])
    P,Q=z*0+1,z
    for _ in range(j):
        P,Q=Q,2*z*Q-P
    return float(P.coef@m[:len(P.coef)])


def endpoint(m,upper=False):
    """Two extremal measures with a given even prefix m_0,...,m_2d.

    Use weight t or 1-t in [0,1] and a monic annihilating polynomial.
    For this example all matrices are nonsingular and all weights positive.
    """
    d=(len(m)-1)//2
    assert len(m)==2*d+1 and d>=1
    r=m[:-1]-m[1:] if upper else m[1:]
    G=r[np.add.outer(np.arange(d),np.arange(d))]
    np.linalg.cholesky(G)
    c=np.r_[np.linalg.solve(G,-r[d:2*d]),1.]
    roots=np.polynomial.polynomial.polyroots(c)
    assert np.isrealobj(roots) and np.all((roots>0)&(roots<1))
    loc=np.sort(np.r_[float(upper),roots])
    weights=np.linalg.solve(np.vander(loc,increasing=True).T,m[:d+1])
    assert min(weights)>0.
    test=lambda j:float(loc**j@weights)
    np.testing.assert_allclose([test(j) for j in range(len(m))],m,rtol=1e-11,atol=1e-13)
    return dict(t=loc,w=weights,speed=2*np.arcsin(np.sqrt(loc))/H,
                next_moment=test(len(m)),polynomial=c,
                next_reading=chebmean(np.r_[m,test(len(m))],len(m)))


def recover(g):
    """Use the first vanishing positive moment test, with no supplied atom count.

    This branch tests for an endpoint at 0 as in the paper. It returns no
    conclusion if its witness fails. Tolerance is for floating roundoff only.
    """
    m=moment(g)
    for j in range(1,(len(m)-2)//2+1):
        low=endpoint(m[:2*j+1])
        if abs(m[2*j+1]-low['next_moment'])<5.e-13:
            return dict(orders=2*j+1,measure=low,alternative=endpoint(m[:2*j+1],True),
                        readings=g,moments=m)
    raise ValueError('No vanishing witness in the supplied exact-data prefix')


def mutual(q):
    """Compare axis marginals with tetrahedral diagonals by subtraction."""
    x,y,z=q
    return float(2-x-y-z+x*y*z)


def design(marginal,min_order):
    # Search for a discriminating diagonal test using the recovered supports.
    choices=[]
    for n in range(1,9):
        worst=min(mutual(np.cos(n*H*np.array(s))) for s in product(*[r['speed'] for r in marginal])
                  if sum(v>1.e-7 for v in s)>=2)
        choices.append([n,max(worst,0.),int(min_order>=n)])
    take=max((v for v in choices if v[-1]),key=lambda v:v[1])
    return choices,take


def invert(probes):
    """Only the probe table is supplied. No weights or velocities from fixture()."""
    result={}
    for i in 'xyz':
        rec=probes[probes['axis']==i]
        assert np.array_equal(rec['n'],np.arange(1,len(rec)+1))
        result[i]=recover(np.r_[1.,rec['reading']])
    marginal=[result[i]['measure'] for i in 'xyz']
    choices,take=design(marginal,min(result[i]['orders'] for i in 'xyz'))
    diag=probes[probes['axis']=='diag']
    assert len(diag)==4 and np.all(diag['n']==take[0])
    assert set(zip(diag['dx'],diag['dy'],diag['dz']))==set((1,u,v) for u,v in product((1,-1),repeat=2))
    for j,i in enumerate('xyz'):
        assert (np.column_stack([probes[k] for k in ('dx','dy','dz')])[probes['axis']==i]
                ==np.eye(3)[j]).all()
    gap=2.-sum(result[i]['readings'][int(take[0])] for i in 'xyz')+diag['reading'].mean()
    if abs(gap)>5.e-12:
        raise ValueError('Axis alignment not certified by these measurements')
    velocities,weights=[],[]
    for axis,r in zip(np.eye(3),marginal):
        for u,p in zip(r['speed'][1:],r['w'][1:]):
            velocities.append(axis*u)
            weights.append(p)
    assert abs(sum(weights)-1)<2.e-11
    V,w=np.array(velocities),np.array(weights)
    return result,choices,gap,V,w


def main():
    V,w=fixture()
    probes=read('probes')
    result,choices,gap,A,p=invert(probes)
    # Out-of-sample probes are generated after recovery, off the sampling grid.
    check=[]
    for i in range(1,41):
        s=np.array([np.sin(i),np.cos(1.3*i),np.sin(2.1*i)])*.07*i
        check.append([*s,observe(V,w,s),observe(A,p,s)])
    err=max(abs(x[-1]-x[-2]) for x in check)
    assert err<2.e-10
    save('unseen','sx sy sz truth prediction',check)
    save('diagonals','n minimum_gap axes_available',choices)
    # An explicit measure with exactly the same 1-D marginals and a different joint law.
    # Replace delta of x-only and fast-z-only by a joint component plus zeros.
    d=.05
    C=np.vstack([V,V[1]+V[2],np.zeros(3)])
    b=np.r_[w[0],w[1]-d,w[2]-d,w[3],d,d]
    alt=np.array([observe(C,b,H*r['n']*np.array([r['dx'],r['dy'],r['dz']])) for r in probes])
    delta=alt-probes['reading']
    save('comparison','index axis n recovered other difference',
         [(i+1,a['axis'],a['n'],a['reading'],y,diff)
          for i,(a,y,diff) in enumerate(zip(probes,alt,delta))])
    assert max(abs(delta[:11]))<1.e-13 and abs(delta[11:].mean()-.1)<1.e-12
    alias=A.copy()
    alias[0,0]+=2*np.pi/H
    pred=np.array([observe(alias,p,H*r['n']*np.array([r['dx'],r['dy'],r['dz']])) for r in probes])
    assert max(abs(pred-probes['reading']))<1.e-10
    # For n=2 and 4 <= |v| <= 12, 1-cos(n h v) >= 1.
    epsilon=1.e-5
    dump('inverse',dict(H=H,marginals=result,diagonal_gap=gap,other_gap=delta[11:].mean(),
                        vectors=A,weights=p,max_holdout=err,alias_error=max(abs(pred-probes['reading'])),
                        alias_holdout=float(abs(observe(alias,p,[H/2,0.,0.])-observe(A,p,[H/2,0.,0.]))),
                        epsilon=epsilon,broad_overlap_upper=4*epsilon))
    print('Inferred axes, absolute speeds, and weights')
    print(np.column_stack([A,p]))
    print('Gaps:',gap,delta[11:].mean(),'Held-out maximum:',err)


if __name__=='__main__':
    main()

"""How many extra cosine observations? Exact support and noise are different tasks.

The first eleven probes are fixed throughout. A probe is one cosine expectation,
with integer indices in [-3,3] x [-3,3] x [-5,5], modulo overall sign.
Only the finite rank enumeration uses Arb. Its determinant bounds are integer
inequalities. The stability proof for the three added probes is analytic.
"""
from itertools import combinations, product
from math import comb
import numpy as np
from common import dump,read,save
from inverse import H,observe,recover

SINGLE=np.array([1,1,5])
THREE=np.array([[1,1,2],[1,1,-2],[2,2,0]])
FOUR=np.array([[2,i*2,j*2] for i,j in product([1,-1],repeat=2)])
V0=np.array([[12.,0.,0.],[0.,12.,0.],[0.,0.,1.2],[0.,0.,8.]])
P0=np.array([209/2,209/2,450,225])/884
AXES=np.array([n*d for d,m in zip(np.eye(3,dtype=int),[3,3,5]) for n in range(1,m+1)])
N=np.array([s for s in product(range(-3,4),range(-3,4),range(-5,6))
            if sum(v!=0 for v in s)>=2 and next(v for v in s if v)>0])
RT=np.sqrt(2.)
C=1.+1./RT
B=RT/4
D=2.
U=1.-1./RT
FCOEF=np.array([RT-1.25,(1.-RT)/2,-.25])
COEF=np.r_[np.tile(D*FCOEF-[1.,B,0.],2),[0.,-1.,0.,0.,0.],.5,.5,B]
OFFSET=2.+B+2.*D*U
L1=np.sum(np.abs(COEF))
GAP=.5


def readings(V,p,n):
    return np.cos((H*n)@V.T)@p


def marginal_candidates(raw):
    """No directions or weights supplied to the inference other than the axis table."""
    grids=[]
    speeds=[]
    weights=[]
    for direction,axis in zip('xyz',np.eye(3)):
        part=raw[raw['axis']==direction]
        r=recover(np.r_[1.,part['reading']])['measure']
        grids.append(np.r_[-r['speed'][1:],r['speed']])
        for s,w in zip(r['speed'][1:],r['w'][1:]):
            speeds.append(s*axis)
            weights.append(w)
    possible=np.array([v for v in product(*grids) if sum(abs(q)>1.e-8 for q in v)>1])
    score=2.-np.cos(H*N[:,None,:]*possible).sum(axis=2)+np.cos((H*N)@possible.T)
    return np.array(speeds),np.array(weights),score.min(axis=1)


def infer12(axis_table,n,new_reading):
    """Reject incompatible extra probes. Round-off tolerances are not noise bars."""
    V,p,minima=marginal_candidates(axis_table)
    i,=np.flatnonzero((N==n).all(axis=1))
    if minima[i]<=1.e-8:
        raise ValueError('A single reading here does not certify axis support')
    if abs(1.-p.sum())>1.e-10 or abs(observe(V,p,H*n)-new_reading)>1.e-10:
        raise ValueError('Not the identified axial distribution')
    return V,p


def witness(V):
    """Pointwise, no speed grid assumed. Compare the kernel with its minorant."""
    angles=V*H
    c=np.cos(angles)
    u,v=1.-c[:,0],1.-c[:,1]
    w=1.-np.cos(2*angles[:,2])
    pplus=1.-np.cos(angles[:,0]+angles[:,1])
    a,b=angles[:,0],angles[:,1]
    T=1.-np.cos(a)-np.cos(b)+np.cos(a+b)
    T+=B*(1.-np.cos(2*a)-np.cos(2*b)+np.cos(2*(a+b)))
    K=T+w*pplus+D*(u*(u-C)**2+v*(v-C)**2)
    return K,(RT-1)*u*v+w*pplus+u*(u-C)**2+v*(v-C)**2


def tilted(t):
    """Keep the one added (1,1,5) measurement fixed while hiding O(t) oblique mass."""
    angle=3*np.pi/4
    d=np.cos(angle)-np.cos(angle+t)
    a=P0[0]
    q=a*d/(1.+d)
    V=np.vstack([V0,[12,0,8],[0,0,0]])
    V[0,1]=t/H
    p=np.r_[P0,q,q]
    p[[0,3]]-=q
    return V,p,q


def trials():
    dirs=np.vstack([AXES,SINGLE,THREE,FOUR])
    base=readings(V0,P0,dirs)
    rows=[]
    for t in [.04,.02,.01,.004,.002,.001,.0001,.00001,.000001]:
        V,p,q=tilted(t)
        vals=readings(V,p,dirs)
        diff=vals-base
        eps=np.max(np.abs(diff[:12]))
        target=(np.sum((np.abs(V)>=4)&(np.abs(V)<=12),axis=1)>=2)
        assert abs(q-p[target].sum())<1.e-15 and abs(diff[11])<5.e-15
        assert abs((P0[0]-q)*(1.-np.cos(3*t))-eps)<5.e-15
        K=OFFSET+np.r_[vals[:11],vals[12:15]]@COEF
        L=2.-sum(vals[[1,4,7]])+np.mean(vals[15:])
        assert q*GAP<=K+1.e-14 and q<=L+1.e-14
        rows.append([t,q,eps,q/np.sqrt(eps),diff[11],K,L])
    save('noise_trials','t hidden max_error_12 hidden_over_sqrt_error delta_extra K L2',rows)
    save('design_probes','nx ny nz G12 G14 G15 reading',
         [[*n,int(i<12),int(i<11 or 12<=i<15),int(i<11 or i>=15),r]
          for i,(n,r) in enumerate(zip(dirs,base))])
    return rows


def signed_rows():
    """Column factors h and individual positive atom weights are removed.

    Columns are the two transverse tilts for each of x, y, slow z, fast z.
    The sine arguments are exact rational multiples of pi. Arb certifies each
    rounded integer. Zero sine values at multiples of pi are handled the same way.
    """
    from flint import arb,ctx
    ctx.prec=128
    scale=100000
    A=[]
    table={}
    for i,num,den in [(0,3,4),(1,3,4),(2,3,40),(2,1,2)]:
        rounded=np.empty(len(N),dtype=np.int64)
        for n in sorted(set(N[:,i])):
            x=scale*(arb.pi()*int(n)*num/den).sin()
            k=round(float(x))
            if not (abs(x-k)<arb(1)/2 and abs(k)<=scale):
                raise ArithmeticError('Unresolved sine interval')
            rounded[N[:,i]==n]=k
            table[f'{int(n)*num}/{den}']=k
        A.extend(rounded*N[:,j] for j in range(3) if j!=i)
    return scale,np.array(A).T,table


def integer_minors():
    """Certify rank 2 for the required pairs and 3 for ALL fully mixed triples.

    For a determinant of order r the rounding error is <= r! r (5/2) (5S)^(r-1).
    The absolute integer determinant and its intermediate values stay below
    6(5S)^3 = 7.5e17, well within signed 64 bits. Discard a tuple only after
    exhibiting one minor above the error bound. No floating rank decision.
    """
    scale,A,table=signed_rows()
    assert 6*(5*scale)**3 < np.iinfo(np.int64).max
    planes=N!=0
    mixed=planes.all(axis=1)
    i,j=np.triu_indices(len(N),1)
    # Same-plane pairs leave an unmeasured axis. A two-axis exchange is invisible.
    missing=(~(planes[i]|planes[j])).any(axis=1)
    pairs=np.stack([i[~missing],j[~missing]],axis=1)
    triples=np.array(list(combinations(np.flatnonzero(mixed),3)),dtype=np.int64)
    results=dict(count=len(N),all_three=int(sum(mixed)),same_plane=int(missing.sum()),
                 scale=scale,sines=table)
    for r,indices,limit in [(2,pairs,10*(5*scale)),(3,triples,45*(5*scale)**2)]:
        initial=len(indices)
        checked=[]
        for cols in combinations(range(A.shape[1]),r):
            if not len(indices):
                break
            if r==2:
                x,y=A[:,cols].T
                a,b=indices.T
                det=x[a]*y[b]-x[b]*y[a]
            else:
                x,y,z=A[:,cols].T
                a,b,c=indices.T
                det=(x[a]*(y[b]*z[c]-y[c]*z[b])+x[b]*(y[c]*z[a]-y[a]*z[c])
                     +x[c]*(y[a]*z[b]-y[b]*z[a]))
            ok=np.abs(det)>limit
            if ok.any():
                checked.append(dict(columns=cols,count=int(ok.sum()),minimum=int(np.abs(det[ok]).min())))
            indices=indices[~ok]
        if len(indices):
            raise ArithmeticError(f'Unresolved {r}-tuples: {len(indices)}')
        results[f'rank{r}']=dict(total=initial,limit=limit,certificates=checked)
    assert results['rank3']['total']==comb(180,3)
    assert results['rank2']['total']+results['same_plane']==comb(258,2)
    return results


def main():
    q=read('probes')[:11]
    assert len(q)==11
    V,w,m=marginal_candidates(q)
    good=N[m>1.e-8]
    assert len(good)==4 and np.all(np.abs(good)==SINGLE)
    val=observe(V0,P0,H*SINGLE)
    v,p=infer12(q,SINGLE,val)
    np.testing.assert_allclose(readings(v,p,FOUR),read('probes')['reading'][11:],atol=1.e-11)
    rows=trials()
    save('design','nx ny nz minimum_gap identifies',
         [[*s,g,int(g>1.e-8)] for s,g in zip(N,m)])
    rank=integer_minors()
    rank.update(single_value=val,min_gap=float(m.max()),offset=OFFSET,coefficients=COEF,
                l1=L1,event_floor=GAP,amplification=L1/GAP)
    dump('rank',rank)
    print('Positive single probes',good.tolist(),'minimum',m.max())
    print('Three-probe bound:',L1,GAP,L1/GAP,'tilted example',rows[3])
    print('Pair/triple ranks',rank['rank2']['total'],rank['rank3']['total'])


if __name__=='__main__':
    main()

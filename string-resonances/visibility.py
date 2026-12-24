"""Ranks of physical coupling maps at fixed Chan-Paton matrix.
The outputs count the linear span excited by pairs at tree level.
The full vector-multiplet calculation assumes unbroken N=4 and Z=0.
"""
from collections import Counter
from fractions import Fraction as Q
from functools import lru_cache
from math import comb,lcm
from angular import partial,residue,multiply
from oscillators import by_helicity


def rank(mat):
    a=[list(map(Q,row)) for row in mat]
    r=0
    for j in range(len(a[0])):
        pivot=next((i for i in range(r,len(a)) if a[i][j]),None)
        if pivot is None:
            continue
        a[r],a[pivot]=a[pivot],a[r]
        for i in range(r+1,len(a)):
            c=a[i][j]/a[r][j]
            a[i]=[x-c*y for x,y in zip(a[i],a[r])]
        r+=1
    return r


@lru_cache(None)
def jacobi_flip(k):
    """P_k^(4,0) by a direct binomial sum, independent of the angular recurrence."""
    out=[Q(0)]*(k+1)
    for p in range(k+1):
        poly=(Q(comb(k+4,p)*comb(k,k-p),2**k),)
        for i in range(k):
            poly=multiply(poly,(1 if i<p else -1,1))
        for i,a in enumerate(poly):
            out[i]+=a
    return tuple(out)


def flipped(poly):
    """Remove ((1-z)/2)^2. Read out d^J_(2,-2) in a fixed phase convention."""
    p=list(poly)
    weights={}
    for k in range(len(p)-1,-1,-1):
        b=jacobi_flip(k)
        v=p[k]/b[-1]
        if v:
            weights[k+2]=v
        for i,x in enumerate(b):
            p[i]-=v*x
    assert not any(p)
    return weights


def even_clifford():
    """Eight fermion creation operators, four spin doublets. Keep even parity."""
    weight=Counter()
    for a in range(5):
        for b in range(5):
            if (a+b)%2==0:
                weight[(a-b)//2]+=comb(4,a)*comb(4,b)
    return {j:weight[j]-weight[j+1] for j in range(3)}


def massive_bosons(orbital):
    """Tensor products of the orbital spins with the even Clifford sector."""
    out=Counter()
    for ell in orbital:
        for s,copies in even_clifford().items():
            for j in range(abs(ell-s),ell+s+1):
                out[j]+=copies
    return out


def grid(n):
    return [(i,j,1) for i in range(n) for j in range(n-i)]


def inner(u,v):
    return sum(x*y for x,y in zip(u,v))


def scaled_gram(n,vectors):
    """Remove square roots by multiplying row and column i by ||v_i||^(n-1).
    Further multiply by a common positive denominator. The rank is unchanged.
    """
    raw=residue(n)
    d=n-1
    common=lcm(*(v.denominator for v in raw))
    poly=[(j,int(common*v),(d-j)//2) for j,v in enumerate(raw) if v]
    def item(u,v):
        x=inner(u,v)
        y=inner(u,u)*inner(v,v)
        return sum(c*x**j*y**p for j,c,p in poly)
    return [[item(u,v) for u in vectors] for v in vectors]


def integer_pivots(mat):
    """Leading minors by fraction-free symmetric elimination."""
    a=[r[:] for r in mat]
    divisor=1
    for k in range(len(a)):
        pivot=a[k][k]
        yield pivot
        if pivot==0:
            return
        for i in range(k+1,len(a)):
            for j in range(k+1,i+1):
                q,r=divmod(pivot*a[i][j]-a[i][k]*a[j][k],divisor)
                assert not r
                a[i][j]=a[j][i]=q
        divisor=pivot


def produce(put,top=24):
    pol=by_helicity(top)
    assert even_clifford()=={0:42,1:27,2:1}
    rows=[]
    totals=[]
    for n in range(1,top+1):
        p=residue(n)
        w0=partial(p)
        w2=partial(p,2)
        flip=flipped(p)
        assert set(flip)==set(w2)
        assert all(flip[j]==(-1)**(n+j+1)*w for j,w in w2.items())
        susy=massive_bosons(w0)
        states=sum(pol[n].values())
        copies=0
        visible=0
        gauge=0
        for j in range(n+2):
            u,v,x=w0.get(j,0),w2.get(j,0),flip.get(j,0)
            gram=[[u,0,0,0],[0,u,0,0],[0,0,v,x],[0,0,x,v]]
            dim=rank(gram)
            assert v>=abs(x) and u>=0
            assert dim==2*(u>0)+(v>0)
            total=pol[n].get(j,0)-pol[n].get(j+1,0)
            assert dim<=susy[j]<=total
            copies+=dim
            gauge+=(2*j+1)*dim
            visible+=(2*j+1)*susy[j]
            rows.append((n,j,u,v,x,dim,susy[j],total))
        d=n*(n+1)//2
        assert copies==2*((n+1)//2)+n
        assert gauge==n*(2*n+5)
        assert visible==128*d
        totals.append((n,d,copies,gauge,visible,states,Q(gauge,states),Q(visible,states)))
    put("ranks","n J equal opposite flip gauge_rank multiplet_boson_copies free_copies",rows)
    put("reach","n directions gauge_copies gauge_states multiplet_bosons free_bosons gauge_fraction multiplet_fraction",totals)
    tests=[]
    for n in range(1,11):
        sites=grid(n)
        mat=scaled_gram(n,sites)
        minors=list(integer_pivots(mat))
        assert len(minors)==len(sites) and min(minors)>0
        extra=sites+[tuple(-x for x in sites[0])]
        new=list(integer_pivots(scaled_gram(n,extra)))
        assert new==minors+[0]
        tests.append((n,len(sites),len(minors),len(str(minors[-1])),new[-1]))
    put("directions","n samples positive_minors determinant_digits extended_determinant",tests)

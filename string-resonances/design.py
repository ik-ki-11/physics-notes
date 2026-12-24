"""Two 21-direction experiments. Certify an icosahedral Gram spectrum in Z[phi].
phi=(1+sqrt(5))/2. A pair (a,b) below represents the number a+b*phi.
No symbolic algebra package or random search is required.
"""
from fractions import Fraction as Q
from itertools import combinations,product
from math import lcm
from mpmath import mp
from visibility import grid
from angular import residue,evaluate,multiply

ONE=(1,0)
ZERO=(0,0)
GOLD=(0,1)


def add(a,b):
    return a[0]+b[0],a[1]+b[1]


def scale(s,a):
    return s*a[0],s*a[1]


def times(a,b):
    x,y=a
    u,v=b
    return x*u+y*v,x*v+y*u+y*v


def conj(a):
    return a[0]+a[1],-a[1]


def vecadd(u,v):
    return tuple(add(x,y) for x,y in zip(u,v))


def difference(u,v):
    return tuple(add(x,scale(-1,y)) for x,y in zip(u,v))


def dot(u,v):
    out=ZERO
    for x,y in zip(u,v):
        out=add(out,times(x,y))
    return out


def half(v):
    # Use a lexicographic rule in the integer ring to pick one of each +/- pair.
    return next(x for x in v if x!=ZERO)>ZERO


def icosahedron():
    vertices=[]
    for i,j in product((1,-1),repeat=2):
        p=(ZERO,scale(i,ONE),scale(j,GOLD))
        for r in range(3):
            vertices.append(p[r:]+p[:r])
    sums=[vecadd(v,w) for v,w in combinations(vertices,2)
          if dot(difference(v,w),difference(v,w))==(4,0)]
    assert len(sums)==30 and len(set(sums))==30
    axes=[v for v in vertices+sums if half(v)]
    assert len(axes)==21 and len(set(axes))==21
    return axes


def entry(v,w):
    """H = diag(||v||^5) G diag(||v||^-5). H and G are similar.
    Return numerator in Z[phi] and a positive rational-integer denominator.
    """
    x=dot(v,w)
    nu=dot(w,w)
    y=times(dot(v,v),nu)
    x2=scale(9,times(x,x))
    a=add(x2,scale(-1,y))
    b=add(x2,scale(-4,y))
    num=times(x,times(a,b))
    for _ in range(5):
        num=times(num,conj(nu))
    norm=times(nu,conj(nu))
    assert norm[1]==0 and norm[0]>0
    return num,40*norm[0]**5


def dot_fast(u,v):
    x=y=0
    for (a,b),(c,d) in zip(u,v):
        x+=a*c+b*d
        y+=a*d+b*c+b*d
    return x,y


def characteristic(axes):
    """Newton identities after clearing denominators. Ascending monomial order."""
    a=[[entry(v,w) for w in axes] for v in axes]
    k=lcm(*(d for row in a for _,d in row))
    mat=[[scale(k//d,num) for num,d in row] for row in a]
    cols=list(zip(*mat))
    power=mat
    trace=[0]
    coeff=[1]
    for m in range(1,len(axes)+1):
        if m>1:
            power=[[dot_fast(row,col) for col in cols] for row in power]
        assert sum(row[i][1] for i,row in enumerate(power))==0
        trace.append(sum(row[i][0] for i,row in enumerate(power)))
        num=-sum(coeff[m-j]*trace[j] for j in range(1,m+1))
        c,r=divmod(num,m)
        assert not r
        coeff.append(c)
    return tuple(reversed([Q(v,k**i) for i,v in enumerate(coeff)]))


def raw_grid():
    return [tuple((x,0) for x in u) for u in grid(6)]


def real_sites(axes):
    phi=(1+mp.sqrt(5))/2
    out=[]
    for u in axes:
        v=[i+j*phi for i,j in u]
        out.append([x/mp.norm(v) for x in v])
    return out


def gram(axes):
    coords=real_sites(axes)
    poly=[mp.mpf(str(c)) for c in residue(6)]
    return mp.matrix([[evaluate(poly,mp.fdot(v,w)) for v in coords] for w in coords])


def produce(put):
    ico=icosahedron()
    factors=[((-81,64),4),((-81,128),5),((6561,-27954,16000),3),((29889,-80342,32000),3)]
    f=(Q(1),)
    for coeff,m in factors:
        for _ in range(m):
            f=multiply(f,[Q(v,coeff[-1]) for v in coeff])
    assert characteristic(ico)==f
    with mp.workdps(65):
        def s(x):
            return mp.nstr(x,28,strip_zeros=False)
        spectra=[]
        coords=[]
        summary=[]
        for label,axes in (("grid",raw_grid()),("icosahedron",ico)):
            g=gram(axes)
            vals=list(mp.eigsy(g,eigvals_only=True))
            assert len(vals)==21 and min(vals)>0
            assert abs(mp.fsum(vals)-21)<mp.mpf("1e-60")
            if label=="icosahedron":
                exact=sorted([v for coeff,m in factors for v in mp.polyroots(coeff[::-1]) for _ in range(m)])
                assert max(abs(x-y) for x,y in zip(vals,exact))<mp.mpf("1e-60")
            for i,v in enumerate(real_sites(axes),1):
                coords.append((label,i,*map(s,v)))
            for i,x in enumerate(vals,1):
                spectra.append((label,i,s(x)))
            tau=vals[0]
            # A unit-diagonal PSD perturbation that loses rank at the exact threshold.
            other=(g-tau*mp.eye(21))/(1-tau)
            assert max(abs(other[i,i]-1) for i in range(21))<mp.mpf("1e-60")
            assert abs(mp.eigsy(other,eigvals_only=True)[0])<mp.mpf("1e-60")
            shift=max(abs(g[i,j]-other[i,j]) for i in range(21) for j in range(21))
            assert shift<=tau/(1-tau)
            summary.append((label,s(tau),s(vals[-1]),s(vals[-1]/tau),s(tau/21),s(shift)))
    put("axes","design i x y z",coords)
    put("eigenvalues","design i lambda",spectra)
    put("design","design minimum maximum condition sufficient_entry_error singular_shift",summary)
    put("characteristic","power coefficient",list(enumerate(f)))

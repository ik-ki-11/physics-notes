"""Exact arithmetic for pole polynomials. Coefficients are in ascending order."""
from collections import defaultdict
from fractions import Fraction as Q
from functools import lru_cache
from math import comb, factorial, gcd


def multiply(a, b):
    out = [Q(0)]*(len(a)+len(b)-1)
    for i,x in enumerate(a):
        if x:
            for j,y in enumerate(b):
                if y:
                    out[i+j] += x*y
    return tuple(out)


def evaluate(poly,z):
    total = 0
    for coefficient in reversed(poly):
        total = total*z+coefficient
    return total


def divisors(n):
    return tuple(d for d in range(1,n+1) if n%d==0)


def sigma(n):
    return sum(divisors(n))


def roots(n,primitive=False):
    """Values of x=-t/s, not z=cos(theta)."""
    return tuple(Q(k,n) for k in range(1,n)
                 if not primitive or gcd(k,n)==1)


@lru_cache(None)
def residue(n,primitive=False):
    """Forward-normalized F or its reduced-denominator factor B."""
    if n<1:
        raise ValueError("Use n>=1")
    p=(Q(1),)
    for x in roots(n,primitive):
        a=1/(2*x)
        p=multiply(p,(1-a,a))
    return p


@lru_cache(None)
def basis(k,m=0):
    """P_k^(0,2m)(z), normalized at 1. Spin J=k+m. m=0 gives Legendre."""
    if k==0:
        return (Q(1),)
    if k==1:
        return (Q(-m),Q(1+m))
    a=0
    b=2*m
    t=2*k+a+b
    den=2*k*(k+a+b)*(t-2)
    u=Q((t-1)*(a*a-b*b),den)
    v=Q((t-1)*t*(t-2),den)
    w=Q(2*(k+a-1)*(k+b-1)*t,den)
    out=list(multiply((u,v),basis(k-1,m)))
    for i,y in enumerate(basis(k-2,m)):
        out[i]-=w*y
    return tuple(out)


def partial(poly,m=0):
    """Strip the shared angular prefactor ((1+z)/2)^m before calling."""
    p=list(map(Q,poly))
    out={}
    for k in range(len(p)-1,-1,-1):
        if not p[k]:
            continue
        v=basis(k,m)
        c=p[k]/v[-1]
        out[k+m]=c
        for j,y in enumerate(v):
            if y:
                p[j]-=c*y
    if any(p):
        raise ArithmeticError("incomplete angular decomposition")
    return dict(sorted(out.items()))


@lru_cache(None)
def legendre_integral(k,j):
    """(2j+1)/2 integral z^k P_j dz, computed by Rodrigues' identity."""
    if k<j or (k-j)%2:
        return Q(0)
    numerator=(2*j+1)*factorial(k)*2**j*factorial((k+j)//2)
    return Q(numerator,factorial((k-j)//2)*factorial(k+j+1))


def project(poly):
    out={}
    for j in range(len(poly)):
        w=sum(x*legendre_integral(k,j) for k,x in enumerate(poly) if x)
        if w:
            out[j]=w
    return out


def casimir(n,primitive=False):
    return sum((1/x for x in roots(n,primitive)),Q(0))


def oscillator_counts(top):
    """24 transverse bosons as a comparison only, never used in the superstring amplitude."""
    a=[1]+[0]*top
    for m in range(1,top+1):
        for _ in range(24):
            for k in range(m,top+1):
                a[k]+=a[k-m]
    r=[0]
    for n in range(1,top+1):
        q,rem=divmod(n*a[n],24)
        if rem:
            raise ArithmeticError("nonintegral logarithmic derivative")
        r.append(q-sum(r[j]*a[n-j] for j in range(1,n)))
    return a,r


def covers(n):
    for d in divisors(n):
        for b in range(d):
            yield (n//d,b,d)


def prime_factors(n):
    return tuple(d for d in divisors(n) if d>1 and len(divisors(d))==2)


def local_score(H):
    """Rank-limit score, a two-index comparison of cover matrices only."""
    a,b,d=H
    s=Q(1)
    for p in prime_factors(a*d):
        if (a%p,b%p,d%p)==(0,0,0):
            return Q(0)
        s/=2
    return s


def accepted(H,x,n):
    a,b,d=H
    u,v=x
    return (a*u+b*v)%n==0 and d*v%n==0


def vertices(n):
    """All vertices of the normalized positive slice with primitive roots.

    Every vertex has support at most the number of independent equations.
    Enumerate full bases, including degenerate vertices with zero entries.
    Used only for small levels.
    """
    from itertools import combinations
    x=[t for t in roots(n,True) if t<Q(1,2)]
    js=list(range((n-1)%2,n,2))
    equations=[[Q(1)]*len(js)]+[
        [evaluate(basis(j),1-2*t) for j in js] for t in x]
    rhs=[Q(1)]+[Q(0)]*len(x)
    out=set()
    for ids in combinations(range(len(js)),len(rhs)):
        a=[[row[j] for j in ids]+[b] for row,b in zip(equations,rhs)]
        for j in range(len(rhs)):
            ii=next((k for k in range(j,len(a)) if a[k][j]),None)
            if ii is None:
                break
            a[j],a[ii]=a[ii],a[j]
            a[j]=[v/a[j][j] for v in a[j]]
            for k in range(len(a)):
                if k!=j:
                    a[k]=[v-a[k][j]*z for v,z in zip(a[k],a[j])]
        else:
            weights=[Q(0)]*len(js)
            for k,row in zip(ids,a):
                weights[k]=row[-1]
            if min(weights)>=0:
                out.add(tuple(weights))
    return js,sorted(out)


def partitions_of(k,cap=None):
    if k==0:
        yield ()
    else:
        for a in range(min(k,cap or k),0,-1):
            for rest in partitions_of(k-a,a):
                yield (a,)+rest


def partition_weight(part,t):
    """Coefficient from exp[(1+t) sum_j u^j/j]."""
    counts=defaultdict(int)
    for i in part:
        counts[i]+=1
    weight=Q(1)
    for i,p in counts.items():
        weight*=Q(1+t,i)**p/factorial(p)
    return weight

"""Exact polynomial and log-polynomial checks for the angular projectors.

Ascending powers of z. The logarithmic companion is atanh(z), on -1<z<1.
No angular grid is used for the rational orthogonality checks.
"""
from fractions import Fraction as F
from functools import lru_cache
from math import comb
import numpy as np

one = (F(1),)
zero = (F(0),)
z = (F(0), F(1))
D = (F(1),F(0),F(-1))


def trim(p):
    a=list(p)
    while len(a)>1 and not a[-1]:
        a.pop()
    return tuple(a) or zero


def add(*terms):
    v=[F(0)]*max(map(len,terms))
    for p in terms:
        for i,t in enumerate(p):
            v[i]+=t
    return trim(v)


def mul(*terms):
    v=one
    for p in terms:
        a=[F(0)]*(len(v)+len(p)-1)
        for i,t in enumerate(v):
            if t:
                for j,u in enumerate(p):
                    if u:
                        a[i+j]+=t*u
        v=trim(a)
    return v


def times(c,p):
    return trim([c*f for f in p])


def minus(p,q):
    return add(p,times(-1,q))


def der(p):
    return trim([i*p[i] for i in range(1,len(p))])


def primitive(p):
    return trim([F(0)]+[v/(i+1) for i,v in enumerate(p)])


def div_D(p):
    x=list(p)
    q=[]
    for i in range(len(x)-2):
        q.append(x[i])
        x[i+2]+=x[i]
    assert not any(x[-2:])
    return trim(q)


def integral(p,a=-1,b=1):
    return sum(c*(b**(i+1)-a**(i+1))/(i+1) for i,c in enumerate(p))


def log_integral(p):
    # Integral of polynomial * atanh(z), from -1 to 1.
    v=F(0)
    h=F(0)
    for i in range(1,len(p),2):
        h+=F(1,i)
        v+=p[i]*h*2/(i+1)
    return v


def flip(p):
    return tuple((-1)**i*c for i,c in enumerate(p))


@lru_cache(None)
def leg(j):
    if j==0:
        return one
    if j==1:
        return z
    return add(times(F(2*j-1,j),mul(z,leg(j-1))),times(-F(j-1,j),leg(j-2)))


@lru_cache(None)
def companion(j):
    # Ferrers Q_j = P_j atanh - companion_j.
    if j==0:
        return zero
    if j==1:
        return one
    return add(times(F(2*j-1,j),mul(z,companion(j-1))),
               times(-F(j-1,j),companion(j-2)))


@lru_cache(None)
def wigner(j,m=1):
    """d^j_mm, independent Jacobi/binomial expansion."""
    assert j>=m>=0
    n=j-m
    neg=minus(z,one)
    pos=add(z,one)
    return times(F(1,2**j),add(*[
        times(comb(n,k)*comb(n+2*m,n-k),mul(*([neg]*(n-k)+[pos]*(k+m))))
        for k in range(n+1)]))


@lru_cache(None)
def intensity(j):
    assert j>0
    d=wigner(j)
    assert d==add(leg(j),times(F(1,j*(j+1)),mul(minus(one,z),der(leg(j)))))
    p=times(F(2*j+1,2),mul(d,d))
    assert integral(p)==1
    return p


@lru_cache(None)
def weight(l):
    """Return W_l = polynomial + log_coefficient*atanh(z)."""
    assert l>=1
    a=der(leg(l))
    A=mul(D,a,a)
    B=mul(a,minus(leg(l),mul(D,der(companion(l)))))
    # h = A*atanh+B, W'=(1-z^2)h'-zh, W(0)=0.
    P=primitive(minus(mul(D,der(A)),mul(z,A)))
    P=add(P,(-sum(P),))
    Q=primitive(add(A,mul(D,der(B)),times(-1,mul(z,B)),times(-1,div_D(P))))
    assert flip(P)==P and flip(Q)==times(-1,Q) and sum(P)==0
    return Q,P


def moment(l,p):
    a,b=weight(l)
    return integral(mul(a,p))+log_integral(mul(b,p))


def w1(x):
    x=np.asarray(x,dtype=float)
    if np.any(abs(x)>1+1.e-12):
        raise ValueError("The argument is a cosine.")
    x=np.clip(x,-1.,1.)
    q=np.arctanh(np.where(abs(x)<1,x,0.))
    return (x*(5-3*x*x)+3*(1-x*x)**2*q)/4


def bk(k):
    return F(6*(4*k+3),(2*k-3)*(2*k-1)*(2*k+1)*(k+1)*(k+2)*(k+3))


def produce(put):
    Q,P=weight(1)
    assert Q==times(F(1,4),add(times(5,z),times(-3,mul(z,z,z))))
    assert P==times(F(3,4),mul(D,D))
    rows=[]
    for j in range(1,25):
        u=j*(j+1)
        p=intensity(j)
        s=integral(p,0,1)-integral(p,-1,0)
        p2=integral(mul(leg(2),p))
        assert p2==F((u-3)**2,u*(4*u-3))
        exact=[moment(l,p) for l in range(1,11)]
        assert exact==[F(int(j==l),2) for l in range(1,11)]
        assert moment(1,flip(p))==-exact[0]
        assert len(minus(p,flip(p)))==2*j
        M=F(1,u)
        short=[]
        for k in range(j+1):
            if k:
                M*=F((2*k+1)**2,4*k*k)*F(4*(u-k*(k+1)),4*u-4*k*k+1)
            assert M==integral(mul(p,leg(2*k+1)))
            short.append(bk(k)*M)
        assert sum(short)==exact[0]
        rows.append([j,s,p2,sum(short[:3]),*exact])
    put("projectors","J FB P2 first_three "+" ".join(f"W{l}" for l in range(1,11)), rows)
    rows=[]
    for l in range(1,11):
        a,b=weight(l)
        for i in range(max(len(a),len(b))):
            rows.append([l,i,a[i] if i<len(a) else 0,b[i] if i<len(b) else 0])
    put("weights","ell power regular log",rows)
    assert moment(1,mul(wigner(2),wigner(3)))==F(3,20)
    assert integral(mul(wigner(2),wigner(3)))==0
    # An even J=1 distribution reproduced exactly using a 2/5 : 3/5 spin-2 mixture.
    # |d^2_01|^2 = 3/2 z^2 (1-z^2). Each density is normalised.
    p11=times(F(1,2),add(intensity(1),flip(intensity(1))))
    p22=times(F(1,2),add(intensity(2),flip(intensity(2))))
    p02=times(F(15,4),mul(z,z,D))
    assert p11==add(times(F(3,5),p22),times(F(2,5),p02))
    assert integral(leg(1))==0
    rows=[]
    for k in range(26):
        n=2*k+1
        assert F(2*n+1,2)*moment(1,leg(n))==bk(k)
        rows.append([k,n,bk(k),float(bk(k)),float(F(1,2)-sum(bk(i) for i in range(k+1)))])
    put("series","k degree coefficient value signed_tail",rows)


if __name__=="__main__":
    from common import output,Path
    import sys
    produce(output(Path(sys.argv[1])))

"""Conditional reconstruction checks. All small-polynomial operations use Q.
These functions build pole data and truncated rows, not new full S matrices.
"""
from fractions import Fraction as Q
from angular import evaluate, multiply, partial, basis, residue
from math import prod


def theta(j,h):
    return 1+(j-1)*h


def mass2(n,h,u):
    return u if n==1 else 2+(n-2)*h


def normalized(n,h):
    """Angular polynomial at spacing h, first positive transfer set to 1."""
    p=(Q(1),)
    for k in range(1,n):
        a=(2+(n-2)*h)/(2*theta(k,h))
        p=multiply(p,(1-a,a))
    return p


def transfer(n,q,h):
    return prod((1-q/theta(k,h) for k in range(1,n)),start=Q(1))


def row(r,b,h,u):
    """Soft normalization fixed to 1. theta_r is the second argument."""
    q=theta(r,h)
    return sum(q*mass2(n,h,u)/theta(n,h)*transfer(n,q,h)/(b+mass2(n,h,u))
               for n in range(1,r+1))


def check_dilation(maximum):
    for j in range(maximum+1):
        # z dP_j/dz = j P_j + sum_{k=j-2,j-4,...}(2k+1)P_k
        coeff=tuple(i*p for i,p in enumerate(basis(j)))
        assert partial(coeff)==({j:Q(j)} if j else {}) | {
            k:Q(2*k+1) for k in range(j-2,-1,-2)}
    for h in (Q(1,5),Q(1,2),Q(1)):
        for n in range(2,maximum+1):
            c=n*h/(2+(n-2)*h)
            shifted=tuple(w/c**k for k,w in enumerate(residue(n)))
            shifted=tuple(w/sum(shifted) for w in shifted)
            assert shifted==normalized(n,h)
            assert min(partial(shifted).values())>=0
            assert min(partial(shifted,2).values())>=0


def produce(put):
    # Test exact coefficient identity after eliminating u. Coefficient j
    # is in ascending powers of h.
    u3=(Q(0),Q(1,3),Q(2,3))
    y=list(multiply(u3,u3))
    for j,v in enumerate(multiply((Q(2),Q(1)),u3)):
        y[j]+=v
    y[0]-=2
    y[1]-=2
    assert tuple(9*x for x in y)==multiply((-2,2),(9,15,7,2))
    check_dilation(30)
    output=[]
    for h,u in [(Q(1),Q(1)),(Q(1,5),Q(4,5)),(Q(1),Q(7,10))]:
        for r in range(1,13):
            t=theta(r,h)
            assert row(r,Q(0),h,u)==1
            lower=row(1,t,h,u)
            upper=row(r,Q(1),h,u)
            if u==h==1:
                assert lower==upper
                assert all(row(r,theta(k,h),h,u)==row(k,t,h,u) for k in range(1,13))
            if h==Q(1,5) and r in (2,3):
                assert (upper==lower)==(r==2)
            output.append((h,u,r,t,mass2(r,h,u),mass2(r,h,u)/t,upper,lower,upper-lower))
    put("crossing","h u n threshold mass_squared relative_scale G_1n G_n1 gap",output)
    angles=[]
    for j in range(1,401):
        h=Q(j,200)
        x3=1/(2+h)
        x6=(1+h)/(2+4*h)
        delta=x3-x6
        assert delta==h*(1-h)/((2+h)*(2+4*h))
        if Q(1,2)<=h<=2:
            assert abs(h-1)<=20*abs(delta)
        angles.append(tuple(float(z) for z in (h,x3,x6,delta)))
    put("overlap","h x31 x62 difference",angles)

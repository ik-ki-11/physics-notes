"""Two angular models with identical ten bin integrals. Exact local existence.

Decimal seeds are numerical solutions, not physical measurements. The output
coherent polynomial is the centre of a box, not the exact root.
"""
from fractions import Fraction as F
from math import comb
import numpy as np
from spin import (z, D, one, intensity, leg, der, mul, wigner, flip,
                  integral, times, add, primitive)
from bins import solve_exact

SEED = """0.661982497017 0.714409083473 0.661449786013 1.035804761271
-0.234974414137 0.322623344046 -2.717873820471 0.266144485771
3.724087679001 1.711525153811"""
RADIUS=F(1,10**9)


def law(name):
    j,code=name.split("_")
    j=int(j)
    if code=="00":
        return times(F(2*j+1,2),mul(leg(j),leg(j)))
    if code=="01":
        return times(F(2*j+1,2*j*(j+1)),mul(D,der(leg(j)),der(leg(j))))
    return intensity(j) if code=="11" else flip(intensity(j))


def value(p,x):
    v=F(0)
    for a in p[::-1]:
        v=v*x+a
    return v


def finite(n,k,p):
    return sum(comb(n,i)*p**i*(1-p)**(n-i) for i in range(k,n+1))


def threshold(p0,p1lo,p1hi):
    """One-sided, nonrandomised binomial test with two specific alternatives."""
    assert 0<p0<p1lo<=p1hi<1
    k=1
    prior=F(0)
    for n in range(1,500):
        while finite(n,k,p0)>F(1,20):
            k+=1
        assert finite(n,k-1,p0)>F(1,20)
        if finite(n,k,p1lo)>=F(4,5):
            return n,k,float(finite(n,k,p0)),float(finite(n,k,p1lo)),float(prior)
        prior=max(prior,finite(n,k,p1hi))
        assert prior<F(4,5)
    raise ArithmeticError("Illustration exceeds search window")


def identify(put,target,witness):
    from frontier import EDGES,cells
    a,b=EDGES[:-1],EDGES[1:]
    normal=sum(target)/5
    inc=times(normal,add(*(times(v,law(name)) for name,v in witness.items()
                           if "_" in name)))
    assert [5*x for x in cells(inc)]==target
    d=[wigner(j) for j in range(2,12)]
    c=list(map(F,SEED.split()))
    amp=add(*(times(h,f) for h,f in zip(c,d)))
    full=mul(amp,amp)
    assert integral(mul(amp,wigner(1)))==0
    res=[5*y-t for y,t in zip(cells(full),target)]
    mat=[list(row) for row in zip(*[[10*x for x in cells(mul(amp,f))] for f in d])]
    iden=[[F(i==j) for j in range(10)] for i in range(10)]
    inv=list(zip(*[solve_exact(mat,row) for row in iden]))
    U=max(sum(map(abs,row)) for row in inv)
    err=max(map(abs,res))
    r=RADIUS
    # |d_j| <= 1 implies |Q(h)| <= 100 r^2, Lipschitz constant 200 r.
    assert U*(err+100*r*r)<r and 200*U*r<1
    put("contraction","residual linv radius image lipschitz",
        [[float(err),float(U),float(r),float(U*(err+100*r*r)),float(200*U*r)]])
    put("coherent_root","J centre radius",[[j,float(x),float(r)] for j,x in enumerate(c,2)])
    # One contributing helicity combination, four equiprobable initial states.
    # T=16 pi sum (2j+1) a_j d_j. Only a fixed-energy normalisation check.
    from lineshape import UNIT
    from common import read,INPUTS
    energy=float(read("high",INPUTS)[0]["E"])
    scale=np.sqrt(128*np.pi*energy**2/(1000*UNIT))/(16*np.pi)
    checks=[]
    for j,h in enumerate(c,2):
        tau=scale*float(h)/(2*j+1)
        diag=np.sqrt(1-4*tau**2)
        S=np.array([[diag,2j*tau],[2j*tau,diag]])
        assert np.allclose(S.conj().T@S,np.eye(2),rtol=0,atol=2.e-15)
        checks.append([j,tau,scale*float(abs(h)+r)/(2*j+1),diag])
    put("unitarity","J transition upper_abs elastic_S",checks)
    per_z=10*r*(2*sum(map(abs,c))+10*r)
    put("matched","z mixture coherent bound",
        [[float(x),float(value(inc,x)),float(value(full,x)),float(per_z)]
         for x in [F(i,200) for i in range(-200,201)]])
    rows=[]
    pa,pb=primitive(inc),primitive(full)
    for i,(lo,hi) in enumerate(zip(a,b)):
        m=target[i]/5
        for t in range(1,20):
            x=lo+F(t,100)
            p=(value(pa,x)-value(pa,lo))/m
            q=(value(pb,x)-value(pb,lo))/m
            err=min(x-lo,hi-x)*per_z/m+abs(cells(full)[i]-m)/m
            # The residual term accounts for using the opposite edge.
            rows.append([i+1,lo,x,hi,p,q,err,m/normal])
    rows.sort(key=lambda row:-abs(row[4]-row[5]))
    i,lo,x,hi,p,q,err,prob=rows[0]
    assert abs(p-q)-err>max(abs(v[4]-v[5])+v[6] for v in rows[1:])
    put("splits","bin low split high mixture_left coherent_left error_bound fraction",
        [[v[0],*map(float,v[1:])] for v in rows])
    from decision import produce
    produce(put,rows,target)
    side="left" if p<q else "right"
    if side=="right":
        p,q=1-p,1-q
    # Outward rounding to make the exact binomial calculations small.
    center=F(round(q*10**7),10**7)
    eps=F(1,10**6)
    assert abs(center-q)+err<eps
    n,k,size,power,prior=threshold(p,center-eps,center+eps)
    put("split_test","bin split side p_null p_alt_lower p_alt_upper n k size power_lower "
        "earlier_power_upper",
        [[i,float(x),side,float(p),float(center-eps),float(center+eps),n,k,size,power,prior]])

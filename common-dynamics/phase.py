"""Common phase freedom in a single channel.

This operation preserves all local helicity bilinears. It is not a proof
of crossing, locality, unitarity in other channels, or a valid UV theory.
"""
from math import factorial,comb
from fractions import Fraction as F
from functools import lru_cache
import numpy as np
from scipy.special import roots_legendre
from study import phi
from blind import LOCKED,gauge,couplings

A=F("2.9811544769950700")
B=F("2.8749639243093076")
MAT=((F("-2.50079447730321"),F("-10.73666510260837")),
     (F("8.10081157275733"),F("5.35447035576730")))


@lru_cache(None)
def moment(n):
    if n%2:
        return F(3,2*(n+2))
    return F(3,4)*(F(1,n+1)+F(1,n+3))


def taylor(k,N):
    tot=[F(0),F(0)]
    # Integrals of z^k times the truncated exponential.
    for n in range(N+1):
        term=sum(comb(n,j)*A**(n-j)*B**j*moment(k+n+2*j) for j in range(n+1))
        tot[n%2]+=(-1)**(n//2)*term/factorial(n)
    return tot


@lru_cache(None)
def bounds(N=55):
    err=(A+B)**(N+1)/factorial(N+1)
    f=taylor(0,N)
    b=[taylor(i,N) for i in (1,3)]
    J=[[-x[1] for x in b],[x[0] for x in b]]
    norm=max(abs(x)+abs(y) for x,y in MAT)
    res=max(map(abs,f))+err
    slope=max(sum(abs(F(int(i==j))-sum(MAT[i][l]*J[l][j] for l in range(2)))
                  for j in range(2)) for i in range(2))+2*norm*err
    r=F(1,10**12)
    # Each entry of the Hessian of either component is bounded by one.
    L=slope+4*r*norm
    image=norm*res+L*r
    assert MAT[0][0]*MAT[1][1]!=MAT[1][0]*MAT[0][1]
    assert L<1 and image<r
    return tuple(map(float,[err,res,norm,slope,r,L,image]))


def energy_switch(s,M,G):
    u,v,_=gauge(M,G)
    x=s/u
    r=v/u
    p=1-1j*r
    y=(p*np.exp(1-p))**-4
    return (x*np.exp(1-x))**4*(y.real-(x-1)*y.imag/r)


def angular(z):
    return float(A)*z+float(B)*z**3


def produce(put):
    put("contraction","tail residual norm inverse_error radius lipschitz image",[bounds()])
    M,G=LOCKED[:2]
    u,v,_=gauge(M,G)
    assert abs(energy_switch(u-1j*v,M,G)-1)<1.e-12
    assert energy_switch(0.,M,G)==0
    z,w=roots_legendre(200)
    unit=np.exp(1j*angular(z))
    rows=[]
    for j in range(1,41):
        b=w@(phi(1,1,z)*phi(j,1,z)*unit)
        other=w@(phi(1,-1,z)*phi(j,-1,z)*unit)
        assert abs(b.conjugate()-other)<2.e-12
        rows.append([j,b.real,b.imag,abs(b)**2])
    assert rows[0][-1]<1.e-24
    assert abs(sum(t[-1] for t in rows)-1)<1.e-11
    put("phase_spectrum","J real imag fraction",rows)
    out=[]
    X=couplings(LOCKED)[0]
    from blind import photon
    p=photon(z)
    for E in np.unique(np.r_[np.linspace(10,215,206), 91.237,188.6]):
        g=energy_switch(E**2,M,G)
        coef=w@(phi(1,1,z)**2*np.exp(1j*g*angular(z)))
        A=p*(1+E**2/(E**2-u+1j*v)*X[:,None,:])
        # Check all 16 pairwise products at each angle, including transverse ones.
        array=A.transpose(1,0,2).reshape(len(z),4)
        gram=lambda a:a[:,:,None]*a.conj()[:,None,:]
        before=gram(array)
        after=gram(array*np.exp(1j*g*angular(z))[:,None])
        err=np.max(abs(before-after))/np.max(abs(before))
        assert err<2.e-14
        out.append([E,g,abs(coef)**2,err])
    put("phase_path","E switch full_J1_ratio max_relative_change",out)

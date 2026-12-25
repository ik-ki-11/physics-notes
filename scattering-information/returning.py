"""Return to the definite-helicity, level-six example of note five.

This is an isolated residue intensity experiment, not OPAL or a full resonance
line shape with a finite width. Repeated unknown normalisation and sign matter.
"""
from fractions import Fraction as F
from math import sqrt, comb
import numpy as np
from bins import solve_exact
from spin import (one,z,leg,wigner,mul,add,minus,integral,times,flip,intensity,der)
from common import INPUTS,read,column
from scipy.special import ndtri


def ambiguous(put,D,P):
    """Exhibit a second nonnegative, real solution for three wide bins."""
    # For unscaled direction (1,x,y) the quadratic forms should all equal.
    def form(l,r):
        norm=integral(P,l,r)
        return [[integral(mul(a,b),l,r)/norm for b in D] for a in D]
    def poly(G,H):
        a,b,c=[[v-u for u,v in zip(r,t)] for r,t in zip(G,H)]
        return b[1],(2*a[1],2*c[1]),(a[0],2*a[2],c[2])
    def evaluate(p,v):
        return sum(c*v**i for i,c in enumerate(p))
    edge=[F(0),F(1,2),F(4,5),F(1)]
    forms=[form(l,r) for l,r in zip(edge,edge[1:])]
    a,b,c=poly(forms[0],forms[1])
    A,B,C=poly(forms[0],forms[2])
    h=minus(times(A,b),times(a,B))
    k=minus(times(A,c),times(a,C))
    quartic=add(times(a,mul(k,k)),times(-1,mul(b,h,k)),mul(c,h,h))
    assert evaluate(quartic,F(36,41))==0
    lo,hi=F(89,100),F(9,10)
    assert F(36,41)<lo and evaluate(quartic,lo)*evaluate(quartic,hi)<0
    assert a and evaluate(h,lo)*evaluate(h,hi)>0
    for _ in range(64):
        mid=(lo+hi)/2
        if evaluate(quartic,lo)*evaluate(quartic,mid)<=0:
            hi=mid
        else:
            lo=mid
    # Rational interval signs guarantee x>0 for the second solution.
    kk=sum(min(v*lo**i,v*hi**i) for i,v in enumerate(k))
    ll=sum(max(v*lo**i,v*hi**i) for i,v in enumerate(k))
    assert kk*ll>0 and kk*evaluate(h,lo)<0
    put("quartic","power coefficient",[[i,v] for i,v in enumerate(quartic)])
    rows=[]
    for lab,y in (("true",F(36,41)),("second",(lo+hi)/2)):
        x=-evaluate(k,y)/evaluate(h,y)
        v=np.array([1,float(x),float(y)])
        ratios=np.array([v@np.array(mat,float)@v for mat in forms])
        coeff=v/np.sqrt(ratios[0])
        assert min(coeff)>0 and max(abs(ratios/ratios[0]-1))<1.e-10
        rows.append([lab,*coeff,18*coeff[2]/143,*list(ratios/ratios[0])])
    put("branches","solution w1 w3 w5 spin7 bin1_ratio bin2_ratio bin3_ratio",rows)


def beam(put):
    rows=[]
    for a,c in zip(read("high",INPUTS),read("counts",INPUTS),strict=True):
        assert a["nominal"]==c["nominal"]
        s=float(a["AFB_t"])
        e=np.hypot(float(a["at_stat"]),float(a["at_sys"]))
        f,b=float(c["f_t"]),float(c["b_t"])
        def lower(value):
            return max(0,(value-7/64)/(.75-7/64))
        # One-sided Gaussian planning bound, no combining of cuts/energies.
        rows.append([a["nominal"],f+b,(f-b)/(f+b),s,e,lower(s),
                     lower(s-ndtri(.95)*e),lower(s-ndtri(1-.05/7)*e)])
    put("hemispheres","nominal n raw corrected sd lower lower_95 lower_simultaneous",rows)
    for j in range(1,25):
        p=intensity(j)
        actual=integral(p,0,1)-integral(p,-1,0)
        pred=F(2*j+1,(j*(j+1))**2)*der(leg(j))[0]**2
        assert actual==pred
        if j%2:
            # Section 6. Check the odd-J recurrence against direct integrals.
            if j>1:
                k=j-2
                assert actual/previous==F(2*k+5,2*k+1)*F(k,k+3)**2 < 1
            previous=actual
        else:
            assert actual==0
        if j>=2:
            assert pred<=F(7,64)


def produce(put):
    beam(put)
    w=[F(41,140),F(9,20),F(9,35)]
    g=times(F(1,4),mul(add(one,z),add(one,z)))
    D=[mul(g,leg(j)) for j in (1,3,5)]
    R=add(*(times(s,t) for s,t in zip(w,D)))
    P=mul(R,R)
    ambiguous(put,D,P)
    assert R[-1]/wigner(7,2)[-1]==F(162,5005)
    v=integral(P)
    a=integral(mul(leg(14),P))
    b=integral(mul(leg(14),leg(14),P))
    assert a==F(2,29)*F(2**14,comb(28,14))*F(63,32)**2*w[-1]**2
    mu=a/v
    var=b/v-mu**2
    put("level6","W6 integral raw_P14 mean_P14 variance n_equal_1sd n_equal_5sd",
        [[F(162,5005),v,a,float(mu),float(var),float(var/mu**2),float(25*var/mu**2)]])
    # Three unknown coefficients, the same fixed known exposure for each design
    # coefficients, and the same expected total count over -1<z<1.
    # At isolated zeros the limiting integrand is used in the unbinned Fisher.
    I=np.array([[4*float(integral(mul(x,y))/v) for x in D] for y in D])
    rows=[]
    raw=[]
    for name,edges in [
            ("continuous",None),
            ("front3",[91,94,97,100]),
            ("wide3",[0,50,80,100]),
            ("wide5",[0,20,40,60,80,100]),
            ("all10",list(range(-100,101,20))),
            ("all40",list(range(-100,101,5))),
            ("all200",list(range(-100,101)))]:
        B=np.zeros_like(I)
        fraction=F(0)
        if edges is not None:
            for i,(left,right) in enumerate(zip(edges,edges[1:])):
                l,r=F(left,100),F(right,100)
                y=integral(P,l,r)/v
                h=[2*integral(mul(R,d),l,r)/v for d in D]
                B+=np.array([[float(x1*x2/y) for x1 in h] for x2 in h])
                raw.append([name,i+1,float(l),float(r),float(y),*map(float,h)])
                fraction+=y
        else:
            B=I.copy()
            fraction=F(1)
        T=np.linalg.inv(B)
        sig=float(sqrt(T[2,2])/float(w[2]))
        rows.append([name,float(fraction),*np.sqrt(np.diag(T)),sig,
                     100*sig**2,np.linalg.cond(B)])
    put("level_design","scheme used sd1 sd3 sd5 fractional5 n_10pct condition",rows)
    put("level_bins","scheme bin left right fraction d1 d3 d5",raw)
    # Four identical intensities without a common sign. Five resolve it.
    # R = g z H(z^2), H an arbitrary real quadratic in the sign-free version.
    zs=[F(1,5),F(2,5),F(3,5),F(4,5),F(9,10)]
    candidates=[]
    for x in zs:
        f=(x*x-zs[0]**2)*(x*x-zs[1]**2)
        h=(x*x-zs[2]**2)*(x*x-zs[3]**2)
        factor=x*(1+x)**2/4
        r,s=factor*(f+h),factor*(f-h)
        assert (r*r==s*s)==(x!=zs[-1])
        candidates.append([x,r,s,r*r,s*s])
    put("level_twins","z R S rate_R rate_S",candidates)
    # Point inversion from the last three positive directions. Prove positivity
    # of the basis over [0.91,1] from the last zero of P5 in the text.
    def value(p,x):
        return sum(v*x**k for k,v in enumerate(p))
    basis=[[value(d,x) for d in D] for x in [F(92,100),F(95,100),F(99,100)]]
    assert min(min(row) for row in basis)>0
    assert solve_exact(basis,[sum(s*t for s,t in zip(row,w)) for row in basis])==w


if __name__=="__main__":
    from common import output,Path
    import sys
    produce(output(Path(sys.argv[1])))

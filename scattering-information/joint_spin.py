"""Angular identification for one isolated, helicity-conserving spin J>=1.

The six-output inverse in §§45–50 is a conditional design. OPAL and SLD
numbers set scales. We never interpret a fitted Z pseudo-observable as a
spin-blind measurement or an experimental exclusion of higher spins.
"""
from fractions import Fraction as F
from math import ceil, log, sqrt
from scipy.optimize import brentq
from common import INPUTS, read
from spin import leg, add, times, minus, mul, intensity, integral, flip

P1,P2,P3=map(leg,(1,2,3))
ODD=minus(P1,times(F(4,9),P3))
C=F(1,20)
CUBIC=add(P2,times(C,ODD))
CRIT=F(9,170)
assert CUBIC==(F(-1,2),F(1,12),F(3,2),F(-1,18))


def coefficients(j):
    u=j*(j+1)
    D=u*(4*u-3)
    return F(1,u),F((u-3)**2,D),F(9*(u-2),D),F(5,D)


def jacobi_moments(j):
    # Multiply the unnormalised d^j_11 by z. Track the terms returning to j.
    a=lambda j: F(j*(j+2),(j+1)*(2*j+1))
    b=lambda j: F(1,j*(j+1))
    c=lambda j: F(j*j-1,j*(2*j+1))
    up=a(j)*c(j+1)
    down=c(j)*a(j-1)
    m=b(j)
    v=m*m+up+down
    w=m**3+up*(2*m+b(j+1))
    if j>1:
        w+=down*(2*m+b(j-1))
    return m,(3*v-1)/2,(5*w-3*m)/2


def intervals(put):
    rows=[]
    for j in range(1,1002):
        l,t,h,b=coefficients(j)
        assert (l,t,h)==jacobi_moments(j)
        assert l-F(4,9)*h==b
        if j<=24:
            p=intensity(j)
            assert [integral(mul(p,w)) for w in (P1,P2,P3,CUBIC)]==[l,t,h,t+C*b]
            assert integral(mul(flip(p),CUBIC))==t-C*b
        if j<=100 or j==1000:
            rows.append([j,l,t,h,b,t-C*b,t+C*b,float(t),float(C*b)])
        if j>=2:
            _,tn,_,bn=coefficients(j+1)
            assert tn-t>CRIT*(b+bn)
    _,t1,_,b1=coefficients(1)
    _,t2,_,b2=coefficients(2)
    _,t3,_,b3=coefficients(3)
    assert (t1-t2)/(b1+b2)==CRIT
    assert (t1-t2)-C*(b1+b2)==F(1,630)
    assert t3-t1>CRIT*(b1+b3)
    put("joint_intervals","J P1 P2 P3 odd lower upper centre halfwidth",rows)


def physical():
    return {r["name"]:(F(r["estimate"]),F(r["error"])) for r in read("pole",INPUTS)}


def hemisphere(put,values):
    # Values borrowed solely to set the inputs of a hypothetical spin-blind
    # experiment. An unpolarised hemisphere difference is k_J * Ae * Amu.
    f,sf=values["FBmu"]
    e,se=values["Ae"]
    m,sm=values["Amu"]
    k=F(7,64)
    target=f/(k*e)
    assert 0<target<1 and f/(F(11,256)*e)>1
    rows=[]
    diff=lambda a:f-a*sf-k*(e+a*se)*(m+a*sm)
    for z in [0,1,2,3,4,5,brentq(diff,5,6)]:
        lower=f-z*sf
        top=k*(e+z*se)*(m+z*sm)
        assert min(e-z*se,m-z*sm)>0
        rows.append(list(map(float,(z,lower,top,lower-top,target))))
    put("spin_alternative","scale F_lower Jge2_upper gap J3_required_Amu",rows)


def cost(put,values):
    e,se=values["Ae"]
    f,_=values["FBmu"]
    goal=values["Amu"][1]
    m=4*f/(3*e)
    rows=[]
    # Exactly specified left-polarisation excess p. The independent external
    # error on Ae enters only by first-order propagation on the correct branch.
    for p in [F(0),F(7,10),F(1)]:
        lam=(e+p)/(1+e*p)
        slope=(1-p*p)/(1+e*p)**2
        scale=m*se*slope/lam
        assert 0<=scale<goal
        x=lam*m
        law=add(times((1+x)/2,intensity(1)),times((1-x)/2,flip(intensity(1))))
        assert integral(law)==1
        for mode,w,b,margin,length in [
            ("cubic",CUBIC,F(1,40),(1-abs(x))/40,F(3,2)+F(13,90)),
            ("two",P1,F(1,2),F(1,70),F(3,2))]:
            y=integral(mul(law,w))
            v=integral(mul(law,w,w))-y*y
            assert y==b*x+(F(1,10) if mode=="cubic" else 0)
            # Sample variance is v/n. 'two' uses P2 for the spin and z to fit
            # Amu. Both averages are formed on the very same events.
            assert v>0
            n=ceil(v/(b*b*lam*lam*(goal**2-scale**2)))
            assert scale**2+v/(n*b*b*lam*lam)<=goal**2
            assert scale**2+v/((n-1)*b*b*lam*lam)>goal**2
            # Hoeffding sufficient count for a 1% spin-error bound at THIS
            # point. Cubic is correct if sample mean remains in J=1 interval.
            ns=ceil(float(length**2/(2*margin**2))*log(200))
            rows.append([mode,*map(float,(p,lam,x,y,v,b,scale,margin,length)),n,ns,max(n,ns)])
    put("joint_cost","method polarization lambda x mean variance gain calibration margin "
        "range_upper n_precision n_spin sufficient_for_both",rows)


def angular_table(put):
    """What if only the published ten angular averages are available?"""
    import numpy as np
    from bins import ratio_limit, info
    from common import column
    data=read("angles",INPUTS)
    rows=[]
    for ref in read("high",INPUTS):
        nominal=ref["nominal"]
        part=[r for r in data if r["nominal"]==nominal]
        y=column(part,"value")
        a,b=column(part,"down"),column(part,"up")
        s=column(part,"sys_percent")/100
        extra=y*(s+column(part,"lumi_percent")/100)
        low=np.maximum(y-a-extra,0)
        high=y+b+extra
        for label,w,turn in [("cubic",CUBIC,9-sqrt(81.5)),("P2",P2,0.),("z",P1,None)]:
            weights=[]
            for r in part:
                lo,hi=F(r["low"]),F(r["high"])
                values=[sum(c*z**i for i,c in enumerate(w)) for z in (lo,hi)]
                if turn is not None and lo<turn<hi:
                    values.append(sum(c*turn**i for i,c in enumerate(w)))
                weights.append(list(map(float,(integral(w,lo,hi)/(hi-lo),min(values),max(values)))))
            avg,left,right=np.array(weights).T
            m,down,up=info(avg,y,a,b,s)[:3]
            rows.append([nominal,label,m,down,up,left@y/sum(y),right@y/sum(y),
                         ratio_limit(left,low,high),ratio_limit(right,low,high,False)])
    put("joint_binned","nominal weight uniform stat_down stat_up free_min free_max "
        "box_min box_max",rows)


def produce(put):
    intervals(put)
    values=physical()
    hemisphere(put,values)
    cost(put,values)
    angular_table(put)


if __name__=="__main__":
    from common import output,Path
    import sys
    produce(output(Path(sys.argv[1])))

"""One bit per event, finite critical regions and a response stress test."""
from math import floor, ceil, sqrt
from fractions import Fraction as F
import numpy as np
from scipy.special import betainc, ndtri, eval_legendre, roots_legendre
from bins import BMAX
from spin import w1, bk

B=.81
ALPHA=.05
GOAL=.8


def tail(n,k,p):
    j=np.clip(k,1,n)
    return np.where(k>n,0.,np.where(k<=0,1.,betainc(j,n-j+1,p)))


def plan(A,fraction=0.,flip=0.,save=False):
    """A central equal-tail rule. N is fixed in advance. No optional stopping."""
    mu=(1-2*flip)*2*A/3
    upper=.5+fraction/2
    lower=.5+((1-fraction)*mu-fraction*B)/(2*B)
    if lower<=upper:
        return [A,fraction,flip,upper,lower,0,0,0,0,0], []
    z=ndtri(1-ALPHA/2)
    limit=ceil(1.08*(z+ndtri(GOAL))**2/(4*(lower-upper)**2)+4096)
    assert limit<2_000_000
    prev=0.
    log=[]
    for base in range(1,limit,50000):
        n=np.arange(base,min(base+50000,limit+1))
        k=np.floor(n*upper+z*np.sqrt(n*upper*(1-upper))+1).astype(int)
        k=np.minimum(n+1,k)
        while True:  # Validate both inequalities for every tested N.
            a=tail(n,k,upper)
            move=(a>ALPHA/2).astype(int)-(tail(n,k-1,upper)<=ALPHA/2).astype(int)
            if not np.any(move):
                break
            k+=move
        assert np.all(k>n/2)
        power=tail(n,k,lower)+tail(n,k,1-lower)
        if save:
            for j in np.where((n%500==0)|(abs(n-45867)<=15))[0]:
                log.append([n[j],k[j],2*a[j],power[j]])
        ok=np.flatnonzero(power>=GOAL)
        if ok.size:
            i=ok[0]
            prev=max(prev,max(power[:i],default=0.))
            return [A,fraction,flip,upper,lower,n[i],k[i],2*a[i],power[i],prev],log
        prev=max(prev,max(power))
    raise ArithmeticError("Extend search range")


def produce(put):
    assert BMAX<B
    scans=[]
    for i,(A,r,e) in enumerate([(.0159,0,0),(.0136,0,0),(.0182,0,0),
                               (.0159,0,.02),(.0159,.001,0),(.0159,.003,0),
                               (.0159,.005,0),(.0159,.007,0)]):
        row,curve=plan(A,r,e,save=(i==0))
        scans.append(row)
        if i==0:
            put("power","n k size power",curve)
    put("events","A background flips p0max p1min n k size_bound power_min prior_max",scans)
    x,w=roots_legendre(320)
    q=3*(1+x*x)/8
    W=w1(x)
    rows=[]
    for A in (.0159,.0136,.0182):
        p=q+x*A
        mu=2*A/3
        var=(w*p)@(W*W)-mu*mu
        oracle=1/((w*x*x)@(1/p))
        rows.append([A,mu,var,oracle,1-A*A,2.25*var,2.25*(B*B-mu*mu),
                     mu/(2*B+mu)])
    put("efficiency","A mean variance angular_bound FB_variance W_variance bit_variance "
        "background_limit",rows)
    # Spherical heat blurring, t=sigma^2/2. Tail is a uniform absolute bound
    # for the original continuous moment. The variance is for a pure vector test.
    rows=[]
    xi=np.arange(161)/80-1
    put("shape","z W1 scalar vector_even tensor01 tensor11",
        [[v,w1(v),.5,3*(1+v*v)/8,15/4*v*v*(1-v*v),5/8*(1-3*v*v+4*v**4)]
         for v in xi])
    for s in (0.,.02,.05,.1,.15):
        H=np.zeros_like(x)
        for k in range(26):
            n=2*k+1
            H+=float(bk(k))*np.exp(n*(n+1)*s*s/2)*eval_legendre(n,x)
            if k+1 in (2,3,4,5,6,8,10,12,16,20,24,26):
                tail_bound=F(1,2)-sum(bk(j) for j in range(k+1))
                assert tail_bound>=0
                smeared=.5+.25*np.exp(-3*s*s)*eval_legendre(2,x)+.0159*np.exp(-s*s)*x
                var=(smeared*w)@(H*H)-(.0159*2/3)**2
                rows.append([s,k+1,n,float(tail_bound),var,
                             sqrt(var/45867),sqrt(var/45867)+float(tail_bound)])
    put("blur","sigma K degree uniform_bias variance sd_45867 sum_bound",rows)


if __name__=="__main__":
    from common import output,Path
    import sys
    produce(output(Path(sys.argv[1])))

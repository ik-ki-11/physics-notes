"""Full-angle moment, exact finite-band bin inversion, and shape-free bounds."""
import math
from fractions import Fraction as F
import numpy as np
from scipy.integrate import quad
from scipy.optimize import brentq
from scipy.special import eval_legendre
from common import INPUTS, read, column
from spin import intensity, minus, flip, w1, integral

TURN=brentq(lambda x:2-3*x*x-3*x*(1-x*x)*np.arctanh(x),.01,.9)
BMAX=float(w1(TURN))


def edges(lo,hi):
    vs=[float(w1(lo)),float(w1(hi))]
    for x in (TURN,-TURN):
        if lo<=x<=hi:
            vs.append(float(w1(x)))
    return quad(w1,lo,hi,epsabs=1.e-12)[0]/(hi-lo),min(vs),max(vs)


def solve_exact(mat,b):
    a=[list(r)+[v] for r,v in zip(mat,b)]
    for j in range(len(a)):
        k=next(i for i in range(j,len(a)) if a[i][j])
        a[j],a[k]=a[k],a[j]
        a[j]=[v/a[j][j] for v in a[j]]
        for i in range(len(a)):
            if i!=j:
                a[i]=[v-a[i][j]*u for v,u in zip(a[i],a[j])]
    return [r[-1] for r in a]


def bin_duals(n=5):
    mat=[[integral(minus(intensity(j),flip(intensity(j))),F(i,n),F(i+1,n))
          for i in range(n)] for j in range(1,25)]
    duals=[solve_exact(mat[:n],[F(int(j==l),2) for j in range(n)]) for l in range(n)]
    response=[[sum(v*g for v,g in zip(row,b)) for b in duals] for row in mat]
    assert all(t==F(int(i==j),2) for i,r in enumerate(response[:n]) for j,t in enumerate(r))
    return duals,response


def ratio_limit(a,lower,upper,minimum=True):
    """Extremise a weighted ratio over an independent nonnegative box."""
    assert np.all(lower>=0) and np.sum(lower)>0 and np.all(upper>=lower)
    def fun(x):
        return (a-x)@np.where((a<x)==minimum,upper,lower)
    return brentq(fun,min(a)-1.e-8,max(a)+1.e-8)


def info(weights,y,down,up,rel):
    S=sum(y)
    t=weights@y/S
    d=(weights-t)/S
    def rms(a,b):
        return np.linalg.norm(d*np.where(d>0,a,b))
    # All-common normalisation cancels. The alternate scenario assigns
    # independent statistical errors and independent bin systematics.
    stat_lo=rms(down,up)
    stat_hi=rms(up,down)
    separate=np.linalg.norm(d*y*rel)
    return (t,stat_lo,stat_hi,math.hypot(max(stat_lo,stat_hi),separate),
            np.sum(abs(d)*(np.maximum(down,up)+y*rel)))


def produce(put):
    duals,response=bin_duals()
    x=np.arange(11)/5-1
    l,r=x[:-1],x[1:]
    avg,low,high=np.array([edges(a,b) for a,b in zip(l,r)]).T
    B=np.array(duals,dtype=float)
    W=np.c_[-B[:,::-1],B]
    put("angular_bins","from_z to_z average lower upper K1 K2 K3 K4 K5",
        [[l[i],r[i],avg[i],low[i],high[i],
          *([v[i-5] for v in duals] if i>=5 else [-v[4-i] for v in duals])]
         for i in range(10)])
    put("alias","J K1 K2 K3 K4 K5",[[j,*row] for j,row in enumerate(response,1)])
    ans=[]
    ranges=[]
    I=read("angles",INPUTS)
    for scan in read("high",INPUTS):
        tag=scan["nominal"]
        rows=[v for v in I if v["nominal"]==tag]
        assert np.allclose(column(rows,"low"),l) and np.allclose(column(rows,"high"),r)
        y=column(rows,"value")
        a,b=column(rows,"down"),column(rows,"up")
        rel=column(rows,"sys_percent")/100
        lum=column(rows,"lumi_percent")/100
        assert np.ptp(rel)==np.ptp(lum)==0
        for lab,k in zip(["avg","K1","K2","K3","K4","K5","FB"],
                         [avg,*W,np.sign(l+r)]):
            ans.append([tag,lab,sum(y)*.2,*info(k,y,a,b,rel),float(scan["AFB_t"])])
        # Deliberately allow even luminosity to fluctuate separately here.
        # These boxes are deterministic stress tests, not confidence regions.
        delta_a,delta_b=a+y*(rel+lum),b+y*(rel+lum)
        def lower_numerator(t):
            return np.where(low<0,y+t*delta_b,np.maximum(y-t*delta_a,0))@low
        critical=brentq(lower_numerator,0,20)
        for t in (0.,.5,1.,1.5,2.):
            left=np.maximum(0.,y-t*delta_a)
            right=y+t*delta_b
            ranges.append([tag,t,ratio_limit(low,left,right),
                           ratio_limit(high,left,right,False),critical])
    put("angular_results","nominal weight integral T stat_down stat_up independent_sd "
        "linear_worst published_AFB",ans)
    put("envelopes","nominal radius min max zero_at",ranges)
    real=[]
    mid=read("figure15",INPUTS)
    for k in ("low","peak","high"):
        sample=[r for r in mid if r["band"]==k]
        v=column(sample,"dsigma_dz")
        x=column(sample,"z")
        t=w1(x)@v/v.sum()
        assert len(x)==19 and np.max(abs(x-column(sample,"z_drawn")))<.0015
        a,b,c=np.array([edges(s-.05,s+.05) for s in x]).T
        d=abs(w1(x)-t)
        q=(.00001,.001,.01,.05)
        for err in q:
            # Common absolute disturbance to each ordinate, not OPAL errors.
            low_y,high_y=np.maximum(v-err,0),v+err
            real.append([k,err,t,a@v/v.sum(),ratio_limit(w1(x),low_y,high_y),
                         ratio_limit(w1(x),low_y,high_y,False),
                         ratio_limit(b,low_y,high_y),ratio_limit(c,low_y,high_y,False)])
    put("peak_markers","band error_nb midpoint bin_mean point_min point_max shape_min shape_max",real)
    # Exact conversion in a pure vector distribution within |z|<cut.
    rows=[]
    from scipy.special import eval_jacobi
    from scipy.special import roots_legendre
    for cut in (1.,.99,.95,.9,.8,.7):
        if cut==1.:
            j2=j3=0.
        else:
            x,q=roots_legendre(64)
            def leak(j):
                p=((1+x*cut)/2*eval_jacobi(j-1,0,2,x*cut))**2*q
                return float(p@w1(x*cut)/sum(p))
            j2,j3=leak(2),leak(3)
        fraction=.75*(cut+cut**3/3)
        gain=2*quad(lambda z:z*w1(z),0,cut)[0]/fraction
        rows.append([cut,fraction,gain,j2,j3])
    put("acceptance","cut vector_fraction vector_gain pure_2 pure_3",rows)


if __name__=="__main__":
    from common import output,Path
    import sys
    produce(output(Path(sys.argv[1])))

"""Fixed total N for one new bin edge and a preselected pair of hypotheses.

Integer multinomial lower and upper tests. Floats suggest an ordering only.
The largest upper bound at N-1 rules out all smaller N by ignoring extra data.
"""
from fractions import Fraction as F
from functools import lru_cache
from math import comb,log,sqrt

S=10**10
ALPHA=F(1,20)


@lru_cache(None)
def outcomes(n):
    return [(i,j,n-i-j,comb(n,i)*comb(n-i,j))
            for i in range(n+1) for j in range(n+1-i)]


def certify(n,p,q,r,err):
    """Compress to [left, right, elsewhere], preserving all likelihood ratios."""
    def prob(z):
        # r is identical between hypotheses. Use the same rounded in-bin count.
        return [round(S*z*r),round(S*r)-round(S*z*r),S-round(S*r)]
    P=prob(p)
    Q=prob(q)
    assert min(P)>0 and min(Q)>0
    # Product TV <= n times the one-event TV, including uncertain coherent root.
    e0=F(2*n,S)
    e1=e0+n*r*err
    def mass(v):
        a,b,c=[[k**i for i in range(n+1)] for k in v]
        return [t*a[i]*b[j]*c[l] for i,j,l,t in outcomes(n)]
    f=mass(P)
    g=mass(Q)
    den=S**n
    assert sum(f)==sum(g)==den
    # Feasible lower bound with a randomised final decision at one outcome.
    order=sorted(range(len(f)),key=lambda i:g[i]/f[i],reverse=True)
    a=0
    b=0
    budget=(ALPHA-e0)*den
    for j in order:
        if a+f[j]>budget:
            break
        a+=f[j]
        b+=g[j]
    low=(b+(budget-a)*g[j]/f[j])/den-e1
    # A Lagrange multiplier gives an upper bound even if ordering had ties.
    # E_Q phi <= lambda E_P phi + sum(Q-lambda P)_+.
    ga,fa=g[j],f[j]
    residual=sum(max(0,y*fa-x*ga) for x,y in zip(f,g))
    high=(ALPHA+e0)*ga/fa+F(residual,fa*den)+e1
    assert low<=high and high-low<F(1,10000)
    return low,high


def produce(put,splits,target):
    results=[]
    scans=[]
    for mode,inside,n in [("all",False,37),("central",True,41)]:
        eligible=sum(target[1:-1])/sum(target) if inside else F(1)
        options=[]
        for i,lo,x,hi,p,q,err,prob in splits:
            if inside and i in (1,10):
                continue
            r=prob/eligible
            overlap=1-float(r)*(1-sqrt(float(p*q))-sqrt(float((1-p)*(1-q))))
            chord=sqrt(2-2*overlap)
            upper=certify(n-1,p,q,r,err)[1]
            lower,bound=certify(n,p,q,r,err)
            options.append((lower,upper,i,x,bound,chord,r))
            scans.append([mode,i,float(x),n,float(r),chord,float(upper),float(lower),float(bound)])
        peak=max(t[1] for t in options)
        lower,_,i,x,high,chord,r=max(options)
        assert peak<F(4,5)<=lower
        assert all(t[0]==lower or t[4]<lower for t in options)
        results.append([mode,len(options),n,i,float(x),float(eligible),float(r),chord,
                        float(peak),float(lower),float(high)])
    put("fixed_n","area cuts n bin split eligible bin_fraction chord previous_upper power_lower power_upper",
        results)
    put("cut_power","area bin split n bin_fraction chord previous_upper power_lower power_upper",scans)

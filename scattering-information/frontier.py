"""All-spin certificates for ten angular bins at the first LEP2 energy.

A finite LP locates candidate supporting lines. The proof uses only rational
arithmetic, including primal witnesses at *each* corner of the frontier.
The large-J lemma and the physical scope are stated in the accompanying note.
"""
from fractions import Fraction as F
from functools import lru_cache
from math import comb
from itertools import product
import numpy as np
from scipy.optimize import linprog
from common import INPUTS, read
from spin import add, times, mul, wigner, integral, leg, der, D
from bins import solve_exact

PREFIX=16
END=512
EDGES=tuple(F(i,5) for i in range(-5,6))
NAMES=["00","01","11","1m"]
ZERO=F(0)


def dot(x,y):
    return sum(a*b for a,b in zip(x,y,strict=True))


def cells(p):
    return tuple(integral(p,a,b) for a,b in zip(EDGES,EDGES[1:]))


def distributions(limit):
    """Exact CDF recursion at the nine inner boundaries, then first differences."""
    yield "0_00", (F(1,10),)*10
    last=list(EDGES)
    now=[F(1)]*11
    c=[(1+x)/2 for x in EDGES]
    for j in range(1,limit+1):
        u=j*(j+1)
        nu=F(2*j+1,2)
        # Advance P_{j-1} to P_j. last need not be P_-1 at the first step.
        last,now=now,[((2*j-1)*x*p-(j-1)*q)/j for x,p,q in zip(EDGES,now,last)]
        rows=[]
        for i,(x,f,g) in enumerate(zip(EDGES,now,last)):
            c[i]+=x*(f*f+g*g)/2-f*g
            b=j*(g-x*f)
            s=b*b/(1-x*x) if abs(x)<1 else ZERO
            rows.append((c[i],c[i]+nu*b*f/u,c[i]-nu*(1-x)*s/u**2))
        vec=[tuple(b-a for a,b in zip(col,col[1:])) for col in zip(*rows)]
        vec.append(vec[-1][::-1])
        if j<=PREFIX:
            P=leg(j)
            d=wigner(j)
            assert cells(times(nu,mul(P,P)))==vec[0]
            assert cells(times(nu/u,mul(D,der(P),der(P))))==vec[1]
            assert cells(times(nu,mul(d,d)))==vec[2]
        for name,p in zip(NAMES,vec):
            assert min(p)>0 and sum(p)==1
            yield f"{j}_{name}",p


def observations(radius=F(1),tag="189"):
    obs=[r for r in read("angles",INPUTS) if r["nominal"]==tag]
    bins=[]
    for row in obs:
        v=F(row["value"])
        sys=v*(F(row["sys_percent"])+F(row["lumi_percent"]))/100
        a=max(ZERO,v-radius*(F(row["down"])+sys))
        b=v+radius*(F(row["up"])+sys)
        bins.append((a,v,b))
    return bins


def vertices(box):
    # Bit i of the index selects the upper endpoint of bin i, negative z first.
    for i in range(1024):
        p=tuple(row[2*(i>>j&1)] for j,row in enumerate(box))
        total=sum(p)
        assert total>0
        yield "b"+str(i),tuple(a/total for a in p)


def changes():
    for i,j in product(range(10),repeat=2):
        if i!=j:
            yield "d"+str(i)+str(j),tuple(F(int(k==i)-int(k==j)) for k in range(10))


def program(box):
    # Unknowns are ten bin weights, the intercept and the absolute slope.
    A=[]
    b=[]
    ids=[]
    for name,row in distributions(PREFIX):
        A.append(row+(ZERO,ZERO))
        b.append(F(name.startswith("1_")))
        ids.append(name)
    for name,row in vertices(box):
        A.append(tuple(-x for x in row)+(F(1),ZERO))
        b.append(ZERO)
        ids.append(name)
    for name,row in changes():
        A.append(row+(ZERO,F(-1)))
        b.append(ZERO)
        ids.append(name)
    return A,b,ids


class Oracle:
    def __init__(self,box):
        self.A,self.b,self.ids=program(box)
        self._a=np.array(self.A,dtype=float)
        self._b=np.array(self.b,dtype=float)

    def __call__(self,delta):
        h=[ZERO]*10+[F(1),-delta]
        r=linprog(-np.array(h,float),self._a,self._b,
                  bounds=(None,None),method="highs-ds",
                  options={"dual_feasibility_tolerance":1.e-9,
                           "primal_feasibility_tolerance":1.e-9})
        if not r.success:
            raise ArithmeticError(r.message)
        # Reconstruct a basis using only the active rows. No rounded LP values
        # are used in the exact primal or dual feasibility tests.
        support=np.flatnonzero(-r.ineqlin.marginals>1.e-10)
        basis=[]
        for i in np.r_[support,np.flatnonzero(abs(r.ineqlin.residual)<5.e-9)]:
            if i not in basis and np.linalg.matrix_rank(self._a[basis+[i]])>len(basis):
                basis.append(i)
                if len(basis)==12:
                    break
        assert len(basis)==12
        mat=[self.A[i] for i in basis]
        x=tuple(solve_exact(mat,[self.b[i] for i in basis]))
        v=solve_exact(list(zip(*mat)),h)
        assert min(v)>=0
        primal={self.ids[i]:val for i,val in zip(basis,v) if val}
        assert sum(a for k,a in primal.items() if k.startswith("1_"))==dot(x,h)
        return x,primal

    def discover(self):
        # Between adjacent supporting lines a new one must protrude at their
        # intersection or be redundant. Primal equalities close every gap.
        first=self(ZERO)[0]
        last=(ZERO,)*12
        def inner(a,b):
            point=(a[-2]-b[-2])/(a[-1]-b[-1])
            c,_=self(point)
            if c[-2]-point*c[-1]==a[-2]-point*a[-1]:
                return [a]
            assert a[-1]>c[-1]>b[-1]
            return inner(a,c)+inner(c,b)
        lines=inner(first,last)+[last]
        cuts=[ZERO]+[(a[-2]-b[-2])/(a[-1]-b[-1]) for a,b in zip(lines,lines[1:])]
        assert min(np.diff(cuts))>0
        return lines,cuts,[self(x)[1] for x in cuts]


def asin_interval(x):
    # 64 terms suffice. The positive remainder is below the geometric tail.
    if x<0:
        a,b=asin_interval(-x)
        return -b,-a
    a=sum(F(comb(2*k,k),4**k*(2*k+1))*x**(2*k+1) for k in range(64))
    return a,a+x**129/(1-x*x)


def tail_bound(w):
    """Upper bound on every weighted spin distribution for J>END."""
    jumps=[a-b for a,b in zip(w,w[1:])]
    shift=(w[0]+w[9])/2
    term=sum(v*asin_interval(z)[int(v>0)] for z,v in zip(EDGES[1:-1],jumps))
    tv=sum(map(abs,jumps))
    return shift+max(F(31,100)*term,F(33,100)*term)+tv*F(5,2*END+3)


def validate(lines,cuts,witnesses,box,put,extra=()):
    """Verify the proposed frontier without an optimiser or float comparison."""
    assert cuts[0]==0 and lines[-1]==(ZERO,)*12
    assert len(lines)==len(cuts)==len(witnesses)
    P=dict(distributions(PREFIX))
    X=dict(vertices(box))
    B=dict(changes())
    bars=[]
    exact=[]
    proofs=[]
    active=[]
    for l,(line,delta,proof) in enumerate(zip(lines,cuts,witnesses)):
        w,a,h=line[:10],line[10],line[11]
        val=a-h*delta
        if l:
            assert delta>cuts[l-1] and lines[l-1][11]>h
            assert val==lines[l-1][10]-delta*lines[l-1][11]
        assert min(proof.values())>=0 and val>=0
        assert max(w)-min(w)==h
        assert all(dot(w,row)<=int(k.startswith("1_")) for k,row in P.items())
        assert min(dot(w,row) for row in X.values())==a
        upper=tail_bound(w)
        assert upper<=0
        assert sum(v for k,v in proof.items() if k in P)==1
        assert sum(v for k,v in proof.items() if k in X)==1
        assert sum(v for k,v in proof.items() if k in B)==delta
        assert sum(v for k,v in proof.items() if k.startswith("1_"))==val
        def mix(choices):
            return tuple(sum(v*choices[k][i] for k,v in proof.items() if k in choices)
                         for i in range(10))
        p,q,d=mix(P),mix(X),mix(B)
        assert all(s+t==r for s,t,r in zip(p,d,q))
        assert sum(map(abs,d))==2*delta
        for key,v in sorted(proof.items()):
            proofs.append([l,key,v,float(v)])
        for i in range(10):
            active.append([l,i+1,float(p[i]),float(q[i]),float(d[i])])
        exact.append([l,delta,val,a,h,*w])
        bars.append([l,*map(float,(delta,val,a,h,upper,*w))])
    check_large(lines[:-1]+list(extra))
    ws=" ".join("w"+str(i+1) for i in range(10))
    put("frontier","index delta minimum intercept slope tail_upper "+ws,bars)
    put("rational","index delta minimum intercept slope "+ws,exact)
    put("witnesses","index key exact value",proofs)
    put("distributions","index bin mixture box shift",active)


def check_large(lines):
    # A second finite block. Round each probability *outwards*. For negative
    # weights use the lower endpoint. Only integer comparisons decide the sign.
    scale=10**14
    import math
    integer=[]
    for line in lines:
        den=math.lcm(*(v.denominator for v in line[:10]))
        integer.append([int(v*den) for v in line[:10]])
    for key,row in distributions(END):
        if int(key.split("_")[0])>PREFIX:
            lo=[(v.numerator*scale)//v.denominator for v in row]
            for coeff in integer:
                assert sum(k*(v+(k>0)) for k,v in zip(coeff,lo))<0,(key,coeff)


def demonstrate(put,lines,witness):
    box=observations()
    coeff=[2,16,31,19,-26]
    A=add(*(times(F(k,10),wigner(j)) for j,k in enumerate(coeff,4)))
    coherent=[5*x for x in cells(mul(A,A))]
    incoherent=[5*x for x in cells(add(*[times(F(k,10)**2,mul(wigner(j),wigner(j)))
                                               for j,k in enumerate(coeff,4)]))]
    assert sum(coherent)==sum(incoherent)
    # Reconstruct absolute bin heights for the f_min=58.6% witness. The convex
    # combination is over *normalised* corners, hence the harmonic rescaling.
    corners=[]
    for name,alpha in sorted(witness.items()):
        if name.startswith("b"):
            m=int(name[1:])
            vec=[box[i][2*(m>>i&1)] for i in range(10)]
            corners.append((alpha/sum(vec),vec))
    t=sum(a for a,_ in corners)
    fit=[sum(a*v[i] for a,v in corners)/t for i in range(10)]
    rows=[]
    for i,(lo,y,hi) in enumerate(box):
        c=coherent[i]
        u=(c-y)/(hi-y if c>=y else y-lo)
        assert lo<=fit[i]<=hi and -1<u<1
        rows.append([i+1,float(EDGES[i]),float(EDGES[i+1]),
                     *map(float,(lo,y,hi,fit[i],lines[0][i],c,incoherent[i],u))])
    put("interference","bin low high lower obs upper minimiser contrast coherent dephased deviation",rows)
    put("amplitudes","J coefficient",[[j,F(k,10)] for j,k in enumerate(coeff,4)])
    from twins import identify
    identify(put,fit,witness)
    test=[]
    extra=[]
    for radius in (F(1),F(11,10),F(3,2),F(2)):
        # Separate zero-TV optima for three altered boxes.
        if radius==1:
            line,proof=lines[0],witness
        else:
            line,proof=Oracle(observations(radius))(ZERO)
        X=dict(vertices(observations(radius)))
        P=dict(distributions(PREFIX))
        w=line[:10]
        assert min(proof.values())>0
        assert min(dot(w,row) for row in X.values())==line[10]
        assert all(dot(w,row)<=int(k.startswith("1_")) for k,row in P.items())
        assert sum(v for k,v in proof.items() if k in P)==1
        assert sum(v for k,v in proof.items() if k in X)==1
        assert sum(v for k,v in proof.items() if k.startswith("1_"))==line[10]
        for i in range(10):
            assert (sum(v*P[k][i] for k,v in proof.items() if k in P)==
                    sum(v*X[k][i] for k,v in proof.items() if k in X))
        assert tail_bound(w)<0
        extra.append(line)
        test.append([float(radius),float(line[10]),float(line[11])])
    put("other_boxes","radius minimum slope",test)
    return extra


def produce(put):
    box=observations()
    lines,cuts,witnesses=Oracle(box).discover()
    extra=demonstrate(put,lines,witnesses[0])
    validate(lines,cuts,witnesses,box,put,extra)


if __name__=="__main__":
    from common import output,Path
    import sys
    produce(output(Path(sys.argv[1])))

"""What if only some of the original angular bins were released?

For each nonempty subset, find one feasible mixture using spins through 16.
These *upper* bounds and a matching all-spin lower certificate for each
winner suffice. No need to optimise the other subsets at unbounded spin.
"""
from itertools import combinations
from fractions import Fraction as F
from functools import lru_cache
from math import comb
import numpy as np
from scipy.optimize import linprog
from bins import solve_exact
from frontier import (PREFIX,ZERO,distributions,observations,dot,tail_bound,
                      check_large)


def encode(s):
    return " ".join(str(i+1) for i in s)


def decode(s):
    return tuple(int(i)-1 for i in s.split())


def independent(matrix,order,n):
    index=[]
    for i in order:
        if np.linalg.matrix_rank(matrix[index+[i]])>len(index):
            index.append(i)
            if len(index)==n:
                return index
    raise ArithmeticError("insufficient rank")


class Search:
    def __init__(self):
        self.laws=dict(distributions(PREFIX))
        self.ids=list(self.laws)
        self.P=np.array(list(self.laws.values()),float)
        self.box=observations()
        self.cost=np.array([int(s.startswith("1_")) for s in self.ids]+[0],float)

    def program(self,s):
        m=len(s)
        x=self.P[:,s].T
        a=np.array([self.box[i] for i in s],float)
        A=np.r_[np.c_[-x,a[:,0]],np.c_[x,-a[:,2]]]
        b=np.r_[np.ones(len(self.ids)),0]
        r=linprog(self.cost,A,np.zeros(2*m),[b],[1],method="highs-ds",
                  options={"dual_feasibility_tolerance":1.e-9,
                           "primal_feasibility_tolerance":1.e-9})
        if not r.success:
            raise ArithmeticError((s,r.message))
        return r,np.vstack((b,A))

    def witness(self,s):
        r,M=self.program(s)
        support=np.flatnonzero(r.x>1.e-10)
        assert support[-1]==len(self.ids)
        names=[self.ids[i] for i in support[:-1]]
        ii=independent(M[:,support],[0]+list(1+np.flatnonzero(
            abs(r.ineqlin.residual)<1.e-8)),len(support))
        eq=[[F(1)]*len(names)+[ZERO]]
        for i in ii[1:]:
            j=s[(i-1)%len(s)]
            side=0 if i<=len(s) else 2
            eq.append([self.laws[name][j] for name in names]+[-self.box[j][side]])
        h=solve_exact(eq,[F(1)]+[ZERO]*len(names))
        return dict(zip(names,h[:-1])),h[-1]

    def contrast(self,s):
        # w_i = intercept plus signed changes on selected bins.
        r,_=self.program(s)
        m=len(s)
        delta=r.ineqlin.marginals[m:]-r.ineqlin.marginals[:m]
        active=[(s[i],0 if a>0 else 2) for i,a in enumerate(delta) if abs(a)>1.e-9]
        eq=[[ZERO]+[self.box[i][side] for i,side in active]]
        rhs=[ZERO]
        for j,v in enumerate(r.lower.marginals[:-1]):
            if abs(v)<1.e-8:
                k=self.ids[j]
                eq.append([F(1)]+[self.laws[k][i] for i,_ in active])
                rhs.append(F(k.startswith("1_")))
        ii=independent(np.array(eq,float),range(len(eq)),len(active)+1)
        x=solve_exact([eq[i] for i in ii],[rhs[i] for i in ii])
        w=[x[0]]*10
        for (i,_),v in zip(active,x[1:]):
            w[i]+=v
        return x[0],w

    def check_mix(self,s,mix,t):
        assert sum(mix.values())==1 and min(mix.values())>=0 and t>0
        for i in s:
            p=sum(mass*self.laws[k][i] for k,mass in mix.items())
            assert self.box[i][0]*t<=p<=self.box[i][2]*t
        return sum((v for k,v in mix.items() if k.startswith("1_")),ZERO)

    def check_weight(self,s,b,w):
        assert all(w[i]==b for i in range(10) if i not in s)
        assert sum((w[i]-b)*self.box[i][0 if w[i]>=b else 2] for i in s)>=0
        assert all(dot(w,p)<=int(name.startswith("1_")) for name,p in self.laws.items())
        assert tail_bound(w)<=0


def validate(records,duals):
    model=Search()
    maxima=[ZERO]*11
    assert len(records)==1023
    for k in range(1,11):
        for s in combinations(range(10),k):
            mix,t=records[s]
            maxima[k]=max(maxima[k],model.check_mix(s,mix,t))
    lines=[]
    central=tuple(range(1,9))
    matched=set()
    for label,s,b,w in duals:
        model.check_weight(s,b,w)
        if label=="central":
            assert s==central
        else:
            assert b==maxima[len(s)]
            matched.add(len(s))
        assert model.check_mix(s,*records[s])==b
        lines.append(tuple(w)+(b,ZERO))
    assert matched==set(range(3,11))
    assert maxima[1]==maxima[2]==0<maxima[3]
    assert maxima[3]<F(9,10)*maxima[10]<=maxima[4]
    assert maxima[6]<maxima[7]==maxima[10]
    check_large(lines)
    return maxima


def audit(folder):
    from common import read
    records={}
    for r in read("sparse_witness",folder):
        tokens=[s.split("=") for s in r["mixture"].split()]
        records[decode(r["bins"])]=({k:F(v) for k,v in tokens},F(r["scale"]))
    duals=[]
    for r in read("sparse_dual",folder):
        duals.append((r["case"],decode(r["bins"]),F(r["intercept"]),
                      [F(r[f"w{i+1}"]) for i in range(10)]))
    maxima=validate(records,duals)
    for k,r in enumerate(read("sparse",folder),1):
        assert abs(float(maxima[k])-float(r["best"]))<1.e-11
    print("PASS: exact upper witnesses for all 1023 nonempty bin subsets and all-spin winners")


def produce(put):
    model=Search()
    records={}
    duals=[]
    winners=[]
    entries=[]
    for k in range(1,11):
        best=F(-1)
        for s in combinations(range(10),k):
            mix,t=model.witness(s)
            records[s]=mix,t
            v=model.check_mix(s,mix,t)
            if v>best:
                best=v
                winner=s
            entries.append([encode(s),t," ".join(key+"="+str(a) for key,a in sorted(mix.items())),
                            float(v)])
        if k>=3:
            duals.append(("best",winner,*model.contrast(winner)))
        winners.append(winner)
    central=tuple(range(1,9))
    duals.append(("central",central,*model.contrast(central)))
    maxima=validate(records,duals)
    put("sparse_witness","bins scale mixture feasible_fraction",entries)
    put("sparse_dual","case bins intercept "+" ".join(f"w{i+1}" for i in range(10)),
        [[lab,encode(s),b,*w] for lab,s,b,w in duals])
    put("sparse","number choices bins best ratio",
        [[k,comb(10,k),encode(s),float(maxima[k]),float(maxima[k]/maxima[10])]
         for k,s in enumerate(winners,1)])
    put("window","bins lower",[[encode(central),float(duals[-1][2])]])


if __name__=="__main__":
    from common import output,Path
    import sys
    produce(output(Path(sys.argv[1])))

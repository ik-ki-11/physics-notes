"""Exact rational experiments on angular information."""
from fractions import Fraction as Q
from math import gcd
from angular import (residue, partial, project, casimir, multiply, sigma, divisors,
    accepted, covers, roots, local_score, oscillator_counts, vertices, evaluate,
    partitions_of, partition_weight, basis)


def fractions(n):
    phi=len(roots(n,True))
    js,vs=vertices(n)
    for i,j in enumerate(js):
        yield n,j,len(vs),len(js)-1-phi//2,min(v[i] for v in vs),max(v[i] for v in vs),partial(residue(n)).get(j,Q(0))


def produce(put,top=60):
    from math import factorial
    counts,log_counts=oscillator_counts(top)
    channels,levels,flags,raw,allroots=[],[],[],[],[]
    for n in range(1,top+1):
        f=residue(n)
        b=residue(n,True)
        w=partial(f)
        h=partial(b)
        opposite=partial(f,2)
        closed=partial(multiply(f,f)) if n<=24 else {}
        assert project(f)==w and project(b)==h
        if n<=24:
            assert project(multiply(f,f))==closed
        assert w.get(n-1,0)>0 and opposite.get(n+1,0)>0
        for name,part,degree in (("open00",w,n-1),("open22",opposite,n+1),
                                  ("closed00",closed,2*n-2),("primitive",h,len(b)-1)):
            if not part:
                continue
            assert sum(part.values())==1 and max(part)==degree
            if name!="primitive":
                assert min(part.values())>0
            for j,v in part.items():
                channels.append((n,name,j,v,float(v)))
        assert list(w)==list(range((n-1)%2,n,2))
        L=sum(j*(j+1)*x for j,x in w.items())
        d2=sum((j*(j+1)-L)**2*x for j,x in w.items())
        h2=sum((Q(1,x*x) for x in range(1,n)),Q(0))
        assert L==casimir(n)==sum(casimir(d,True) for d in divisors(n))
        assert d2==L**2+2*L-2*n*n*h2
        assert sum(j*(j+1)*x for j,x in opposite.items())==L+6
        if closed:
            assert sum(j*(j+1)*x for j,x in closed.items())==2*L
        integral=sum(x*x/(2*j+1) for j,x in w.items())
        assert integral==sum(v/Q(j+1) for j,v in enumerate(multiply(f,f)) if j%2==0)
        assert evaluate(f,1)==1 and evaluate(f,-1)==(-1)**(n-1)
        assert log_counts[n]==sigma(n)
        assert sum(2*j+1 for j in w)==n*(n+1)//2
        restored=(Q(1),)
        for d in divisors(n):
            if d>1:
                restored=multiply(restored,residue(d,True))
        assert restored==f
        levels.append((n,counts[n],log_counts[n],len(b)-1,len(w),n*(n+1)//2,L,
                       casimir(n,True),d2,integral,float(integral),evaluate(f,0)))
        bad=[j for j,y in h.items() if y<0]
        flags.append((n,len(b)-1,casimir(n,True),min(h.values()),
                      "|".join(map(str,bad)) or "-",int(not bad)))
        hs=list(covers(n))
        assert len(hs)==sigma(n)
        if n>=2:
            is_prime=len(divisors(n))==2
            scores=[local_score(H) for H in hs]
            assert (min(scores)==Q(1,2))==is_prime
            assert max(scores)<=Q(1,2)
            for H,score in zip(hs,scores):
                raw.append((n,*H,score))
            for k in range(1,n):
                x=Q(k,n)
                z=1-2*x
                hits=sum(accepted(H,(k,0),n) for H in hs)
                assert hits==sigma(gcd(n,k)) and (hits==1)==(x.denominator==n)
                assert evaluate(f,z)==0
                allroots.append((n,k,x,z,x.denominator,int(gcd(n,k)==1),hits))
        assert w[n-1]==Q(n**(n-1)*factorial(n-1),factorial(2*n-2))
    put("levels","n bosonic_count sigma primitive_zeros spin_count rank mean_L primitive_I var_L angular_mean_square intensity_decimal P_at_zero",levels)
    put("weights","n channel J exact decimal",channels)
    put("signs","n degree primitive_I minimum_nonzero negative_spins nonnegative",flags)
    put("covers","n a b d rank_score",raw)
    put("nodes","n k x z first_level primitive accepted",allroots)
    put("bounds","n J vertices affine_dimension lower upper disk",
        [item for n in range(2,19) for item in fractions(n)])
    rows=[]
    for n,t in [(5,-2),(6,-2),(6,-1),(6,Q(-5,2))]:
        parts=list(partitions_of(n-1))
        assert sum(partition_weight(p,t) for p in parts)==evaluate(residue(n),1+Q(2*t,n))
        for part in parts:
            rows.append((n,t,"+".join(map(str,part)),partition_weight(part,t)))
    put("cancellations","n T partition value",rows)
    features=[]
    for k in range(401):
        z=Q(k-200,200)
        at6=evaluate(residue(6),z)
        candidate=evaluate(residue(6,True),z)
        lo=Q(7,25)*z+Q(18,25)*evaluate(basis(3),z)
        hi=Q(11,35)*z+Q(24,35)*evaluate(basis(5),z)
        assert lo==z*candidate and at6==Q(5,8)*lo+Q(3,8)*hi
        features.append((float(z),float(at6),float(candidate),float(lo),float(hi),
                         float(evaluate(residue(5),z))))
    put("curves","z disk6 primitive6 low_vertex high_vertex disk5",features)

"""Independent changes of spin basis and a constructive test of lost roots."""
from fractions import Fraction as Q
from math import factorial as fac, comb
from angular import (basis, evaluate, multiply, partial, residue, roots, divisors, project)


def kernel(l, j, m=2):
    """Squared Clebsch-Gordan coefficient |<l 0; m m | j m>|^2."""
    if min(j-m, j-l+m, m+l-j) < 0:
        return Q(0)
    return Q((2*j+1)*fac(j-m+l)*fac(j+m)*fac(2*m),
             fac(m+l+j+1)*fac(m+l-j)*fac(j-l+m)*fac(j-m))


def recouple(weights, m=2):
    out={}
    for l,w in weights.items():
        for j in range(max(m,l-m),m+l+1):
            out[j]=out.get(j,Q(0))+w*kernel(l,j,m)
    return {j:w for j,w in out.items() if w}


def hard_direction(n):
    """Vanish at all new roots and at 1, change the leading coefficient."""
    b=residue(n,True)
    shift=n-3-(len(b)-1)
    assert shift>=0
    return (Q(0),)*shift+multiply(b,(Q(1),Q(0),Q(-1)))


def signed_pair(n):
    """Two elastic residue polynomials satisfying the same new-zero data."""
    src=residue(n)
    delta=hard_direction(n)
    w=project(src)
    dw=project(delta)
    assert set(dw)<=set(w)
    eta=min(w[j]/abs(v) for j,v in dw.items())/2
    pair=[]
    for sign in (-1,1):
        p=tuple(x+sign*eta*y for x,y in zip(src,delta))
        weights=project(p)
        assert set(weights)==set(w) and all(x>0 for x in weights.values())
        assert evaluate(p,1)==1
        assert all(evaluate(p,1-2*x)==0 for x in roots(n,True))
        assert any(evaluate(p,1-2*x)!=0 for x in roots(n))
        op=recouple(weights)
        assert all(x>0 for x in op.values()) and sum(op.values())==1
        assert op[n+1]==p[-1]*2**(n-1)/comb(2*n+2,n-1)
        pair.append(op[n+1])
    return eta,sorted(pair)


def produce(put,top=60):
    for l in range(top):
        # P_l d^2_22 has no projections beyond l+2.
        assert recouple({l:Q(1)})==partial(basis(l),2)
        assert sum(recouple({l:Q(1)}).values())==1
    rows=[]
    for n in range(1,top+1):
        w=project(residue(n))
        other=recouple(w)
        assert other==partial(residue(n),2)
        assert other[n+1]==w[n-1]*kernel(n-1,n+1)
        dim=len(w)-1-len(roots(n,True))//2
        assert (dim>0)==(n>=6 and len(divisors(n))>2)
        if dim:
            eta,(lo,hi)=signed_pair(n)
            assert lo<other[n+1]<hi
        else:
            eta=Q(0)
            lo=hi=other[n+1]
        rows.append((n,dim,kernel(n-1,n+1),eta,lo,other[n+1],hi))
    put("identification","n dimension multiplier step low_example disk high_example",rows)

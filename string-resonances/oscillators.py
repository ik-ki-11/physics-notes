"""Four-dimensional spin content of the GSO-projected NS open string.
One oriented Chan-Paton label, parallel coincident D3-branes, zero separation.
The two helicity-carrying and six neutral transverse oscillators have a
common mode number. The odd powers of u=sqrt(q) select odd NS fermion count.
"""
from collections import defaultdict
from angular import divisors,sigma,residue,partial


def by_helicity(top):
    lim=2*top+1
    z=[defaultdict(int) for _ in range(lim+1)]
    z[0][0]=1
    for mode in range(1,lim+1):
        # Odd modes are fermionic and may be occupied at most once per species.
        steps=range(lim,mode-1,-1) if mode%2 else range(mode,lim+1)
        for spin in (-1,1,0,0,0,0,0,0):
            for k in steps:
                for j,d in z[k-mode].items():
                    z[k][j+spin]+=d
    return [dict(z[2*n+1]) for n in range(top+1)]


def jacobi(top):
    values=[8]+[0]*top
    for j in range(1,top+1):
        for _ in range(8):
            for k in range(top,j-1,-1):
                values[k]+=values[k-j]
            for k in range(j,top+1):
                values[k]+=values[k-j]
    return values


def produce(put,top=24):
    z=by_helicity(top)
    totals=jacobi(top)
    assert [sum(c.values()) for c in z]==totals
    assert z[0]=={0:6,1:1,-1:1}
    log=[0]
    many=[]
    spins=[]
    for n in range(1,top+1):
        a=z[n]
        assert all(a[m]==a.get(-m) for m in a)
        m={j:a.get(j,0)-a.get(j+1,0) for j in range(n+2)}
        assert min(m.values())>=0 and m[n+1]==1 and max(a)==n+1
        assert sum((2*j+1)*v for j,v in m.items())==totals[n]
        if n==1:
            assert m=={0:42,1:27,2:1}
        q,rem=divmod(n*totals[n]-16*sum(log[j]*totals[n-j] for j in range(1,n)),16*8)
        assert not rem
        log.append(q)
        assert q==sum(d for d in divisors(n) if (n//d)%2)
        assert q==sigma(n)-(sigma(n//2) if n%2==0 else 0)
        w0,w2=partial(residue(n)),partial(residue(n),2)
        many.append((n,totals[n],sum(m.values()),q,sigma(n),len(w0),len(w2),n+1))
        for j,c in m.items():
            spins.append((n,j,a[j],c,(2*j+1)*c,w0.get(j,0),w2.get(j,0)))
            assert c or j not in w0 and j not in w2
    put("ns","n states multiplets log_reading sigma seen_00 seen_22 max_J",many)
    put("multiplicity","n J jz_count copies polarizations weight_00 weight_22",spins)

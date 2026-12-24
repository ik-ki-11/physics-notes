"""Normalized highest-spin three-point coupling and comparison with two other routes."""
from fractions import Fraction as Q
from math import comb,factorial,pi,prod,sqrt
from angular import divisors,roots,partial,residue


def overlap(j):
    """Squared overlap with |++ 0 ... 0> built by adding spin-one factors."""
    result=Q(1)
    for ell in range(3,j+1):
        result*=Q(ell*ell-4,ell*(2*ell-1))
    return result


def three(n):
    """|F|^2/(2 g^2 M_s^2), relative to one specified n=1 channel."""
    return Q(n*n,factorial(n))*Q(n,2)**(n-1)*overlap(n+1)


def from_primitive(n):
    full=prod((1/x for d in divisors(n) if d>1 for x in roots(d,True)),start=Q(1))
    return full/comb(2*n+2,n-1)


def color(which):
    # The anti-commutator or commutator lies along one normalized generator.
    t1=((0,0.5),(0.5,0))
    t2=((0,-0.5j),(0.5j,0))
    left,right=(t1,t1) if which=="symmetric" else (t1,t2)
    sign=1 if which=="symmetric" else -1
    def entry(i,j):
        return sum(left[i][k]*right[k][j]+sign*right[i][k]*left[k][j]
                   for k in range(2))
    return 4*sum(abs(entry(i,j))**2 for i in range(2) for j in range(2))


def produce(put,top=60):
    table=[]
    assert color("symmetric")==color("antisymmetric")==2
    for n in range(1,top+1):
        w=partial(residue(n),2)[n+1]
        assert w==from_primitive(n)==three(n)/n
        assert w==Q(n**(n-1)*factorial(n+3),factorial(2*n+2))
        strength=2*n*w
        # A fixed unordered final pair with opposite helicities. No color sum.
        rel_width=w/(8*pi*(2*n+3))
        table.append((n,n+1,"11" if n%2 else "12",sqrt(n),overlap(n+1),
                      w,three(n),strength,sqrt(strength),rel_width))
    put("leading","n J colors mass_in_Ms overlap_sq weight_22 vertex_ratio_sq F2_over_g2Ms2 F_over_gMs partial_width_over_g2M",table)

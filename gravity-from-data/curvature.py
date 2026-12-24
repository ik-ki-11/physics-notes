"""Independent local checks from the metric, with no gravitational equation as input."""
from itertools import product
import sympy as sp

from observations import save


def invariants(g, coords):
    n = 4
    t = range(n)
    inv = g.inv()
    # Levi-Civita connection and R^a_{bcd}, with R_0i0i = -a''/a in a FLRW tetrad.
    Gamma = {}
    for a,b,c in product(t,repeat=3):
        Gamma[a,b,c] = sp.simplify(sum(
            inv[a,d]*(g[d,b].diff(coords[c])+g[d,c].diff(coords[b])-g[b,c].diff(coords[d]))
            for d in t)/2)
    R = {}
    for a,b,c,d in product(t,repeat=4):
        term = Gamma[a,b,d].diff(coords[c])-Gamma[a,b,c].diff(coords[d])
        term += sum(Gamma[a,k,c]*Gamma[k,b,d]-Gamma[a,k,d]*Gamma[k,b,c] for k in t)
        R[a,b,c,d] = sp.simplify(term)
    ric = sp.Matrix(n,n,lambda b,d:sp.simplify(sum(R[a,b,a,d] for a in t)))
    scalar = sp.simplify(sp.trace(inv*ric))
    ric_sq = sp.simplify(sp.trace((inv*ric)**2))
    assert g.is_diagonal()
    riem_sq = sp.simplify(sum(g[a,a]*inv[b,b]*inv[c,c]*inv[d,d]*v**2
                              for (a,b,c,d),v in R.items() if v!=0))
    Csq = sp.simplify(riem_sq-2*ric_sq+scalar**2/3)
    return R,scalar,Csq


def run():
    coords = sp.symbols("t x y z",real=True)
    t = coords[0]
    w = sp.Function("w")(t)
    g = sp.diag(-1,sp.exp(2*w),sp.exp(-2*w),1)
    assert g.det()==-1
    R,S,C2 = invariants(g,coords)
    wd,wdd = w.diff(t),w.diff(t,2)
    assert sp.simplify(S-2*wd**2)==0
    assert sp.simplify(C2-4*wdd**2-sp.Rational(16,3)*wd**4)==0
    def vary(f):
        return sp.simplify(f.diff(w)-f.diff(wd).diff(t)+f.diff(wdd).diff(t,2))
    assert sp.simplify(vary(S)+4*wdd)==0
    assert sp.simplify(vary(C2)-8*w.diff(t,4)+64*wd**2*wdd)==0
    E = sp.Symbol("eps")
    trial = E*t**4/24
    assert all(sp.simplify(x.subs(w,trial).doit().subs(t,0))==0 for x in R.values())
    assert sp.simplify(vary(C2).subs(w,trial).doit().subs(t,0)-8*E)==0
    a = sp.Function("a", positive=True)(t)
    R0,S0,C0 = invariants(sp.diag(-1,a**2,a**2,a**2),coords)
    assert C0==0
    assert sp.simplify(R0[1,2,1,2]/a**2-(a.diff(t)/a)**2)==0
    assert sp.simplify(-R0[0,1,0,1]/a**2+a.diff(t,2)/a)==0
    assert sp.simplify(S0-6*((a.diff(t)/a)**2+a.diff(t,2)/a))==0
    out = [("R_flat_FLRW",S0),("C2_flat_FLRW",C0),("R_shear",S),("C2_shear",C2),
           ("variation_R",vary(S)),("variation_C2",vary(C2))]
    save("weyl.csv","expression result",out)
    for tag,e in out:
        print(tag,e)


if __name__=="__main__":
    run()

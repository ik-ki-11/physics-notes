"""Recover two exponents from four exact, possibly unevenly spaced readings."""
from itertools import combinations
import math

import numpy as np
from scipy.optimize import brentq
from scipy.special import exprel

from observations import load, save


def widths(points, power):
    """Log of each positive integral of exp(power*t) over a successive interval."""
    lo, hi = points[:-1], points[1:]
    span = hi - lo
    top = power * (hi if power >= 0 else lo)
    return top + np.log(span*exprel(-abs(power)*span))


def cross(fun):
    extent = 1.
    for _ in range(36):
        if fun(-extent)*fun(extent) <= 0:
            return brentq(fun, -extent, extent, xtol=5e-13)
        extent *= 2
    raise ValueError("Near a degeneracy. Use higher precision.")


def recover(x, H):
    """Input four increasing x and positive increasing clocks. Pivot at the first point."""
    t = np.array(x) - x[0]
    y = np.log(np.array(H)/H[0])
    assert len(t) == len(y) == 4 and min(np.diff(t)) > 0 and min(np.diff(y)) > 0
    slopes = np.diff(y)/np.diff(t)
    diff = np.diff(slopes)
    if max(abs(diff)) < 1e-12:
        return "power", None
    if diff.prod() <= 0:
        return "inconsistent", None

    def solve_for_n(p):
        target = np.diff(widths(y, p))
        n = cross(lambda n: np.diff(widths(t, n))[0] - target[0])
        return n, target[1] - np.diff(widths(t, n))[1]

    p = cross(lambda p: solve_for_n(p)[1])
    n, eps = solve_for_n(p)
    bs = widths(y, p) - widths(t, n)
    if max(abs(bs-bs[0])) > 1e-9 or abs(eps) > 1e-9:
        raise ArithmeticError("Bad inversion")
    return "unique", np.array([p, n, math.exp(bs[0])])


def truth(t, p, n, b):
    d = b*t*exprel(n*t)
    return np.exp(d if p == 0 else np.log1p(p*d)/p)


def run(d):
    records = []
    for name, pars in [("square", (2.,3.,.45)), ("alternative", (1.3,2.2,.64)),
                       ("logH", (0.,.62,.51)), ("logz", (-.7,0.,.43)),
                       ("power", (1.5,1.2,.8))]:
        x = np.arange(5)*np.log(1.3) if name == "square" else np.array([0.,.19,.5,.88,1.1])
        H = 68.*truth(x, *pars)
        typ, ans = recover(x[:4], H[:4])
        pred, delta = "", ""
        if name == "power":
            assert typ == "power"
            ans = [""]*3
        else:
            assert typ == "unique" and np.allclose(ans, pars, rtol=0, atol=2e-10)
            assert np.allclose(recover(x[:4], 9.37*H[:4])[1], ans, rtol=0, atol=2e-10)
            pred = H[0]*truth(x[4], *ans)
            delta = abs(pred/H[4]-1)
            assert delta < 1e-11
        records.append((name, *pars, *x, *H, typ, *ans, pred, delta))
    save("synthetic.csv", "name p n b x0 x1 x2 x3 x4 H0 H1 H2 H3 H4 status p_rec n_rec "
         "b_rec H4_pred rel_error", records)

    i = d.index("DH")
    x = np.log1p(d.z[i])
    y = 1/d.y[i]
    out = []
    for js in combinations(range(6),4):
        j = list(js)
        typ, ans = recover(x[j], y[j])
        slopes = np.diff(np.log(y[j]))/np.diff(x[j])
        vals = [""]*5
        if ans is not None:
            p, n, b = ans
            def D(point):
                dt = point - x[j[0]]
                return 1+p*b*dt*exprel(n*dt)
            vals = [p,n,b,int(D(0)>0),int(D(x[-1])>0)]
        out.append(("".join(str(a+1) for a in j), *d.z[i[j]], *slopes, typ, *vals))
    save("quartets.csv", "nodes z1 z2 z3 z4 slope1 slope2 slope3 status p n b_local "
         "extends_to_zero extends_to_last", out)
    print("Every four-point subset of the six radial central values:")
    print([(r[0], *(round(v,3) for v in r[9:11])) for r in out if r[8]=="unique"])


if __name__ == "__main__":
    run(load())

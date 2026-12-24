"""Spectral wire lengths in whitened observation space and a four-point experiment."""
import numpy as np
from scipy.integrate import quad
from scipy.stats import norm

from observations import load, save
from histories import Problem, predict
from twins import Twins


def gap(P):
    edges = np.sum((P-np.roll(P, -1,axis=0))**2)
    diagonals = np.sum((P[:2]-P[2:])**2)
    mixed = np.linalg.norm(P[0]-P[1]+P[2]-P[3])**2
    assert np.isclose(edges-diagonals,mixed,atol=2.e-10)
    return edges,diagonals,mixed


def superpose(d):
    t = Twins(Problem(d).fit())
    V = d.index("DV")[0]
    z0 = d.z[V]
    u0,m0 = t.u(z0),t.integral(z0)
    tail = .21
    def component(z,a,b):
        if z>z0+tail:
            return 0.
        taper = 1 if z<=z0 else np.cos(np.pi*(z-z0)/(2*tail))**2
        return taper*(2*a*m0/z0*(1-z/z0)+b*u0*(2*z/z0-1))
    def evaluate(a,b):
        u = t.u(d.z)+np.array([component(z,a,b) for z in d.z])
        m = np.array([t.integral(z)+quad(component,0,z,args=(a,b),
                      points=[z0,z0+tail],epsabs=1e-13)[0] for z in d.z])
        assert abs(u[V]/u0-1-b)<1e-11 and abs(m[V]/m0-1-a)<1e-11
        assert min(a,b)>=0 and t.u(z0+tail) > max(2*a*m0*tail/z0**2, b*u0)
        return np.select([d.kind=="DH",d.kind=="DM"],[u,m],np.cbrt(d.z*m*m*u))

    out = []
    L = np.linalg.cholesky(d.C)
    for strength in [.01,.05,.1,.2]:
        a=b=strength
        Y = np.stack([evaluate(0,0),evaluate(a,0),evaluate(a,b),evaluate(0,b)])
        P = np.linalg.solve(L,Y.T).T
        theory = Y[0,V]**2/d.C[V,V]*((1+a)**(2/3)-1)**2*((1+b)**(1/3)-1)**2
        assert np.max(abs(np.delete(d.C[V],V)))==0
        for name,points in [("13",P),("12",np.delete(P,V,axis=1))]:
            sides,diags,mixed = gap(points)
            assert abs(mixed-(theory if name=="13" else 0))<1e-11
            out.append((name,a,b,Y[0,V],sides,diags,mixed,np.sqrt(mixed)))
    save("superposition.csv","sample a b DV_base sides2 diagonals2 gap gap_root",out)


def comparisons(d):
    m = Problem(d)
    pred = {}
    for name,kw in [("free",{}),("fixed23",dict(p=2,n=3)),("n3",dict(n=3)),
                    ("n2",dict(n=2)),("power",dict(pure=True))]:
        f = m.fit(**kw)
        pred[name] = predict(d.z,d.kind,f.theta,f.L)
    t = Twins(m.fit())
    pred["minus"] = t.readings(d,-.2)
    pred["plus"] = t.readings(d,.2)
    rows = []
    for a,b in [("free","fixed23"),("free","n3"),("free","n2"),("n3","fixed23"),
                ("power","fixed23"),("minus","plus")]:
        h = np.linalg.norm(m.W@(pred[a]-pred[b]))
        z = d.index("DH")
        reduced = np.linalg.norm(np.linalg.solve(np.linalg.cholesky(d.C[np.ix_(z,z)]),
                                                  (pred[a]-pred[b])[z]))
        assert reduced<=h+1.e-11
        rows.append((a,b,h,h*h/2,norm.cdf(-h/2),reduced))
    save("information.csv","model_a model_b distance KL_nats equal_prior_error radial_distance",rows)


if __name__=="__main__":
    obs = load()
    superpose(obs)
    comparisons(obs)

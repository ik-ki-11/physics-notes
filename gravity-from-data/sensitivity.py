"""A curvature-safe bound, an input cross-check and sensitivity to the extrapolation cap."""
import numpy as np
from scipy.optimize import brentq, least_squares
from scipy.stats import norm

from observations import BAO, load, save
from histories import Problem, predict
from order import rows, fieller


def printed(d):
    # DESI DR2 Results II, v3, Table 4. Rounded summaries for sensitivity only.
    # In each pair the order below is transverse, radial.
    y = np.zeros(13)
    C = np.zeros_like(d.C)
    M,H,V = map(d.index,("DM","DH","DV"))
    y[V[0]],C[V[0],V[0]] = 7.942,.075**2
    for i,j,line in zip(M,H,[
        (13.588,.167,21.863,.425,-.459),(17.351,.177,19.455,.330,-.404),
        (21.576,.152,17.641,.193,-.416),(27.601,.318,14.176,.221,-.434),
        (30.512,.760,12.817,.516,-.500),(38.988,.531,8.632,.101,-.431)
    ]):
        a,s,b,w,r = line
        y[i],y[j] = a,b
        C[i,i],C[j,j] = s*s,w*w
        C[i,j] = C[j,i] = s*w*r
    assert np.max(abs(y-d.y))<.002
    return BAO(d.z,y,d.kind,C)


def unknown_curvature(d, alpha=.05):
    x,t,v,g,m = rows(d)
    # Six g/V and 15 ordered g/g ratios plus V upper and D_last lower.
    c = norm.isf(alpha/23)
    def sd(a):
        return np.sqrt(a@d.C@a)
    def limits(k,j):
        vu = v@d.y+k*sd(v)
        dl = m[-1]@d.y-k*sd(m[-1])
        r = t*vu/dl
        assert 0<r<1
        delta = (2/3)*np.log(np.arcsin(r)/r)
        ratio = fieller(g[j],v,d.C,d.y,k)[1]
        return vu,dl,r,delta,ratio,np.log(ratio)-delta
    out = []
    for j in range(6):
        vu,dl,r,delta,ratio,lower = limits(c,j)
        bound = -lower/x[j] if lower>0 else ""
        if limits(0,j)[-1]>0:
            root = brentq(lambda k: limits(k,j)[-1],0,8)
            pval = min(1.,23*norm.sf(root))
        else:
            pval = 1.
        out.append((np.expm1(x[j]), c, vu, dl, r, delta, ratio, max(0.,lower), bound, pval))
    b = fieller(g[2],g[-1],d.C,d.y,c)[1]
    return out, np.log(b), np.log(b)/(x[-1]-x[2])


def cap_check(d):
    # Remove the highest redshift pair. Look for sensitivity to the outer log-H limit.
    mask = d.z==max(d.z)
    a = Problem(d)
    a.W = np.linalg.inv(np.linalg.cholesky(d.C[~mask][:,~mask])) @ np.eye(len(d.z))[~mask]
    a.obs = a.W @ d.y
    test = d.subset(np.flatnonzero(mask))
    out = []
    for T in [1.20,1.23,1.25,1.3,1.4,1.5,1.7,2.,2.5,3.,4.,6.]:
        best = None
        for start in [[-3,-2],[0,.7],[2,3],[-8,-7]]:
            opt = least_squares(lambda v:a.project([v[0],v[1],T,0.]),start,
                                bounds=(-50,50),ftol=5e-13,xtol=1e-12,gtol=1e-11)
            assert opt.success
            f = a.project([*opt.x,T,0.],True)
            if best is None or best.chi>f.chi:
                best = f
        err = predict(test.z,test.kind,best.theta,best.L,order=192)-test.y
        out.append((T,best.p,best.n,best.L,best.chi,err@np.linalg.solve(test.C,err)))
    save("extrapolation.csv","T p n L Q_train Q_test",out)


def run(d):
    vals = []
    for name,data in [("release",d),("table4",printed(d))]:
        res,slow,q = unknown_curvature(data)
        if name=="release":
            save("curvature.csv","z critical V_hi D_lo r log_penalty ratio_lo min_accel "
                 "q_min_upper p_upper",res)
        m = Problem(data)
        f = m.fit()
        n3 = m.fit(n=3)
        g = m.fit(p=2,n=3)
        vals.append((name,res[2][7],res[2][8],res[2][9],slow,q,f.p,f.n,f.chi,n3.p,n3.chi,g.chi))
    save("robustness.csv","input min_accel q_min_upper p_upper min_decel q_max_lower "
         "p n Q p_n3 Q_n3 Q23", vals)
    cap_check(d)


if __name__=="__main__":
    run(load())

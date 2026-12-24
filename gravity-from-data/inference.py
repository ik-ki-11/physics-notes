"""Profiles, interval projection, predictive checks and a plug-in null simulation."""
import argparse
import numpy as np
from scipy.optimize import brentq
from scipy.special import exprel
from scipy.stats import chi2, beta

from observations import load, save
from histories import Problem, X, predict, slope

NBOOT = 4096
SEED = 144061


def fitted(d):
    data = []
    perpoint = []
    bracket = []
    for sample in ("radial", "twelve", "all", "curved"):
        a = Problem(d, sample)
        for name, kw in [("free", {}), ("fixed23", dict(p=2, n=3)), ("square",dict(p=2)),
                         ("logH",dict(p=0)), ("logz",dict(n=0)), ("power",dict(pure=True))] + [
                             (f"n{n}",dict(n=n)) for n in (1,2,3,4)]:
            f = a.fit(**kw)
            pred = predict(a.d.z, a.d.kind, f.theta, f.L, f.k, 160)
            alt = np.sum((a.W @ (pred-a.d.y))**2)
            assert abs(alt-f.chi) < 2e-8
            dom = 1-f.n/(f.p*f.b) if f.p<0 and f.n else 0
            pole = ""
            if f.p<0 and dom>0:
                pole = np.expm1(np.log(dom)/f.n)
            elif f.p<0 and f.n==0:
                pole = np.expm1(-1/(f.p*f.b))
            q = lambda x: slope(x,*f.theta)-1
            zt = np.expm1(brentq(q,0,X)) if q(0)*q(X)<0 else ""
            data.append((sample, name, f.p,f.n,f.T,f.b,f.L,f.k,f.chi,f.rank,
                         len(a.d.y), q(0),q(np.log1p(.706)),zt,pole))
            if sample=="all" and name in ("free","fixed23","n3","n2"):
                for i, (m, y) in enumerate(zip(pred,d.y)):
                    perpoint.append((name, i+1, d.z[i], d.kind[i], y, m, m-y, (m-y)/d.C[i,i]**.5))
            if name=="free" or name.startswith("n"):
                ends = []
                for inc in [1, chi2.ppf(.95,1)]:
                    for sign in [-1,1]:
                        def eq(p):
                            starts = [f.coord,[p,1.14*p+.7,1.23,0.]]
                            return a.fit(p=p, starts=starts, **kw).chi-f.chi-inc
                        radius = .25
                        while radius < 30 and eq(f.p+sign*radius)<0:
                            radius *= 1.8
                        assert radius<30
                        ends.append(brentq(eq, f.p, f.p+sign*radius))
                bracket.append((sample,name,f.n,f.p,f.chi,*ends))
    save("models.csv", "sample model p n T b L k Q parameters N q0 q0706 z_transition z_pole",data)
    save("predictions.csv", "model row z observable measured predicted residual marginal_pull",perpoint)
    save("widths.csv", "sample model n_star p_star Q p_minus1 p_plus1 p_minus384 p_plus384",bracket)


def profile(d):
    rows = []
    for sample in ("all","radial","curved"):
        a = Problem(d, sample)
        ref = a.fit()
        warm = ref.coord
        for p in np.arange(-10,12.001,.1):
            f = a.fit(p=p,starts=[warm,[p,p*1.14+.7,1.25,0.]])
            warm = f.coord
            rows.append((sample,p,f.n,f.T,f.b,f.L,f.k,f.chi,f.chi-ref.chi))
    save("profiles.csv","sample p n T b L k Q delta",rows)
    # A thin valley is easier to inspect in slices of fixed n.
    rows = []
    a = Problem(d)
    ref = a.fit()
    for n in np.linspace(-6,6,121):
        f = a.fit(n=n,starts=[ref.coord,[n*.9-.55,n,1.24,0.]])
        ends = []
        for sign in [-1, 1]:
            def eq(p):
                return a.fit(p=p,n=n,starts=[f.coord]).chi - f.chi - 3.84145882
            ends.append(brentq(eq, f.p, f.p+.65*sign))
        rows.append((n,f.p,f.chi,f.chi-ref.chi,*ends))
    save("slices.csv","n p Q delta lower384 upper384",rows)


def tail(d):
    a = Problem(d,"all",256)
    rows = []
    for p in (-160,-80,-40,-20,-10,10,20,40,80,160):
        f = a.fit(p=p,scale=230,starts=[[p,p*r,1.2,0] for r in [.92,1.1,1.28]])
        refined = predict(d.z,d.kind,f.theta,f.L,0.,512)
        chi_512 = np.linalg.norm(a.W@(refined-d.y))**2
        assert abs(chi_512-f.chi)<.002
        rows.append((p,f.n,f.T,f.L,f.chi,chi_512))
    save("tails.csv","p n T L Q256 Q512",rows)

    # No optimisation is needed for this one-sided counterexample.
    r,T,L = .96,1.328,32.31
    x = np.log1p(d.z)
    u = np.exp(-np.where(x==X,T,r*x))
    m = x*exprel((1-r)*x)
    v = np.select([d.kind=="DH",d.kind=="DM"],[u,m],np.cbrt(d.z*m*m*u))
    Q = np.linalg.norm(a.W@(L*v-d.y))**2
    bound = chi2.ppf(.95,len(x))
    assert T>r*X and Q<bound
    rows = []
    for j in (10,20,40,80,160,320):
        y = predict(d.z,d.kind,(-j,-j*r,T),L,0.,512)
        rows.append((j,r,T,L,np.linalg.norm(a.W@(y-d.y))**2,bound))
    save("unbounded.csv","m r T L Q threshold",rows+[("limit",r,T,L,Q,bound)])
    print("tail Q, 95% data ellipsoid",Q,bound)


def predictive(d):
    """Entire bins are removed together. Quoted score is conditional on the training fit."""
    out = []
    for z in sorted(set(d.z)):
        mask = d.z == z
        assert not np.any(d.C[mask][:,~mask])
        test = d.subset(np.flatnonzero(mask))
        a = Problem(d)
        # Keep the same valid-history interval X, change the observed coordinates.
        a.W = np.linalg.inv(np.linalg.cholesky(d.C[~mask][:,~mask])) @ np.eye(len(d.z))[~mask]
        a.obs = a.W @ d.y
        for name, kw in [("free", {}), ("fixed23", dict(p=2,n=3)), ("n3",dict(n=3))]:
            f = a.fit(**kw)
            guess = predict(test.z,test.kind,f.theta,f.L,0.,128)
            err = guess-test.y
            testQ = err @ np.linalg.solve(test.C,err)
            out.append((z, name, f.p, f.n, f.T, f.L, f.chi, testQ, len(test.z)))
    save("holdout.csv","z model p n T L Q_train Q_test n_test",out)
    for nm in ("free","fixed23","n3"):
        print(nm, "sum of seven plug-in test losses",sum(r[-2] for r in out if r[1]==nm))


def refit(a):
    """Identical optimization for the observation and for every simulated catalogue."""
    base = a.fit(p=2,n=3,starts=[[2,3,1.2,0]])
    cubic = a.fit(n=3,starts=[base.coord])
    starts = [cubic.coord, [2,3,1.2,0], [-10,-9,1.30,0], [10,12,1.15,0], [0,.75,1.26,0]]
    return base, cubic, a.fit(starts=starts)


def bootstrap(d):
    """A parametric check of a fitted simple null. No Wilks asymptotics required."""
    a = Problem(d)
    generating = a.fit(p=2,n=3)
    base,cubic,free = refit(a)
    for primary,repeat in zip((generating,a.fit(n=3),a.fit()), (base,cubic,free)):
        assert abs(primary.chi-repeat.chi)<1.e-7
    value = base.chi-free.chi
    value_n = base.chi-cubic.chi
    mu = predict(d.z,d.kind,generating.theta,generating.L)
    draws = np.random.default_rng(SEED).standard_normal((NBOOT,len(d.y)))
    rows = []
    for i,e in enumerate(draws):
        a.obs = a.W @ mu + e
        f0,f1,f2 = refit(a)
        assert f0.chi >= f1.chi-1e-7 and f1.chi >= f2.chi-1e-7
        rows.append((i+1,f0.chi,f1.chi,f2.chi,f1.p,f2.p,f2.n))
        if (i+1)%512==0:
            print(f"null {i+1}/{NBOOT}",flush=True)
    save("null_draws.csv","id Q23 Qn3 Qfree p_n3 p_free n_free",rows)
    vals = np.array(rows)
    result = []
    for tag,j,obs in [("free",3,value),("n3",2,value_n)]:
        delta = vals[:,1]-vals[:,j]
        r = int(np.sum(delta>=obs))
        result.append((tag,SEED,NBOOT,obs,r,(r+1)/(NBOOT+1),beta.ppf(.025,r,NBOOT-r+1),
                       beta.ppf(.975,r+1,NBOOT-r),*np.quantile(delta,[.5,.9,.95,.99])))
    save("null_check.csv","alternative seed N delta hits p_plus1 mc95_lo mc95_hi q50 q90 q95 q99",result)
    print("draws on exponent box edge",int((abs(vals[:,5:]).max(axis=1)>49.99).sum()))


if __name__ == "__main__":
    cli = argparse.ArgumentParser()
    cli.add_argument("--only",choices=["fits","bootstrap","both"],default="both")
    which = cli.parse_args().only
    data = load()
    if which!="bootstrap":
        fitted(data)
        tail(data)
        predictive(data)
        profile(data)
    if which!="fits":
        bootstrap(data)

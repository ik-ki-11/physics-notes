"""Energy scans, profile checks, statistical errors and out-of-sample comparisons."""
import math
import numpy as np
from scipy.linalg import block_diag
from scipy.optimize import brentq
from scipy.stats import chi2
from common import read, INPUTS, column, matrix
from lineshape import ALPHA, Experiment, Fold, solve, pole, GAMMA_TERM, LABELS, START
from design import whiten


def profile(fold,y,fit,which=0,level=1.):
    """Profile roots around the selected minimum at fixed covariance."""
    def f(x):
        return solve(fold,y,fit.cov,fit.p,fix={which:x}).value-fit.value-level
    centre = fit.p[which]
    roots = []
    for s in (-1,1):
        end=centre+1.8*s*math.sqrt(level)*fit.errors[which]
        for _ in range(4):
            if f(end)>0:
                break
            end=centre+(end-centre)*1.3
        roots.append(brentq(f,*sorted((end,centre)),xtol=2.e-10))
    return roots


def report(label, f):
    m,w=pole(f.p)
    corr=0 if not f.errors[3] else f.pcov[0,3]/(f.errors[0]*f.errors[3])
    dof=len(f.delta)-np.count_nonzero(f.errors)
    return [label,len(f.delta),f.value,dof,chi2.sf(f.value,dof),*f.p,*f.errors,
            m,w,corr,ALPHA*m*np.sqrt(f.p[2])*1000/3]


HEADER = "model n chi2 dof tail M G r j dM dG dr dj pole_m pole_w rho_Mj eff_MeV"


def energy(put,e,f):
    params=f.p
    trial = [
        ("main",f), ("stat_only",e.response(statonly=True)),
        ("fixed_j",e.response(fix={3:.0043})),
        ("zero_j",e.response(fix={3:0.})),
        ("first",Experiment(mode="first").response()),
        ("soft",Experiment(mode="soft").response()),
        ("bare",Experiment(mode="bare").response()),
        ("cut_0p02",Experiment(xcut=.98).response()),
        ("alpha0",Experiment(gamma=1.).response()),
        ("plus_1990",Experiment(np.arange(25)).response()),
        ("refined",Experiment(order=24,hermite=8).response()),
        ("published_corr",solve(Fold(e.E),e.corrected,f.cov)),
        ("no_spread",solve(Fold(e.E),e.y,f.cov)),
        ("diagonal",solve(e.fold,e.y,np.diag(np.diag(f.cov))))]
    bare=dict(trial)["bare"]
    put("fits",HEADER,[report(k,x) for k,x in trial])
    # Under the same covariance, no changes to error bars when the model changes.
    same=solve(Fold(e.E,e.rms,mode="bare"),e.y,f.cov, bare.p)
    put("bare_same_cov",HEADER,[report("bare_same_cov",same)])
    put("profiles","parameter delta low high",
        [[label,a,*profile(e.fold,e.y,f,j,a)] for j,label in enumerate(LABELS)
         for a in (1.,chi2.ppf(.95,1))])
    startpoints=[]
    for m in (90.,91.,92.):
        for w in (1.4,3.5):
            for j in (-.15,.15):
                t=solve(e.fold,e.y,f.cov,np.array([m,w,.142,j]))
                startpoints.append([m,w,j,t.value,*t.p])
    put("starts","initial_M initial_G initial_j chi2 M G r j",startpoints)
    grid=[]
    for M in np.linspace(90.93,91.43,101):
        t=solve(e.fold,e.y,f.cov,params,{0:M})
        grid.append([M,t.value-f.value,*t.p[1:]])
    put("valley","M delta_chi2 G r j",grid)
    put("parameter_cov","parameter M G r j",[[a,*r] for a,r in zip(LABELS,f.pcov)])
    put("scan_cov","row "+" ".join("r"+str(i+1) for i in e.index),
        [[i+1,*r] for i,r in zip(e.index,f.cov)])
    y=e.fold(params)
    components=e.components(params)
    jac=e.fold.jac(params)
    # These are additive covariance contributions in the locally linear GLS.
    K=f.pcov@jac.T@np.linalg.inv(f.cov)
    assert np.allclose(K@f.cov@K.T,f.pcov)
    put("budget","source M G r j",
        [[name,*np.sqrt(np.maximum(0,np.diag(K@cov@K.T)))] for name,cov in components.items()])
    put("points","row E observed prediction bare diagonal whitened stat energy spread lumi selection",
        [[idx+1, e.E[i],e.y[i],y[i],yb,(y[i]-e.y[i])/np.sqrt(f.cov[i,i]),f.delta[i],
          *(np.sqrt(mat[i,i]) for mat in components.values())]
         for i,(idx,yb) in enumerate(zip(e.index,Fold(e.E,e.rms,mode="bare")(bare.p)))])
    E=np.linspace(87.9,94.6,336)
    put("curves","E kf bare no_photons_same_params",
        np.column_stack((E,Fold(E)(params), Fold(E,mode="bare")(bare.p),
                         Fold(E,mode="bare")(params))))
    # Information loss from rounding the 1990 calibration block.
    put("calibration","choice minimum_eigenvalue",
        [[k,np.linalg.eigvalsh(a*abs(a))[0]] for k,a in
         [("1990_1991",matrix(13)),("1991",matrix(13)[7:,7:]),("1993_1995",matrix(14))]])
    return bare


class Stack:
    def __init__(self,*models):
        self.models = models
    def __call__(self,p):
        return np.concatenate([m(p) for m in self.models])
    def jac(self,p):
        return np.vstack([m.jac(p) for m in self.models])


def high(put,e,f,bare):
    data=read("high",INPUTS)
    E=column(data,"E")
    de=column(data,"dE")
    yi,yn=column(data,"incl"),column(data,"tight")
    si,sn=[np.hypot(column(data,k+"_stat"),column(data,k+"_sys")) for k in ("i","t")]
    # Do not count the nested event classes as independent observations.
    a,b=[Fold(E,xcut=c,order=240) for c in (.99,.2775)]
    incl,tight=a(f.p)*1000,b(f.p)*1000
    assert max(abs(Fold(E,order=330)(f.p)*1000-incl))<1.e-7
    raw=Fold(E,mode="bare")(bare.p)*1000
    J=1000*(a.jac(f.p)-b.jac(f.p))
    dp=np.sqrt(np.diag(J@f.pcov@J.T))
    put("holdout","E incl incl_err tight tight_err measured_gap err_upper kf_incl kf_tight "
        "model_gap param_sd bare_both gap_ratio",
        np.column_stack((E,yi,si,yn,sn,yi-yn,si+sn,incl,tight,incl-tight,dp,raw,(yi-yn)/(si+sn))))
    # Repeat the fit with ONLY the high-energy tight rows added. An explicitly
    # modelled rank-one systematic, plus diagonal counting and energy errors.
    slope=(Fold(E+.001,xcut=.2775,order=40)(f.p)-
           Fold(E-.001,xcut=.2775,order=40)(f.p))/.002
    sig = column(data,"t_sys")*.001
    stat = column(data,"t_stat")*.001
    obs=np.r_[e.y,.001*yn]
    combined=Stack(e.fold,b)
    rows=[]
    for how in ("common","independent","extra_2pct","extra_5pct"):
        vh=np.diag(stat**2+(de*slope)**2)
        vh+=np.diag(sig**2) if how=="independent" else np.outer(sig,sig)
        if how.startswith("extra"):
            frac=.02 if "2pct" in how else .05
            vh+=frac**2*np.outer(tight,tight)*1.e-6
        t=solve(combined,obs,block_diag(f.cov,vh),f.p)
        rows.append(report(how,t))
    put("joint",HEADER,rows)
    vh=np.diag(stat**2+(de*slope)**2)+np.outer(sig,sig)
    # Prospective change in precision from the new measurement, at fixed p.
    J=b.jac(f.p)
    rows=[]
    for choices in [[i] for i in range(len(E))]+[list(range(len(E)))]:
        v=vh[np.ix_(choices,choices)]
        g=J[choices]
        P=np.linalg.inv(np.linalg.inv(f.pcov)+g.T@np.linalg.solve(v,g))
        rows.append(["all" if len(choices)>1 else data[choices[0]]["nominal"],
                     *np.sqrt(np.diag(P)),P[0,3]/np.sqrt(P[0,0]*P[3,3])])
    put("gain","point dM dG dr dj rho",rows)
    # Single-cut linearised predictive diagnostics (no fitting to holdout).
    rows=[]
    for mode,fit in [("kf",f),("bare",bare)]:
        for label,cut,y,k in [("inclusive",.99,yi,"i"),("tight",.2775,yn,"t")]:
            fold=Fold(E,mode=mode,order=240,xcut=cut)
            stat = column(data,k+"_stat")
            sig = column(data,k+"_sys")
            sl = (Fold(E+.002,mode=mode,xcut=cut,order=240)(fit.p)-
                  Fold(E-.002,mode=mode,xcut=cut,order=240)(fit.p))*1000/.004
            sel=fold.jac(fit.p)*1000
            dif=fold(fit.p)*1000-y
            for how in ("common","independent"):
                ve=np.diag(stat**2+(sl*de)**2)
                ve+=np.diag(sig**2) if how=="independent" else np.outer(sig,sig)
                vp=ve+sel@fit.pcov@sel.T
                rows.append([mode,label,how,dif@np.linalg.solve(ve,dif),dif@np.linalg.solve(vp,dif)])
    put("prediction","model cut systematic experimental_chi2 predictive_chi2",rows)


def toys(put,e,f,choices,reps=2048):
    """Conditional parametric bootstrap. The covariance, design and seed are fixed."""
    seed=6202601
    rng=np.random.Generator(np.random.PCG64(seed))
    x=f.p
    F=e.fold
    L=np.linalg.cholesky(f.cov)
    sims=F(x)[None,:]+rng.standard_normal((reps,len(L)))@L.T
    W,R=whiten(F.jac(x),f.cov)
    scores=np.linalg.solve(R,W@(sims-F(x)).T).T
    rows=[]
    detail=[]
    for k in (18,12,4):
        ii=choices[k]
        pars=[]
        errors=[]
        for n,y in enumerate(sims):
            t=solve(F,y,f.cov,x,idx=ii)
            pars.append(t.p)
            errors.append(t.errors)
            detail.append([k,n,*t.p,*t.errors,t.value])
        pars=np.array(pars)
        errors=np.array(errors)
        diff=pars-x
        for i,label in enumerate(LABELS):
            pull=diff[:,i]/errors[:,i]
            coverage=np.mean(abs(pull)<=1)
            lo,hi=np.quantile(pars[:,i],[.16,.84])
            rows.append([k,label,len(sims),np.mean(diff[:,i]),np.std(diff[:,i],ddof=1),
                         lo,hi,coverage,np.sqrt(coverage*(1-coverage)/len(sims)),
                         np.sqrt(np.mean((diff[:,i]-scores[:,i])**2))])
    put("sim_summary","points parameter repeats bias sd p16 p84 within_one binomial_se rms_vs_linear_full",rows)
    put("sim_fits","points id M G r j dM dG dr dj chi2",detail)


if __name__=="__main__":
    import sys
    from common import output, Path
    from design import produce
    put=output(Path(sys.argv[1]))
    e=Experiment()
    f=e.response()
    b=energy(put,e,f)
    high(put,e,f,b)
    ids=produce(put,e,f)
    toys(put,e,f,ids)

"""Chiral photon + single pole, with the same coefficients at every energy."""
from dataclasses import dataclass, replace
from functools import lru_cache
import numpy as np
from scipy.optimize import least_squares
from scipy.linalg import cholesky,solve_triangular

from response import kernel, NOM, templates, energy_weights
from study import scan,rates,chirality,BEAM,SIGN,M0,G0,R0,PAIR,ls


@dataclass(frozen=True)
class Choices:
    central: bool=False
    high: str="lep"
    polar: tuple=("9495","9798")
    corr: float=0.
    split: bool=False
    efficiency: float=0.
    offset: float=0.       # +/- vertical digitisation stress by sign of z*P


A=Choices()
START=np.array([M0,G0,R0,.15,.14])
LABELS=("M","G","r","Ae","Amu")
SCALE=np.array([.04,.02,.002,.02,.03])
LOW=np.array([90.,1.8,.07,-.9999,-.9999])
HIGH=np.array([92.,3.3,.19,.9999,.9999])


def grouped(j, residue):
    """Two initial helicities, each summed over the two final states."""
    T=templates(j)
    c=np.empty((2,3,2*j+1))
    for h in range(2):
        vals=residue[2*h:2*h+2]
        mat=T[[h,1-h]]
        c[h]=np.einsum('xk,xkd->kd',np.array([np.ones(2),vals**2,vals]).T,mat)
    return c


def sld_response(xs,k,choices):
    d=k.d
    z=(d.edges[1:]+d.edges[:-1])/2
    tilt=1+choices.efficiency*(2*(z/d.edges[-1])**2-1)
    x=xs*tilt
    if k.bg:
        x=(1-k.bg)*x+k.bg*np.mean(x)
    return x


def response_sum(mom,c,k,choices):
    # mom for each observed energy, 4 channels, bin and Legendre order.
    parts=np.einsum("ecbd,hcd->ehb",mom[:,:3,:,:c.shape[-1]],c,optimize=True)
    if k.thrust:
        x=np.array([[1+k.P,1-k.P],[1-k.P,1+k.P]])@parts[0]
        return sld_response(x,k,choices)
    return parts.sum(axis=1)


def polar_data(d,choices):
    z=(d.edges[1:]+d.edges[:-1])/2
    keep=(abs(z)<.7) if choices.central else np.ones_like(z,dtype=bool)
    shifts=(.2 if d.name=="9495" else 1.)*choices.offset
    y=d.y+shifts*np.array([1,-1])[:,None]*np.sign(z)
    # Include a small independent vertical-reading allowance.
    sd=np.hypot(d.sd, .15 if d.name=="9495" else .7)
    return keep,y,sd


def normalize(x,d,choices):
    keep,y,sd=polar_data(d,choices)
    yy,ss,xx=y[:,keep],sd[:,keep],x[:,keep]
    axis=(1,) if choices.split else (0,1)
    coeff=(yy*xx/ss**2).sum(axis=axis,keepdims=True)/((xx/ss)**2).sum(axis=axis,keepdims=True)
    return x*coeff, ((xx*coeff-yy)/ss).ravel(),coeff.ravel()


@lru_cache(None)
def whitener(high,corr):
    sd=rates(high).sd.ravel()
    c=(1-corr)*np.diag(sd**2)+corr*np.outer(sd,sd)
    return solve_triangular(cholesky(c,lower=True),np.eye(len(sd)),lower=True)


def scan_prediction(m,g,r,d,i,photon=1.):
    f=scan()[0].fold
    return (energy_weights(f.s,f.weight,m,g,photon).sum(axis=1)@np.array([1.,r,d,i]))/1000


def forward(p, j=1, o=NOM, choices=A, signs=SIGN, chosen=None):
    m,g,r,a,b=p
    residue=chirality(r,a,b,signs)
    d=(residue.sum()/2 if j==1 else 0.)
    exp,white=scan()
    xs=scan_prediction(m,g,r,d,0.,o.photon)
    pred={"scan":xs}
    scores={"scan":white@(xs-exp.y)}
    scales={}
    c=grouped(j,residue)
    for nm in (choices.high,*choices.polar):
        k=chosen[nm] if chosen else kernel(nm,o,2*j)
        x=response_sum(k.moments(m,g),c,k,choices)
        if k.thrust:
            pred[nm],scores[nm],scales[nm]=normalize(x,k.d,choices)
        else:
            pred[nm]=x
            scores[nm]=whitener(nm,choices.corr)@(x-k.d.y).ravel()
    return pred,scores,scales


def held(p,name="lower",j=1,o=NOM,signs=SIGN):
    m,g,r,a,b=p
    c=grouped(j,chirality(r,a,b,signs))
    k=kernel(name,o,2*j)
    x=response_sum(k.moments(m,g),c,k,A)
    if name=="lower":
        return np.column_stack([x.sum(1),(x[:,1]-x[:,0])/x.sum(1)])
    return x


@dataclass
class Fit:
    p: np.ndarray
    val: float
    pred: dict
    scores: dict
    scale: dict
    cov: np.ndarray
    calls: int

    def cost(self,label):
        x=self.scores.get(label,np.zeros(0))
        return x@x

    def dof(self):
        return sum(x.size for x in self.scores.values())-sum(x.size for x in self.scale.values())-len(self.p)


def solve(j=1,o=NOM,choices=A,signs=SIGN,start=START,chosen=None):
    def cost(p):
        r=forward(p,j,o,choices,signs,chosen)[1]
        return np.concatenate(list(r.values()))
    sol=least_squares(cost,start,bounds=(LOW,HIGH),x_scale=SCALE,
                      ftol=3.e-11,xtol=3.e-11,gtol=1.e-10,max_nfev=600)
    if not sol.success:
        raise RuntimeError(sol.message)
    out=forward(sol.x,j,o,choices,signs,chosen)
    return Fit(sol.x,2*sol.cost,*out,np.linalg.pinv(sol.jac.T@sol.jac),sol.nfev)


def variants():
    yield "baseline",NOM,A
    yield "ALEPH",NOM,replace(A,high="aleph")
    yield "DELPHI",NOM,replace(A,high="delphi")
    yield "OPAL",NOM,replace(A,high="opal")
    yield "early",NOM,replace(A,polar=("9495",))
    yield "late",NOM,replace(A,polar=("9798",))
    yield "central_SLD",NOM,replace(A,central=True)
    yield "separate",NOM,replace(A,split=True)
    yield "positive_corr",NOM,replace(A,corr=.02)
    for name,opt in [
        ("recoil_off",replace(NOM,recoil=False)),
        ("spread_off",replace(NOM,sld_spread=0.)),
        ("spread_100MeV",replace(NOM,sld_spread=.1)),
        ("no_bg",replace(NOM,sld_bg=False)),
        ("photon_98",replace(NOM,photon=.98)),
        ("photon_102",replace(NOM,photon=1.02)),
        ("smear",replace(NOM,lep_width=.01,sld_width=.02)),
        ("flip",replace(NOM,lep_flip=.01,sld_flip=.01)),
        ("refine",replace(NOM,order=28))]:
        yield name,opt,A
    for sign,lab in [(-1,"minus"),(1,"plus")]:
        yield "pol_"+lab,replace(NOM,pol_shifts=sign),A
        yield "energy_"+lab,replace(NOM,energy_shift=.03*sign),A
        yield "tilt_"+lab,NOM,replace(A,efficiency=.02*sign)
        yield "digit_"+lab,NOM,replace(A,offset=sign)


def put_fit(put):
    from scipy.special import chdtrc
    results=[]
    for label,det,choices in variants():
        fit=solve(o=det, choices=choices)
        if label=="baseline":
            reference=fit
        err=np.sqrt(np.diag(fit.cov))
        results.append([label,fit.val,fit.dof(),chdtrc(fit.dof(),fit.val),
                        *fit.p,*err,fit.cost("scan"),fit.cost(choices.high),
                        fit.cost("9495"),fit.cost("9798")])
    put("fit","case chi2 dof nominal_tail M G r Ae Amu seM seG ser seAe seAmu "
        "scan high early late",results)
    put("covariance","name M G r Ae Amu",[[k,*v] for k,v in zip(LABELS,reference.cov)])
    exp,_=scan()
    put("scan","E beam_sd y sd fit residual",
        [[E,s,y,v,p,p-y] for E,s,y,v,p in zip(exp.E,exp.rms,exp.y,exp.stat,
                                               reference.pred["scan"])])
    d=rates("lower")
    rows=[]
    for j,calc in [(1,held(reference.p))]:
        for i,e in enumerate(d.energies):
            rows.append([j,e,*d.y[i],*d.sd[i],*calc[i],*((calc[i]-d.y[i])/d.sd[i])])
    put("holdout","J E sigma afb d_sigma d_afb fit_sigma fit_afb pull_sigma pull_afb",rows)
    return reference


def put_spins(put,ref):
    """Try the eight factorised real sign patterns, refitting all continuous parameters.

    These nonlinear fits need not be global minima. A separate supporting
    inequality handles the entire no-J=1 family.
    """
    from itertools import product
    from response import Kernel
    signs=[np.array([x,y,z,x*y*z],float) for x,y,z in product((-1,1),repeat=3)]
    short=[]
    details=[]
    angular=[]
    for j in (1,2,3,4,5,6,7,8,9,10,11,12):
        chosen={nm:Kernel(nm,NOM,2*j) for nm in ("lep","9495","9798")}
        runs=[]
        for i,sign in enumerate(signs):
            f=solve(j=j,signs=sign,chosen=chosen)
            key="".join("p" if t>0 else "m" for t in sign)
            runs.append((f,key))
            details.append([j,key,"base",f.val,*f.p])
        top,code=min(runs,key=lambda t:t[0].val)
        sign=signs[[t[1] for t in runs].index(code)]
        for label,start in [("pos",[.4,.7]),("neg",[-.35,-.45]),("split",[-.4,.7])]:
            f=solve(j=j,signs=sign,chosen=chosen,start=np.r_[START[:3],start])
            details.append([j,code,label,f.val,*f.p])
            if f.val<top.val-1.e-7:
                top=f
        if j==1:
            assert abs(top.val-ref.val)<1.e-5
        short.append([j,code,top.val,*top.p,*[top.cost(k) for k in top.scores]])
        if j in (1,2):
            for nm in ("lep","9495","9798"):
                d=rates(nm)
                for a,exp in enumerate(top.pred[nm]):
                    for i,x in enumerate(exp):
                        angular.append([j,nm,a+1,i+1,d.edges[i],d.edges[i+1],
                                        d.y[a,i],d.sd[a,i],x])
    put("spins","J signs chi2 M G r Ae Amu scan high early late",short)
    put("starts","J signs start chi2 M G r Ae Amu",details)
    put("angular","J source row bin low high measured sd fit",angular)


def identify(put,p):
    swap=np.r_[p[:3],p[4],p[3]]
    base=forward(p)
    alt=forward(swap)
    rows=[]
    for nm in base[1]:
        diff=base[1][nm]-alt[1][nm]
        rows.append([nm,np.linalg.norm(diff),abs(diff).max()])
    put("exchange","source norm max_pull",rows)
    grid=[]
    for case,choices in (("both",A),("unpolarized",replace(A,polar=())),
                         ("split",replace(A,split=True))):
        for v in np.linspace(.06,.40,35):
            def residual(t):
                scores=forward(np.r_[t[:3],v,t[3]],choices=choices)[1]
                return np.concatenate(list(scores.values()))
            free=[0,1,2,4]
            model=least_squares(residual,p[free],bounds=(LOW[free],HIGH[free]),
                              x_scale=SCALE[free])
            assert model.success
            grid.append([case,v,*model.x,model.fun@model.fun])
    put("profile","case Ae M G r Amu chi2",grid)


def produce(put):
    main=put_fit(put)
    put_spins(put,main)
    identify(put,main.p)
    return main.p

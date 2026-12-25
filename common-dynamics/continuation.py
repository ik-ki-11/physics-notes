"""Carry the two specific densities from part six, including their normalisation."""
from dataclasses import replace
from fractions import Fraction
from functools import lru_cache
from itertools import product
import math

import numpy as np
from numpy.polynomial.legendre import legval,legint
from scipy.special import roots_legendre,roots_hermitenorm
from scipy.stats import binom

from study import PREVIOUS,read,col,ls,phi,chirality,BEAM,SIGN,scan,rates,C0
from response import polynomial, kernel, NOM, energy_weights,angular_edges
from fit import A,polar_data,normalize,sld_response


@lru_cache(None)
def twins():
    # Both normalised angular laws, in the ordinary Legendre basis, degree <=22.
    z,w=roots_legendre(32)
    mixed=np.zeros_like(z)
    for row in read("witnesses",PREVIOUS/"data"):
        if row["index"]!="0" or "_" not in row["key"]:
            continue
        j,channel=row["key"].split("_")
        j=int(j)
        weight=float(Fraction(row["exact"]))
        if j==0:
            assert channel=="00"
            mixed+=weight*.5
        else:
            assert channel in ("11","1m")
            mixed+=weight*phi(j,1 if channel=="11" else -1,z)**2
    c=read("coherent_root",PREVIOUS/"data")
    amp=sum(float(r["centre"])*phi(int(r["J"]),1,z)/np.sqrt(int(r["J"])+.5)
            for r in c)
    target=col(read("interference",PREVIOUS/"data"),"minimiser")
    total=.2*sum(target)
    pair=polynomial([mixed,amp**2/total],z,w,22)
    # No loss of the original ten absolute bin averages.
    for t in pair:
        assert np.max(abs(np.diff(legval(np.linspace(-1,1,11),legint(t)))*5*total-target))<1.e-10
    return total,pair


def anchored(params):
    """One phenomenological pole continuation; the second branch has a node.

    The earlier table was supplied at a single energy, without a photon
    prescription. We enforce it on the hard distribution before radiation.
    The +/- labels here indicate orientation, not a spin assignment.
    """
    M,G,r,ae,am=params
    m,g=ls.pole((M,G))
    s0=188.635**2
    chi=s0/(s0-m*m+1j*m*g)
    total,pair=twins()
    target=total*s0/(C0*1.e3)
    a=chirality(r,ae,am)
    v=chi*a
    b=-v.copy()
    u=v[SIGN>0]
    centre=u.real.mean()
    B=-centre+np.sqrt((target-np.sum(abs(u-centre)**2))/2)
    b[SIGN>0]=B
    assert np.isclose(np.sum(abs(b+v)**2),target)
    assert np.allclose(b[SIGN<0]+v[SIGN<0],0.)
    factors=np.stack((abs(b)**2,a*a,(b.conj()*a).real,(b.conj()*a).imag),axis=1)
    return b,a,factors


def carry(put,params):
    M,G=params[:2]
    b,a,fac=anchored(params)
    put("continuation","initial orientation b_real b_imag r",
        [[int(x),int(y),c.real,c.imag,v] for x,y,c,v in zip(BEAM,SIGN,b,a)])
    exp,white=scan()
    ew=energy_weights(exp.fold.s,exp.fold.weight,M,G).sum(1)
    sx=ew@fac.sum(0)/1e3
    total,pair=twins()
    detail=[]
    summary=[]
    for tag,t in zip(("mix","wave"),pair,strict=True):
        v=white@(sx-exp.y)
        summary.append([tag,"scan",len(v),v@v,0.])
        shapes=np.where(SIGN[:,None]>0,t,t*(-1.)**np.arange(23))
        for nm in ("lep","9495","9798"):
            k=kernel(nm,NOM,22)
            d=k.d
            vals=np.einsum("ecbd,hc,hd->ehb",k.moments(M,G),fac,shapes,optimize=True)
            if k.thrust:
                x=np.array([[1+k.P,1-k.P],[1-k.P,1+k.P]])@vals[0].reshape(2,2,-1).sum(1)
                y,res,exposure=normalize(sld_response(x,k,A),d,A)
                ndof=len(res)-1
                scale=exposure[0]
            else:
                y=vals.sum(1)
                res=((y-d.y)/d.sd).ravel()
                ndof=len(res)
                scale=0.
            summary.append([tag,nm,ndof,res@res,scale])
            for r in range(len(y)):
                detail.extend([tag,nm,r+1,i+1,v,d.y[r,i],d.sd[r,i]]
                              for i,v in enumerate(y[r]))
    put("fixed","model sample rows_less_exposures discrepancy exposure",summary)
    put("fixed_bins","model sample row bin prediction measurement error",detail)
    put("fixed_scan","E y sd both",list(zip(exp.E,exp.y,exp.stat,sx)))


def observed(nm):
    d=rates(nm)
    keep,y,sd=polar_data(d,replace(A,central=True))
    def fold(v):
        v=v[:,keep].sum(0)
        return v[7:]+v[:7][::-1]
    return fold(y),np.sqrt(fold(sd**2))


def folded(pair,beta=0.,width=0.,order=16):
    # Common symmetric response for both signs cancels all orientation weights.
    z=np.arange(8)/10
    t,w=roots_hermitenorm(order)
    a=angular_edges(z[None,:]-width*t[:,None],beta,True)
    assert np.max(abs(a))<1
    result=[]
    for shape in pair:
        P=legint(shape)
        s=w@(legval(a,P)-legval(-a,P))/np.sqrt(2*np.pi)
        result.append(np.diff(s)/s[-1])
    return np.array(result)


def ptest(n,a,b,alpha=.05):
    """Most powerful test for binomial p <= a vs p >= b, randomised cutoff."""
    k=binom.isf(alpha,n,a)
    above=binom.sf(k,n,a)
    gamma=(alpha-above)/binom.pmf(k,n,a)
    pw=binom.sf(k,n,b)+gamma*binom.pmf(k,n,b)
    return k,gamma,pw


def binary(a,b,alpha=.05,goal=.8):
    if b<=a:
        return None
    hi=1
    while hi<=2**21 and ptest(hi,a,b,alpha)[2]<goal:
        hi*=2
    if hi>2**21:
        return None
    lo=0
    while hi-lo>1:
        m=(lo+hi)//2
        if ptest(m,a,b,alpha)[2]>=goal:
            hi=m
        else:
            lo=m
    k,g,p=ptest(hi,a,b,alpha)
    return hi,int(k),g,p,ptest(hi-1,a,b,alpha)[2] if hi>1 else alpha


def band(p,eps=.02,bg=.01):
    """Sharp probability range for arbitrary per-event efficiency and admixture."""
    lo=(1-bg)*p*(1-eps)/(1+eps-2*p*eps)
    hi=1-(1-bg)*(1-p)*(1-eps)/(1-eps+2*p*eps)
    return lo,hi


def seven_grid(pair,divisions=96,nodes=160):
    """Uniform bounds for two-hole rule on central thrust bins.

    For given beta and width the probability integral at u uses the odd
    primitive at the inverse-boosted u-width*N. Integrate N on [-9,9].
    See the note for interpolation, truncated tails and numerical guards.
    """
    d=np.linspace(0.,.04,divisions+1)
    w=np.linspace(0.,.02,divisions+1)
    thresholds=np.array([.1,.2,.4,.5,.7])
    x,g=roots_legendre(nodes)
    x*=9.
    g=9*g*np.exp(-x**2/2)/np.sqrt(2*np.pi)
    assert abs(g.sum()-1.)<2.e-12
    y=thresholds[None,:,None]-x[None,None,:]*w[:,None,None]
    assert abs(y).max()<=.881
    coefficients=[]
    for f in pair:
        even=f.copy()
        even[1::2]=0.
        coefficients.append(legint(2*even))
    cdf=np.empty((len(d),len(w),2,len(thresholds)))
    for i,b in enumerate(d):
        z=(1-b)*y/np.sqrt(1-(2*b-b*b)*y*y)
        for r,a in enumerate(coefficients):
            cdf[i,:,r]=legval(z,a)@g
    # Linear interpolation in d and width. The numerator uses four edges.
    error=(500*(.04/divisions)**2+2400*(.02/divisions)**2)/8+1.e-6
    denom=cdf[:,:,:,-1]
    holes=cdf[:,:,:,1]-cdf[:,:,:,0]+cdf[:,:,:,3]-cdf[:,:,:,2]
    assert np.all(denom>.49)
    upper=1-(holes-4*error)/(denom+error)
    lower=1-(holes+4*error)/(denom-error)
    mesh=1-holes/denom
    return d,w,mesh,error,np.min(lower,axis=(0,1)),np.max(upper,axis=(0,1))


def masks(put,pair):
    # A bit is an arbitrary union of the seven fixed |z| bands. The complement
    # carries exactly the same information. Keep all 126 orientations.
    M=np.array([((i>>np.arange(7))&1) for i in range(1,127)])
    samples=np.stack([folded(pair,b,h)@M.T for b,h in product((0.,.28),(0.,.02))])
    assert samples.shape==(4,2,126)
    ideal=samples[0]
    worst_a=band(samples[:,0].max(0))[1]
    worst_b=band(samples[:,1].min(0))[0]
    code=lambda mask:"m"+"".join(str(int(t)) for t in mask)
    records=[]
    scans=[]
    for label,a,b,budget in [("ideal",ideal[0],ideal[1],15),("corners",worst_a,worst_b,27)]:
        # Even an unknown, continuously varying response must allow these corners.
        # Relax a by 2e-6 and b by 2e-6 to favour the experimenter.
        use=b>a
        limit,coin,powprev=ptest(budget-1,a-2.e-6,b+2.e-6)
        powprev=np.where(use,powprev,.05)
        at=ptest(budget,a,b)[2]
        at=np.where(use,at,.05)
        i=int(np.argmax(powprev))
        assert powprev[i]<.8 and max(at)>.8 and code(M[i])=="m1011011"
        scans.append([label,budget-1,code(M[i]),powprev[i],max(at)])
        for j,row in enumerate(M):
            records.append([label,code(row),a[j],b[j],powprev[j],at[j]])
    put("bit_masks","case mask null_upper alt_lower prior_power_upper current_power",records)
    put("bit_search","case previous mask previous_upper power_at_next",scans)
    d,w,mesh,err,lo,hi=seven_grid(pair)
    upper=band(hi[0])[1]
    lower=band(lo[1])[0]
    # Accept H0 unless at least 24 fall OUTSIDE the two holes. Equivalently
    # at most 3 fall inside. No randomisation for this upper construction.
    false=binom.sf(23,27,upper)
    power=binom.sf(23,27,lower)
    assert false<.05 and power>.8
    put("bit_grid","d beta width mix wave",[[t,np.sqrt(2*t-t*t),h,*mesh[i,j]]
        for i,t in enumerate(d) for j,h in enumerate(w) if (i%4==0 and j%4==0)])
    put("bit_bounds","model minimum maximum cdf_error low high low_eff_bg high_eff_bg",
        [[name,mesh[:,:,u].min(),mesh[:,:,u].max(),err,lo[u],hi[u],
          band(lo[u])[0],band(hi[u])[1]] for u,name in enumerate(("mix","wave"))])
    tests=[]
    for label,a,b in [("ideal",ideal[0,108]+2.e-6,ideal[1,108]-2.e-6),
                      ("continuous",upper,lower)]:
        n,k,g,p,prior=binary(a,b)
        tests.append([label,n,a,b,k,g,p,prior,binom.sf(k,n,a),binom.sf(k,n,b)])
        if label=="continuous":
            assert n==27 and k==23
        else:
            assert n==15 and binom.sf(k,n,b)>.8 and binom.sf(k,n,a)<.05
    put("bit_cost","case n p0 p1 reject_above boundary_coin power prior_power "
        "size_without_coin power_without_coin",tests)


def observed_test(put,pair):
    pred=folded(pair)
    yes=np.array([False,True,False,False,True,False,False])
    totals=[]
    detail=[]
    for name in ("9495","9798"):
        y,s=observed(name)
        h=y[yes].sum()/y.sum()
        err=np.linalg.norm((yes-h)*s)/y.sum()
        for i in range(7):
            detail.append([name,i+1,i/10,(i+1)/10,y[i],s[i],y[i]/sum(y),
                           np.linalg.norm((np.eye(7)[i]-y[i]/sum(y))*s)/sum(y),
                           *pred[:,i]])
        for tag,p in zip(("mix","wave"),pred,strict=True):
            scale=(p*y/s**2).sum()/((p/s)**2).sum()
            totals.append([name,tag,sum(y),sum(y[yes]),h,err,sum(p[yes]),
                           np.sum(((scale*p-y)/s)**2),scale])
    put("central","sample model total holes fraction sd model_fraction central_chi2 scale",totals)
    put("folded","sample bin low high events error fraction sd mix wave",detail)


def old_split(put,pair):
    rows=[]
    x,q=roots_hermitenorm(28)
    for width in [0.,.001,.005,.01,.015,.02,.025,.03,.04,.05]:
        for flip in (0.,.005,.02):
            values=[]
            for f in pair:
                P=legint(f)
                points=np.clip(np.array([.4,.52,.6])[None,:]-width*x[:,None],-1,1)
                s=q@((1-flip)*legval(points,P)-flip*legval(-points,P))/np.sqrt(2*np.pi)
                values.append((s[2]-s[1])/(s[2]-s[0]))
            a,b=values
            n=binary(band(a)[1],band(b)[0])
            rows.append([width,flip,a,b,binom.sf(6,9,a),binom.sf(6,9,b),*n])
    put("old_split","width flip mix wave size_9 power_9 n boundary coin power prior",rows)


def produce(put,params):
    carry(put,params)
    total,pair=twins()
    put("twins","degree mix wave",[[j,pair[0,j],pair[1,j]] for j in range(23)])
    observed_test(put,pair)
    old_split(put,pair)
    masks(put,pair)

"""A calibrated test of 'no J=1 beyond the photon'.

No pole model or partial-wave cutoff enters this module. The only dynamical
anchor in the null is the photon amplitude in every helicity channel. The
sufficiency construction is for the enlarged, pooled Hilbert-space problem.
"""
from functools import lru_cache
from itertools import combinations
from dataclasses import replace
import numpy as np

from study import rates
from response import kernel, NOM


def pool(name="lep",o=NOM,weights=None):
    d=rates(name)
    q=kernel(name,o).photons()
    total=q.sum((1,2))
    if weights is None:
        weights=total/np.sum(d.sd**2,axis=1)
    weights=weights/(total@weights)
    p=np.einsum("e,ebh->bh",weights,q)
    assert np.max(abs(p.sum(0)-.5))<3.e-13
    return weights,p,weights@d.y,weights[:,None]*d.sd


def covariance(s,rho=.02):
    # Upper envelope for all nonnegative linear statistics if |rho_ij|<=rho.
    return (1-rho)*np.diag((s*s).sum(0))+rho*np.outer(s.sum(0),s.sum(0))


def partition(n,groups=10,contiguous=False):
    """Each unordered partition appears once, in restricted growth order."""
    if contiguous:
        for cuts in combinations(range(groups-1),n-1):
            yield np.searchsorted(cuts,np.arange(groups))
        return
    def step(labels,k):
        if len(labels)==groups:
            if k==n:
                yield labels
            return
        if groups-len(labels)>=n-k:
            for j in range(min(k+1,n)):
                yield from step(labels+[j],max(k,j+1))
    yield from step([0],1)


def aggregate(labels,n,p,y,c):
    A=np.eye(n)[np.asarray(labels)].transpose((0,2,1))
    return A@p,A@y,A@c@A.transpose((0,2,1))


def margin(p,y):
    """Minimum of the support ratio. Return a tangent direction as well."""
    # Shapes: p = batch x bins x 2, y = batch x bins, p sums to (1/2,1/2).
    lo=np.zeros((len(p),1))
    hi=np.ones_like(lo)
    a,b=p[:,:,0],p[:,:,1]
    for _ in range(45):
        t=(lo+hi)*.5
        h=a*(1-t)**2+b*t**2
        u=np.sum((t*b-(1-t)*a)*np.sqrt(y/h),axis=1,keepdims=True)
        lo=np.where(u<0,t,lo)
        hi=np.where(u<0,hi,t)
    k=2*np.sqrt(h/y)
    return (k*y).sum(1), t[:,0], k


def harmonic(p,k):
    """H and the attainable point grad H on the supporting plane."""
    s=1/np.sum(p/k[...,None],axis=-2)
    g=np.sum(.25*p*s[...,None,:]**2,axis=-1)/k**2
    return .25*np.sum(s,axis=-1),g


def norm(v):
    return np.sqrt(np.maximum(0.,(v*v).sum(-1)))


def matvec(c,k):
    return (c@k[...,None])[...,0]


def best(p0,y0,c0):
    """Bracket the best signal-to-error ratio with a plane and a point.

    A damped Newton step proposes the plane. No optimality claim relies on
    a solver success flag. A feasible gradient point gives the upper bound.
    """
    m,t,k0=margin(p0,y0)
    active=m<1-1.e-11
    hi=np.zeros_like(m)
    lo=np.zeros_like(m)
    z=k0.copy()
    if np.any(active):
        p,y,c,k=(x[active] for x in (p0,y0,c0,k0))
        h=harmonic(p,k)[0]
        gap=h-(y*k).sum(1)
        cov=(k*matvec(c,k)).sum(1)
        k*= (gap/cov)[:,None]
        for iteration in range(16):
            h,g=harmonic(p,k)
            d=g-y
            v=matvec(c,k)
            a=(k*d).sum(1)/np.sqrt((k*v).sum(1))
            b=np.sqrt(np.maximum(0.,(d*np.linalg.solve(c,d[:,:,None])[:,:,0]).sum(1)))
            if np.max(b-a)<3.e-10:
                break
            # -H'' + C is positive definite. Respect the open positive orthant.
            s=1/(p/k[:,:,None]).sum(1)
            r=(p/(k**2)[:,:,None])*np.sqrt(.5*s[:,None,:]**3)
            hess=c-r@r.transpose(0,2,1)+np.eye(k.shape[1])*(2*g/k)[:,None,:]
            step=np.linalg.solve(hess,(d-v)[:,:,None])[:,:,0]
            k+=step/np.maximum(1.,np.max(-1.5*step/k,axis=1,keepdims=True))
        assert np.all(k>0)
        assert np.max(abs(a-b))<2.e-7,(np.max(abs(a-b)),np.min(m))
        hi[active]=b
        lo[active]=a
        z[active]=k
    z/=harmonic(p0,z)[0][:,None]
    return m,t,z,lo,hi


def zscore(k,y,c):
    return (1-k@y)/np.sqrt((k*(k@c)).sum(-1))


def survey(put,verbose=False):
    d=rates("lep")
    w,p,y,s=pool()
    c=covariance(s)
    c0=covariance(s,0.)
    ref=w@d.theory
    overview=[]
    designs=[]
    blocks=[]
    for n in range(1,11):
        for scope in (["any"] if n<3 else ["adjacent","any"] if n<10 else ["adjacent"]):
            labels=np.array(list(partition(n,contiguous=scope=="adjacent")))
            if verbose:
                print("solving",scope,n,len(labels),flush=True)
            a,b,e=aggregate(labels,n,p,y,c)
            m,t,k,low,high=best(a,b,e)
            refp,refb,refc=aggregate(labels,n,p,ref,c)
            _,_,theory,plan,_=best(refp,refb,refc)
            full=np.take_along_axis(theory,labels,axis=1)
            emp=np.take_along_axis(k,labels,axis=1)
            choice=np.argmax(plan) if plan.max()>0 else np.argmin(margin(refp,refb)[0])
            observed=np.argmax(low) if low.max()>0 else np.argmin(m)
            i=choice
            shown=full[i]
            key=lambda row:"b"+"".join(map(str,labels[row]))
            overview.append([scope,n,len(labels),m.min(),key(np.argmin(m)),
                             low[observed],high.max(),key(observed),
                             key(i),plan[i],shown@y, zscore(shown,y,c),
                             zscore(shown,y,c0), np.max(np.maximum(0,high-low))])
            designs.append([scope,n,"expected",key(i),*shown])
            designs.append([scope,n,"observed",key(observed),*emp[observed]])
            if n<=3 or scope=="adjacent":
                blocks.extend([scope,n,key(j),m[j],t[j],low[j],high[j],plan[j]]
                              for j in range(len(m)))
            if verbose:
                print(scope,n,*[str(round(x,6)) if isinstance(x,float) else x
                                  for x in overview[-1][3:-1]],flush=True)
    put("groups","scope levels tried min_support support_mask best_low best_high best_mask "
        "design_mask expected_z observed_score observed_z observed_z_diag max_gap",overview)
    put("masks","scope levels mask support t z_low z_high expected_z",blocks)
    put("designs","scope levels source mask "+" ".join(f"k{i+1}" for i in range(10)),designs)
    return np.array(designs[-2][4:])


def distance(h, score):
    """Lower bound on excess J=1 power relative to Q for a given score."""
    from scipy.optimize import brentq
    if score>=1:
        return 0.
    def eq(t):
        return .25*np.sum(h/(h+t)**2)-score
    x=brentq(eq,0.,100)
    return .5*np.sum((x/(x+h))**2)


def stress(put,k):
    w,p,y,s=pool()
    d=rates("lep")
    D=(p/k[:,None]).sum(0)
    raw=y@k
    diag=np.sqrt(k@covariance(s,0.)@k)
    sd=np.sqrt(k@covariance(s)@k)
    assert np.isclose(harmonic(p,k)[0],1)
    put("filter","bin low high plus minus observed zfitter k accept",
        [[i+1,d.edges[i],d.edges[i+1],*p[i],y[i],w@d.theory[:,i],k[i],k[i]/max(k)]
         for i in range(10)])
    def stats(name,option=NOM,how="fixed",rho=.02):
        x=rates(name)
        a,h,t,u=pool(name,option, w if how=="fixed" else None)
        floor=harmonic(h,k)[0]
        val=k@t
        sigma=np.sqrt(k@covariance(u,rho)@k)
        return val/floor,sigma/floor,(floor-val)/sigma
    rows=[]
    for o,choice in [("baseline",NOM),("no_recoil",replace(NOM,recoil=False)),
                     ("fine",replace(NOM,order=28)),("flip_005",replace(NOM,lep_flip=.005)),
                     ("flip_02",replace(NOM,lep_flip=.02)),
                     ("width_01",replace(NOM,lep_width=.01)),
                     ("width_05",replace(NOM,lep_width=.05)),
                     ("width_10",replace(NOM,lep_width=.10)),
                     ("width_20",replace(NOM,lep_width=.20)),
                     ("q_98",replace(NOM,photon=.98)),
                     ("q_95",replace(NOM,photon=.95)),
                     ("q_92",replace(NOM,photon=.92)),
                     ("q_102",replace(NOM,photon=1.02)),
                     ("stress",replace(NOM,photon=.98,lep_flip=.01,lep_width=.03))]:
        rows.append([o,*stats("lep",choice)])
    for rho in (0,.01,.03,.05,.10,1.):
        rows.append([f"rho_{rho:g}",*stats("lep",rho=rho)])
    for rho in (0,.02,.10):
        rows.append([f"OPAL_{rho:g}",*stats("opal",how="refit",rho=rho)])
    put("stress","case score sd gap_in_sd",rows)
    energy=[]
    q=kernel("lep").photons()
    for i,e in enumerate(d.energies):
        v=d.y[i]@k
        h=harmonic(q[i]/q[i].sum(),k)[0]*q[i].sum()
        er=np.sqrt(k@covariance(d.sd[i:i+1])@k)
        energy.append([d.name,e,w[i],q[i].sum(),h,v,er,(h-v)/er,w[i]*(h-v)])
    put("energies","source E weight photon floor measured sd gap_in_sd contribution",energy)
    # If the full corrected table were biased down, how much bias would
    # be needed to cross a specified margin? TV moves events at fixed total.
    power=[]
    for n in (0.,1.,1.644854,1.96,2.,2.575829,3.):
        v=raw+n*sd
        deficit=max(0.,1-v)
        power.append([n,v,deficit,deficit/v,deficit/(np.ptp(k)*sum(y)),
                      distance(D,v)])
    put("tolerance","n upper photon_loss rate_increase tv_move power_over_photon",power)
    # Elliptic confidence distance for a predetermined linear projection.
    # For signed statistics the covariance bound uses absolute weights.
    # Here k is positive, so it is directly attained by equicorrelation.
    put("photon_summary","score diagonal cap gap_diag gap_cap expected dplus dminus",
        [[raw,diag,sd,(1-raw)/diag,(1-raw)/sd,w@d.theory@k,*D]])
    # Ratios for the one binary mark with known luminosity and no other readouts.
    # This design differs from a partition into unweighted angular bins.
    from scipy.stats import poisson
    from scipy.optimize import brentq
    def power_at(n,r,alpha):
        # Reject a Poisson mean >= n for low counts. Randomise at equality.
        m=poisson.ppf(alpha,n)
        gamma=(alpha-poisson.cdf(m-1,n))/poisson.pmf(m,n)
        return poisson.cdf(m-1,n*r)+gamma*poisson.pmf(m,n*r),m,gamma
    planned=w@d.theory@k
    out=[]
    ref=w@d.theory.sum(1)
    for loss in (0.,.01,.03,.05,.08):
        floor=1-loss
        for alpha in (.05,.01):
            for goal in (.80,.95):
                if planned>=floor:
                    continue
                n=brentq(lambda x:power_at(x,planned/floor,alpha)[0]-goal,.1,1.e8)
                power,m,gamma=power_at(n,planned/floor,alpha)
                # n null selected events in expectation. Physical exposure at
                # energy e equals n max(k) w_e/floor, with w_e in inverse pb.
                out.append([loss,alpha,goal,n,int(m),gamma,power,n*planned/floor,
                            n*max(k)*ref/floor,n*max(k)*w.sum()/floor])
    put("thinning","loss alpha goal null_mean reject_below randomize power "
        "alt_selected alt_total lumi_pb_inv",out)


def produce(put):
    k=survey(put)
    stress(put,k)

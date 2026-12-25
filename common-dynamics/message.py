"""A single binary answer for a specified core, accuracy and realised outcome.

The anchor in the cover is the published reference prediction, not the
extra LEP measurement. That datum enters only in the last, observed check.
"""
import numpy as np
from scipy.special import gammaincc,gammainccinv
from scipy.stats import poisson

from shared import Problem,prepare,raw_weights
from instrument import detectors,constants
from addition import inspect
from blind import LOCKED,aperture,coefficients,apply
from response import kernel
import envelope


INDEX=10                      # 188.6 GeV, backward angle (zero-based)
TRIAL=6.35
CAP=.017                      # upper bound on the reported error in pb
SCALE=4.                      # common acceptance rule
EXTRA=2.                      # number of reported errors for a "yes"


def reference(opt):
    """Keep the fixed design error of 0.016 pb. Redact the measured ordinate."""
    p=Problem(central=True,drop=1,restore=INDEX,opt=opt)
    b=p.blocks[0]
    b.observation=b.observation.copy()
    b.observation[INDEX]=b.target[INDEX]
    assert abs(b.observation[INDEX]-.1064)<1.e-12
    assert abs(b.err[INDEX]-.016)<1.e-12
    return p


def produce(put):
    ops=list(detectors())
    p=reference(ops[0][1])
    c=prepare(p)[0]
    wr,weights=raw_weights(p,c)
    terms=[]
    for name,op in ops:
        gap,_,block=constants(reference(op),p,c)
        terms.append((gap,block))
    boxes=envelope.run(p,c,8.,TRIAL,terms)
    put("flag_cover","u0 u1 v0 v1 depth test bound Fmin Fmax penalty inside outside",boxes)
    # For any compatible model the scan projection and both totals pass at
    # TRIAL even after allowing the biases below. The scan-shape alternative
    # is then impossible. The remaining boxes imply D_ref > TRIAL*s_ref.
    b=p.blocks[0]
    y0=b.target[INDEX]
    weight=weights["lep"].copy()
    k=weight[INDEX]
    assert k>0
    weight[INDEX]=0.
    z=abs(weight*b.err)
    core=(wr*p.sd)**2+.98*(z@z)+.02*z.sum()**2
    bias=.03*abs(weight*b.observation).sum()
    shift=0.
    sum_variance=0.
    for block in p.blocks[1:]:
        a=weights[block.name]
        keep=block.target!=0
        assert max(abs(a[~keep]),default=0.)<1.e-12
        shift=max(shift,.005*sum(abs(block.observation[keep]))/np.linalg.norm(block.err[keep]))
        bias+=.005*block.limit*sum(abs(a*block.observation))
        sum_variance+=block.limit**2*np.sum((a*block.err)**2)
    assert SCALE+shift<TRIAL
    def noise(e,extra):
        return np.sqrt(core+extra+(k*e)**2+.04*z.sum()*k*e)
    low=noise(b.err[INDEX],0.)
    high0=noise(0.,sum_variance)
    high1=noise(CAP,sum_variance)
    minD=TRIAL*low
    # Separate the extra bin from the core. z_* is a theoretical integrated
    # cross section under the detector map, before additive shifts.
    floor=y0+(minD-bias-SCALE*high0)/k
    assert floor>.176
    # A pre-existing vector solution fixes the centre without using y_*.
    t=aperture(.89,LOCKED)
    inst=kernel("lep")
    v=apply(coefficients(t.X),inst.moments(*t.params[:2]),inst).ravel()[INDEX]
    core_vector=inspect(p,c,False)
    vector_max=max(core_vector[-4],EXTRA,np.hypot(core_vector[-5],EXTRA))
    assert vector_max<SCALE
    def highest(e):
        # Upper endpoint where this exclusion inequality is exhausted.
        return (y0+(minD-bias-SCALE*noise(e,sum_variance))/k)/1.03
    gap=minD-bias-SCALE*high1-k*(1.03*(v+EXTRA*CAP)-y0)
    assert gap>.035 and v-EXTRA*CAP>0
    # With fixed weights, the worst upward shift and error both occur at
    # the largest admitted uncertainty. The narrower intervals are safe.
    put("flag","anchor k trial reference_se_min reference_gap_min core_se_max "
        "augmented_se_max other_bias_max sum_shift_max true_bin_floor centre "
        "error_cap tolerance passing_vector_T_max exclusion_margin",
        [[y0,k,TRIAL,low,minD,high0,high1,bias,shift,floor,v,CAP,EXTRA,vector_max,gap]])
    e=np.linspace(0.,.03,301)
    put("flag_curve","error low high ceiling",
        [[s,v-EXTRA*s,v+EXTRA*s,highest(s)] for s in e])
    # A separate hypothetical one-bit report based on raw Poisson counts.
    # Make all planning choices without the measured backward bin.
    predictions=[]
    for label,op in ops:
        G=kernel("lep",op)
        u=apply(coefficients(t.X),G.moments(*t.params[:2]),G).ravel()[INDEX]
        predictions.append([label,u])
    assert max(r[1] for r in predictions)<.1124
    put("flag_vector","detector prediction",predictions)
    counting(put)
    # Only now consult the additional experimental value.
    actual=inst.d.y.ravel()[INDEX]
    err=inst.d.sd.ravel()[INDEX]
    reply=0<err<=CAP and abs(actual-v)<=EXTRA*err
    assert reply
    put("flag_reply","measurement error distance reply low high ceiling",
        [[actual,err,abs(actual-v)/err,int(reply),v-EXTRA*err,v+EXTRA*err,highest(err)]])


def most_power(L,a,b):
    """Small counts favour b<a. Include the boundary with a calibrated coin."""
    k=int(poisson.ppf(.05,L*a))
    coin=(.05-poisson.cdf(k-1,L*a))/poisson.pmf(k,L*a)
    assert -1.e-10<=coin<=1+1.e-10
    return k,coin,poisson.cdf(k-1,L*b)+coin*poisson.pmf(k,L*b)


def counting(put):
    """Exact for two one-sided rate families, not for unrestricted models.

    Assume the new counter has the same response as the core plus an overall
    calibration uncertainty. L is in inverse pb. The upper background rate is
    independent of that uncertainty. All quantities below are design inputs.
    """
    outputs=[]
    detail=[]
    for rel,bg in [(0,0),(.01,0),(.03,0),(.05,0),(.10,0),(.15,0),(.20,0),
                   (.03,.005),(.03,.01),(.03,.02)]:
        a=.176*(1-rel)
        b=.1124*(1+rel)+bg
        assert a>b
        # For a fixed integer k, invert P(N<=k)=.05 and .8. As k increases
        # the lower endpoint increases. Stop at the first nonempty interval.
        for k in range(20000):
            lo=gammainccinv(k+1,.05)/a
            hi=gammainccinv(k+1,.8)/b
            if rel==.03 and bg==0:
                detail.append([k,lo,hi,hi-lo])
            if lo<=hi:
                break
        else:
            raise ArithmeticError("No threshold within enumeration")
        # Randomisation can reduce the exposure. Power cannot decrease
        # with L since independent thinning simulates any smaller experiment.
        left,right=0.,lo
        for _ in range(46):
            L=(left+right)/2
            if most_power(L,a,b)[2]>=.8:
                right=L
            else:
                left=L
        kr,coin,power=most_power(right,a,b)
        assert abs(power-.8)<1.e-10 and right<=lo
        outputs.append([rel,bg,a,b,k,lo,hi,right,kr,coin])
        if rel==.03 and bg==0:
            L=298.5
            assert k==39 and lo<L<hi
            put("count_reply","exposure cut mean_null mean_vector size power",
                [[L,k,a*L,b*L,gammaincc(k+1,L*a),gammaincc(k+1,L*b)]])
    put("count_steps","cut min_exposure max_exposure overlap",detail)
    put("count_design","calibration extra_bg min_null max_vector cut min_exposure "
        "max_exposure random_exposure random_boundary accept_boundary",outputs)

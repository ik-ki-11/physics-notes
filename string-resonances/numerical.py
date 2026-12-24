"""Forward data, blind scan, holdouts and stress tests for the inverse."""
from mpmath import mp
from angular import partial,residue,evaluate
from oracle import make_oracle,GAP,NORMALIZATION
from recover import Step,scan,ladder,probe_set,lobatto,condition,InversionError
from tomography import angular_recovery,curve,top_from_fit,top_from_locations

DPS=110
DIGITS=78
COUNT=16


def s(x,places=20):
    return mp.nstr(x,places,strip_zeros=False)


def central_residue(n,x):
    """Independent Laurent limit in the physical s channel, no angular polynomial."""
    # Compute in dimensionless S,T. The two gamma quotients are evaluated
    # independently of the Euclidean/crossed oracle.
    h=mp.mpf("1e-27")
    t=-n*x
    def one(delta):
        y=n+delta
        return delta*mp.gamma(1-y)*mp.gamma(1-t)*mp.rgamma(1-y-t)/t
    return (one(h)+one(-h))/2


def leading_estimates(sequence,angular,tag):
    """Compare two independent ways to infer the angular weight at the top spin."""
    for n,row in enumerate(sequence,1):
        root=top_from_locations(sequence,n)
        truth=mp.mpf(str(partial(residue(n),2)[n+1]))
        fit=top_from_fit(angular[n-1][1]) if n<=len(angular) else None
        rel_root=abs(root/truth-1)
        rel_fit=abs(fit/truth-1) if fit is not None else None
        err=max([abs(row.mu/(n*mp.mpf(GAP))-1)]+[
                 abs(r.q/(j*mp.mpf(GAP))-1) for j,r in enumerate(sequence[:n-1],1)])
        bound=mp.expm1((n-1)*(mp.log1p(err)-mp.log1p(-err)))
        assert rel_root<=bound+mp.eps*500
        if tag=="full":
            assert rel_root<mp.mpf("1e-60")
            assert fit is None or rel_fit<mp.mpf("1e-60")
        # This ratio is dimensionless, calibrating M_s^2 to the first observed pole.
        f=mp.sqrt(2*row.mu/sequence[0].mu*root)
        yield (tag,n,s(root,38),s(f,30),s(rel_root,10),s(err,10),s(bound,10),
               s(fit,38) if fit is not None else "-",
               s(rel_fit,10) if fit is not None else "-")


def nonlinear():
    """Control only. Finite signed pole sum, no claim to be a string amplitude."""
    masses=tuple(map(mp.mpf,("1.14","3.06","4.01","7.63","8.82","9.51","13.74","16.8")))
    zeros=tuple(map(mp.mpf,("1.36","2.12","4.83","6.18","8.55","10.23","11.97")))
    def func(b,q):
        terms=[]
        p=mp.one
        for i,mass in enumerate(masses):
            terms.append(q*p/(mass+b))
            if i<len(zeros):
                p*=1-q/zeros[i]
        return mp.fsum(terms)
    return func,masses,zeros


def noiseless(put):
    f=make_oracle()
    sequence=ladder(f,COUNT,digits=DIGITS)
    fit,angular=angular_recovery(f,sequence)
    gap,C=mp.mpf(GAP),mp.mpf(NORMALIZATION)
    def truth(i):
        return i*gap
    audit=[]
    estimates=[]
    for i,row in enumerate(sequence,1):
        m=truth(i)
        err=abs(row.mu/m-1)
        assert err < mp.mpf("1e-63") and abs(row.q/m-1)<mp.mpf("1e-63")
        assert abs(row.residue/(m*C)-1)<mp.mpf("1e-63")
        assert fit[i-1][1]<mp.mpf("1e-63")
        estimates.append((i,s(row.lo,10),s(row.hi,10),row.evaluations,
                          s(row.q,88),s(row.mu,88),s(mp.sqrt(row.mu)),
                          s(row.residue/row.mu,60),s(err,8),s(row.mismatch,8),s(fit[i-1][1],8)))
        step=Step([v.mu for v in sequence[:i-1]])
        for x in step.points:
            audit.append((i,s(x,102),s(f(x,row.q),102)))
    put("ladder","n bracket_lo bracket_hi evaluations q recovered_mu recovered_mass strength_over_mu rel_mu_error pair_gap heldout_row_rel",estimates)
    put("samples","n b G",audit)
    spins=[]
    physical=[]
    for n,(scale,weights,external) in enumerate(angular,1):
        exact=partial(residue(n))
        assert abs(scale/C-1)<mp.mpf("1e-60") and external<mp.mpf("1e-60")
        for j,w in enumerate(weights):
            true=exact.get(j,0)
            err=abs(w-mp.mpf(str(true)))
            assert err<mp.mpf("1e-60")
            spins.append((n,j,s(w,68),str(true),s(err,8),s(scale,30),s(external,8)))
        for x in map(mp.mpf,("0.083","0.203","0.413","0.631","0.781","0.947")):
            actual=central_residue(n,x)
            recovered=curve(weights,1-2*x)
            err=abs(actual-recovered)
            assert err<mp.mpf("1e-48")
            physical.append((n,s(x),s(recovered,42),s(actual,42),s(err,8)))
    put("recovered_spins","n J recovered exact abs_error scale withheld_2n_rel",spins)
    put("angles","n x predicted gamma_limit abs_error",physical)
    leading=list(leading_estimates(sequence,angular,"full"))
    checks=[]
    for tag,spacing,factor,warp in [("rescale","2.19","0.051","1"),
                                     ("warp","1.73","0.37","1.27")]:
        control=make_oracle(spacing,factor,warp)
        for j,r in enumerate(ladder(control,7,46),1):
            mu=j*mp.mpf(spacing)
            q=mu*mp.mpf(warp)
            assert abs(r.mu-mu)<mp.mpf("1e-35") and abs(r.q-q)<mp.mpf("1e-35")
            checks.append((tag,j,s(q),s(r.q),s(mu),s(r.mu),s(abs(r.mu-mu),8)))
    alt,mus,qs=nonlinear()
    for j,r in enumerate(ladder(alt,7,46),1):
        mu,q=mus[j-1],qs[j-1]
        assert abs(r.mu-mu)<mp.mpf("1e-35") and abs(r.q-q)<mp.mpf("1e-35")
        checks.append(("nonlinear",j,s(q),s(r.q),s(mu),s(r.mu),s(abs(r.mu-mu),8)))
    put("controls","kind n q_input q_found mu_input mu_found abs_mu_error",checks)
    rows=[]
    for n in (1,2,3,6):
        stage=Step([truth(i) for i in range(1,n)])
        # Dense samples for plotting only. The blind search above never reads this table.
        for k in range(2,105):
            q=gap*(n-1+mp.mpf(k)/100)
            obs=stage.query(f,q)
            rows.append((n,s(q),s(obs.left),s(obs.right),s(obs.gap),int(obs.admissible())))
    put("scan","n transfer mu_left mu_right difference descending",rows)
    return leading


def conditioning(put):
    gap=mp.mpf(GAP)
    bounds=[]
    for r in range(1,17):
        mu=r*gap
        for name,lo,hi in (("main","0.25","24"),("wide","0.25","100")):
            pts=lobatto(r+1,lo,hi)
            cm,cd=condition(pts,mu)
            lo,hi=mp.mpf(lo),mp.mpf(hi)
            opt=mp.chebyt(r,(2*mu+lo+hi)/(hi-lo))
            assert abs(cd/opt-1)<mp.mpf("1e-84")
            bounds.append((r,name,s(lo),s(hi),s(cm),s(cd),s(opt)))
        anc,three=probe_set(r)
        for tag,pair in (("left",three[:2]),("right",three[1:])):
            pts=tuple(sorted(anc+pair))
            cm,cd=condition(pts,mu)
            opt=mp.chebyt(r,(2*mu+mp.mpf("24.25"))/mp.mpf("23.75"))
            assert cd/opt>=1-mp.mpf("1e-90")
            bounds.append((r,tag,"0.25","24",s(cm),s(cd),s(opt)))
    put("condition","n nodes low high k_mass k_den lower_den",bounds)
    # One-step perturbation test with exact previous masses and q.
    trials=[]
    for r in (2,4,6,8,10,12,14,16):
        mu=r*gap
        stage=Step([j*gap for j in range(1,r)])
        xs=sorted(stage.anchors+stage.probes[:2])
        fp=make_oracle()
        for e in ("1e-14","1e-10","1e-6"):
            eps=mp.mpf(e)
            cm,cd=condition(xs,mu)
            for direction in (-1,1):
                obs=stage.read([fp(x,mu)*(1+direction*eps*(-1)**xs.index(x))
                                if x in xs else fp(x,mu) for x in stage.points])
                err=abs(obs.left/mu-1)
                bound=eps*cm/(1-eps*cd) if eps*cd<1 else None
                if bound is not None:
                    assert err<=bound*(1+mp.mpf("1e-75"))
                trials.append((r,e,direction,s(err),s(bound) if bound is not None else "-"))
    put("alternating","n epsilon sign relative_error guaranteed_bound",trials)


def unsteady(put):
    """Run the full chain with smooth bounded deterministic readout errors."""
    rows=[]
    gap=mp.mpf(GAP)
    scenarios=[("ripple",e,i) for e in ("1e-14","1e-10","1e-6","1e-3")
               for i in range(8)]
    scenarios+= [("contact",v,0) for v in ("1e-10","1e-6","1e-3")]
    for kind,eps,i in scenarios:
        oracle=(make_oracle(eps=eps,phase=2*mp.pi*i/8) if kind=="ripple"
                else make_oracle(contact=eps))
        prev=[]
        for n in range(1,13):
            try:
                result=scan(oracle,[r.mu for r in prev],digits=23,
                            last_zero=prev[-1].q if prev else None)
            except InversionError as exc:
                rows.append((kind,eps,i,n,"-","-","-","-",str(exc)))
                break
            true=n*gap
            error=abs(result.mu/true-1)
            qerr=abs(result.q/true-1)
            ok=(error<=mp.mpf(".01") and qerr<=mp.mpf(".01"))
            rows.append((kind,eps,i,n,s(result.q),s(result.mu),s(qerr),s(error),
                         "pass" if ok else "outside 1 percent"))
            if not ok:
                break
            prev.append(result)
    put("stress","kind epsilon phase_index n q_hat mu_hat relative_q relative_mu status",rows)


def rounded(put,leading):
    out=[]
    gap=mp.mpf(GAP)
    for digits in (10,14,18,24,36,48):
        f=make_oracle()
        def g(b,q):
            return mp.mpf(mp.nstr(f(b,q),digits))
        previous=[]
        for n in range(1,17):
            try:
                result=scan(g,[p.mu for p in previous],digits=50,
                            last_zero=previous[-1].q if previous else None)
            except InversionError as exc:
                out.append((digits,n,"-","-","-",str(exc)))
                break
            err=max(abs(result.mu/(n*gap)-1),abs(result.q/(n*gap)-1))
            out.append((digits,n,s(result.q,14),s(result.mu,14),s(err,8),
                        "pass" if err<=mp.mpf(".01") else "outside 1 percent"))
            if err>mp.mpf(".01"):
                break
            previous.append(result)
        _,angular=angular_recovery(g,previous)
        leading.extend(leading_estimates(previous,angular,str(digits)))
    put("rounding","digits n q_hat mu_hat largest_rel status",out)
    put("inferred","digits n top_nodes F_over_gMs rel_nodes input_error node_bound top_fit rel_fit",leading)


def produce(put):
    with mp.workdps(DPS):
        leading=noiseless(put)
        conditioning(put)
    with mp.workdps(63):
        unsteady(put)
        rounded(put,leading)

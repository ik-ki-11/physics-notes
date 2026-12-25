"""Independent numerical checks for the seventh study. No network access."""
import numpy as np
from scipy.special import roots_legendre
from scipy.integrate import quad
from scipy.stats import binom

from study import scan,read,col,rates,phi,chirality,C0,ls,PREVIOUS,DATA,SIGN,M0,G0
from response import kernel,NOM
import continuation,blind,fit,shared,weights,phase,analyzers


def checks(folder):
    reports=[]
    def bound(label,observed,limit):
        peak=np.max(abs(np.asarray(observed)))
        assert peak<limit,(label,peak,limit)
        reports.append([label,peak,limit])

    # PDFs are never needed here. These checks compare two experiments'
    # reported integrals to separately extracted points.
    bound("SLD94_integer_sum",rates("9495").y.round().sum()-2603,.001)
    e,W=scan()
    bound("OPAL_whitening",W@e.response().cov@W.T-np.eye(18),1.e-10)
    q=np.loadtxt(PREVIOUS/"data"/"scan_cov.csv",delimiter=",",skiprows=1)
    bound("OPAL_cov",q[:,1:]-e.response().cov,1.e-12)
    d=rates("lep")
    # A check on every 0.2-wide bin including both angle orientations.
    a=kernel("lep")
    z,w=roots_legendre(310)
    for t in (1,-1):
        A=np.stack([phi(j,t,z) for j in range(1,129)])
        bound("orthogonality_"+str(t),(A*w)@A.T-np.eye(128),1.e-10)
    # Integrate the lab photon laws without transfer matrices. For either
    # direction of the recoil use the exact Lorentz Jacobian.
    y,v=roots_legendre(20)
    x=(.1*y[None,:]+.5*(d.edges[1:]+d.edges[:-1])[:,None])
    test=np.zeros((8,10,2))
    for sign in (-1,1):
        bet=sign*a.beta[:,:,None,None]
        z=(x-bet)/(1-bet*x)
        J=(1-bet**2)/(1-bet*x)**2
        for j,t in enumerate((1,-1)):
            P=3/16.*(1+t*z)**2
            test[:,:,j]+=.05*np.einsum("et,etb->eb",C0*1e3*a.w/a.s,(P*J)@v)
    bound("lab_frame_photon",test-a.photons(),1.e-11)
    # Independent scan prediction from the older real photon convention.
    p=colrow(read("fit",folder)[0],"M G r Ae Amu")
    m,g,r,b,c=p
    _,wg=ls.pole(p)
    val=chirality(r,b,c)
    eq=e.fold([m,g,ls.GAMMA_TERM*r,ls.GAMMA_TERM*val.sum()])
    bound("scan_conventions",eq-col(read("scan",folder),"fit"),2.e-11)
    f=fit.forward(p)
    bound("global_Y2",sum(x@x for x in f[1].values())-float(read("fit",folder)[0]["chi2"]),1.e-8)
    def residual(p):
        return np.concatenate(list(fit.forward(p)[1].values()))
    jac=np.array([(residual(p+t)-residual(p-t))/(2*t[j])
                  for j,t in enumerate(np.diag(fit.SCALE*1.e-4))])
    C=np.array([colrow(row,"M G r Ae Amu") for row in read("covariance",folder)])
    bound("centred_Jacobian",np.sqrt(np.diag(np.linalg.inv(jac@jac.T))/np.diag(C))-1,.00010)
    # The arbitrary numbers assigned to exposure have no bearing on the shape.
    bound("swap_unpolarised",fit.forward(np.r_[p[:3],p[4],p[3]])[0]["lep"]-f[0]["lep"],1.e-13)

    total,pair=continuation.twins()
    even=abs(pair[:,::2])
    deg=np.arange(0,23,2)
    bound("odd_primitive_first",2*even.sum(1),16.04)
    bound("odd_primitive_second",even@(deg*(deg+1)),1692.)
    # Independent Gaussian quadrature with a real-line survival integral
    # for a boosted thrust observation. Compare the CDF on three grid nodes.
    from scipy.special import ndtr
    z,w=roots_legendre(780)
    u=np.array([.1,.2,.4,.5,.7])
    y=np.array([np.polynomial.legendre.legval(z,t) for t in pair])
    pts=read("bit_grid",folder)
    for j in (12,312,624):
        row=pts[j]
        b,h=colrow(row,"beta width")
        t=z/np.sqrt(1-b*b*(1-z*z))
        prob=ndtr((u[:,None]-t)/h)-ndtr((-u[:,None]-t)/h)
        c=(y*w)@prob.T
        yes=1-(c[:,1]-c[:,0]+c[:,3]-c[:,2])/c[:,4]
        bound("thrust_CDF_"+str(j),yes-colrow(row,"mix wave"),1.e-9)
    a,b=colrow(read("bit_cost",folder)[1],"p0 p1")
    # Direct binomial expansion, no special function for the tail.
    import math
    def tail(p):
        return sum(math.comb(27,i)*p**i*(1-p)**(27-i) for i in range(24,28))
    bound("binomial",np.array([tail(a),tail(b)])-binom.sf(23,27,[a,b]),1.e-13)
    assert tail(a)<.05 and tail(b)>.80
    # Variable response does not affect the high-energy all-angle test
    # through a Jacobian normalisation error.
    q,phot,y,sd=weights.pool()
    k=col(read("filter",folder),"k")
    val=sum(.25/(phot[:,j]/k).sum() for j in (0,1))
    bound("filter_normalisation",val-1,1.e-11)
    bound("observed_score",y@k-float(read("photon_summary",folder)[0]["score"]),1.e-11)
    blocks=read("groups",folder)
    assert sum(int(row["tried"]) for row in blocks if row["scope"]=="any")==115974
    assert len(read("bit_masks",folder))==252
    # Verify the claimed lower bound by *forward prediction* from the exact
    # minimising amplitude. This uses primitive tail integrals evaluated at
    # the raw cut positions, not cumulative jumps of a dual objective.
    problem=shared.Problem()
    c=shared.prepare(problem)[0]
    wr,coeff=shared.raw_weights(problem,c)
    amin,support,edge,detail=problem.exact(c,return_profile=True)
    blockrows=[v for v in read("linear",folder) if v["case"]=="baseline"]
    bound("forward_weights",np.concatenate(list(coeff.values()))-col(blockrows,"coefficient"),1.e-10)
    def primal(xs):
        power=sum(q@(abs(x)**2) for x,(q,_,_) in zip(xs,detail))
        answer=wr*(power-problem.anchor)
        for block in problem.blocks:
            n=block.trans.shape[-1]
            index=np.searchsorted(edge,block.edge)
            bound("all_edges_"+block.name,edge[index]-block.edge,1.e-12)
            out=block.photon.copy()
            for j,(x,(mu,_,_)) in enumerate(zip(xs,detail)):
                factors=np.array([abs(x)**2,2*x.real,2*x.imag])*mu
                tail=np.c_[np.cumsum(factors[:,::-1],axis=1)[:,::-1],np.zeros(3)]
                v=(tail[:,index].T*block.jump).sum(1)
                def deposit(ix):
                    return np.bincount(ix+1,weights=v,minlength=n+1)[1:]
                out+=block.trans[j//2]@(deposit(block.nxt)-deposit(block.prev))
            assert out.min()>-1.e-8
            answer+=coeff[block.name]@(out-block.target)
        return answer
    x=[v[1] for v in detail]
    bound("dual_attained",primal(x)-support,1.e-8)
    rng=np.random.default_rng(740077)
    rand=[]
    for mu,x0,_ in detail:
        q=rng.normal(size=(2,len(x0)))
        f=q[0]+1j*q[1]
        rand.append(f-(mu@f)/mu.sum())
    assert primal(rand)>support+.1
    # Verify the angular projection and exposure tests against a second
    # quadrature and direct experimental summaries.
    t=blind.aperture(.89,blind.LOCKED)
    other=blind.aperture(.89,blind.LOCKED,n=320)
    bound("cap_spare",t.spare-other.spare,1.e-11)
    bound("cap_stationarity",t.direction-t.residual,1.e-11)
    bound("Jacobi_tail",blind.expansion(t,n=360)[0],1.e-10)
    bound("full_angular_rate",blind.cap_change(t,"lep").sum(1),1.e-10)
    tag=analyzers.azimuth(t,(.4,.7),.01,.03,.48,order=580)
    bound("transverse",tag[:,2]-colrow(read("azimuth",folder)[2],"p0 p1"),1.e-11)
    # Independent complex quadrature of the rotating photon component.
    for j,t in enumerate((np.cos,np.sin)):
        f=lambda z: 3/8*(1+z)**2*t(phase.angular(z))
        bound("cubic_root_"+str(j),quad(f,-1,1,epsabs=1.e-13)[0],2.e-14)
    return reports


def colrow(row,names):
    return np.array([float(row[k]) for k in names.split()])


if __name__=="__main__":
    print(len(checks(DATA)),"checks passed.")

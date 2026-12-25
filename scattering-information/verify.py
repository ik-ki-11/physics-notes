"""Offline independent checks of the mathematics and the deposited numbers.

python verify.py                    full checks
python verify.py --certificate      only the rational all-spin LP verification

The certificate path never invokes the LP solver. A Python run must keep
assertions enabled. PDF reading and internet access are not required.
"""
from fractions import Fraction as F
from math import atan, atanh, comb, exp, log, log1p, pi, sqrt, isclose
import numpy as np
from scipy.integrate import quad
from scipy.special import eval_jacobi, eval_legendre, roots_legendre
from scipy.stats import binom
from common import DATA,INPUTS,read,column,output,Path


def certificates(folder=DATA):
    import frontier
    source=read("rational",folder)
    lines=[tuple(F(r[v]) for v in ["w"+str(i) for i in range(1,11)]+["intercept","slope"])
           for r in source]
    steps=[F(r["delta"]) for r in source]
    primal=[{} for _ in steps]
    for r in read("witnesses",folder):
        primal[int(r["index"])][r["key"]]=F(r["exact"])
    def check(name,header,rows):
        ref=read(name,folder)
        assert list(ref[0])==header.split()
        for row,other in zip(rows,ref,strict=True):
            for v,w in zip(row,other.values(),strict=True):
                if isinstance(v,float):
                    assert isclose(v,float(w),abs_tol=1.e-11,rel_tol=1.e-11)
                else:
                    assert str(v)==w
    frontier.validate(lines,steps,primal,frontier.observations(),check)
    # Recheck the contraction, the power and the outward grid comparison.
    import twins
    box=frontier.observations()
    p=primal[0]
    corners=[]
    for name,a in p.items():
        if name[0]=="b":
            code=int(name[1:])
            values=[box[i][(code>>i&1)*2] for i in range(10)]
            corners.append((a/sum(values),values))
    den=sum(w for w,_ in corners)
    y=[sum(w*v[i] for w,v in corners)/den for i in range(10)]
    twins.identify(check,y,p)
    assert len(lines)==13 and .18213<float(steps[-1])<.18214
    print("PASS: exact primal bounds, dual weights, unbounded-spin tail, and coherent twin")


def independently_fold(E,cut,p):
    # Independent adaptive quadrature directly in x, subtracting only a known
    # singular part. Split at the pole. No y=x^(beta) quadrature in this check.
    M,G,r,j=p
    u=M**4/(M*M+G*G)
    v=u*(G/M)
    alpha=1/137.035999177
    beta=2*alpha/pi*(log(E**2/(.00051099895069**2))-1)
    factor=1+3*beta/4+alpha/pi*(pi*pi/3-.5)+beta**2*(9/32-pi*pi/12)
    def f(x):
        s=E*E*(1-x)
        return 4*pi*alpha**2/3*.1973269804**2*1.e7*(
            (137.035999177/128.886)**2/s+((r+j)*s-j*u)/((s-u)**2+v*v))
    base=f(0.)
    def y(x):
        z=f(x)
        q=1-x
        hard=-beta/2*(1+q)+beta**2/8*((4+4*q)*log(1/x)
             -(1+3*q*q)*log1p(-x)/x-5-q)
        return z*hard+(z-base)*factor*beta*x**(beta-1)
    peak=1-u/(E*E)
    points=sorted(set(x for x in (peak-.01,peak,peak+.01) if 0<x<cut))
    return base*factor*cut**beta+quad(y,0,cut,points=points,epsabs=2.e-13,
                                      epsrel=5.e-12,limit=350)[0]


def spectra(folder=DATA):
    from lineshape import Experiment,Fold
    e=Experiment()
    primary=read("fits",folder)[0]
    p=np.array([float(primary[n]) for n in ("M","G","r","j")])
    V=np.array([list(map(float,list(v.values())[1:])) for v in read("scan_cov",folder)])
    y=e.fold(p)
    d=e.y-y
    assert np.linalg.eigvalsh(V)[0]>0
    assert abs(d@np.linalg.solve(V,d)-float(primary["chi2"]))<1.e-8
    J=[]
    for v,step in zip(np.eye(4),(3.e-5,3.e-5,.0001,.0001)):
        m2,m1,p1,p2=[e.fold(p+k*step*v) for k in (-2,-1,1,2)]
        J.append((m2-8*m1+8*p1-p2)/(12*step))
    J=np.array(J).T
    assert np.max(abs(J-e.fold.jac(p)))<1.e-8
    fac=J.T@np.linalg.solve(V,J)
    sd=np.sqrt(np.diag(np.linalg.inv(fac)))
    assert np.max(abs(sd/np.array([float(primary["d"+k]) for k in ("M","G","r","j")])-1))<5.e-8
    for row in read("subsets",folder):
        idx=np.array(list(map(int,row["scan_rows"].split())))-8
        q=J[idx]
        Fsub=q.T@np.linalg.solve(V[np.ix_(idx,idx)],q)
        r=np.linalg.eigvals(np.linalg.solve(fac,Fsub)).min()
        assert abs(float(row["best"])-r)<3.e-7
    assert sum(int(r["subsets"]) for r in read("subsets",folder))==2**18-sum(comb(18,k) for k in range(4))
    # Independent check at the endpoints and the peak, including the beam profile.
    h,b=np.polynomial.hermite.hermgauss(9)
    discrepancies=[]
    for i in (1,4,7,10,11,15,17):
        t=sum(w*independently_fold(e.E[i]+sqrt(2)*u*e.rms[i],.99,p)
              for u,w in zip(h,b))/sqrt(pi)
        discrepancies.append(abs(t-y[i])/t)
    for record in read("holdout",folder):
        for cut,key in ((.99,"kf_incl"),(.2775,"kf_tight")):
            z=1000*independently_fold(float(record["E"]),cut,p)
            discrepancies.append(abs(z-float(record[key]))/z)
    assert max(discrepancies)<2.e-8
    print("PASS: adaptive ISR/beam check, max relative deviation %.4g, Jacobian and subset scores"
          %max(discrepancies))


def angular(folder=DATA):
    # Independent evaluation using a Gauss rule after a tanh substitution.
    # Resolve the oscillations near t=0 independently of the exponential tail.
    x,q=roots_legendre(112)
    t=(np.arange(-17,17)[:,None]+.5+.5*x).ravel()
    z=np.tanh(t)
    q=np.tile(q,34)*.5/np.cosh(t)**2
    W=read("weights",folder)
    def at(w):
        c=[r for r in W if int(r["ell"])==w]
        return sum((float(F(r["regular"]))+float(F(r["log"]))*t)*z**int(r["power"]) for r in c)
    B=np.stack([at(k) for k in range(1,7)])
    err=[]
    for j in range(1,65):
        d=((1+z)/2)*eval_jacobi(j-1,0,2,z)
        v=(j+.5)*(d*d)*q
        err.append(abs(sum(v)-1))
        err.extend(abs(B@v-.5*(np.arange(1,7)==j)))
    assert max(err)<1.e-9
    print("Angular orthogonality, max error %.4g"%max(err))
    # Check large-J CDF formula against high-order quadrature, across all four channels.
    from frontier import distributions
    edge=np.linspace(-1,1,11)
    t,q=roots_legendre(600)
    z=(edge[:-1]+.1)[:,None]+.1*t
    computed=dict(distributions(513))
    for j in (2,7,17,64,237,512,513):
        p=eval_legendre(j,z)
        q1=(eval_legendre(j-1,z)-z*p)*j/np.sqrt((1-z*z)*j*(j+1))
        f=(1+z)/2*eval_jacobi(j-1,0,2,z)
        g=(1-z)/2*eval_jacobi(j-1,2,0,z)
        for key,h in zip(("00","01","11","1m"),(p,q1,f,g)):
            prob=.1*(j+.5)*((h*h)@q)
            assert max(abs(np.array(computed[f"{j}_{key}"],float)-prob))<4.e-9
    # New semi-analytic witness must be compared with the *same* bin averages.
    alt=read("coherent_root",folder)
    rate=sum(float(row["centre"])*(1+z)/2*eval_jacobi(int(row["J"])-1,0,2,z) for row in alt)
    data=read("interference",folder)
    assert max(abs(.5*((rate*rate)@q)-column(data,"minimiser")))<1.e-10
    print("PASS: independent Jacobi integrals, all-spin weights to J=64, CDFs to J=513, equal bins")


def combined(folder=DATA):
    # Independent angular quadrature and full coupled inverse. Avoid using
    # the closed response formula to generate the observations for the test.
    z,w=roots_legendre(148)
    cubic=(3*z*z-1)/2+z/12-z**3/18
    intervals=read("joint_intervals",folder)
    interval=[(int(r["J"]),float(F(r["lower"])),float(F(r["upper"]))) for r in intervals]
    by_left=sorted(interval,key=lambda r:r[1])
    assert all(b[1]>a[2] for a,b in zip(by_left,by_left[1:]))
    v={r["parameter"]:float(r["value"]) for r in read("effective",folder)}
    a,b=v["Ae"],v["Amu"]
    total=0
    for j in (1,2,3,4,7,12,19,24,32):
        d=(1+z)/2*eval_jacobi(j-1,0,2,z)
        angular=(j+.5)*w*d*d
        for ae,am,pol in ((a,b,0),(0.,-.31,1.),(-.78,.17,.25),(.9,.8,1.)):
            prod=(ae+pol)/(1+pol*ae)
            q=(1+prod*am)*angular/2+(1-prod*am)*angular[::-1]/2
            mean=q@cubic
            choices=[h for h,l,u in interval if l<=mean<=u]
            assert choices==[j]
            u=j*(j+1)
            restored=4*(mean*u*(4*u-3)-(u-3)**2)/prod
            assert abs(restored-am)<1.e-4
            # Synthetic widths in GeV. Independently test the spin factor
            # via the formation cross section at k=M/2.
            M,G,e,m=91.1,2.3,.082,.088
            H=(2*j+1)/4*4*pi/(M/2)**2*(e/G)*(m/G)
            P=M*G*sqrt(H/(4*pi*(2*j+1)))
            assert abs(P/sqrt(m/e)-e)<1.e-13 and abs(P*sqrt(m/e)-m)<1.e-13
            total+=1
    for r in read("joint_cost",folder):
        pol=float(r["polarization"])
        lam=(a+pol)/(1+a*pol)
        q=(3*(1+z*z)/8+3*lam*b*z/4)*w
        y=cubic if r["method"]=="cubic" else z
        gain=.025 if r["method"]=="cubic" else .5
        var=q@(y-q@y)**2
        assert abs(float(r["variance"])-var)<2.e-12
        assert abs(float(r["mean"])-q@y)<1.e-12
        def mu(aa):
            return (q@y-(.1 if r["method"]=="cubic" else 0))*(1+aa*pol)/(gain*(aa+pol))
        deriv=mu(a+1.e-16j).imag/1.e-16
        n=int(r["n_precision"])
        goal=lambda k:var/(gain**2*lam**2*k)+(.00216*deriv)**2
        assert goal(n)<=.015**2<goal(n-1)
        tail=lambda n: 2*exp(-2*n*(float(r["margin"])/float(r["range_upper"]))**2)
        k=int(r["n_spin"])
        assert tail(k)<=.01<tail(k-1)
    # Compare every binned range with an explicit scan of its 1024 vertices.
    cube=np.array([[(i>>j)&1 for j in range(10)] for i in range(1024)])
    raw=read("angles",INPUTS)
    for r in read("joint_binned",folder):
        sample=[k for k in raw if k["nominal"]==r["nominal"]]
        lo,hi=column(sample,"low"),column(sample,"high")
        y=column(sample,"value")
        sys=y*(column(sample,"sys_percent")+column(sample,"lumi_percent"))/100
        low=np.maximum(0,y-column(sample,"down")-sys)
        high=y+column(sample,"up")+sys
        choices=low+cube*(high-low)
        fn={"z":lambda z:z,"P2":lambda z:eval_legendre(2,z),
            "cubic":lambda z:eval_legendre(2,z)+(z-4*eval_legendre(3,z)/9)/20}[r["weight"]]
        mesh=np.linspace(lo,hi,10001)
        L,U=fn(mesh).min(axis=0),fn(mesh).max(axis=0)
        avg=fn((hi+lo)/2+z[:,None]*.1).T@w/2
        assert abs(avg@y/y.sum()-float(r["uniform"]))<1.e-11
        assert abs(min((choices@L)/choices.sum(axis=1))-float(r["box_min"]))<1.e-9
        assert abs(max((choices@U)/choices.sum(axis=1))-float(r["box_max"]))<1.e-9
    assert float(read("joint_binned",folder)[2]["box_min"])>1/6
    print("PASS: cubic and beam inversion,",total,"designs, exact-angle variance and counts")


def additional(folder=DATA):
    # Binomial tails checked against a separate distribution implementation.
    for row in read("events",folder):
        p,x=float(row["p0max"]),float(row["p1min"])
        n,k=int(row["n"]),int(row["k"])
        if not n:
            assert p>=x
            continue
        assert binom.sf(k-1,n,p)<=.025<binom.sf(k-2,n,p)
        assert abs(binom.sf(k-1,n,x)+binom.cdf(n-k,n,x)-float(row["power_min"]))<3.e-9
        assert float(row["prior_max"])<.8<=float(row["power_min"])
    # Helicity weights from the level-six product, independent of the CSV parameters.
    x,w=roots_legendre(65)
    R=((1+x)/2)**2*np.prod([1-3*(1-x)/k for k in range(1,6)],axis=0)
    q=w*(R**2)
    assert abs((q@eval_legendre(14,x))/sum(q)-float(read("level6",folder)[0]["mean_P14"]))<1.e-12
    # Verify two branches directly by high-order positive-z integration.
    for a,b in ((0,.5),(.5,.8),(.8,1)):
        z=(b-a)*x/2+(a+b)/2
        ell=np.array([eval_legendre(j,z) for j in (1,3,5)])
        rates=[]
        for row in read("branches",folder):
            c=[float(row[k]) for k in ("w1","w3","w5")]
            rates.append(w@(((1+z)/2)**4*(c@ell)**2))
        assert abs(rates[1]/rates[0]-1)<2.e-10
    h={r["parameter"]:float(r["value"]) for r in read("effective",folder)}
    for name,lab in (("e","Ae"),("mu","Amu")):
        l,r=h[name+"L"],h[name+"R"]
        assert abs((l*l-r*r)/(l*l+r*r)-h[lab])<2.e-12
        assert abs(1000*h["M"]*(l*l+r*r)/(24*pi)-h["width_"+name])<2.e-9
    assert abs(3*h["Amu"]*h["Ae"]/4-h["F"])<1.e-12
    print("PASS: counting tails, string identifiability, pole inverse and chiral normalisation")


def check(folder=DATA,only=False):
    if not __debug__:
        raise SystemExit("Use Python without -O. This project checks assertions.")
    certificates(folder)
    import sparse
    sparse.audit(folder)
    if not only:
        spectra(folder)
        angular(folder)
        combined(folder)
        additional(folder)


if __name__=="__main__":
    import argparse
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--certificate",action="store_true")
    ap.add_argument("--folder",type=Path,default=DATA)
    a=ap.parse_args()
    check(a.folder,a.certificate)

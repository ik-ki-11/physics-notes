"""Three smooth common-pole examples and an optional way to find them.

A frozen list makes checking independent of local nonlinear optimisation.
Each entry gives Jmax, number of design readings, whether coefficients are
factorised, a search seed and real numbers ordered as in unpack(). The last
two numbers are log exposures. Verification uses both a Legendre expansion
and direct polynomial integration in angle.
"""
from dataclasses import replace
from functools import lru_cache
from math import comb
import argparse
import numpy as np
from numpy.linalg import norm
from numpy.polynomial import Polynomial
from numpy.polynomial.legendre import legvander
from scipy.special import roots_legendre
from scipy.optimize import minimize

from study import phi,scan,M0,G0,SIGN,PAIR
from response import kernel,energy_weights,NOM
from shared import Problem,prepare,raw_weights
import blind,certificate

RECIPES={
    "eight_139": (8,139,False,28,[
        -0.0000048335, 0.1386500051, -0.0707255725, -0.0477308368,
        0.0028152423, -0.0040677052, 0.0045236780, 0.0028590910,
        -0.0187193954, -0.1819415878, 0.0990843849, 0.0053452234,
        0.0185764051, -0.0205459568, 0.0043356769, -0.0065027905,
        -0.0196660518, -0.1577750451, 0.0697594980, 0.0118214863,
        0.0312691800, -0.0207962050, 0.0133508285, -0.0148953510,
        -0.0002157800, 0.1270199499, -0.0626736527, -0.0300816074,
        0.0090315304, -0.0035190166, -0.0011644775, 0.0032186282,
        -0.0003747832, 0.0014564226, 0.0041615862, 0.0011187912,
        -0.0013786507, -0.0008035544, -0.0003784866, 0.0003416902,
        -0.0002409718, 0.0015255670, -0.0031687851, -0.0025329037,
        -0.0001959221, 0.0008102168, 0.0015835316, 0.0017703055,
        -0.0002483042, 0.0023334483, -0.0028021079, -0.0026833360,
        -0.0013851524, 0.0001855778, 0.0013181130, 0.0023712705,
        -0.0004251833, 0.0022637233, 0.0054463758, 0.0021773819,
        -0.0005298412, -0.0009179435, -0.0010963158, -0.0003924763,
        0.1567023016, 1.4437343333,
    ]),
    "eight_162": (8,162,False,28,[
        0.0173366191, 0.1584303953, -0.0407256624, -0.0156257891,
        0.0113073575, -0.0104172383, -0.0071912074, -0.0104989926,
        -0.0288102337, -0.1836476420, 0.0871262918, -0.0003645225,
        0.0149269061, -0.0063709083, 0.0084471393, 0.0090831140,
        -0.0306821959, -0.1566342568, 0.0571242689, 0.0123804993,
        0.0263834343, -0.0077291779, 0.0148602090, -0.0046451189,
        0.0162176155, 0.1413751355, -0.0401410955, -0.0072542051,
        0.0192343987, 0.0064774325, 0.0005150146, 0.0044614969,
        -0.0010155900, 0.0077699301, 0.0138425386, 0.0087032426,
        -0.0011667106, -0.0142579544, -0.0225596422, -0.0128692404,
        -0.0009648822, 0.0028303331, -0.0022988000, -0.0024733075,
        0.0007168842, -0.0012889912, 0.0020856031, -0.0007541414,
        -0.0009821651, 0.0033676683, -0.0020728523, -0.0021289043,
        -0.0016227828, 0.0004132338, -0.0008684066, 0.0010677563,
        -0.0013827877, 0.0046835372, 0.0092676402, 0.0067526066,
        0.0007050608, -0.0076424180, -0.0120659025, -0.0071822829,
        0.2882966198, 1.5742521315,
    ]),
    "four_162": (4,162,True,23,[
        0.2176481491, 0.2604675130, 0.0116746943, -0.0448775060,
        -0.1945019236, -0.1854510870, -0.1355311273, 0.0478895326,
        0.2117202177, 0.4331643447, 0.0114283041, 0.1134564741,
        -0.1570294624, -0.4840718277, -0.0756582701, 0.0522842003,
        -0.0058269553, 0.1888609564, 0.3105364323, -0.0665751015,
        0.0062417904, -0.1903048686, -0.2923271157, 0.1070344308,
        -0.0124754173, -0.3338722446, 0.0948273610, -0.2012974214,
        -0.0022995426, 0.2422371910, -0.2224020426, 0.2219142698,
        0.3343509790, 1.6219667018,
    ]),
}

def unpack(vec,factored):
    """Complex C[h,J] or complex electron and muon vertex factors."""
    cells=vec[:-2].reshape(2,4,-1)
    a=cells[0]+1j*cells[1]
    if factored:
        a=a.reshape(2,2,-1)
        c=np.einsum("hj,ij->hij",a[0],a[1]).reshape(4,-1)
    else:
        c=a
    return c,a


@lru_cache(None)
def contrast(n):
    """Mask, weights of the 3 standardised sums and the 3 joint tests."""
    assert n in (138,139,162)
    p=Problem() if n==162 else Problem(central=True,drop=1,restore=10)
    wr,w=raw_weights(p,prepare(p)[0])
    e,W=scan()
    f=e.fold
    S=energy_weights(f.s,f.weight,M0,G0).sum(1)[:,1]/1000
    v=np.zeros((6,162))
    v[0,:18]=(W@S)*p.sd
    mask=np.ones(162,dtype=bool)
    if n<162:
        mask[18:98]=np.tile([False]+[True]*8+[False],8)
        mask[28]=n==139
    sig=np.ones(162)
    data=np.zeros(162)
    data[:18]=W@e.y
    for j,b in enumerate(p.blocks):
        o=slice(18+b.offset,18+b.offset+b.n)
        sig[o]=b.err
        data[o]=b.observation
        k=w[b.name]
        if j:
            mask[o]=b.target!=0
            v[j,o]=mask[o]*b.err/norm(mask[o]*b.err)
            v[j+3,o]=k*b.err/norm(k*b.err)
        else:
            v[3,o]=k*b.err*mask[o]
            v[3,:18]=wr*p.sd*v[0,:18]
            v[3]/=np.sqrt(.98*norm(v[3,o])**2+.02*sum(abs(v[3,o]))**2+norm(v[3,:18])**2)
    assert sum(mask)==n
    return mask,v,data,sig


@lru_cache(None)
def operator(L):
    """Linear map from three angular polynomials to all non-photon terms.

    The Gauss rule extracts every Legendre coefficient through degree 2L.
    The vector C is mapped isometrically onto the quadrature sample R.
    The first 18 outputs are whitened OPAL cross sections.
    """
    z,u=roots_legendre(2*L+3)
    basis=np.array([[phi(j+1,t,z) for j in range(L)] for t in SIGN])*np.sqrt(u)
    assert np.max(abs(basis@basis.transpose(0,2,1)-np.eye(L)))<1.e-12
    D=2*L
    node=legvander(z,D)*(np.arange(D+1)+.5)
    m=np.zeros((3,4,len(z),162))
    e,W=scan()
    Q,S,A,B=energy_weights(e.fold.s,e.fold.weight,M0,G0).sum(1).T/1000
    m[:,:,:,:18]=np.array([W@S,.5*(W@A),.5*(W@B)])[:,None,None,:]
    base=[W@Q]
    for b in Problem().blocks:
        # The readout matrix below already includes charge flips.
        k=kernel(b.name,replace(NOM,sld_flip=0.,lep_flip=0.),degree=D)
        a=k.moments(M0,G0)
        s=(node@a[:,1:,:,:].transpose(1,0,3,2)).transpose(0,2,1,3).reshape((3,len(z),-1))
        s[1:]/=2
        base.append(b.photon)
        for h in range(4):
            m[:,h,:,18+b.offset:18+b.offset+b.n]=s@b.trans[h//2].T
    return basis,m.reshape(-1,162),np.concatenate(base)


EARLY=slice(98,126)
LATE=slice(126,162)


def evaluate(vec,n,product,price=0.,details=False):
    """Exact criterion and a differentiable search objective for examples."""
    c,a=unpack(vec,product)
    basis,M,base=operator(c.shape[1])
    mask,w,data,sig=contrast(n)
    p=basis[:,0]/2
    R=np.einsum("hj,hjk->hk",c,basis)
    q=norm(c)**2
    frac=norm(c[:,0])**2/q
    F=np.stack((abs(R)**2,2*p*R.real,2*p*R.imag))
    pred=F.ravel()@M+base
    for o,u in zip((EARLY,LATE),vec[-2:]):
        pred[o]*=np.exp(u)
    r=(pred-data)*mask/sig
    v=w@r
    y=norm(r[:18])
    proj=norm(v[3:])
    T=max(max(abs(v[:3])),max(abs(r[18:])),proj)
    if details:
        return frac,q,y,T,r@r,v,pred,r

    # Exceedances of the selected search targets, with a buffer below 4.
    goal=3.85 if product else 3.92
    def soft(u):
        d=np.sign(u)*np.maximum(0.,abs(u)-goal)
        return d@d,2*d
    grad=np.zeros_like(r)
    pen,grad[18:]=soft(r[18:])
    part,dv=soft(v[:3])
    pen+=part
    grad+=dv@w[:3]
    for val,cap,direction in [
        (proj,goal,v[3:]@w[3:]),
        (y,7.8,np.r_[r[:18],np.zeros(144)]),
        (norm(r),np.sqrt(184 if n==162 else 154),r)]:
        if val>cap:
            pen+=(val-cap)**2
            grad+=2*(val-cap)/val*direction
    d=grad*mask*price/sig
    de=[d[o]@pred[o] for o in (EARLY,LATE)]
    for o,u in zip((EARLY,LATE),vec[-2:]):
        d[o]*=np.exp(u)
    H,B,D=(M@d).reshape(3,4,-1)
    dr=2*(H*R+(B+1j*D)*p)
    dc=np.einsum("hk,hjk->hj",dr,basis)-2*frac*c/q
    dc[:,0]+=2*c[:,0]/q
    if product:
        dc=dc.reshape(2,2,-1)
        dc=np.array([np.einsum("hij,ij->hj",dc,a[1].conj()),
                     np.einsum("hij,hj->ij",dc,a[0].conj())])
    return frac+price*pen,np.r_[dc.real.ravel(),dc.imag.ravel(),de]


def search(L,n,product,seed):
    """Optional local search. Different starts need not produce the same fit."""
    rng=np.random.default_rng(seed)
    if product:
        q=rng.normal(size=(2,2,2,L))*.1
        q[0,:,:,0]=np.sqrt([1.15,.85])*[1,-1]*np.sqrt(.5*np.sqrt(.124))
    else:
        q=rng.normal(size=(2,4,L))*.008
        x=blind.couplings(blind.DEFAULT)[0]
        x[1]=x[1,::-1]
        q[:,:,0]+=np.array([x.real.ravel(),x.imag.ravel()])/2
    vec=np.r_[q.ravel(),-np.log([.701,.195])]
    # Check analytical gradient independently at a generic point.
    u=rng.normal(size=vec.size)
    step=1.e-8
    d=(evaluate(vec+step*u,n,product,.03)[0]-evaluate(vec-step*u,n,product,.03)[0])/(2*step)
    assert np.isclose(evaluate(vec,n,product,.03)[1]@u,d,atol=.0001,rtol=1.e-6)
    for price in [.002,.03,1.,30.]:
        opt=minimize(evaluate,vec,args=(n,product,price),jac=True,method="L-BFGS-B",
                     options=dict(maxiter=3000 if product else 2500,ftol=1.e-13,maxcor=10))
        vec=opt.x
    return vec

def primitives(c):
    """An independent angular check using ordinary polynomial coefficients.

    Evaluate the closed binomial sum instead of sampling Jacobi polynomials.
    Return antiderivatives of p², |R|² and p R for each initial helicity.
    """
    powers=[]
    for t,co in zip(SIGN,c):
        x=Polynomial([0.,t])
        p=(1+x)*np.sqrt(3/32)
        R=Polynomial([0j])
        for n,v in enumerate(co):
            P=sum(comb(n,k)*comb(n+2,n-k)*((x+1)/2)**k*((x-1)/2)**(n-k)
                  for k in range(n+1))
            R+=.5*np.sqrt(n+1.5)*(1+x)*v*P
        r=R*Polynomial(R.coef.conjugate())
        a=(p*R).integ()
        assert abs(2*(a(1)-a(-1))-co[0])<1.e-10
        assert abs(r.integ()(1)-r.integ()(-1)-norm(co)**2)<1.e-9
        powers.append([p*p,Polynomial(r.coef.real),p*R])
    return [[(powers[h][j]+powers[h+1][j]).integ() for j in range(3)]
            for h in (0,2)]


def direct(c,vec):
    """Integrate from physical bin endpoints without the Legendre operator."""
    from study import rates
    P=primitives(c)
    U,V=certificate.U,certificate.V

    def integrate(s,f,z):
        a=(s/(s-U+1j*V))[...,None]
        result=[]
        for h in range(2):
            b,d,q=[F(z) for F in P[h]]
            y=b+abs(a)**2*d+2*(a*q).real
            result.append((np.diff(y,axis=-1)*f[...,None]).sum(-2))
        return np.array(result)

    ex,W=scan()
    s=ex.fold.s
    f=certificate.C*ex.fold.weight/s
    values=[W@integrate(s,f,np.array([-1.,1.])).sum(axis=0).ravel()]
    for j,name in enumerate(("lep","9495","9798")):
        d=rates(name)
        s,f,beta=certificate.nodes(d)
        settings={"bg":"1","pol_shift":0.,"sld_width":.005,"lep_width":0.,
                  "sld_flip":.0025,"lep_flip":0.,"recoil":"1"}
        _,_,z,prob=certificate.angles(d,np.ones(d.y.size),settings,beta)
        a=np.einsum("k,hklm->hlm",prob,integrate(s,f,z))
        if d.pol:
            y=np.array([[1+d.pol,1-d.pol],[1-d.pol,1+d.pol]])@a[:,0,:]
            y=.9975*y+.0025*y[:,::-1]
            y=((1-d.bkg)*y+d.bkg*y.mean())*np.exp(vec[j-3])
        else:
            y=a.sum(0)
        values.append(y.ravel())
    return np.concatenate(values)


def produce(put):
    test=[]
    profiles=[]
    bins=[]
    for label,(L,n,factored,seed,saved) in RECIPES.items():
        vec=np.array(saved)
        c,_=unpack(vec,factored)
        independent=direct(c,vec)
        for j,wave in enumerate(c.T):
            det=abs(np.linalg.det(wave.reshape(2,2)))
            if factored:
                assert det<1.e-13
            profiles.append([label,j+1,norm(wave)**2,det,
                             *np.column_stack((wave.real,wave.imag)).ravel()])
        for m in (138,139,162):
            share,r,y,T,score,v,pred,res=evaluate(vec,m,factored,details=True)
            _,_,observed,sigma=contrast(m)
            err=np.max(abs((independent-pred)/sigma))
            assert err<1.e-8
            if m<=n:
                assert T<4. and y<8. and share<(.006 if n==139 else (.05 if factored else .019))
            test.append([label,L,int(factored),n,m,r,share,y,T,score,*v,norm(v[3:]),
                         *np.exp(-vec[-2:]),err])
        for start,end,name in ((0,18,"white"),(18,98,"lep"),
                               (98,126,"9495"),(126,162,"9798")):
            bins.extend([label,name,i+1-start,observed[i],sigma[i],pred[i],independent[i],res[i]]
                        for i in range(start,end))
    put("witness","recipe Jmax factorised designed evaluated r share scan_norm T chi2 "
        "r_pull early_total late_total unpol early late projection inverse_early "
        "inverse_late max_pull_difference",test)
    put("witness_waves","recipe J power abs_det "+
        " ".join(f"{s}_re {s}_im" for s in PAIR),profiles)
    put("witness_bins","recipe block index observed error prediction independent pull",bins)


if __name__=="__main__":
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--search",action="store_true",help="also rerun a local optimisation")
    args=parser.parse_args()
    def show(name,header,rows):
        if name=="witness":
            print(header)
            for row in rows:
                print(*row)
    produce(show)
    if args.search:
        for name,(L,n,factored,seed,_) in RECIPES.items():
            optimum=search(L,n,factored,seed)
            print("new local candidate",name,evaluate(optimum,n,factored,details=True)[:5])
            print(optimum.tolist())

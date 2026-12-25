"""An exact common-pole ambiguity on a central aperture.

All 2-vectors are ordered by *orientation* t=+,- for each electron h. The
second row has final-helicity order R,L. Inner products are real Euclidean
unless stated otherwise. This is a partial-wave construction, not a local
field theory with a single irreducible exchanged particle.
"""
from dataclasses import dataclass,replace
from functools import lru_cache
from itertools import product

import numpy as np
from scipy.optimize import root,brentq
from scipy.special import roots_legendre
from study import chirality,ls,C0,M0,G0,R0,read,DATA,PAIR,rates,scan
from response import kernel,NOM,energy_weights
from fit import A, normalize,sld_response,grouped,response_sum


def real_dot(x,y):
    return (x.conj()*y).real


def gauge(M,G):
    m,g=ls.pole((M,G))
    u,v=m*m,m*g
    return u,v,(u+1j*v)/np.hypot(u,v)


def couplings(params):
    """Rank-one J=1 reference that matches the full unpolarised interference."""
    M,G,r,ae,am=params
    u,v,eta=gauge(M,G)
    # The two small phases put the product of the two chiral sums
    # perpendicular to eta in the real plane.
    psi=.5*np.arctan2(u,v)
    def vertex(a):
        l,r=np.sqrt([1+a,1-a])
        d=np.arctan((l-r)/(l+r)*np.tan(psi))
        return np.array([l*np.exp(1j*d),-r*np.exp(-1j*d)]),d
    e,de=vertex(ae)
    m,dm=vertex(am)
    x=np.sqrt(r)*np.outer(e,m)
    assert abs(np.linalg.det(x))<1.e-12
    x[1]=x[1,::-1]
    assert abs((eta*x.sum()).real)<1.e-12
    return x,de,dm


DEFAULT=np.array([M0,G0,R0,.15,.14])
# Locked decimals so the aperture calculation can also use interval arithmetic.
DECIMALS=("91.18147","2.47748","0.1240124","0.158341","0.129223")
LOCKED=np.array(DECIMALS,dtype=float)


def photon(z):
    return np.sqrt(3/32)*np.stack([1+z,1-z],axis=-1)


def visible(a):
    return (3*a+a**3)/16


def unpack(x):
    return x[:2]+1j*x[2:]


def pack(z):
    return np.r_[z.real,z.imag]


@dataclass
class Aperture:
    params: np.ndarray
    a: float
    direction: np.ndarray
    residual: np.ndarray
    K: float
    lower: float
    upper: float

    @property
    def spare(self):
        return self.K-self.upper

    @property
    def eta(self):
        return gauge(*self.params[:2])[2]

    @property
    def X(self):
        return couplings(self.params)[0]

    def reference(self,z):
        p=photon(z)
        return p[None,:,:]*self.X[:,None,:]

    def alternate(self,z):
        """Return R(z) for the common high-wave amplitude p + chi R."""
        assert self.spare>=-1.e-11
        z=np.asarray(z)
        p=photon(z)
        inc=np.abs(z)<=self.a
        alt=np.empty((2,len(z),2),complex)
        for h in range(2):
            centre,radius=local(p[inc],self.X[h],self.eta)
            alt[h,inc]=centre+maximiser(p[inc],radius,self.direction[h])
            outside=p[~inc]
            alt[h,~inc]=self.residual[h]*outside/(.25-visible(self.a))
            # The leftover power can occupy any unit-norm cap function
            # orthogonal to the photon. Split it equally among the channels.
            for j,t in enumerate((1,-1)):
                zbar,sd=edge_moments(self.a,t)
                alt[h,~inc,j]+=np.sqrt(max(0.,self.spare)/4)*(
                    (z[~inc]-zbar)*outside[:,j]/sd)
        return alt/self.eta-p


@lru_cache(None)
def edge_moments(a,t):
    z,w=nodes(a,24,"out")
    f=3/32*(1+t*z)**2
    mean=w@(f*z)/(w@f)
    return mean,np.sqrt(w@(f*(z-mean)**2))


def local(p,x,eta):
    u0=eta*p*(1+x)
    Q=(p**2).sum(axis=1)
    b=(p*u0.real).sum(axis=1)
    c=p*(b/Q)[:,None]
    return c,np.linalg.norm(u0-c,axis=1)


def maximiser(p,radius,d):
    e=p*d
    perp=e-p*((p*e.real).sum(axis=1)/(p*p).sum(axis=1))[:,None]
    return perp*(radius/np.linalg.norm(perp,axis=1))[:,None]


@lru_cache(None)
def rule(n):
    return roots_legendre(n)


@lru_cache(maxsize=180)
def nodes(a,n,region="in"):
    t,w=rule(n)
    if region=="in":
        return a*t,a*w
    z=(1+a)/2+t*(1-a)/2
    return np.r_[-z[::-1],z],np.tile(w*(1-a)/2,2)


def aperture(a,params=DEFAULT,n=128):
    M,G=params[:2]
    eta=gauge(M,G)[2]
    X=couplings(params)[0]
    K=.25*np.sum(abs(1+X)**2)
    z,w=nodes(float(a),n)
    p=photon(z)
    D=[]
    C=[]
    for x in X:
        centre,radius=local(p,x,eta)
        goal=eta/4-w@(p*centre)
        def remaining(d):
            return goal-w@(p*maximiser(p,radius,d))
        def eq(v):
            d=unpack(v)
            return pack(remaining(d)-d)
        # A candidate direction gives both bounds, even if the nonlinear
        # optimiser fails to return a stationary point.
        diff=.04*np.array([-1,1])
        starts=[goal+diff,goal,goal+.5*diff,goal+1j*diff]
        trials=[]
        for d0 in starts:
            sol=root(eq,pack(d0),tol=1.e-11)
            if np.isfinite(sol.x).all():
                trials.append((np.linalg.norm(sol.fun),unpack(sol.x)))
                if trials[-1][0]<1.e-10:
                    break
        d=min(trials,key=lambda t:t[0])[1]
        D.append(d)
        C.append(remaining(d))
    D,C=np.array(D),np.array(C)
    o=.25-visible(a)
    low=4*visible(a)*K+np.sum(2*real_dot(C,D)-abs(D)**2)/o
    high=4*visible(a)*K+np.sum(abs(C)**2)/o
    return Aperture(np.array(params),a,D,C,K,low,high)


def critical(params=DEFAULT,n=128):
    return brentq(lambda a:aperture(a,params,n).spare,.86,.96,xtol=1.e-13)


def coefs(p,R,w,z,degree):
    """Rows |p|^2, |R|^2, Re(p*R), Im(p*R) in Legendre coefficients."""
    from response import polynomial
    x=p[None,:,:]*R
    q=np.broadcast_to(p, R.shape)
    values=np.stack([abs(q)**2,abs(R)**2,x.real,x.imag],axis=1).sum(-1)
    return polynomial(values,z,w,degree)


def coefficients(X):
    z,w=rule(6)
    p=photon(z)
    return coefs(p,X[:,None,:]*p,w,z,2)


def apply(c,mom,k):
    parts=np.einsum("ecbd,hcd->ehb",mom[:,:,:,:c.shape[-1]],c,optimize=True)
    if not k.thrust:
        return parts.sum(1)
    return sld_response(np.array([[1+k.P,1-k.P],[1-k.P,1+k.P]])@parts[0],k,A)


def scan_ref(params):
    M,G=params[:2]
    X=couplings(params)[0]
    r=.25*np.sum(abs(1+X)**2)-1
    exp,white=scan()
    f=exp.fold
    W=energy_weights(f.s,f.weight,M,G).sum(1)
    sig=(W[:,0]+W[:,1]*r)/1e3
    return sig,white@(sig-exp.y)


def predict(params,central=False):
    sig,loss=scan_ref(params)
    pred={"scan":sig}
    err={"scan":loss}
    c=coefficients(couplings(params)[0])
    for name in ("lep","9495","9798"):
        k=kernel(name)
        d=k.d
        x=apply(c,k.moments(*params[:2]),k)
        use=replace(A,central=central)
        if k.thrust:
            pred[name],err[name],_=normalize(x,d,use)
        else:
            pred[name]=x
            dx=(x-d.y)/d.sd
            err[name]=(dx[:,1:-1] if central else dx).ravel()
    return pred,err


def fitted(central=True):
    from scipy.optimize import least_squares
    from fit import LOW,HIGH,SCALE
    def res(p):
        return np.concatenate(list(predict(p,central)[1].values()))
    start=DEFAULT.copy()
    lo=LOW.copy()
    lo[3:]=.005
    fit=least_squares(res,start,bounds=(lo,HIGH),x_scale=SCALE,
                      ftol=1.e-11,xtol=1.e-11,gtol=1.e-10)
    assert fit.success
    return fit.x


def cap_change(t,name,opt=NOM):
    """Exact integrals on both hidden caps for the discrete detector kernel.

    The intensities inside cancel at every energy. Evaluate the difference
    outside using the real coefficients of the quadratic in s, to avoid
    subtracting large near-pole terms after detector convolution.
    """
    from shared import make_block
    from numpy.polynomial.legendre import legval,legint
    b=make_block(name,*t.params[:2],opt=opt)
    # Outside either cap the added function is a linear polynomial times p_t.
    n=b.trans.shape[-1]
    v=np.zeros((2,n))
    for side in (-1,1):
        z,w=rule(8)
        size=(1-t.a)/2
        mid=side*(1+t.a)/2
        zz=z*size+mid
        p=photon(zz)
        g=coefs(p,t.alternate(zz),w,z,4)-coefs(p,t.reference(zz),w,z,4)
        u=np.clip((b.edge-mid)/size,-1,1)
        for h in range(2):
            delta=np.zeros(len(u))
            for j,fac in enumerate((1.,2.,2.)):
                f=legint(g[h,j+1])
                delta+=fac*b.jump[:,j]*size*(legval(1.,f)-legval(u,f))
            def deposit(ix):
                return np.bincount(ix+1,weights=delta,minlength=n+1)[1:]
            v[h]+=deposit(b.nxt)-deposit(b.prev)
    return (b.trans[0]@v[0]+b.trans[1]@v[1]).reshape(rates(name).y.shape)


def compare(name,x,central):
    d=rates(name)
    use=replace(A,central=central)
    if d.pol:
        pred,err,_=normalize(x,d,use)
    else:
        pred=x
        err=(pred-d.y)/d.sd
        err=(err[:,1:-1] if central else err).ravel()
    return pred,err@err


def panels(t,put):
    from dataclasses import replace
    c=coefficients(t.X)
    details=[]
    totals=[]
    extra=[]
    for nm in ("lep","9495","9798"):
        d=rates(nm)
        for lab,opt in [
            ("baseline",NOM),
            ("noflip",replace(NOM,sld_flip=0.)),
            ("migrate",replace(NOM,sld_width=.02,lep_width=.01,lep_flip=.005)),
            ("wide",replace(NOM,sld_width=.03,lep_width=.03,lep_flip=.01))]:
            k=kernel(nm,opt)
            ref=apply(c,k.moments(*t.params[:2]),k)
            change=cap_change(t,nm,opt)
            other=ref+change
            for central in (True,False):
                region="centre" if central else "full"
                xs,cs=compare(nm,ref,central)
                ys,hs=compare(nm,other,central)
                if central:
                    incl=np.s_[:,(abs((d.edges[1:]+d.edges[:-1])/2)<.7)] if d.pol else np.s_[:,1:-1]
                else:
                    incl=np.s_[:,:]
                separation=(ys-xs)[incl]/d.sd[incl]
                total=np.linalg.norm(separation)
                totals.append([nm,lab,region,separation.size,cs,hs,total,
                               abs(separation).max()])
                if lab=="baseline" and central:
                    # An edge-dependent change to the uniform SLD background
                    # leaks a small constant into the central bins in 1997-98.
                    assert total<(.01 if nm=="9798" else 1.e-7)
                if nm=="lep" and lab=="baseline" and not central:
                    assert max(abs(change.sum(1)))<1.e-10
                    for i,E in enumerate(d.energies):
                        diff=(xs[i]-ys[i])/d.sd[i]**2
                        x=diff@(d.y[i]-ys[i])
                        noise=diff*d.sd[i]
                        er=np.sqrt(.98*sum(noise**2)+.02*sum(abs(noise))**2)
                        extra.append([E,x/er,(diff@(xs[i]-ys[i]))/er,
                                      (d.y[i,0]-ys[i,0])/d.sd[i,0],
                                      (d.y[i,-1]-ys[i,-1])/d.sd[i,-1]])
                if lab=="baseline" and not central:
                    for r in range(len(xs)):
                        for i in range(d.y.shape[1]):
                            details.append([nm,r+1,i+1,d.edges[i],d.edges[i+1],
                                           d.y[r,i],d.sd[r,i],xs[r,i],ys[r,i]])
    put("aperture_fits","block response region rows vector_cost high_cost "
        "separation largest",totals)
    put("aperture_bins","block row bin low high measured error vector alternate",details)
    put("outer","E contrast_over_sd expected_over_sd first_pull last_pull",extra)


def fiducial(t,put):
    from study import INPUT,col
    c=coefficients(t.X)
    rows=[]
    stats=[]
    for name in ("aleph","delphi"):
        d=rates(name)
        for label,opt in [("baseline",NOM),("blur",replace(NOM,lep_width=.01,lep_flip=.005)),
                          ("broad",replace(NOM,lep_width=.03,lep_flip=.01)),
                          ("no_recoil",replace(NOM,recoil=False))]:
            k=kernel(name,opt)
            x=apply(c,k.moments(*t.params[:2]),k)
            y=x+cap_change(t,name,opt)
            ref=col(read("aleph_total",INPUT),"zfitter") if name=="aleph" else d.theory.sum(1)
            for scope,sl in (("full",np.arange(10)),("central",np.arange(1,9)),
                             ("ends",np.array([0,9]))):
                sd=d.sd[:,sl]
                obs=d.y[:,sl]
                diff=(x[:,sl]-y[:,sl])/sd**2
                # Conditional sensitivity, not a significance under exact detector laws.
                residual=diff*sd
                scale=np.hypot(np.sqrt(.98)*np.linalg.norm(residual),
                               np.sqrt(.02)*np.abs(residual).sum())
                gap=(diff*(obs-y[:,sl])).sum()/scale if scale>1.e-8 else 0.
                stats.append([name,label,scope,sd.size,np.sum(((x[:,sl]-obs)/sd)**2),
                              np.sum(((y[:,sl]-obs)/sd)**2),gap,
                              np.max(abs(x.sum(1)/ref-1))])
            if label=="baseline":
                for j,e in enumerate(d.energies):
                    for i in range(10):
                        rows.append([name,e,i+1,d.edges[i],d.edges[i+1],
                                     d.y[j,i],d.sd[j,i],x[j,i],y[j,i]])
    put("restricted","source E bin low high measured error vector alternate",rows)
    put("restricted_cost","source test scope n vector_cost alternate_cost contrast "
        "max_total_vector_SM_relative",stats)


def expansion(t,upper=128,n=248):
    """Orthogonal projection, retaining only J >= 2. Integrate the caps separately."""
    from study import phi
    z,w=[np.r_[a,b] for a,b in zip(nodes(t.a,n),nodes(t.a,n,"out"))]
    f=t.alternate(z)
    D=np.array([[phi(j,sg,z) for sg in (1,-1)] for j in range(1,upper+1)])
    return np.einsum("jtq,hqt,q->jht",D,f,w,optimize=True)


def finite(t,put):
    """Replace the discontinuous example by finite polynomial amplitudes."""
    from study import phi
    N=128
    U=expansion(t,N)
    assert np.max(abs(U[0]))<1.e-10
    U[0]=0
    coeffs=[]
    for j,row in enumerate(U,1):
        coeffs.append([j,np.sum(abs(row)**2),
                       *np.stack([row.real,row.imag],axis=-1).ravel()])
    put("partial_waves","J norm2 Lp_re Lp_im Lm_re Lm_im Rp_re Rp_im Rm_re Rm_im",coeffs)
    z,w=rule(2*N+6)
    p=photon(z)
    D=np.array([[phi(j,sg,z) for sg in (1,-1)] for j in range(1,N+1)])
    num=[6,8,12,16,24,32,48,64,96,128]
    polys=[]
    for n in num:
        mult=np.sqrt((t.K-1)/np.sum(abs(U[:n])**2))
        alt=np.einsum("jht,jtq->hqt",mult*U[:n],D[:n],optimize=True)
        pc=coefs(p,alt,w,z,2*n)
        assert np.max(abs(pc[:,2:,0]))<1.e-11
        assert abs(pc[:,1,0].sum()*2-(t.K-1))<1.e-11
        polys.append((n,mult,pc))
    rows=[]
    from response import Kernel
    for nm in ("lep","9495","9798"):
        k=Kernel(nm,degree=2*N)
        mom=k.moments(*t.params[:2])
        orig=apply(coefficients(t.X),mom,k)
        inc=(abs((k.d.edges[1:]+k.d.edges[:-1])/2)<(.7 if k.thrust else .8))
        ref,_=compare(nm,orig,True)
        for n,scale,pc in polys:
            x=apply(pc,mom,k)
            xp,cs=compare(nm,x,True)
            allp,full=compare(nm,x,False)
            ch=(xp-ref)[:,inc]/k.d.sd[:,inc]
            rows.append([nm,n,scale,1-1/scale**2,cs,full,np.linalg.norm(ch),abs(ch).max()])
    put("truncation","source maxJ multiplier omitted_fraction central_cost full_cost "
        "central_gap largest",rows)
    return U


def sample(t,put):
    from study import INPUT
    central=fitted()
    assert np.max(abs(central-LOCKED))<5.e-6
    results=[]
    for label,params in [("reference",DEFAULT),("centre",central),("fixed",LOCKED),
                         ("all",fitted(False))]:
        coef,de,dm=couplings(params)
        crit=critical(params)
        for central_only in (True,False):
            y,delta=predict(params,central_only)
            score=[r@r for r in delta.values()]
            results.append([label,"central" if central_only else "all",*params,de,dm,
                            crit,sum(score),*score])
    put("complex_fit","params used M G r Ae Amu delta_e delta_mu critical sum_cost "
        "scan LEP early late",results)
    points=[]
    for a in np.unique(np.r_[np.arange(800,971)/1000,.897491,.897493,critical(t.params)]):
        s=aperture(a,t.params)
        points.append([a,s.K,s.lower,s.upper,s.spare,
                       np.sum(abs(s.direction-s.residual)**2)/(.25-visible(a))])
    put("threshold","a available lower upper spare gap",points)
    put("direction","initial sign x_real x_imag d_real d_imag remainder_real remainder_imag",
        [["LR"[h],1-2*j,t.X[h,j].real,t.X[h,j].imag,t.direction[h,j].real,
          t.direction[h,j].imag,t.residual[h,j].real,t.residual[h,j].imag]
         for h in (0,1) for j in (0,1)])
    z=np.r_[np.linspace(-1,-t.a-1.e-7,180),np.linspace(-t.a,t.a,701),
            np.linspace(t.a+1.e-7,1,180)]
    table=[]
    p=photon(z)
    r1=t.reference(z)
    r2=t.alternate(z)
    u,v,_=gauge(*t.params[:2])
    for E in [91.237,130.1,188.6]:
        s=E**2
        chi=s/(s-u+1j*v)
        A,B=p+chi*r1,p+chi*r2
        for P in ([0.,-.7292,.7292] if E==91.237 else [0.]):
            rate=lambda a:C0*1e3/s*np.array([1-P,1+P])@(abs(a)**2).sum(2)
            x,y=rate(A),rate(B)
            inc=abs(z)<=t.a
            assert np.max(abs(x[inc]-y[inc]))<3.e-10
            table.extend([E,P,b,r,s2] for b,r,s2 in zip(z,x,y))
    put("cap_curve","E P z vector alternate",table)
    # Numerical checks of all four forbidden amplitudes, not just their sum.
    z,w=[np.r_[a,b] for a,b in zip(nodes(t.a,256),nodes(t.a,128,"out"))]
    f=t.alternate(z)
    p=photon(z)
    assert np.max(abs(np.einsum("hzt,zt,z->ht",f,p,w)))<2.e-12
    assert abs(np.einsum("hzt,z->",abs(f)**2,w)-(t.K-1))<2.e-12


def produce(put):
    t=aperture(.89,LOCKED)
    sample(t,put)
    panels(t,put)
    fiducial(t,put)
    finite(t,put)

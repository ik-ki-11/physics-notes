"""Extra one-bit measurements: a whole-class test and a fixed-pair test."""
from dataclasses import replace
from functools import lru_cache
import numpy as np
from scipy.special import ndtr,roots_legendre
from scipy.stats import binom
from blind import LOCKED,aperture,coefficients,photon,nodes
from response import NOM,kernel,energy_weights
from study import ls
from continuation import binary,band,ptest

MUON=.1056583755  # GeV
CTAU=.299792458*2196.980  # m
LENGTH=10.        # m, hypothetical instrumented path


def min_cost(y,F):
    """Least excess amplitude power for one angular/helicity rate."""
    q=F/2
    return np.where(y<=1/(2*F),(np.sqrt(y)-np.sqrt(q))**2/(1-F),y-.5)


def maximum(F,power):
    # Project the null onto a count fraction, throwing out the scale.
    # Within F<=0.8 the minimiser never passes the quadratic branch.
    assert 0<F<=.8
    return np.sqrt(1-max(0.,1-2*(1-F)*power/F)**2)


def spin(sigma=.01,excess=None,photon_scale=1.):
    """Predictions within |z_lab|<0.8 at 188.6 GeV, with ISR and angle errors."""
    t=aperture(.89,LOCKED)
    m,g=t.params[:2]
    if excess is None:
        excess=t.K-1
    o=replace(NOM,lep_width=sigma,photon=photon_scale)
    k=kernel("lep",o)
    # Each momentum and helicity state sees the same cuts and response.
    P,S,D,I=k.amplitudes(m,g)[1].sum(0)
    F=k.photons()[1,1:-1].sum()/P
    rmax=maximum(F,excess*S/P)
    X=t.X
    # Chirality by orientation. Each orientation has photon norm 1/2.
    val=F*.25*(P+S*abs(X)**2+D*X.real+I*X.imag).sum(0)
    return F,S/P,rmax,(val[0]-val[1])/sum(val),sum(val)


def observation(put):
    t=aperture(.89,LOCKED)
    m,g=t.params[:2]
    F,H,cap,signal,rate=spin()
    assert signal>cap
    points=[]
    for sig in (0.,.005,.01,.02,.05):
        for rmax in (t.K-1,.13,.14,.16):
            for photon_scale in (1.,.98):
                f,h,r,y,v=spin(sig,rmax,photon_scale)
                points.append([sig,rmax,photon_scale,f,h,r,y,v])
    put("helicity_limits","width pole_upper photon accepted_photon factor "
        "null_ratio vector_ratio total_pb",points)
    opt=[]
    for f in np.linspace(.25,.80,111):
        a=maximum(f,H*(t.K-1))
        # Attainment in the larger Hilbert space allowing arbitrary functions.
        t0=(1+a)/2
        s=np.sqrt(f/2)*(np.sqrt(t0)+np.sqrt(1-t0))
        cost=sum(min_cost(s*s*np.array([t0,1-t0]),f))
        assert abs(cost-f*(1-np.sqrt(max(0.,1-a*a)))/(2*(1-f)))<1.e-10
        opt.append([f,a,cost,signal])
    put("tag_curve","photon_fraction maximum min_cost vector",opt)
    slowest=LENGTH/(CTAU*np.sqrt((188.6/(2*MUON))**2-1))
    passing=-np.expm1(-slowest)
    plans=[]
    for category,p,alpha,eps,bg in [
        ("ideal",1.,1.,0.,0.),("polarized",.8,1.,0.,0.),
        ("forward",.8,1/6,0.,0.),("michel",.8,3/16,0.,0.),
        ("michel_bias",.8,3/16,.003,.002),
        ("michel_wide",.8,3/16,.003,.002)]:
        bound=cap
        plo=phi=p
        if category.startswith("michel_"):
            plo,phi=.79,.81
        if category=="michel_wide":
            bound=spin(.01,.14,.98)[2]
        a=band(.5*(1+phi*alpha*bound),eps,bg)[1]
        b=band(.5*(1+plo*alpha*signal),eps,bg)[0]
        decays=passing if alpha<1 else 1.
        test=binary(a,b)
        if test:
            n,k,random,power,prior=test
            count=n/decays
        else:
            n=k=random=power=prior=count=0
        plans.append([category,p,alpha,eps,bg,a,b,n,k,random,power,prior,
                      decays,count,count/rate/1.e6])
    put("tag_budget","case polarization analyzing efficiency background null_p vector_p n "
        "boundary coin power previous decay_fraction produced luminosity_ab_inv",plans)


def azimuth(t,window,width,angle_width,pt,order=320):
    # Synthetic rest-frame angle measurement. The ISR cut fraction here is fixed.
    E=91.237
    f=ls.Fold(np.array([E]), np.array([.05]),xcut=1-(70/E)**2,order=24)
    P,S,D,I=energy_weights(f.s,f.weight,*t.params[:2]).sum((0,1))
    low,high=window
    if width:
        # Resolve each Gaussian transition by subdividing at the selection edges.
        div=np.unique(np.r_[-1.,-t.a,t.a,1.,0.,-low,-high,low,high])
        q,w=roots_legendre(order)
        z=(q[None,:]+1)*np.diff(div)[:,None]/2+div[:-1,None]
        k=(np.diff(div)[:,None]/2*w).ravel()
        z=z.ravel()
        k*=ndtr((high-z)/width)-ndtr((low-z)/width)+ndtr((-low-z)/width)-ndtr((-high-z)/width)
    else:
        q,w=roots_legendre(order)
        z=low+(q+1)*(high-low)/2
        z=np.r_[-z,z]
        k=np.tile(w,2)*(high-low)/2
    p=photon(z)
    result=[]
    for field in (t.reference,t.alternate):
        y=field(z)
        # Rows must be aligned in *final helicity* before interference.
        l,r=y[0],y[1,:,::-1]
        s1,s2=p,p[:,::-1]
        def bilinear(u,v,a,b):
            return (P*u*v+S*(a*b.conj()).real
                    +.5*D*(v*a.real+u*b.real)+.5*I*(v*a.imag+u*b.imag)).sum(axis=1)
        diag=k@(bilinear(s1,s1,l,l)+bilinear(s2,s2,r,r))
        off=2*k@bilinear(s1,s2,l,r)
        assert abs(off)<diag
        result.append([diag,off/diag,.5+pt*np.exp(-2*angle_width**2)*off/diag/np.pi])
    return np.array(result)


def transverse(put):
    t=aperture(.89,LOCKED)
    tests=[]
    for pt,sz,sp in [(0.,.01,.03),(.48,0.,0.),(.48,.01,.03),(.48,.03,.1),
                     (.24,.01,.03),(.08,.01,.03)]:
        a,b=azimuth(t,(.4,.7),sz,sp,pt)
        x,y=a[2],b[2]
        trace=binary(x,y)
        tests.append([pt,sz,sp,a[0],b[0],a[1],b[1],x,y,*(trace or [0,0,0,0,0])])
    put("azimuth","pt_product z_width phi_width vector_pb other_pb vector_cos other_cos "
        "p0 p1 n boundary coin power previous",tests)
    rows=[]
    total=azimuth(t,(0.,.7),.01,.03,.48)[0,0]
    for i in range(7):
        for j in range(i+1,8):
            a,b=azimuth(t,(i/10,j/10),.01,.03,.48)
            x,y=a[2],b[2]
            trace=binary(x,y) if y>=x else binary(1-x,1-y)
            if trace:
                rows.append([i/10,j/10,a[0],a[1],b[1],x,y,trace[0],
                             total*trace[0]/a[0]])
    put("azimuth_cuts","low high rate vector_cos other_cos p0 p1 n expected_central",rows)


def produce(put):
    observation(put)
    transverse(put)

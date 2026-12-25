"""Continuous mass/width stress test for one fixed linear contrast.

This is a deterministic bound for the discretised response, not a sampling
calibration. Each rectangle is covered by a scan-shape, scale, exposure or
linear-gap inequality. The inequalities use ordinary double precision with
large tolerances and are not a directed-rounding interval proof.
"""
from dataclasses import dataclass
import numpy as np

from study import scan,M0,G0,ls,C0
from response import Kernel,energy_weights
from shared import Problem,prepare,design_test,raw_weights

U0=ls.pole((M0,G0))[0]**2
V0=U0*G0/M0


@dataclass
class Box:
    u0: float
    u1: float
    v0: float
    v1: float

    def split(self):
        u=(self.u0+self.u1)/2
        v=(self.v0+self.v1)/2
        if self.u1-self.u0>self.v1-self.v0:
            return Box(self.u0,u,self.v0,self.v1),Box(u,self.u1,self.v0,self.v1)
        return Box(self.u0,self.u1,self.v0,v),Box(self.u0,self.u1,v,self.v1)

    def den(self,s):
        """Tight interval for |s-u+iv|^2."""
        a=np.maximum(0.,np.maximum(self.u0-s,s-self.u1))
        b=np.maximum(s-self.u0,self.u1-s)
        return a*a+self.v0**2, b*b+self.v1**2


def run(p,c,shape=8.,score=8.,bounds=None,share=None):
    """Cover all four constraints, independent of the unknown strength r."""
    assert (p.M,p.G,p.opt.photon)==(M0,G0,1.)
    wr,coef=raw_weights(p,c)
    assert wr>0 and score>0
    *_,rows,_outside=design_test(p,c)
    rows=np.array(rows)
    if bounds is not None:
        rows[:,-4]+=min(entry[0] for entry in bounds)-rows[0,-4]
    if share is not None:
        # Test x² <= eta*r for x the norm of the J=1 part of R.
        eta,lam,bias=share
        assert 0 < eta < 1 and score==4. and bounds is not None
        rows[:,-4]-=bias
    e,W=scan()
    q,s=energy_weights(e.fold.s,e.fold.weight,M0,G0).sum(axis=1).T[:2]/1000
    Y=W@(e.y-q)
    norm=np.linalg.norm(Y)
    base=(W@s)@W*p.sd**2
    s_scan=e.fold.s
    num=C0*e.fold.weight*s_scan
    rescale=p.r+score*p.sd
    records=[]
    for j,b in enumerate(p.blocks):
        k=Kernel(b.name,p.opt)
        L=b.trans.transpose(0,2,1)@coef[b.name]
        L=L.reshape(2,len(k.s),-1)
        lower=np.minimum(L.min(axis=2),0.)
        upper=np.maximum(L.max(axis=2),0.)
        ph=[coef[b.name]@b.photon]
        if bounds is not None:
            extra=[entry[1][j] for entry in bounds]
            lower=np.min([item[0] for item in extra],axis=0)
            upper=np.max([item[1] for item in extra],axis=0)
            ph=[item[2] for item in extra]
        f=1.e3*C0*k.w/k.s
        chi=abs(k.s/(k.s-U0+1j*V0))
        power=f*chi**2
        records.append((b,k.s,f,chi,power,lower,upper,np.array(ph)))

    def assess(bx):
        denmin,denmax=bx.den(s_scan)
        low=(num/denmax).sum(axis=1)
        high=(num/denmin).sum(axis=1)
        centre=.5*(low+high)
        side=.5*(high-low)
        # Lower bound on the distance to the unknown ray in whitened space.
        ray=W@centre
        radius=np.linalg.norm(abs(W)@side)
        size=np.linalg.norm(ray)
        v=ray/size
        residual=np.linalg.norm(Y-v*(v@Y))
        bound=residual-norm*radius/max(size-radius,1.e-20)
        if share is None and bound>shape+.001:
            return ("shape",bound,0.,0.,0.,0.,0.)
        # The regression now measures F times the true residue norm.
        F=base@centre
        dF=abs(base)@side
        low,high=F-dF,F+dF
        if low<=0:
            return None
        rmax=rescale/low
        x=shift=0.
        if share is not None:
            # The scan can now interfere with a=<p,R>. Its possible
            # prediction moves by Re(conj(Z)*a) with |a| <= x.
            zmid=.5*complex(bx.u0+bx.u1,bx.v0+bx.v1)
            rad=.5*np.hypot(bx.u1-bx.u0,bx.v1-bx.v0)
            d=s_scan-zmid
            src=2*C0*e.fold.weight
            assert src.min()>=0
            Z=(src/d).sum(axis=1)
            err=(src*rad/(abs(d)*np.sqrt(denmin))).sum(axis=1)
            B=abs(base@Z)+abs(base)@err
            # F*r <= rhat+4*sd+B*sqrt(eta*r) is quadratic in sqrt(r).
            t=np.sqrt(eta)*B
            root=(t+np.sqrt(t*t+4*low*rescale))/(2*low)
            rmax=root**2
            x=np.sqrt(eta)*root
            bound-=(np.linalg.norm(W@Z)+np.linalg.norm(abs(W)@err))*x
            if bound>shape+.001:
                return ("shape",bound,low,high,0.,0.,0.,rmax,x,B)
            shift=(lam+wr*B)*x
        loss=np.full(2,wr*(1-low))
        linear=np.zeros(2)
        outside=[]
        constant=0.
        for j,(b,s,f,chi,w,l,h,ph) in enumerate(records):
            dmin,dmax=bx.den(s)
            # A positive rescaling of a polarised block just changes its
            # (already arbitrary) inverse exposure. Match the signal scale.
            centre=((bx.u0+bx.u1)/2,(bx.v0+bx.v1)/2)
            den=(s-centre[0])**2+centre[1]**2
            gain=w.sum()/(f*s*s/den).sum() if b.pol else 1.
            down=gain*f*s*s/dmax
            up=gain*f*s*s/dmin
            # For each quadrature point bound the unknown angular average
            # by the extrema of the (signed) weights including lost events.
            loss+=np.sum(h*np.maximum(0.,w-down).sum(1)+
                         (-l)*np.maximum(0.,up-w).sum(1),axis=1)
            # The angle-independent midpoint integrates to zero for p*R.
            # Complex ratio of the rescaled pole and the nominal pole,
            # minus unity. Enclose the numerator in a rectangle.
            dx=abs((gain-1)*(s-U0)+centre[0]-U0)+(bx.u1-bx.u0)/2
            dy=abs(gain*V0-centre[1])+(bx.v1-bx.v0)/2
            delta=chi*np.sqrt((dx*dx+dy*dy)/dmin)
            # With an allowed J=1 projection the midpoint cancellation
            # is unavailable. Use the full absolute weight envelope.
            amplitude=.5*(h-l) if share is None else np.maximum(h,-l)
            linear+=amplitude@(f*delta).sum(axis=1)
            if b.pol:
                _,N,dN,Q,_,limit,_=_outside[j-1]
                constant+=max((1-gain)*ph)
                extra=0.
                if share is not None:
                    # A sum of the two beam samples, both calibrated
                    # shifts, and the largest possible integrated interference.
                    extra=.005*limit*N+2*np.sqrt(gain*Q*2*up.sum())*x
                outside.append((limit*N-gain*Q-2*up.sum()*rmax-extra)/(limit*dN))
        # Separate Cauchy bounds over initial helicities. Photon norm 1/2 each.
        penalty=constant+max(0.,loss.max())*rmax+np.sqrt(2*rmax)*np.linalg.norm(linear)+shift
        corners=(rows[:,-4]-penalty)/rows[:,-3]
        lower=min([corners.min(),*outside])
        if lower>score+.001:
            result=("joint",lower,low,high,penalty,corners.min(),min(outside,default=0.))
            return result if share is None else (*result,rmax,x,B)
        return None

    start=Box(8080.,8470.,160.,310.)
    # Contains M in [90,92], G in [1.8,3.3] under the running-width convention.
    for M in (90.,92.):
        for G in (1.8,3.3):
            m,g=ls.pole((M,G))
            assert start.u0<=m*m<=start.u1 and start.v0<=m*g<=start.v1
    queue=[(start,0)]
    complete=[]
    while queue:
        bx,depth=queue.pop()
        result=assess(bx)
        if result:
            complete.append([bx.u0,bx.u1,bx.v0,bx.v1,depth,*result])
            continue
        if depth>=26:
            raise ArithmeticError(bx,share)
        queue.extend((child,depth+1) for child in bx.split())
    assert abs(sum((b-a)*(d-c) for a,b,c,d,*_ in complete)-390*150)<1.e-6
    return complete


def produce(put):
    p=Problem()
    c=prepare(p)[0]
    cells=run(p,c)
    put("cover","u0 u1 v0 v1 depth test bound Fmin Fmax penalty inside outside",cells)
    put("cover_stats","type boxes min_bound max_depth",
        [[name,len(rows),min(t[6] for t in rows),max(t[4] for t in rows)]
         for name in ("shape","joint") if (rows:=[t for t in cells if t[5]==name])])

"""Read-only verification of the reported separating inequalities.

Rebuilds the seven pole covers from frozen linear weights and public summaries.
Shares the input reader, covariance and ISR nodes. Does not import the search,
response matrices, step integrator or mass-cover algorithm. Verification is
numerical, for the declared finite quadrature, with no directed rounding.
"""
from itertools import product
from math import sqrt
import numpy as np
from numpy.linalg import norm
from scipy.special import roots_hermitenorm

from study import DATA,read,col,scan,rates,ls

M,G=91.18,2.475
U=M**2/(1+(G/M)**2)
V=U*G/M
C=4*np.pi/3*.1973269804**2*1e7/128.886**2


def split_tree(rows):
    """Recover exact dyadic endpoints from decimal output, test for holes."""
    branches=set()
    cells=[]
    for row in rows:
        d=int(row["depth"])
        cell=np.array([float(row[x]) for x in ("u0","u1","v0","v1")]).reshape(2,2)
        box=np.array([[8080.,8470.],[160.,310.]])
        path=""
        for _ in range(d):
            i=np.argmax(box[:,1]-box[:,0])
            mid=box[i].mean()
            which=int(cell[i].mean()>mid)
            box[i,1-which]=mid
            path+=str(which)
        assert np.max(abs(box-cell))<1.e-8
        assert path not in branches
        branches.add(path)
        cells.append(box.ravel())
    assert not any(p[:j] in branches for p in branches for j in range(len(p)))
    deepest=max(map(len,branches))
    assert sum(1<<(deepest-len(p)) for p in branches)==1<<deepest
    return cells


def nodes(d):
    """Rebuild s, C w / s and boost magnitudes from Part VI's ISR rule."""
    E=d.energies
    if d.pol:
        beams=E[0]+.05*roots_hermitenorm(5)[0]
        fold=ls.Fold(E,[.05],xcut=1-(70/E)**2)
        beam=np.repeat(beams,fold.s.size//5).reshape(fold.s.shape)
    else:
        fold=ls.Fold(E,xcut=.2775)
        beam=E[:,None]
    s=fold.s
    w=1000*C*fold.weight/s
    assert w.min()>=0
    return s,w,(beam**2-s)/(beam**2+s)


def angles(d,weights,o,beta):
    """Apply calibration to signed weights and invert every threshold."""
    z=d.edges
    prefix="sld" if d.pol else "lep"
    flip,blur=float(o[prefix+"_flip"]),float(o[prefix+"_width"])
    a=weights.reshape(d.y.shape)
    if d.pol and o["bg"]=="1":
        a=(1-d.bkg)*a+d.bkg*a.mean()
    a=flip*a[:,::-1]+(1-flip)*a
    if d.pol:
        P=d.pol+float(o["pol_shift"])*d.dpol
        a=(a.sum(0)[None,:]+np.array([P,-P])[:,None]*(a[0]-a[1]))[:,None,:]
    else:
        a=np.stack((a,a))
    if o["recoil"]=="0":
        beta=beta*0
    boundaries=[]
    probs=[]
    x,w=roots_hermitenorm(9) if blur else (np.array([0.]),np.array([1.]))
    # Work directly with the observer's weights at each edge. Pad with
    # zeros for unobserved angles before differencing.
    jumps=np.diff(np.pad(a,((0,0),(0,0),(1,1))),axis=2)
    for side in ((1,) if d.pol else (1,-1)):
        boost=side*beta[:,:,None]
        for u,t in zip(x,w/sum(w)):
            y=np.where(abs(z)==1,z,np.clip(z-blur*u,-1.,1.))
            if d.pol:
                edge=y*np.sqrt(1-boost**2)/np.sqrt(1-boost**2*y**2)
            else:
                edge=(y-boost)/(1-y*boost)
            boundaries.append(edge)
            probs.append(t if d.pol else .5*t)
    return a,jumps,np.array(boundaries),np.array(probs)


def floor(blocks,op,wr):
    """Group jumps by their true direction, then integrate the four squares."""
    edges=[np.array([-1.,1.])]
    changes=[np.zeros((2,2,4))]
    ranges={}
    for name,(d,s,f,beta,coef,_) in blocks.items():
        k,jump,z,prob=angles(d,coef,op,beta)
        a=s/(s-U+1j*V)
        F=np.stack((f,f*abs(a)**2,f*a.real,-f*a.imag),axis=2)
        df=np.einsum("j,hei,enc->jenihc",prob,jump,F,optimize=True)
        edges.append(z.ravel())
        changes.append(df.reshape(-1,2,4))
        # After summation over both final states for each initial state,
        # the photon density is 3(1+z²)/16.
        pure=(3*z+z**3)/16
        ph=np.einsum("j,jeni,en,hei->",prob,np.diff(pure,axis=-1),f,k,optimize=True)
        ranges[name]=(np.minimum(0,k.min(2)),np.maximum(0,k.max(2)),ph)
    mesh,ix=np.unique(np.concatenate(edges),return_inverse=True)
    J=np.concatenate(changes)
    total=0.
    const=[]
    mid=(mesh[1:]+mesh[:-1])/2
    length=np.diff(mesh)
    assert length.min()>0 and abs(length.sum()-2)<1.e-12
    for h in range(2):
        Q,H,B,D=[np.cumsum(np.bincount(ix,weights=J[:,h,j]))[:-1] for j in range(4)]
        H+=wr
        assert min(H)>0
        for t in (1,-1):
            # Stable midpoint formula for the integral of a quadratic.
            mu=(3/32)*length*((1+t*mid)**2+length**2/12)
            assert abs(mu.sum()-.25)<1.e-11
            total+=mu@Q
            for r in (B,D):
                # Schur complement after removing the constant component.
                a=mu/H
                total-=(a@(r*r))-(a@r)**2/a.sum()
                const.append((a@r)/a.sum())
    return total,ranges,norm(const)


def limits(s,f,box):
    a,b,c,d=box
    dx=np.maximum(abs(s-a),abs(s-b))
    dy=np.where((s>a)&(s<b),0,np.minimum(abs(s-a),abs(s-b)))
    den=dy**2+c*c
    return (f*s**2/(dx**2+d*d)).sum(1),(f*s**2/den).sum(1),np.sqrt(den)


def verify(folder,name,plan,t,hardware=False,blind=False,share=0.):
    data=read(name,folder)
    items=[r for r in read("linear",folder) if r["case"]==plan]
    e,W=scan()
    s=e.fold.s
    f=C*e.fold.weight/s
    assert f.min()>=0
    Y=W@(e.y-f.sum(1))
    S=W@((f*s**2/((s-U)**2+V*V)).sum(1))
    sd=1/norm(S)
    hat=(S@Y)*sd**2
    reg=next(r for r in read("common",folder) if r["case"]==plan)
    wr=float(reg["wr"])
    assert wr>0 and abs(float(reg["r0"])-hat)<1.e-11
    projected=sd**2*(S@W)
    scan_rows=[r for r in read("scan_weights",folder) if r["case"]==plan]
    assert np.max(abs(col(scan_rows,"coefficient")-wr*projected))<1.e-9
    blocks={}
    totals={}
    allowance=0.
    for source in ("lep","9495","9798"):
        part=[r for r in items if r["source"]==source]
        if not part:
            continue
        d=rates(source)
        k=col(part,"coefficient")
        y=d.y.ravel().copy()
        err=d.sd.ravel()
        if d.pol:
            err=np.hypot(err,.15 if source=="9495" else .7)
        assert np.max(abs(err-col(part,"sd")))<1.e-9
        blocks[source]=(d,*nodes(d),k,err)
        if not d.pol:
            if plan!="baseline":
                active=np.tile([False]+8*[True]+[False],8)
                active[10]=True
                assert np.all(k[~active]==0.)
            if blind:
                y[10]=d.theory.ravel()[10]
                assert abs(y[10]-.1064)<1.e-12
            allowance+=.03*sum(abs(k*y))
            offset=wr*hat+k@y
            v=k*err
            variance=(wr*sd)**2+.98*(v@v)+.02*abs(v).sum()**2
        else:
            active=np.ones(len(y),bool)
            if plan!="baseline":
                active=np.tile(abs((d.edges[1:]+d.edges[:-1])/2)<.7,2)
            assert np.all(k[~active]==0.)
            top=1.6 if source=="9495" else (.32 if plan=="baseline" else .45)
            allowance+=.005*top*sum(abs(k*y))
            totals[source]=[top,y[active].sum(),norm(err[active]),k@y,norm(k*err)]
    allops=read("hardware",folder)
    results=[floor(blocks,o,wr) for o in (allops if hardware else allops[:1])]
    start=min(x[0] for x in results)-offset
    if not blind and not share:
        reference=(min(col(allops,"gap_at_zero")) if hardware else float(reg["gap_at_zero"]))
        assert abs(start-reference)<1.e-8,(start,reference)
    if share:
        reference=[line for line in read("share_weights",folder) if line["plan"]==plan]
        assert len(reference)==len(results)==9
        for (D0,_,mu),o in zip(results,reference):
            assert abs(D0-offset-float(o["gap"]))<1.e-8
            assert abs(mu-float(o["lambda_norm"]))<1.e-8
            assert abs(allowance-float(o["bias"]))<1.e-9
        start-=allowance
    records=[]
    for src,(d,s1,f1,_,_,_) in blocks.items():
        loose=[r[src] for _,r,_ in results]
        low,high,ph=zip(*loose)
        k0=np.min(low,axis=0)
        k1=np.max(high,axis=0)
        prop=s1/(s1-U+1j*V)
        power=(f1*abs(prop)**2).sum(1)
        records.append((src,s1,f1,k0,k1,ph,prop,power))
    corners=[]
    for ls0 in product((0,1),repeat=len(totals)):
        D=start
        vs=variance
        for take,(l,_,_,v,w) in zip(ls0,totals.values()):
            if take:
                D-=l*v
                vs+=(l*w)**2
        corners.append((D,sqrt(vs)))
    checks=[]
    for box,row in zip(split_tree(data),data):
        L,H,minabs=limits(s,f,box)
        B=W@((L+H)/2)
        radius=norm(abs(W)@((H-L)/2))
        shift=movement=0.
        if share:
            # Test a cap on the spin fraction. Form an enclosure of the
            # complex interference, then verify the saved quadratic root.
            x1,x2,y1,y2=box
            z=s-(x1+x2)/2-.5j*(y1+y2)
            ch=s/z
            amp=2*(f*ch).sum(1)
            error=(f*abs(ch)/minabs).sum(1)*abs(complex(x2-x1,y2-y1))
            K=abs(projected@amp)+abs(projected)@error
            low=np.where(projected>=0,L,H)@projected
            assert low>0 and abs(low-float(row["Fmin"]))<1.e-9
            # x²=share*r, and low*r-K*x=hat+t*sd.
            a=low/share
            x=(K+sqrt(K*K+4*a*(hat+t*sd)))/(2*a)
            rmax=x*x/share
            assert abs(K-float(row["B"]))<1.e-9
            assert abs(rmax-float(row["r_max"]))<1.e-8
            assert abs(x-float(row["x_max"]))<1.e-9
            movement=x*(norm(W@amp)+norm(abs(W)@error))
            shift=x*(max(u[2] for u in results)+wr*K)
        if row["test"]=="shape":
            assert norm(B)>radius
            got=norm(Y-(B@Y)/(B@B)*B)-norm(Y)*radius/(norm(B)-radius)
            got-=movement
            assert got>8
        else:
            assert row["test"]=="joint"
            lower=np.where(projected>=0,L,H)@projected
            assert lower>0 and abs(lower-float(row["Fmin"]))<1.e-9
            if not share:
                rmax=(hat+t*sd)/lower
            loss=wr*(1-lower)*np.ones(2)
            change=np.zeros(2)
            base=0.
            outside=[]
            q0,q1,v0,v1=box
            for src,z,w,lo,hi,ph,prop,power in records:
                bot,top,den=limits(z,w,box)
                gain=1.
                if src in totals:
                    gain=power.sum()/(w*z**2/((z-(q0+q1)/2)**2+((v0+v1)/2)**2)).sum()
                    base+=max((1-gain)*v for v in ph)
                    l,N,dN,_,_=totals[src]
                    out=(N-2*gain*(w.sum()+top.sum()*rmax)/l)/dN
                    if share:
                        out-=(.005*N+4*gain*sqrt(w.sum()*top.sum())*x/l)/dN
                    outside.append(out)
                # Upper bounds per quadrature point, before summing over s.
                A=np.maximum(abs(z-q0),abs(z-q1))**2+v1**2
                scale=w*z**2*gain
                loss+=hi@np.maximum(0,w*abs(prop)**2-scale/A).sum(1)
                loss-=lo@np.maximum(0,scale/den**2-w*abs(prop)**2).sum(1)
                corners_abs=np.maximum.reduce([abs(gain*(z-U+1j*V)-(z-x+1j*y))
                                               for x,y in product(box[:2],box[2:])])
                size=(.5*(hi-lo) if not share else np.max(np.stack((hi,-lo)),axis=0))
                change+=size@(w*abs(prop)*corners_abs/den).sum(1)
            penalty=base+rmax*max(0.,*loss)+sqrt(2*rmax)*norm(change)+shift
            got=min([(D-penalty)/noise for D,noise in corners]+outside)
            assert got>t,(name,got,t)
        checks.append(abs(got-float(row["bound"])))
    assert max(checks)<1.e-7,(name,max(checks))
    return len(data),max(checks)


def run(folder=DATA):
    if not __debug__:
        raise RuntimeError("Run with assertions enabled.")
    cases=[("cover","baseline",8.),("fewer_cover","one_no_SLD",4.),
           ("one_cover","one_more",5.5),("hardware_cover","one_more",5.,True),
           ("flag_cover","one_more",6.35,True,True),
           ("share_139","one_more",4.,True,False,.0002),
           ("share_162","baseline",4.,True,False,.0015)]
    count=0
    for args in cases:
        n,err=verify(folder,*args)
        count+=n
        print(f"{args[0]}   {n:4d} boxes   max |difference| {err:.3g}",flush=True)
    print(count,"boxes independently checked.")


if __name__=="__main__":
    run()

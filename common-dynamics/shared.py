"""All angular waves with a common energy dependence.

A coarse angular mesh only proposes a linear contrast. Its floor is
recomputed on the complete step partition of the discrete transfer, with
no expansion cutoff and no constant-amplitude assumption inside a step.
The result is conditional on the energy and detector quadrature.
"""
from dataclasses import dataclass,replace
from functools import lru_cache
import numpy as np
from scipy.special import roots_hermitenorm
from scipy.linalg import block_diag

from study import rates,scan,M0,G0,BEAM,SIGN,chirality,ls
from response import NOM,Kernel,observed_edges,energy_weights
from fit import polar_data, A, whitener


def measure(z,t):
    """Integral from -1 of the single-helicity photon density."""
    return ((1+z)**3 if t==1 else 8-(1-z)**3)/32


def regression(M,G,photon):
    e,W=scan()
    Q,S,_,_=energy_weights(e.fold.s,e.fold.weight,M,G,photon).sum(1).T/1000
    t=W@S
    v=W@(e.y-Q)
    r=t@v/(t@t)
    sd=1/np.linalg.norm(t)
    return r,sd,np.linalg.norm(v-r*t)**2


@dataclass
class Block:
    name: str
    offset: int
    n: int
    power: np.ndarray
    edge: np.ndarray
    jump: np.ndarray
    prev: np.ndarray
    nxt: np.ndarray
    limit: float
    target: np.ndarray
    observation: np.ndarray
    err: np.ndarray
    trans: np.ndarray
    pol: float
    photon: np.ndarray


def make_block(name,M,G,opt=NOM,offset=0,hermite=9,central=False):
    k=Kernel(name,opt,degree=2,hermite=hermite)
    d=k.d
    n=d.y.size
    strength=k.amplitudes(M,G)
    width=opt.sld_width if k.thrust else opt.lep_width
    flip=opt.sld_flip if k.thrust else opt.lep_flip
    t,w=roots_hermitenorm(hermite) if width else (np.array([0.]),np.array([1.]))
    w=w/sum(w)
    m=d.y.shape[1]
    # Every edge creates a negative jump for the ending bin and a positive
    # jump for the starting bin. -1 denotes the unrecorded outside region.
    prev=np.arange(-1,m)
    nxt=np.arange(m+1)
    nxt[-1]=-1
    z=[]
    steps=[]
    before=[]
    after=[]
    for i in range(len(d.energies)):
        for sign in ((1,) if k.thrust else (1,-1)):
            for x,a in zip(t,w):
                edges=np.clip(d.edges-width*x,-1,1)
                edges[d.edges==-1]=-1
                edges[d.edges==1]=1
                b=observed_edges(edges,sign*k.beta[i,:,None],k.thrust,name=="aleph")
                z.append(b.ravel())
                # All transfer variables here are in cross section units.
                change=a*(1 if k.thrust else .5)*strength[i,:,1:]
                steps.append(np.repeat(change,m+1,axis=0))
                before.append(np.tile(np.where(prev<0,-1,prev+m*i),len(b)))
                after.append(np.tile(np.where(nxt<0,-1,nxt+m*i),len(b)))
    z,steps,prev,nxt=map(np.concatenate,(z,steps,before,after))
    steps[:,1:]*=.5
    F=np.eye(m)*(1-flip)+np.eye(m)[::-1]*flip
    tot=k.photons().sum(2)
    if k.thrust:
        keep,y,err=polar_data(d,replace(A,central=central))
        valid=np.tile(keep,2)
        # Only a common scale per run. A detector background redistributes
        # selected events uniformly over the published two-beam panel.
        p=np.block([[F,np.zeros_like(F)],[np.zeros_like(F),F]])
        p=(1-k.bg)*p+k.bg*np.ones_like(p)/n
        transform=np.stack([p@np.vstack([(1+h*k.P)*np.eye(m),(1-h*k.P)*np.eye(m)])
                            for h in (1,-1)])
        photon=(1-k.bg)*np.tile(tot, (2,1))+k.bg*np.mean(tot)
        limit=1.6 if name=="9495" else (.45 if central else .32)
        from fit import grouped,response_sum
        coeff=grouped(1,chirality(.14/ls.GAMMA_TERM,.15,.14))
        rate=response_sum(k.moments(M,G),coeff,k,A)
        y=rate
        target=y.ravel()
        error=err.ravel()
        if central:
            transform[:,~valid]=0.
            target=target*valid
            photon=photon*keep
    else:
        transform=np.stack([np.kron(np.eye(len(d.energies)),F)]*2)
        photon=tot
        limit=1.
        if d.theory is None:
            from fit import grouped,response_sum
            c=grouped(1,chirality(.14/ls.GAMMA_TERM,.15,.14))
            target=response_sum(k.moments(M,G),c,k,A).ravel()
        else:
            target=d.theory.ravel()
        error=d.sd.ravel()
    return Block(name,offset,n,strength,z,steps,prev,nxt,limit,
                 target,d.y.ravel(),error,transform,k.P,photon.ravel())


class Problem:
    def __init__(self, M=M0,G=G0,opt=NOM,pol=("9495","9798"),
                 central=False,hermite=9,drop=0,merge=False,high="lep",restore=None):
        self.M=M
        self.G=G
        self.opt=opt
        self.r,self.sd,self.orth=regression(M,G,opt.photon)
        blocks=[]
        pos=0
        for nm in (high,*pol):
            b=make_block(nm,M,G,opt,pos,hermite,central)
            blocks.append(b)
            pos+=b.n
        self.blocks=blocks
        self.pos=pos
        self.drop=drop
        self.merge=merge
        # Raw linear coefficients are in inverse pb. Whiten in the search,
        # using the published diagonal errors. Project SLD against its benchmark
        # direction so its unknown common scale cancels.
        mats=[]
        delta=[]
        for b in blocks:
            if b.pol:
                unit=b.target/b.err
                unit=unit/np.linalg.norm(unit)
                mat=(np.eye(b.n)-np.outer(unit,unit))/(b.err[:,None]*b.limit)
                if merge:
                    # Only contrasts of the sum of opposite settings survive.
                    count=b.n//2
                    e=np.hypot(b.err[:count],b.err[count:])
                    t=(b.target[:count]+b.target[count:])/e
                    t/=np.linalg.norm(t)
                    c=(np.eye(count)-np.outer(t,t))/(e[:,None]*b.limit)
                    mat=np.block([[c,np.zeros_like(c)],[c,np.zeros_like(c)]])
                delta.append(b.photon)
            else:
                mat=np.diag(1/b.err)
                if drop:
                    omitted=np.tile(np.minimum(np.arange(10),np.arange(9,-1,-1))<drop,b.n//10)
                    if restore is not None:
                        assert omitted[restore]
                        omitted[restore]=False
                    mat[omitted,:]=0.
                delta.append(b.photon-b.target)
            mats.append(mat)
        self.W=block_diag(np.array([[1/self.sd]]),*mats)
        self.anchor=.14/ls.GAMMA_TERM
        self.offset=self.W.T@np.r_[-self.anchor,np.concatenate(delta)]

    def rows(self,N=80):
        # Trial functions use cell averages weighted by each helicity's |p|².
        # Compute collapsed matrices without sampling the discontinuous kernel.
        z=np.linspace(-1,1,N+1)
        m=np.zeros((3,4,N,self.pos+1))
        m[0,:,:,0]=1.
        q=np.array([np.diff(measure(z,t)) for t in SIGN])
        for b in self.blocks:
            pos=np.searchsorted(z,b.edge,side="right")-1
            pos=np.clip(pos,0,N-1)
            n=b.trans.shape[-1]
            for sign in (1,-1):
                start=(measure(b.edge,sign)-measure(z[pos],sign))/np.diff(measure(z,sign))[pos]
                vals=[]
                for direction in (b.nxt,b.prev):
                    ix=(pos*(n+1)+direction+1)
                    def collapse(v):
                        return np.bincount(ix,weights=v,minlength=N*(n+1)).reshape(N,n+1)[:,1:]
                    vals.append(np.array([np.cumsum(collapse(f),axis=0)-collapse(f*start)
                                          for f in b.jump.T]))
                a=vals[0]-vals[1]
                for h in np.where(SIGN==sign)[0]:
                    left=1+b.offset
                    m[:,h,:,left:left+b.n]=a@b.trans[h//2].T
        return m@self.W,q

    def exact(self,c,return_profile=False):
        """Integrate the supporting plane with every raw jump retained."""
        w=self.W@c
        raw=[]
        shifts=[]
        for b in self.blocks:
            w0=w[1+b.offset:1+b.offset+b.n]
            dual=np.c_[b.trans[0].T@w0,b.trans[1].T@w0]
            dual=np.vstack((dual,np.zeros(2)))
            weight=dual[b.nxt]-dual[b.prev]
            raw.append(b.edge)
            shifts.append(weight[:,:,None]*b.jump[:,None,:])
        raw.append(np.array([-1.,1.]))
        shifts.append(np.zeros((2,2,3)))
        edge,idx=np.unique(np.concatenate(raw),return_inverse=True)
        sh=np.concatenate(shifts)
        assert abs(edge[0]+1)<1.e-12 and abs(edge[-1]-1)<1.e-12
        H=np.array([[np.cumsum(np.bincount(idx,weights=v))[:-1] for v in h.T]
                    for h in sh.transpose(1,0,2)])
        H[:,0]+=w[0]
        amin=H[:,0].min()
        if amin<=0:
            return amin, -np.inf, len(edge)-1
        ans=c@self.offset
        detail=[]
        for j in range(4):
            q=np.diff(measure(edge,SIGN[j]))
            a,b,d=H[j//2]
            g=b+1j*d
            avg=(g*(q/a)).sum()/(q/a).sum()
            x=-(g-avg)/a
            assert abs(q@x)<1.e-8
            ans-=np.sum(q*abs(g-avg)**2/a)
            if return_profile:
                detail.append((q,x,avg))
        if return_profile:
            return amin,ans,edge,detail
        return amin,ans,len(edge)-1

    def contrast(self,c,cap=.02):
        w=self.W@c
        # Accounting for SLD uses an upper bound for each inverse exposure.
        # A signed LEP contrast uses |w| in the correlation envelope.
        b=self.blocks[0]
        v=b.err*w[1:1+b.n]
        sq=(1-cap)*np.sum(v**2)+cap*np.sum(abs(v))**2+(w[0]*self.sd)**2
        for d in self.blocks[1:]:
            t=w[1+d.offset:1+d.offset+d.n]
            assert abs(t@d.target)<1.e-6
            sq+=np.sum((t*d.err*d.limit)**2)
        return w,np.sqrt(sq)


def optimum(problem,N=80,verbose=False):
    mat,q=problem.rows(N)
    M=mat.reshape(-1,mat.shape[-1])
    def evaluate(c,full=False):
        a,b,d=(M@c).reshape(3,4,N)
        if np.min(a)<=0:
            return -np.inf
        v=q/a
        norm=v.sum(1,keepdims=True)
        x,y=[((v*r).sum(1,keepdims=True)/norm-r)/a for r in (b,d)]
        score=c@problem.offset-(q*a*(x*x+y*y)).sum()
        value=score-c@c/2
        if not full:
            return value
        grad=problem.offset-c+(q*np.array([x*x+y*y,2*x,2*y])).reshape(-1)@M
        hess=np.eye(len(c))
        for B,X in ((mat[1],x),(mat[2],y)):
            f=B+mat[0]*X[:,:,None]
            f-=((f*v[:,:,None]).sum(1)/norm)[:,None,:]
            J=(f*np.sqrt(2*v[:,:,None])).reshape(-1,len(c))
            hess+=J.T@J
        return value,grad,hess,score
    c=np.zeros(mat.shape[-1])
    c[0]=.1
    for it in range(100):
        f,g,h,s=evaluate(c,True)
        step=np.linalg.solve(h,g)
        if verbose and it%5==0:
            print(it,f,np.linalg.norm(g),g@step,flush=True)
        if g@step<1.e-13:
            break
        fac=1.
        while evaluate(c+fac*step)<f+.01*fac*(g@step):
            fac*=.5
            if fac<1.e-12:
                break
        if fac<1.e-12:
            break
        c+=fac*step
    return c/np.linalg.norm(c),s/np.linalg.norm(c),it


def evaluate_contrast(prob,c):
    # Preserve a valid floor even if the proposal missed a narrow trough.
    # An added positive scan weight shifts A uniformly for both beams.
    amin,score,steps=prob.exact(c)
    shift=max(0.,(1.e-4-amin)*prob.sd)
    if shift:
        c=c.copy()
        c[0]+=shift
        amin,score,steps=prob.exact(c)
    assert amin>0
    _,err=prob.contrast(c)
    _,diag=prob.contrast(c,0.)
    return c, [steps,amin,shift,score,diag,err,score/diag,score/err]


def raw_weights(prob,c):
    w=prob.W@c
    return w[0],{b.name:w[1+b.offset:1+b.offset+b.n] for b in prob.blocks}


def design_test(prob,c):
    """One predetermined contrast, evaluated on data with arbitrary exposures.

    If exposure factors fall outside the box, use total-yield inequalities.
    Inside, it suffices to check the corners of that box. Null subregions
    need only pass their own one-sided test. There is no addition of scores.
    """
    from itertools import product
    (wr,coeff)=raw_weights(prob,c)
    amin,floor,steps=prob.exact(c)
    assert amin>0
    delta=floor+wr*(prob.anchor-prob.r)
    high=prob.blocks[0]
    k=coeff[high.name]
    delta+=k@(high.target-high.observation)
    v=k*high.err
    var=(wr*prob.sd)**2+.98*(v@v)+.02*sum(abs(v))**2
    diag=(wr*prob.sd)**2+v@v
    boxes=[]
    outside=[]
    for d in prob.blocks[1:]:
        e=coeff[d.name]
        active=(d.target!=0)
        n=d.observation[active].sum()
        dn=np.linalg.norm(d.err[active])
        max_l=d.limit
        q,s=2*d.power.sum((0,1))[:2]
        # The scan projection and each total must pass separately under
        # the max rule of §26. Sum their absolute allowances as in §29.
        outer=(max_l*n-q-s*prob.r)/(max_l*dn+s*prob.sd)
        outside.append([d.name,n,dn,q,s,max_l,outer])
        boxes.append([(0.,0.,0.),(max_l,max_l*(e@d.observation),
                                 np.sum((max_l*e*d.err)**2))])
    rows=[]
    for case in product(*boxes):
        gap=delta-sum(x[1] for x in case)
        er=np.sqrt(var+sum(x[2] for x in case))
        erd=np.sqrt(diag+sum(x[2] for x in case))
        rows.append([*(x[0] for x in case),gap,er,gap/erd,gap/er])
    value=min([z[-1] for z in rows+outside])
    return amin,steps,floor,delta,value,rows,outside



def scenarios():
    yield "baseline",{}
    yield "without_SLD",dict(pol=())
    yield "early",dict(pol=("9495",))
    yield "late",dict(pol=("9798",))
    yield "sum_beams",dict(merge=True)
    yield "central_SLD",dict(central=True)
    yield "central_both",dict(central=True,drop=1)
    yield "one_more",dict(central=True,drop=1,restore=10)
    yield "one_no_SLD",dict(central=True,drop=1,restore=10,pol=())
    yield "DELPHI",dict(high="delphi")
    yield "ALEPH",dict(high="aleph")
    yield "hermite_17",dict(hermite=17)
    for lab,opt in [
        ("refine",replace(NOM,order=28)),
        ("recoil_off",replace(NOM,recoil=False)),
        ("smear",replace(NOM,lep_width=.01,sld_width=.02)),
        ("flip",replace(NOM,lep_flip=.01,sld_flip=.01)),
        ("no_bg",replace(NOM,sld_bg=False)),
        ("spread_off",replace(NOM,sld_spread=0.)),
        ("photon_98",replace(NOM,photon=.98)),
        ("photon_95",replace(NOM,photon=.95)),
        ("photon_102",replace(NOM,photon=1.02)),
        ("combined",replace(NOM,photon=.98,lep_width=.03,lep_flip=.01,
                            sld_width=.02,sld_flip=.01))]:
        yield lab,dict(opt=opt)
    for s,lab in ((1,"plus"),(-1,"minus")):
        yield "pol_"+lab,dict(opt=replace(NOM,pol_shifts=s))
        yield "energy_"+lab,dict(opt=replace(NOM,energy_shift=s*.03))
        for v,key in ((.04,"M"),(.06,"G")):
            yield key+"_"+lab,{key:(M0 if key=="M" else G0)+s*v}


def prepare(prob,N=80):
    c,rough,_=optimum(prob,N)
    c,results=evaluate_contrast(prob,c)
    return c,rough,results


def produce(put):
    totals=[]
    weights=[]
    vertex=[]
    outer=[]
    scales=[]
    search=[]
    for lab,params in scenarios():
        p=Problem(**params)
        c,rough,results=prepare(p)
        amin,n,f,d,v,rows,out=design_test(p,c)
        wr,w=raw_weights(p,c)
        totals.append([lab,p.M,p.G,p.r,p.sd,p.orth,wr,n,amin,results[2],rough,
                       f,d,min(t[-2] for t in rows),v])
        if lab in ("baseline","without_SLD","sum_beams","DELPHI","one_more","one_no_SLD"):
            for b in p.blocks:
                for j,(x,y,a,k) in enumerate(zip(b.observation,b.err,b.target,w[b.name])):
                    weights.append([lab,b.name,j+1,x,y,a,k])
            for row in rows:
                padded=([0.,0.] if not p.blocks[1:] else row[:2])
                vertex.append([lab,*padded,*row[-4:]])
            outer.extend([lab,*t] for t in out)
            e,W=scan()
            Q,S,*_=energy_weights(e.fold.s,e.fold.weight,p.M,p.G,p.opt.photon).sum(1).T/1000
            a=wr*((W@S)@W)*p.sd**2
            assert abs(a@(e.y-Q)-wr*p.r)<1.e-8
            scales.extend([lab,j+1,*v] for j,v in enumerate(zip(e.y,Q,S,a)))
        if lab=="baseline":
            for cells in (24,40,60,80,120,160):
                cc,u,j=prepare(p,cells)
                search.append([cells,u,j[3],j[1],j[2],design_test(p,cc)[4]])
    put("common","case M G r0 error scan_cost wr segments min_A added coarse "
        "template_floor gap_at_zero diagonal_box_min gap_min",totals)
    put("linear","case source index data sd target coefficient",weights)
    put("scan_weights","case index data photon signal coefficient",scales)
    put("corners","case early late gap se diagonal capped",vertex)
    put("outside","case source n dn Q S limit gap",outer)
    put("mesh","cells coarse template_floor min_A added gap",search)

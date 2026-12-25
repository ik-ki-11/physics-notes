"""Lower limits on the J=1 fraction of the *pole numerator*.

Works in the same coherent common-pole family. A nonzero J=1 amplitude
interferes in the scan as well as in the angular distributions. This is
not a bound on a fraction of the event count or on a branching ratio.
"""
import numpy as np
from shared import Problem,raw_weights,prepare
from instrument import constants,detectors
from addition import inspect
import envelope


def settings(full):
    kw={} if full else dict(central=True,drop=1,restore=10)
    p=Problem(**kw)
    c=prepare(p)[0]
    _,w=raw_weights(p,c)
    bias=sum((.005 if b.pol else .03)*b.limit*(abs(w[b.name])@abs(b.observation))
             for b in p.blocks)
    details=[]
    bounds=[]
    for name,opt in detectors():
        d=Problem(**kw,opt=opt)
        # Freezing the contrast changes the block matrix and its offset.
        delta,_,bh=constants(d,p,c)
        bounds.append((delta,bh))
        amin,_,_,profile=d.exact(c,True)
        lam=np.array([avg for q,x,avg in profile])
        details.append([name,delta,amin,np.linalg.norm(lam),bias,
                        *np.column_stack((lam.real,lam.imag)).ravel()])
    return p,c,bounds,max(q[3] for q in details),bias,details


def test(opt,eta):
    p,c,bounds,cap,bias,_=opt
    return envelope.run(p,c,8.,4.,bounds,share=(eta,cap,bias))


def produce(put):
    weights=[]
    vectors=[]
    summary=[]
    for full,eta,plan in [(False,.0002,"one_more"),(True,.0015,"baseline")]:
        opt=settings(full)
        p,c,bounds,cap,bias,details=opt
        num=162 if full else 139
        v=inspect(p,c,True,full=full)
        assert v[0]==num and v[1]<8 and v[-4]<4.
        vectors.append([plan,*v])
        weights.extend([plan,*r] for r in details)
        area=test(opt,eta)
        put("share_"+str(num),"u0 u1 v0 v1 depth test bound Fmin Fmax penalty "
            "inside outside r_max x_max B",area)
        shape=[r for r in area if r[5]=="shape"]
        joint=[r for r in area if r[5]=="joint"]
        summary.append([plan,num,eta,cap,bias,len(shape),min(r[6] for r in shape),
                        len(joint),min(r[6] for r in joint)])
    put("share_weights","plan case gap min_A lambda_norm bias "
        "LL_re LL_im LR_re LR_im RL_re RL_im RR_re RR_im",weights)
    put("share_vector","plan n scan_norm r_pull LEP_max early_max late_max early_total "
        "late_total unpol early late projection T chi2 inverse_early inverse_late",vectors)
    put("share_bounds","plan n excluded_share lambda_cap bias shape_boxes "
        "min_shape joint_boxes min_joint",summary)


if __name__=="__main__":
    def show(label,header,rows):
        if len(rows)<4:
            print(label,header)
            for row in rows:
                print(*row)
    produce(show)

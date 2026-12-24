"""Radiation-dominated standing waves, matched to the same initial displacement.

This is a variation about a hot, spatially flat background. It is not the
static-past scattering problem and is not itself a Boltzmann calculation.
The isotropic and axial branches have identical homogeneous responses at
first order. Their difference at the next order isolates the shape response.
"""
import numpy as np
from scipy.integrate import solve_ivp
from scipy.special import loggamma
from common import H_EV,h,WD,WB,WPHOTON,INV_MPC_EV,MPL_EV,save,dump

# Constant relativistic content. Keep the standard massive neutrino in the
# relativistic limit here. The Boltzmann calculation treats its transition.
WR=WPHOTON*(1+(7/8)*(4/11)**(4/3)*3.044)
OR=WR/h**2
HR=H_EV*np.sqrt(OR)
AEQ=WR/(WB+WD)
FNU=1-WPHOTON/WR
MASSES=(1e-27,1e-26,1e-25,1e-24,1e-23,1e-22,1e-21,1e-20,1e-19)
BETAS=(0.,.01,.03,.1,.2,.3,.4,.5,.6,.7,.8,.9,1.,1.2,1.5,1.8,
       2.,2.5,3.,4.,5.,6.,8.,10.,12.,16.,20.,25.,32.)


def am(m):
    return np.sqrt(HR/m)


def action(beta):
    """Limit (v'^2 + (x^2+beta^2) v^2)/(2 sqrt(x^2+beta^2))."""
    return np.exp(np.log(np.pi/2)-np.pi*beta**2/4
                  -2*loggamma(.75+.25j*beta**2).real)


def input_amplitude(m,beta,f=1.):
    """First-order amplitude squared in units of the reduced Planck scale."""
    return 3*f*WD/WR*am(m)/action(beta)


def variation(beta,cuts=(16.,24.,32.,48.),rtol=3.e-11,free=0.):
    """Solve the leading background, the sourced shape and its variation.

    st=(v,v',B,x^2 B',Z,Z'). Return action, response and shape estimate at each cut.
    With free streaming, column 3 is the instantaneous B, not a late limit.
    The derivative of the final action is measured at fixed initial amplitude.
    """
    b2=beta*beta
    def rhs(x,st):
        v,p,b,t,z,g=st
        w2=x*x+b2
        return [p,-w2*v,t/x**2 if x else 0.,(2/3)*b2*v*v-1.6*free*b,g,-w2*z+2*b2*b*v]
    sol=solve_ivp(rhs,[0.,max(cuts)],[0.,1.,0.,0.,0.,0.],t_eval=cuts,
                  method='DOP853',rtol=rtol,atol=rtol*np.array([.01,.01,1e-11,1e-11,1e-14,1e-14]))
    if not sol.success:
        raise ArithmeticError(sol.message)
    x=sol.t
    v,p,b,t,z,g=sol.y
    w=np.sqrt(x*x+b2)
    def scaled(v,p):
        return np.sqrt(w)*v,(p+x*v/(2*w*w))/np.sqrt(w)
    y,dy=scaled(v,p)
    a,da=scaled(z,g)
    r=(3*x*x-2*b2)/(4*w**6)
    V=2*b2*b/w**2
    I=((1+r)*y*y+dy*dy)/2
    J=(1+r)*y*a+dy*da-V*(y*y-I)/2
    tail=np.arcsinh(beta/x)/beta if beta else 1/x
    B=b if free else b+t/x+2/3*b2*action(beta)*tail
    return np.stack([x,I,J,B,y,dy,a,da,b,t],axis=-1)


def shape_bounds(beta,sol):
    """Leading shape bracket from the monotone integral and the exact action.

    Valid for any positive cut. R bounds the integral of the absolute
    Liouville remainder beyond the cut. This is an analytic tail bound,
    with double-precision numerical values for the finite integration.
    """
    x=sol[0]
    R=3/(8*x*x)
    lo=sol[8]+sol[9]/x
    hi=lo+(4/3)*beta**2*action(beta)*np.exp(R)/x
    return lo,hi


def value(m,beta,I,J,B):
    x0=am(m)
    alpha=input_amplitude(m,beta)
    return [m,beta,x0,beta*x0*m/INV_MPC_EV,beta*x0/AEQ,
            np.sqrt(alpha),alpha*B,alpha*J/I,WD*alpha*J/I,
            WD/WR*x0*max(beta,1)]


def main():
    result=[]
    convergence=[]
    for beta in BETAS:
        runs=variation(beta)
        for x,i,j,b,*_ in runs:
            convergence.append((beta,x,i,j,b))
        l,u=shape_bounds(beta,runs[-1])
        x,i,j,b=runs[-1,:4]
        theory=action(beta)
        result.append([beta,theory,i,j,j/theory,b,l,u,
                       j/theory/b if beta else 0.,abs(runs[-2,2]-j)])
    save('hot_kernel','beta I_exact I_num J ratio B B_low B_up reduced_response step_check',result)
    save('hot_cuts','beta cut I_num J B',convergence)
    rows=[value(m,beta,I,J,B) for m in MASSES for beta,I,_,J,_,B,*_ in result]
    save('hot_scan','mass_eV beta am q_Mpc anr_aeq Phi_Mpl shape correction feedback_h2 early_fraction_scale',rows)
    dump('radiation',dict(wr=WR,aeq=AEQ,HR_eV=HR,reduced_Planck_GeV=MPL_EV/1e9,
                          zero_action=action(0.),zero_amplitude_1e22=np.sqrt(input_amplitude(1e-22,0))))
    print('Mass and shell combinations:',len(rows))
    rows=[]
    for beta in BETAS:
        for x,i,j,b,*_ in variation(beta,free=FNU):
            rows.append([beta,x,i,j,j/action(beta),b])
    save('streaming_kernel','beta cut I_num J ratio B_at_cut',rows)


if __name__=='__main__':
    main()

"""A light-cone check in the degree-two TT channel of the closed model.

The emitter and receiver are comoving. Their clock readings are fixed and
the emission slice is filled with identical sources. We isolate a contribution
to log(1+z), with no claim that a single sky separates all other sources.
"""
import math

import numpy as np
from scipy.integrate import solve_ivp

import evolution as ev
import transverse as tr

AXIS = (-.5,-.5,1.)


def eta(u):
    if u <= 1:
        raise ValueError("Use the expanding branch, u>1.")
    return -math.sqrt(2)*math.atanh(1/u)


def transfer(u):
    """b=h/h_static, universal for the equal-energy, degree-two TT lines."""
    if not 1 <= u <= 8:
        raise ValueError("The power-series comparison uses 1 <= u <= 8.")
    _,state = ev.branch([u],[2],[4],4,[1],2,details=True)
    return 10*state["h"][0,0].real


def fluctuation(ue, uo, k=4, N=1, phase_cosine=None):
    """RMS log-redshift perturbation divided by zeta over directions and sites.

    The unphased option is a single zonal condensate or a Section 22 state.
    The phased option is the equal-amplitude Section 22A state only.
    """
    if not 1 < ue < uo <= 8 or k < 2 or N < 1:
        raise ValueError("Use 1 < ue < uo <= 8 and at least one particle, k >= 2.")
    weight = N*tr.angular(k,k,2,2)/(k+1)**2
    if phase_cosine is not None:
        if (k,N)!=(2,2) or abs(phase_cosine)>1:
            raise ValueError("The phase control requires k=N=2 and a cosine.")
        weight = weight*(1+phase_cosine/10)
    h0 = .5/(k+1)
    return abs(transfer(uo)-transfer(ue))*h0*math.sqrt(weight/30)


def wave(uo):
    """Independent integration for the normalised test wave in conformal time."""
    def rhs(t,y):
        v = -math.tanh(t/math.sqrt(2))
        H = (1-v*v)/(math.sqrt(2)*v)
        return [y[1], 8*(v*v-y[0])-2*H*y[1]]
    sol = solve_ivp(rhs,(-24.,eta(uo)),[1.,0.],method="DOP853",
                    dense_output=True,rtol=2e-13,atol=2e-15)
    if not sol.success:
        raise ArithmeticError(sol.message)
    return sol.sol


def photon(ue, uo, direction, amplitude, history, tensor=AXIS):
    """Trace a future-pointing ray backwards from the receiving tetrad.

    The conformal spatial metric in the left-invariant frame is diagonal
    with entries 1+amplitude*b(eta)*tensor. This finite family is a test
    geometry. Only its first derivative is used in the perturbative model.
    """
    te,to = eta(ue),eta(uo)
    if not history.ts[0] < te < to or abs(history.ts[-1]-to)>1e-12:
        raise ValueError("Incompatible wave history or emission time.")
    n = np.asarray(direction,float)
    T = np.asarray(tensor,float)
    if n.shape != (3,) or T.shape != (3,) or not np.linalg.norm(n) or abs(sum(T))>1e-12:
        raise ValueError("Use a direction and a traceless diagonal.")
    n = n/np.linalg.norm(n)
    def metric(t):
        diag = 1+amplitude*history(t)[0]*T
        if np.min(diag) <= 0:
            raise ValueError("Test metric must remain positive definite.")
        return diag
    def rhs(t,state):
        q,x,p = state[0],state[1:4],state[4:7]
        v = p/metric(t)
        v /= math.sqrt(p@v)
        return np.r_[-x@v, q*v+np.cross(x,v), 2*np.cross(p,v),
                     -.5*amplitude*history(t)[1]*(T@v**2)]
    initial = np.r_[1.,0.,0.,0.,n*np.sqrt(metric(to)),0.]
    sol = solve_ivp(rhs,(to,te),initial,method="DOP853",rtol=3.e-13,atol=2.e-15)
    if not sol.success:
        raise ArithmeticError(sol.message)
    y = sol.y[:,-1]
    p = y[4:7]
    log_shift = .5*math.log((p/metric(te))@p)
    if max(abs(y[:4]@y[:4]-1),abs(log_shift-y[7]))>1.e-11:
        raise ArithmeticError("Quaternion norm or photon energy mismatch.")
    return log_shift


def ray_slope(ue,uo,direction,tensor=AXIS,step=.001):
    """Fourth-order centred derivative of the nonlinear null-ray calculation."""
    history = wave(uo)
    def slope(h):
        return (photon(ue,uo,direction,h,history,tensor)
                -photon(ue,uo,direction,-h,history,tensor))/(2*h)
    return (4*slope(step/2)-slope(step))/3

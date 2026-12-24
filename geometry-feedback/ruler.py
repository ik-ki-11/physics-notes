"""Two finite crosses on a Berger sphere. No fitting to field equations.

Use R=1. Inputs to the inverse problem are physical arm lengths and two
optimised prices. The forward check integrates the quaternion ODE instead.
The inverse is local about the round metric. Trial bounds cover our examples.
"""
from itertools import product
import numpy as np
from scipy.integrate import solve_ivp
from scipy.optimize import brentq,least_squares,root


def round_response(r):
    """Rows of d log(price)/d(log u,b) at b=0."""
    r = np.asarray(r,float)
    if not np.all((r>0)&(r<np.pi/2)):
        raise ValueError('Expected an arm ratio between 0 and pi/2.')
    c = np.cos(r)
    s = 2*np.arcsin(np.sin(r)/np.sqrt(2))
    g = 1-2*r*c/(s*np.sqrt(1+c*c))
    return np.stack([g,(3*np.sin(r)**2/(1+c*c)-g)/2],axis=-1)


def edge(r,b):
    """Exact adjacent endpoint distance in units of u, on the near-round branch."""
    angle = r*np.exp(b/2)
    d = np.cos(angle)**2-1j*np.sin(angle)**2
    eta = np.expm1(-3*b)
    def angles(q):
        a = d*np.exp(-1j*eta*q)
        return np.arccos(a.real),a.imag
    def residual(q):
        t,w = angles(q)
        return q-w*t/np.sin(t)
    q = brentq(residual,-np.pi,0.,xtol=2e-15)
    t,_ = angles(q)
    s = np.sqrt(np.exp(-b)*(t*t+eta*q*q))
    # In rescaled geodesic time, pi/(1+max(eta,0)) is a lower bound
    # on cut time, attained along the axis when eta>0.
    if max(t,2*angle)>=np.pi/(1+max(eta,0.)) or s>=np.sqrt(2)*r:
        raise ArithmeticError("Cut-time or active-constraint check failed.")
    return s


def price(arms,u,b):
    return 2*np.sqrt(2)*u*np.array([edge(a/u,b) for a in arms])


def shoot(r,b):
    """Independent endpoint shooting. Evolve the group and body velocity.

    Start at the identity and aim at the relative quaternion of two adjacent
    endpoints. The scalar component is checked after solving for the vector.
    """
    angle = r*np.exp(b/2)
    s,c = np.sin(angle),np.cos(angle)
    target = np.array([c*c,-c*s,c*s,-s*s])
    metric = np.exp(np.array([-b,-b,2*b]))
    def rhs(t,y):
        w,x,v = y[0],y[1:4],y[4:]
        return np.r_[-x@v,w*v+np.cross(x,v),2*np.cross(metric*v,v)/metric]
    def endpoint(v):
        sol = solve_ivp(rhs,[0.,1.],np.r_[1.,0.,0.,0.,v],method="DOP853",
                        atol=2e-15,rtol=4e-14)
        if not sol.success:
            raise ArithmeticError(sol.message)
        return sol.y[:4,-1]
    direct = target[1:]*np.arccos(target[0])/np.linalg.norm(target[1:])
    sol = root(lambda v:endpoint(v)[1:]-target[1:],direct,tol=2e-12)
    if np.linalg.norm(endpoint(sol.x)-target)>1e-12:
        raise ArithmeticError("Failed to hit adjacent endpoint.")
    return np.sqrt(metric@sol.x**2)


def infer(arms,prices):
    """Local inverse, given only the two measured prices and proper lengths."""
    arms = np.array(arms,float)
    prices = np.array(prices,float)
    if (arms.shape!=(2,) or prices.shape!=(2,) or np.min(prices)<=0
            or not 0<arms[0]<arms[1]):
        raise ValueError('Use two distinct increasing positive arms and two prices.')
    floor = max(arms)/1.26
    x = np.log(floor)
    # A round, single-price initial guess. The actual u and b are not inputs.
    def guess(a):
        return a*2*np.sqrt(2)*(2*np.arcsin(np.sin(arms[1]/a)/np.sqrt(2)))-prices[1]
    first = brentq(guess,floor,8*floor) if guess(floor)*guess(8*floor)<0 else 1.3*floor
    fit = least_squares(lambda y:np.log(price(arms,np.exp(y[0]),y[1])/prices),
                        [np.log(first),0.],bounds=([x,-.04],[x+np.log(8),.04]),
                        ftol=1e-14,xtol=1e-14,gtol=1.e-15)
    if not fit.success or max(abs(fit.fun))>2.e-12:
        raise ArithmeticError("Cannot invert these data in the demonstration window.")
    return np.exp(fit.x[0]),fit.x[1]


def recover(us,bs,arms=(.8,1.45),noise=1e-6):
    """Shooting data, inversion errors and four endpoint perturbations per slice."""
    arms = np.asarray(arms,float)
    out = []
    for u,b in zip(us,bs,strict=True):
        val = 2*np.sqrt(2)*u*np.array([shoot(a/u,b) for a in arms])
        ref = price(arms,u,b)
        est = infer(arms,val)
        worst = np.zeros(2)
        for signs in product([-1.,1.],repeat=2):
            test = infer(arms,val*np.exp(noise*np.array(signs)))
            worst = np.maximum(worst,[abs(np.log(test[0]/u)),abs(test[1]-b)])
        row = [u,b,*val,*est,max(abs(val-ref)),*worst]
        out.append(row)
    return np.array(out)


def photon_check(k,eps,ue=1.25,uo=2.,directions=17):
    """Propagate null momenta backwards, predict the observable from crosses only."""
    import closed
    import observation
    n = k+1
    x = np.linspace(-1.,1.,directions)
    state = closed.solve_branch(k,eps,[ue,uo]).state
    readings = recover([ue,uo],state[1])
    be,bo = state[1]
    # Orthonormal viewing directions and unit conformal energy at reception.
    initial = np.stack((np.exp(-bo/2)*np.sqrt(1-x*x),0*x,np.exp(bo)*x,1+0*x),axis=1)
    def rhs(t,y):
        b,db = y[1],y[4]
        ray = y[6:].reshape(-1,4)
        p,E = ray[:,:3],ray[:,3:]
        v = np.exp([b,b,-2*b])*p
        dp = 2*np.cross(p,v)/E
        dE = (db/(2*E))*np.sum(v*p*[1,1,-2],axis=1,keepdims=True)
        return np.r_[closed.flow(y[:6],n,eps,True),np.column_stack((dp,dE)).ravel()]
    def stop(t,y):
        return y[0]-ue
    stop.terminal = True
    beam = solve_ivp(rhs,[0.,-12.],np.r_[state[:,1],initial.ravel()],method='DOP853',
                     rtol=5e-14,atol=1e-15,events=stop)
    if not beam.success or not beam.t_events[0].size:
        raise ArithmeticError('Rays did not reach emission radius.')
    arrival = beam.y[6:,-1].reshape(-1,4)
    p,E = arrival[:,:3],arrival[:,3]
    null = E**2-np.sum(np.exp([be,be,-2*be])*p*p,axis=1)
    exact = uo/ue*E
    (ae,ce),(ao,co) = readings[:,4:6]
    inferred = ao/ae*np.exp(observation.log_redshift(x,ce,co))
    return readings,np.column_stack((x,exact,inferred,null))

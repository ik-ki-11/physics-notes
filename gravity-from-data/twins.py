"""Produce expanding, monotone H histories with identical finite distance predictions."""
import numpy as np
import sympy as sp
from scipy.integrate import quad
from scipy.stats import norm

from histories import Problem, logh, slope, predict, distance
from observations import load, save

CENTER, HALF = .706, .09
TARGETS = (-.2,.2)


def seed(s):
    t = np.asarray(s)**2
    return .5*t*np.maximum(1-t,0.)**5*(1-5*t)


def shape(s):
    t = np.asarray(s)**2
    return s*np.maximum(1-t,0.)**4*(1-16*t+35*t*t)


def dshape(s):
    t = np.asarray(s)**2
    return np.maximum(1-t,0.)**3*(1-5*t)*(91*t*t-52*t+1)


def certify():
    """Isolate all stationary points with rational endpoints, then bound by interval arithmetic."""
    s = sp.Symbol("s")
    A = s**2*(1-s**2)**5*(1-5*s**2)/2
    assert sp.integrate(A,(s,0,1)) == sp.integrate(A,(s,-1,0)) == 0
    f = sp.diff(A,s)
    assert sp.simplify(f-s*(1-s*s)**4*(1-16*s*s+35*s**4))==0
    assert sp.diff(f,s).subs(s,0)==1 and f.subs(s,0)==0
    assert all(sp.diff(f,s,j).subs(s,i)==0 for i in [-1,1] for j in range(4))
    for P,limit in [(f,sp.Rational(147,1000)),(sp.diff(f,s),sp.Rational(5,4))]:
        coeffs = sp.Poly(P,s).all_coeffs()
        boxes = sp.intervals(sp.diff(P,s),eps=sp.Rational(1,10**14),inf=0,sup=1)
        for (l,h),_ in boxes:
            a = b = 0
            for v in coeffs:
                vals = [v + m*t for m in (a,b) for t in (l,h)]
                a, b = min(vals),max(vals)
            assert -limit<a<=b<limit
        assert max(abs(P.subs(s,j)) for j in [0,1])<limit
    assert sp.simplify(sp.diff(f,s)-(1-s**2)**3*(1-5*s**2)*(91*s**4-52*s**2+1))==0
    return float(abs(f.subs(s,1/sp.sqrt(5))))


class Twins:
    def __init__(self, base, width=HALF):
        self.base = base
        self.width = width
        self.u0 = self.u(CENTER)
        self.q0 = self.q(CENTER)

    def u(self, z, target=None):
        y = self.base.L*np.exp(-logh(np.log1p(z),*self.base.theta))
        if target is not None:
            y += (self.q0-target)*self.u0*self.width/(1+CENTER)*shape((z-CENTER)/self.width)
        return y

    def q(self, z, target=None):
        s = slope(np.log1p(z),*self.base.theta)
        if target is None:
            return s-1
        change = (self.q0-target)*self.u0/(1+CENTER)*dshape((z-CENTER)/self.width)
        return (s*self.u(z)-(1+z)*change)/self.u(z,target)-1

    def delta_d(self, z, target):
        return ((self.q0-target)*self.u0*self.width**2/(1+CENTER)
                *seed((z-CENTER)/self.width))

    def integral(self, z, target=None):
        inside = [u for u in [CENTER-self.width,CENTER,CENTER+self.width] if 0<u<z]
        return quad(lambda v:self.u(v,target), 0,z,points=inside,epsabs=1.e-11,epsrel=1.e-13)[0]

    def readings(self, d, target=None):
        u = self.u(d.z,target)
        chi = np.array([self.integral(z,target) for z in d.z])
        D = self.base.L*distance(chi/self.base.L,self.base.k)
        return np.select([d.kind=="DH",d.kind=="DM"],[u,D],np.cbrt(d.z*u*D*D))

    def response(self, z, target):
        # X/H0^2 and rho/rho0 in a flat realization with independently conserved dust.
        return (self.base.L/self.u(z,target))**2,(1+z)**3


def window_averages(twin, target):
    a,b = .6,.8
    cuts = [CENTER-HALF,CENTER,CENTER+HALF]
    def avg(fun):
        return quad(fun,a,b,points=cuts,epsabs=5e-13,epsrel=2e-13)[0]/(b-a)
    # Exchange integrals for the top-hat transverse mean.
    return avg(lambda z:twin.u(z,target)), twin.integral(a,target)+avg(
        lambda z:(b-z)*twin.u(z,target))


def run(d):
    peak = certify()
    records = []
    for sn in ["all","curved"]:
        base = Problem(d,sn).fit()
        t = Twins(base)
        expect = predict(d.z,d.kind,base.theta,base.L,base.k,128)
        lo,hi = CENTER-HALF,CENTER+HALF
        assert base.n - base.p*base.b > 0   # s increasing
        assert t.u(hi)*slope(np.log1p(lo),*base.theta)/(1+hi) > 8.5
        for target in TARGETS:
            assert abs(t.q(CENTER,target)-target)<1e-13
            assert abs(t.q0-target)*t.u0/(1+CENTER)*1.25 < 4.
            assert abs(t.q0-target)*t.u0*HALF/(1+CENTER)*.147 < .05
            y = t.readings(d,target)
            dif = np.max(abs(y-expect))
            Q = np.linalg.norm(np.linalg.solve(np.linalg.cholesky(d.C),y-d.y))**2
            assert dif<2e-11 and abs(Q-base.chi)<5e-10
            w = window_averages(t,target) if sn=="all" else ("","")
            if sn=="all":
                assert np.max(np.abs(np.subtract(w,window_averages(t,None))))<1.e-11
            records.append((sn, t.q0,target,t.q0-target,t.u0,dif,Q,*w))
    save("twins.csv","sample q_base q_target lambda u_star max_distance_error Q mean_u mean_d",records)
    print(records[0])
    a = Problem(d).fit()
    t = Twins(a)
    rows = []
    for z in np.linspace(.58,.83,501):
        m,p = TARGETS
        X1,rho = t.response(z,m)
        X2,_ = t.response(z,p)
        rows.append((z,t.u(z),t.u(z,m),t.u(z,p),t.q(z),t.q(z,m),t.q(z,p),t.delta_d(z,m),
                     t.delta_d(z,p),X1,X2,rho))
    save("hidden.csv","z u_base u_minus u_plus q_base q_minus q_plus dm_minus_shift "
         "dm_plus_shift X_minus X_plus rho",rows)
    design = []
    for width in [.18,.09,.045,.0225,.01125]:
        t = Twins(a,width)
        z = CENTER+width/np.sqrt(5.)
        diff = abs(t.u(z,TARGETS[0])-t.u(z,TARGETS[1]))
        assert abs(diff-(TARGETS[1]-TARGETS[0])*width*t.u0*peak/(1+CENTER))<1e-12
        for sigma in [.3,.1,.03,.01]:
            design.append((width,CENTER-width/np.sqrt(5.),z,diff,sigma,diff**2/(2*sigma**2),
                           norm.cdf(-diff/(2*sigma)),diff/(2*norm.isf(.05))))
    save("design.csv","width z_left z_right delta_u sigma KL_nats P_error sigma_5pct",design)


if __name__ == "__main__":
    run(load())
